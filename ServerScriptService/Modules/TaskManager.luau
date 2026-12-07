--!strict
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage.Shared.GameConfig)
local Network = require(ReplicatedStorage.Shared.Network)
local TaskDefinitions = require(ReplicatedStorage.Shared.TaskDefinitions)
local MessManager = require(script.Parent.MessManager)
local TableManager = require(script.Parent.TableManager)

export type AssignedTaskEntry = {
	id: string,
	title: string,
	completed: boolean,
}

export type TaskCallbacks = {
	onTaskCompleted: () -> (),
}

local TaskManager = {}

local callbacks: TaskCallbacks? = nil
local playerChecklists: { [Player]: { AssignedTaskEntry } } = {}
local activePrompts: { ProximityPrompt } = {}

local function shuffle<T>(list: { T }): { T }
	local copy = table.clone(list)
	for i = #copy, 2, -1 do
		local j = math.random(1, i)
		copy[i], copy[j] = copy[j], copy[i]
	end
	return copy
end

local function getPromptPart(inst: Instance): BasePart?
	if inst:IsA("Model") then
		return inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart")
	elseif inst:IsA("BasePart") then
		return inst
	end
	return nil
end

-- Prompts sit on an attachment just above the prop's top so they stay on-screen
-- even when the prop's centre is hidden (e.g. a cabinet under a countertop).
local function createPromptAnchor(prop: Instance, part: BasePart): Attachment
	-- Top of the prop's solid parts (decor with CanCollide off, like pipes or
	-- antennas, is ignored so the prompt stays within reach).
	local topY = part.Position.Y + part.Size.Y / 2
	if prop:IsA("Model") then
		for _, d in ipairs(prop:GetDescendants()) do
			if d:IsA("BasePart") and d.CanCollide then
				topY = math.max(topY, d.Position.Y + d.Size.Y / 2)
			end
		end
	end
	-- ...but never more than 6 studs above the prop's base, so tall props
	-- (fridge, stove hood, water heater) keep the prompt at reach height.
	local baseY = part.Position.Y - part.Size.Y / 2
	local topPos = Vector3.new(part.Position.X, math.min(topY + 0.5, baseY + 6), part.Position.Z)
	local anchor = Instance.new("Attachment")
	anchor.Name = "TaskPromptAnchor"
	anchor.Parent = part
	anchor.WorldPosition = topPos
	return anchor
end

local function destroyPrompt(prompt: ProximityPrompt)
	local anchor = prompt.Parent
	prompt:Destroy()
	if anchor and anchor:IsA("Attachment") and anchor.Name == "TaskPromptAnchor" then
		anchor:Destroy()
	end
end

local function sendChecklist(player: Player)
	local list = playerChecklists[player] or {}
	Network.Events.TaskListUpdated:FireClient(player, list)
end

local function clearAllPrompts()
	for _, prompt in ipairs(activePrompts) do
		if prompt and prompt.Parent then
			destroyPrompt(prompt)
		end
	end
	table.clear(activePrompts)
end

function TaskManager.Init(hooks: TaskCallbacks)
	callbacks = hooks
	TableManager.Setup()
end

function TaskManager.StartRound(assignments: { [Player]: string }): number
	clearAllPrompts()
	TableManager.EndRound()
	table.clear(playerChecklists)

	local totalAssignedTasks = 0

	for player, role in pairs(assignments) do
		if role == GameConfig.ROBOT_ROLE then
			playerChecklists[player] = {
				{
					id = "Robot_CleanAll",
					title = "Clean all messes & puddles!",
					completed = false,
				},
			}
			sendChecklist(player)
			continue
		end

		local rolePool = shuffle(TaskDefinitions.GetTasksForRole(role))
		local checklist: { AssignedTaskEntry } = {}
		local targetCount = math.min(GameConfig.TASKS_PER_FAMILY_PLAYER, #rolePool)

		for i = 1, targetCount do
			local taskDef = rolePool[i]

			-- The dining table is a multi-step co-op chore handled by TableManager
			-- rather than a single-hold prompt.
			if taskDef.id == "Mother_SetTable" then
				local tableEntry: AssignedTaskEntry = {
					id = taskDef.id,
					title = taskDef.title,
					completed = false,
				}
				table.insert(checklist, tableEntry)
				totalAssignedTasks += 1

				TableManager.BindTask(player, function()
					sendChecklist(player)
				end, function()
					tableEntry.completed = true
					sendChecklist(player)

					if math.random() <= taskDef.messChance and #taskDef.messTypes > 0 then
						local chosenMess = taskDef.messTypes[math.random(1, #taskDef.messTypes)]
						MessManager.SpawnMessAt(TableManager.GetCenterPosition(), chosenMess)
					end

					if callbacks then
						callbacks.onTaskCompleted()
					end
				end)
				continue
			end

			local taggedProps = CollectionService:GetTagged(taskDef.tag)

			if #taggedProps == 0 then
				warn(("[TaskManager] No object in Workspace has tag '%s' for %s"):format(taskDef.tag, role))
				continue
			end

			local prop = taggedProps[math.random(1, #taggedProps)]
			local part = getPromptPart(prop)
			if not part then continue end

			local entry: AssignedTaskEntry = {
				id = taskDef.id,
				title = taskDef.title,
				completed = false,
			}
			table.insert(checklist, entry)
			totalAssignedTasks += 1

			local prompt = Instance.new("ProximityPrompt")
			prompt.Name = "TaskPrompt_" .. taskDef.id
			prompt.ObjectText = taskDef.title
			prompt.ActionText = taskDef.actionText
			prompt.HoldDuration = taskDef.holdDuration
			prompt.MaxActivationDistance = 10
			prompt.RequiresLineOfSight = false
			prompt:SetAttribute("PromptCategory", "Task")
			prompt:SetAttribute("AssignedRole", role)
			prompt:SetAttribute("IsActive", true)
			prompt.Parent = createPromptAnchor(prop, part)
			table.insert(activePrompts, prompt)

			prompt.Triggered:Connect(function(triggeringPlayer: Player)
				if entry.completed then return end
				if triggeringPlayer ~= player then return end
				if triggeringPlayer:GetAttribute("Role") ~= role then return end

				entry.completed = true
				prompt:SetAttribute("IsActive", false)
				destroyPrompt(prompt)

				sendChecklist(player)

				if math.random() <= taskDef.messChance and #taskDef.messTypes > 0 then
					local chosenMess = taskDef.messTypes[math.random(1, #taskDef.messTypes)]
					MessManager.SpawnMessAt(part.Position, chosenMess)
				end

				if callbacks then
					callbacks.onTaskCompleted()
				end
			end)
		end

		playerChecklists[player] = checklist
		sendChecklist(player)
	end

	return totalAssignedTasks
end

-- Called when a player leaves mid-round. Drops their checklist and returns how many
-- of their tasks were still unfinished, so the round total can be reduced.
function TaskManager.RemovePlayer(player: Player): number
	local list = playerChecklists[player]
	if not list then return 0 end

	local unfinished = 0
	for _, entry in ipairs(list) do
		if not entry.completed then
			unfinished += 1
			entry.completed = true -- stops any late prompt trigger from counting
			if entry.id == "Mother_SetTable" then
				TableManager.EndRound()
			end
		end
	end

	playerChecklists[player] = nil
	return unfinished
end

function TaskManager.EndRound()
	clearAllPrompts()
	TableManager.EndRound()
	for player in pairs(playerChecklists) do
		playerChecklists[player] = {}
		sendChecklist(player)
	end
	table.clear(playerChecklists)
end

return TaskManager