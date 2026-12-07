--!strict
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Network = require(ReplicatedStorage.Shared.Network)

export type MessCallbacks = {
	onMessSpawned: (amount: number) -> (),
	onMessCleaned: (amount: number) -> (),
}

local MessManager = {}

local callbacks: MessCallbacks? = nil
local isFlooding = false
local floodThread: thread? = nil
local activeFloodPrompt: ProximityPrompt? = nil
-- "Robot" normally; "Any" if the Robot left mid-round so family can finish cleaning
local cleanerRole = "Robot"

local MESS_COLORS: { [string]: Color3 } = {
	Dust = Color3.fromRGB(165, 165, 175),
	Spill = Color3.fromRGB(95, 185, 255),
	Trash = Color3.fromRGB(145, 110, 75),
	ScatteredToys = Color3.fromRGB(255, 120, 145),
	FloodPuddle = Color3.fromRGB(55, 155, 255),
}

local function getActiveMessesFolder(): Folder
	local folder = workspace:FindFirstChild("ActiveMesses") :: Folder?
	if not folder then
		local newFolder = Instance.new("Folder")
		newFolder.Name = "ActiveMesses"
		newFolder.Parent = workspace
		folder = newFolder
	end
	return folder :: Folder
end

local function createMessVisual(messType: string): Model
	local assetsFolder = ReplicatedStorage:FindFirstChild("Assets")
	local prefabsFolder = assetsFolder and assetsFolder:FindFirstChild("MessPrefabs")
	local prefab = prefabsFolder and prefabsFolder:FindFirstChild(messType)

	if prefab and prefab:IsA("Model") then
		local clone = prefab:Clone()
		for _, desc in ipairs(clone:GetDescendants()) do
			if desc:IsA("BasePart") then
				desc.Anchored = true
				desc.CanCollide = false
			end
		end
		return clone
	end

	local model = Instance.new("Model")
	model.Name = messType

	local part = Instance.new("Part")
	part.Name = "Hitbox"
	part.Anchored = true
	part.CanCollide = false
	part.Material = Enum.Material.SmoothPlastic
	part.Color = MESS_COLORS[messType] or Color3.fromRGB(200, 200, 200)

	if messType == "Spill" or messType == "FloodPuddle" then
		part.Shape = Enum.PartType.Cylinder
		part.Size = Vector3.new(0.2, 3.6, 3.6)
		part.Orientation = Vector3.new(0, 0, 90)
	elseif messType == "Dust" then
		part.Shape = Enum.PartType.Ball
		part.Size = Vector3.new(1.8, 1.2, 1.8)
	else
		part.Size = Vector3.new(1.8, 1.2, 1.8)
	end

	part.Parent = model
	model.PrimaryPart = part
	return model
end

local function findFloorPosition(origin: Vector3): Vector3
	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	rayParams.FilterDescendantsInstances = { getActiveMessesFolder() }

	local result = workspace:Raycast(origin + Vector3.new(0, 4, 0), Vector3.new(0, -20, 0), rayParams)
	if result then
		return result.Position + Vector3.new(0, 0.25, 0)
	end
	return origin
end

function MessManager.Init(hooks: MessCallbacks)
	callbacks = hooks
	getActiveMessesFolder()
end

function MessManager.SpawnMessAt(worldPos: Vector3, messType: string): Model
	local activeFolder = getActiveMessesFolder()
	local messModel = createMessVisual(messType)

	local jitter = Vector3.new(math.random(-35, 35) / 10, 0, math.random(-35, 35) / 10)
	local groundedPos = findFloorPosition(worldPos + jitter)
	messModel:PivotTo(CFrame.new(groundedPos))
	messModel.Parent = activeFolder

	local attachPart = messModel.PrimaryPart or messModel:FindFirstChildWhichIsA("BasePart")
	if attachPart then
		local prompt = Instance.new("ProximityPrompt")
		prompt.Name = "MessCleanPrompt"
		prompt.ObjectText = messType
		prompt.ActionText = "Vacuum / Clean"
		prompt.HoldDuration = 1.2
		prompt.MaxActivationDistance = 10
		prompt.RequiresLineOfSight = false
		prompt:SetAttribute("PromptCategory", "Mess")
		prompt:SetAttribute("AssignedRole", cleanerRole)
		prompt:SetAttribute("IsActive", true)
		prompt.Parent = attachPart

		local cleaned = false
		prompt.Triggered:Connect(function(player: Player)
			if cleaned then return end
			local role = player:GetAttribute("Role")
			if cleanerRole == "Robot" and role ~= "Robot" then return end
			if typeof(role) ~= "string" or role == "" then return end

			cleaned = true
			messModel:Destroy()
			if callbacks then
				callbacks.onMessCleaned(1)
			end
		end)
	end

	if callbacks then
		callbacks.onMessSpawned(1)
	end

	return messModel
