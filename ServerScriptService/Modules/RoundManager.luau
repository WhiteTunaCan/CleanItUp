----!strict
--local Players = game:GetService("Players")
--local ReplicatedStorage = game:GetService("ReplicatedStorage")

--local GameConfig = require(ReplicatedStorage.Shared.GameConfig)
--local Network = require(ReplicatedStorage.Shared.Network)
--local RoleManager = require(script.Parent.RoleManager)

--local RoundManager = {}
--RoundManager.State = "WaitingForPlayers"
--RoundManager.CurrentLevel = 1
--RoundManager.TimeLeft = 0

--RoundManager.TasksCompleted = 0
--RoundManager.TotalTasks = 0
--RoundManager.ActiveMessCount = 0

--local activeParticipants: { Player } = {}
--local roundOutcome: "Win" | "Lose" | nil = nil

--local function getRequiredPlayerCount(): number
--	return GameConfig.DEBUG_SOLO_MODE and 1 or GameConfig.MIN_PLAYERS
--end

--local function broadcastState()
--	Network.Events.GameStateChanged:FireAllClients(
--		RoundManager.State,
--		RoundManager.TimeLeft,
--		RoundManager.CurrentLevel
--	)
--end

--local function broadcastProgress()
--	Network.Events.ProgressUpdated:FireAllClients(
--		RoundManager.TasksCompleted,
--		RoundManager.TotalTasks,
--		RoundManager.ActiveMessCount
--	)
--end

--local function teleportPlayersToHouse(players: { Player })
--	local houseSpawnsFolder = workspace:FindFirstChild("HouseSpawns")
--	if not houseSpawnsFolder then
--		warn("[RoundManager] Missing Workspace.HouseSpawns folder!")
--		return
--	end

--	local spawnPoints = houseSpawnsFolder:GetChildren()
--	if #spawnPoints == 0 then
--		warn("[RoundManager] Workspace.HouseSpawns has no Spawn1..Spawn5 parts inside it!")
--		return
--	end