end

function MessManager.SpawnInitialMesses(count: number)
	local messTypes = { "Dust", "Spill", "Trash", "ScatteredToys" }
	local spawnNodes = CollectionService:GetTagged("MessSpawn")

	if #spawnNodes == 0 then
		spawnNodes = CollectionService:GetTagged("HouseSpawn")
	end

	if #spawnNodes == 0 then
		warn("[MessManager] No MessSpawn tags or HouseSpawns found for initial messes.")
		return
	end

	for i = 1, count do
		local node = spawnNodes[((i - 1) % #spawnNodes) + 1]
		local pos = if node:IsA("Model")
			then node:GetPivot().Position
			elseif node:IsA("BasePart") then node.Position
			else Vector3.zero

		local chosenType = messTypes[math.random(1, #messTypes)]
		MessManager.SpawnMessAt(pos, chosenType)
	end
end

function MessManager.TriggerFloodingSink(onRepaired: (() -> ())?)
	if isFlooding then return end

	local sinks = CollectionService:GetTagged("FloodingSink")
	if #sinks == 0 then
		sinks = CollectionService:GetTagged("Task_Father_Pipe")
	end
	if #sinks == 0 then return end

	local sink = sinks[math.random(1, #sinks)]
	local sinkPart: BasePart? = if sink:IsA("Model")
		then (sink.PrimaryPart or sink:FindFirstChildWhichIsA("BasePart"))
		elseif sink:IsA("BasePart") then sink
		else nil

	if not sinkPart then return end

	isFlooding = true
	Network.Events.HazardAlert:FireAllClients(true, "FLOODING SINK! Repair the pipe before water spreads!")

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "FloodRepairPrompt"
	prompt.ObjectText = "Overflowing Sink"
	prompt.ActionText = "Repair Pipe"
	prompt.HoldDuration = 2.5
	prompt.MaxActivationDistance = 10
	prompt.RequiresLineOfSight = false
	prompt:SetAttribute("PromptCategory", "Hazard")
	prompt:SetAttribute("AssignedRole", "Family")
	prompt:SetAttribute("IsActive", true)
	prompt.Parent = sinkPart
	activeFloodPrompt = prompt

	prompt.Triggered:Connect(function(player: Player)
		if not isFlooding then return end
		if player:GetAttribute("Role") == "Robot" then return end

		MessManager.StopFloodingSink()
		if onRepaired then
			onRepaired()
		end
	end)

	floodThread = task.spawn(function()
		local puddleCount = 0
		while isFlooding and puddleCount < 8 do
			puddleCount += 1
			local spreadRadius = 2 + puddleCount * 1.4
			local angle = math.random() * math.pi * 2
			-- spread away from the sink's back wall (along the sink's facing / LookVector side)
			local away = sinkPart:GetAttribute("FloodDirection") or Vector3.new(0, 0, 1)
			local side = Vector3.new(away.Z, 0, -away.X)
			local offset = away * (2 + math.abs(math.sin(angle)) * spreadRadius) + side * (math.cos(angle) * spreadRadius)
			MessManager.SpawnMessAt(sinkPart.Position + offset, "FloodPuddle")
			task.wait(6)
		end
	end)
end

function MessManager.StopFloodingSink()
	isFlooding = false

	if floodThread then
		task.cancel(floodThread)
		floodThread = nil
	end

	if activeFloodPrompt then
		activeFloodPrompt:Destroy()
		activeFloodPrompt = nil
	end

	Network.Events.HazardAlert:FireAllClients(false, "")
end

-- Lets any role clean messes (used when the Robot disconnects mid-round)
function MessManager.SetAnyoneCanClean(enabled: boolean)
	cleanerRole = if enabled then "Any" else "Robot"
	for _, d in ipairs(getActiveMessesFolder():GetDescendants()) do
		if d:IsA("ProximityPrompt") and d:GetAttribute("PromptCategory") == "Mess" then
			d:SetAttribute("AssignedRole", cleanerRole)
		end
	end
end

function MessManager.IsFlooding(): boolean
	return isFlooding
end

function MessManager.EndRound()
	MessManager.StopFloodingSink()
	cleanerRole = "Robot"
	getActiveMessesFolder():ClearAllChildren()
end

return MessManager