--	for index, player in ipairs(players) do
--		local character = player.Character
--		local rootPart = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
--		local targetSpawn = spawnPoints[((index - 1) % #spawnPoints) + 1] :: BasePart?

--		if rootPart and targetSpawn then
--			rootPart.CFrame = targetSpawn.CFrame + Vector3.new(0, 3, 0)
--		end
--	end
--end

--local function teleportPlayersToLobby(players: { Player })
--	local lobbySpawn = workspace:FindFirstChild("LobbySpawn") :: BasePart?
--	if not lobbySpawn then return end

--	for _, player in ipairs(players) do
--		local character = player.Character
--		local rootPart = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
--		if rootPart then
--			rootPart.CFrame = lobbySpawn.CFrame + Vector3.new(0, 3, 0)
--		end
--	end
--end

--function RoundManager.RegisterTaskCompleted()
--	if RoundManager.State ~= "InRound" then return end
--	RoundManager.TasksCompleted += 1
--	broadcastProgress()
--	RoundManager.CheckWinCondition()
--end

--function RoundManager.RegisterMessSpawned(amount: number?)
--	if RoundManager.State ~= "InRound" then return end
--	RoundManager.ActiveMessCount += (amount or 1)
--	broadcastProgress()
--end

--function RoundManager.RegisterMessCleaned(amount: number?)
--	if RoundManager.State ~= "InRound" then return end
--	RoundManager.ActiveMessCount = math.max(0, RoundManager.ActiveMessCount - (amount or 1))
--	broadcastProgress()
--	RoundManager.CheckWinCondition()
--end

--function RoundManager.CheckWinCondition()
--	if RoundManager.State ~= "InRound" then return end
--	if RoundManager.TasksCompleted >= RoundManager.TotalTasks and RoundManager.ActiveMessCount <= 0 then
--		roundOutcome = "Win"
--	end
--end

--local function runIntermission(): boolean
--	RoundManager.State = "Intermission"
--	RoundManager.TimeLeft = GameConfig.INTERMISSION_TIME

--	while RoundManager.TimeLeft > 0 do
--		if #Players:GetPlayers() < getRequiredPlayerCount() then
--			RoundManager.State = "WaitingForPlayers"
--			broadcastState()
--			return false
--		end

--		broadcastState()
--		task.wait(1)
--		RoundManager.TimeLeft -= 1
--	end

--	return true
--end

--local function runRound()
--	activeParticipants = {}
--	for _, player in ipairs(Players:GetPlayers()) do
--		if #activeParticipants < GameConfig.MAX_PLAYERS then
--			table.insert(activeParticipants, player)
--		end
--	end

--	-- Spin the role roulette UI for 3 seconds, then lock in roles
--	RoundManager.State = "RollingRoles"
--	RoundManager.TimeLeft = 0
--	broadcastState()

--	local assignments = RoleManager.InitiateRoleAssignment(activeParticipants)

--	local familyCount = 0
--	for _, role in pairs(assignments) do
--		if role ~= GameConfig.ROBOT_ROLE then
--			familyCount += 1
--		end
--	end

--	local effectiveFamilyCount = math.max(1, familyCount)
--	RoundManager.TasksCompleted = 0
--	RoundManager.TotalTasks = effectiveFamilyCount * GameConfig.TASKS_PER_FAMILY_PLAYER
--	RoundManager.ActiveMessCount = GameConfig.INITIAL_MESS_COUNT + (RoundManager.CurrentLevel - 1) * 2
--	roundOutcome = nil

--	-- Teleport everyone into the house right as their role reveals
--	teleportPlayersToHouse(activeParticipants)

--	RoundManager.State = "InRound"
--	RoundManager.TimeLeft = math.max(60, GameConfig.BASE_ROUND_TIME - (RoundManager.CurrentLevel - 1) * 5)
--	broadcastState()
--	broadcastProgress()

--	while RoundManager.TimeLeft > 0 and roundOutcome == nil do
--		if #activeParticipants == 0 then
--			roundOutcome = "Lose"
--			break
--		end

--		task.wait(1)
--		RoundManager.TimeLeft -= 1
--		broadcastState()
--	end

--	if roundOutcome == nil then
--		roundOutcome = "Lose"
--	end

--	RoundManager.State = "RoundOver"
--	RoundManager.TimeLeft = GameConfig.ROUND_END_TIME
--	broadcastState()

--	if roundOutcome == "Win" then
--		print(("[RoundManager] VICTORY on Level %d!"):format(RoundManager.CurrentLevel))
--		RoundManager.CurrentLevel += 1
--	else
--		print(("[RoundManager] TIME EXPIRED on Level %d!"):format(RoundManager.CurrentLevel))
--	end

--	task.wait(GameConfig.ROUND_END_TIME)

--	RoleManager.ClearRoles(activeParticipants)
--	teleportPlayersToLobby(activeParticipants)
--	activeParticipants = {}
--end

--function RoundManager.StartLoop()
--	Players.PlayerRemoving:Connect(function(leavingPlayer)
--		local idx = table.find(activeParticipants, leavingPlayer)
--		if idx then
--			table.remove(activeParticipants, idx)
--		end
--	end)

--	task.spawn(function()
--		while true do
--			if #Players:GetPlayers() < getRequiredPlayerCount() then
--				RoundManager.State = "WaitingForPlayers"
--				RoundManager.TimeLeft = 0
--				broadcastState()
--				task.wait(1)
--			else
--				local ready = runIntermission()
--				if ready then
--					runRound()
--				end
--			end
--		end
--	end)
--end

--return RoundManager

--!strict
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage.Shared.GameConfig)
local Network = require(ReplicatedStorage.Shared.Network)
local RoleManager = require(script.Parent.RoleManager)
local TaskManager = require(script.Parent.TaskManager)
local MessManager = require(script.Parent.MessManager)

local MAX_LAUNCH_LEVEL = 10

local RoundManager = {}
RoundManager.State = "WaitingForPlayers"
RoundManager.CurrentLevel = 1
RoundManager.TimeLeft = 0

RoundManager.TasksCompleted = 0
RoundManager.TotalTasks = 0
RoundManager.ActiveMessCount = 0

local activeParticipants: { Player } = {}
local roundOutcome: "Win" | "Lose" | nil = nil
local hasRobotInMatch = false
local hostStartRequested = false

local function isPrivateServer(): boolean
	return game.PrivateServerId ~= "" and game.PrivateServerOwnerId ~= 0
end

local function isPrivateHost(player: Player): boolean
	return isPrivateServer() and player.UserId == game.PrivateServerOwnerId
end

local function tagHostAttribute(player: Player)
	player:SetAttribute("IsPrivateHost", isPrivateHost(player))
end

local function getRequiredPlayerCount(): number
	return GameConfig.DEBUG_SOLO_MODE and 1 or GameConfig.MIN_PLAYERS
end

local VOTE_TIME = 15

-- House spawn points are parts tagged "HouseSpawn" (kept inside the house model).
-- Falls back to a Workspace.HouseSpawns folder if no tagged parts exist.
local function getHouseSpawnPoints(): { BasePart }
	local list: { BasePart } = {}
	for _, inst in ipairs(CollectionService:GetTagged("HouseSpawn")) do
		if inst:IsA("BasePart") and inst:IsDescendantOf(workspace) then
			table.insert(list, inst)
		end
	end
	if #list == 0 then
		local folder = workspace:FindFirstChild("HouseSpawns")
		if folder then
			for _, child in ipairs(folder:GetChildren()) do
				if child:IsA("BasePart") then
					table.insert(list, child)
				end
			end
		end
	end
	return list
end

local function broadcastState()
	Network.Events.GameStateChanged:FireAllClients(
		RoundManager.State,
		RoundManager.TimeLeft,
		RoundManager.CurrentLevel
	)
end

local function broadcastProgress()
	Network.Events.ProgressUpdated:FireAllClients(
		RoundManager.TasksCompleted,
		RoundManager.TotalTasks,
		RoundManager.ActiveMessCount
	)
end

local function teleportPlayersToHouse(players: { Player })
	local spawnPoints = getHouseSpawnPoints()
	if #spawnPoints == 0 then
		warn("[RoundManager] No parts tagged 'HouseSpawn' found - players can't be sent into the house!")
		return
	end

	for index, player in ipairs(players) do
		local targetSpawn = spawnPoints[((index - 1) % #spawnPoints) + 1] :: BasePart
		task.spawn(function()
			-- Wait (up to 10s) for characters that are still loading or respawning
			local deadline = os.clock() + 10
			local rootPart: BasePart? = nil
			while os.clock() < deadline and player.Parent == Players do
				local character = player.Character
				rootPart = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
				if rootPart then break end
				task.wait(0.2)
			end
			if rootPart and RoundManager.State == "InRound" then
				rootPart.CFrame = targetSpawn.CFrame + Vector3.new(0, 3, 0)
			end
		end)
	end
end

-- Players can't die: any damage is healed straight back (the client also disables
-- the Dead state and the Reset button).
local function makeUnkillable(character: Model)
	local humanoid = character:WaitForChild("Humanoid", 10) :: Humanoid?
	if not humanoid then return end
	humanoid.BreakJointsOnDeath = false
	humanoid.RequiresNeck = false
	humanoid.HealthChanged:Connect(function(health: number)
		if health < humanoid.MaxHealth and humanoid.Parent then
			humanoid.Health = humanoid.MaxHealth
		end
	end)
end

-- Safety net: if a player still respawns mid-round, send them back into the house
local function onCharacterAdded(player: Player, character: Model)
	if RoundManager.State ~= "InRound" or not table.find(activeParticipants, player) then return end
	local spawnPoints = getHouseSpawnPoints()
	if #spawnPoints == 0 then return end
	local rootPart = character:WaitForChild("HumanoidRootPart", 10) :: BasePart?
	if rootPart and RoundManager.State == "InRound" then
		local targetSpawn = spawnPoints[math.random(1, #spawnPoints)] :: BasePart
		rootPart.CFrame = targetSpawn.CFrame + Vector3.new(0, 3, 0)
	end
end

local function teleportPlayersToLobby(players: { Player })
	local lobbySpawn = workspace:FindFirstChild("LobbySpawn") :: BasePart?
	if not lobbySpawn then return end

	for _, player in ipairs(players) do
		local character = player.Character
		local rootPart = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if rootPart then
			rootPart.CFrame = lobbySpawn.CFrame + Vector3.new(0, 3, 0)
		end
	end
end

function RoundManager.RegisterTaskCompleted()
	if RoundManager.State ~= "InRound" then return end
	RoundManager.TasksCompleted += 1
	broadcastProgress()
	RoundManager.CheckWinCondition()
end

function RoundManager.RegisterMessSpawned(amount: number?)
	if RoundManager.State ~= "InRound" then return end
	RoundManager.ActiveMessCount += (amount or 1)
	broadcastProgress()
end

function RoundManager.RegisterMessCleaned(amount: number?)
	if RoundManager.State ~= "InRound" then return end
	RoundManager.ActiveMessCount = math.max(0, RoundManager.ActiveMessCount - (amount or 1))
	broadcastProgress()
	RoundManager.CheckWinCondition()
end

function RoundManager.CheckWinCondition()
	if RoundManager.State ~= "InRound" then return end

	local tasksDone = RoundManager.TasksCompleted >= RoundManager.TotalTasks
	local messesDone = (RoundManager.ActiveMessCount <= 0) or (not hasRobotInMatch and GameConfig.DEBUG_SOLO_MODE)

	if tasksDone and messesDone and not MessManager.IsFlooding() then
		roundOutcome = "Win"
	end
end

TaskManager.Init({
	onTaskCompleted = RoundManager.RegisterTaskCompleted,
})

MessManager.Init({
	onMessSpawned = RoundManager.RegisterMessSpawned,
	onMessCleaned = RoundManager.RegisterMessCleaned,
})

local function runIntermission(): boolean
	RoundManager.State = "Intermission"
	RoundManager.TimeLeft = GameConfig.INTERMISSION_TIME

	while RoundManager.TimeLeft > 0 do
		if #Players:GetPlayers() < getRequiredPlayerCount() then
			RoundManager.State = "WaitingForPlayers"
			broadcastState()
			return false
		end

		broadcastState()
		task.wait(1)
		RoundManager.TimeLeft -= 1
	end

	return true
end

local function runWaitingForHost(): boolean
	hostStartRequested = false
	RoundManager.State = "WaitingForHost"
	RoundManager.TimeLeft = 0
	broadcastState()

	while not hostStartRequested do
		if #Players:GetPlayers() < getRequiredPlayerCount() then
			RoundManager.State = "WaitingForPlayers"
			broadcastState()
			return false
		end

		-- If the private server owner left, fall back to automatic intermission
		if not Players:GetPlayerByUserId(game.PrivateServerOwnerId) then
			return runIntermission()
		end

		task.wait(0.25)
	end

	return true
end

-- After a round, participants vote: "Next" (only after a win), "Retry", or "Lobby".
-- Ends early once everyone voted. No votes / tie -> win: Next, loss: Retry.
local function runLevelVote(won: boolean, canAdvance: boolean): string
	local voters = table.clone(activeParticipants)
	local options = if canAdvance then { "Next", "Retry", "Lobby" } else { "Retry", "Lobby" }
	local default = if canAdvance then "Next" else "Retry"
	local votes: { [Player]: string } = {}

	local function tally(): { [string]: number }
		local counts: { [string]: number } = {}
		for _, opt in ipairs(options) do counts[opt] = 0 end
		for voter, choice in pairs(votes) do
			if voter.Parent == Players then
				counts[choice] += 1
			end
		end
		return counts
	end

	local function sendUpdate()
		local counts = tally()
		for _, voter in ipairs(voters) do
			if voter.Parent == Players then
				Network.Events.LevelVoteUpdated:FireClient(voter, counts, #voters)
			end
		end
	end

	local conn = Network.Events.LevelVoteCast.OnServerEvent:Connect(function(player: Player, choice: unknown)
		if not table.find(voters, player) then return end
		if typeof(choice) ~= "string" or not table.find(options, choice) then return end
		votes[player] = choice
		sendUpdate()
	end)

	for _, voter in ipairs(voters) do
		Network.Events.LevelVoteOpened:FireClient(voter, won, RoundManager.CurrentLevel, options, VOTE_TIME)
	end
	sendUpdate()

	RoundManager.TimeLeft = VOTE_TIME
	while RoundManager.TimeLeft > 0 do
		local present, voted = 0, 0
		for _, voter in ipairs(voters) do
			if voter.Parent == Players then
				present += 1
				if votes[voter] then voted += 1 end
			end
		end
		if present == 0 or voted >= present then break end
		task.wait(1)
		RoundManager.TimeLeft -= 1
		broadcastState()
	end
	conn:Disconnect()

	local counts = tally()
	local best, bestCount, tie = default, -1, false
	for _, opt in ipairs(options) do
		if counts[opt] > bestCount then
			best, bestCount, tie = opt, counts[opt], false
		elseif counts[opt] == bestCount then
			tie = true
		end
	end
	if bestCount <= 0 or (tie and counts[default] == bestCount) then
		best = default
	end

	for _, voter in ipairs(voters) do
		if voter.Parent == Players then
			Network.Events.LevelVoteClosed:FireClient(voter, best)
		end
	end
	task.wait(2)
	return best
end

local function runRound()
	activeParticipants = {}
	for _, player in ipairs(Players:GetPlayers()) do
		if #activeParticipants < GameConfig.MAX_PLAYERS then
			table.insert(activeParticipants, player)
		end
	end

	RoundManager.State = "RollingRoles"
	RoundManager.TimeLeft = 0
	broadcastState()

	local assignments = RoleManager.RollAndAssignRoles(activeParticipants)

	hasRobotInMatch = false
	for _, role in pairs(assignments) do
		if role == GameConfig.ROBOT_ROLE then
			hasRobotInMatch = true
			break
		end
	end

	RoundManager.TasksCompleted = 0
	RoundManager.ActiveMessCount = 0
	roundOutcome = nil

	local roundDuration = math.max(60, GameConfig.BASE_ROUND_TIME - (RoundManager.CurrentLevel - 1) * 5)
	RoundManager.State = "InRound"
	RoundManager.TimeLeft = roundDuration

	local assignedCount = TaskManager.StartRound(assignments)
	RoundManager.TotalTasks = assignedCount

	local initialMesses = GameConfig.INITIAL_MESS_COUNT + (RoundManager.CurrentLevel - 1) * 2
	MessManager.SpawnInitialMesses(initialMesses)

	teleportPlayersToHouse(activeParticipants)
	broadcastState()
	broadcastProgress()

	local hasFamilyInMatch = false
	for _, role in pairs(assignments) do
		if role ~= GameConfig.ROBOT_ROLE then
			hasFamilyInMatch = true
			break
		end
	end

	-- No family = nobody can stop the flood, so skip it (solo Robot testing)
	local hazardTriggered = not hasFamilyInMatch
	local hazardTriggerTime = math.floor(roundDuration * 0.65)

	while RoundManager.TimeLeft > 0 and roundOutcome == nil do
		if #activeParticipants == 0 then
			roundOutcome = "Lose"
			break
		end

		if not hazardTriggered and RoundManager.TimeLeft <= hazardTriggerTime then
			hazardTriggered = true
			MessManager.TriggerFloodingSink(function()
				RoundManager.CheckWinCondition()
			end)
		end

		RoundManager.CheckWinCondition()
		if roundOutcome ~= nil then break end

		task.wait(1)
		RoundManager.TimeLeft -= 1
		broadcastState()
	end

	if roundOutcome == nil then
		roundOutcome = "Lose"
	end

	TaskManager.EndRound()
	MessManager.EndRound()

	RoundManager.State = "RoundOver"
	RoundManager.TimeLeft = VOTE_TIME
	broadcastState()

	local won = roundOutcome == "Win"
	if won then
		print(("[RoundManager] VICTORY on Level %d!"):format(RoundManager.CurrentLevel))
	else
		print(("[RoundManager] TIME EXPIRED on Level %d!"):format(RoundManager.CurrentLevel))
	end

	local canAdvance = won and RoundManager.CurrentLevel < MAX_LAUNCH_LEVEL
	local choice = runLevelVote(won, canAdvance)
	print(("[RoundManager] Vote result: %s"):format(choice))

	if choice == "Next" then
		RoundManager.CurrentLevel = math.min(MAX_LAUNCH_LEVEL, RoundManager.CurrentLevel + 1)
	end

	RoleManager.ClearRoles(activeParticipants)

	-- "Next"/"Retry" start the next round straight away (players stay in the house)
	local keepGoing = choice ~= "Lobby" and #Players:GetPlayers() >= getRequiredPlayerCount()
	if not keepGoing then
		teleportPlayersToLobby(activeParticipants)
	end
	activeParticipants = {}
	return keepGoing
end

function RoundManager.StartLoop()
	local function onPlayerAdded(player: Player)
		tagHostAttribute(player)
		player.CharacterAdded:Connect(function(character)
			task.spawn(makeUnkillable, character)
			onCharacterAdded(player, character)
		end)
		if player.Character then
			task.spawn(makeUnkillable, player.Character)
		end
	end
	Players.PlayerAdded:Connect(onPlayerAdded)
	for _, player in ipairs(Players:GetPlayers()) do
		onPlayerAdded(player)
	end

	Network.Events.HostCommand.OnServerEvent:Connect(function(player: Player, command: unknown, value: unknown)
		if not isPrivateHost(player) then return end
		if RoundManager.State ~= "WaitingForHost" then return end

		if command == "Start" then
			if #Players:GetPlayers() >= getRequiredPlayerCount() then
				hostStartRequested = true
			end
		elseif command == "SetLevel" and typeof(value) == "number" then
			RoundManager.CurrentLevel = math.clamp(math.floor(value), 1, MAX_LAUNCH_LEVEL)
			broadcastState()
		end
	end)

	Players.PlayerRemoving:Connect(function(leavingPlayer)
		local idx = table.find(activeParticipants, leavingPlayer)
		if idx then
			table.remove(activeParticipants, idx)

			if RoundManager.State == "InRound" then
				-- Their unfinished chores no longer block the win
				local unfinished = TaskManager.RemovePlayer(leavingPlayer)
				RoundManager.TotalTasks = math.max(RoundManager.TasksCompleted, RoundManager.TotalTasks - unfinished)

				-- If the last Robot left, let the family clean up instead
				if leavingPlayer:GetAttribute("Role") == GameConfig.ROBOT_ROLE then
					local robotLeft = false
					for _, p in ipairs(activeParticipants) do
						if p:GetAttribute("Role") == GameConfig.ROBOT_ROLE then
							robotLeft = true
							break
						end
					end
					if not robotLeft then
						MessManager.SetAnyoneCanClean(true)
					end
				end

				broadcastProgress()
				RoundManager.CheckWinCondition()
			end
		end
	end)

	task.spawn(function()
		while true do
			if #Players:GetPlayers() < getRequiredPlayerCount() then
				RoundManager.State = "WaitingForPlayers"
				RoundManager.TimeLeft = 0
				broadcastState()
				task.wait(1)
			else
				local ready = if isPrivateServer() then runWaitingForHost() else runIntermission()
				if ready then
					-- keep playing back-to-back rounds while players vote Next / Retry
					while runRound() do end
				end
			end
		end
	end)
end

return RoundManager