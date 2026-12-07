----!strict
--local Players = game:GetService("Players")
--local ReplicatedStorage = game:GetService("ReplicatedStorage")

--local Network = require(ReplicatedStorage.Shared.Network)

--local RoleManager = {}

--local PRIMARY_ROLES = { "Mother", "Father", "Robot" }
--local ROLL_DURATION = 3
--local LOBBY_ROLE = "Lobby"

--local roleRollEvent = ReplicatedStorage:FindFirstChild("RoleRollEvent") :: RemoteEvent?
--if not roleRollEvent then
--	local newEvent = Instance.new("RemoteEvent")
--	newEvent.Name = "RoleRollEvent"
--	newEvent.Parent = ReplicatedStorage
--	roleRollEvent = newEvent
--end

--local function shuffle<T>(list: { T }): { T }
--	local copy = table.clone(list)
--	for i = #copy, 2, -1 do
--		local j = math.random(1, i)
--		copy[i], copy[j] = copy[j], copy[i]
--	end
--	return copy
--end

--local function setLeaderstatRole(player: Player, roleText: string)
--	local leaderstats = player:FindFirstChild("leaderstats")
--	if not leaderstats then
--		leaderstats = Instance.new("Folder")
--		leaderstats.Name = "leaderstats"
--		leaderstats.Parent = player
--	end

--	local roleStat = leaderstats:FindFirstChild("Role") :: StringValue?
--	if not roleStat then
--		roleStat = Instance.new("StringValue")
--		roleStat.Name = "Role"
--		roleStat.Parent = leaderstats
--	end

--	roleStat.Value = roleText
--end

--local equippedOutfit: { [Player]: Instance } = {}

--local function cleanEquippedOutfit(player: Player)
--	local equipped = equippedOutfit[player]
--	if equipped ~= nil and equipped.Parent ~= nil then
--		equipped:Destroy()
--	end
--	equippedOutfit[player] = nil
--end

--local function resolveOutfitAsset(roleName: string): Instance?
--	local assetsFolder = ReplicatedStorage:FindFirstChild("Assets")
--	if assetsFolder == nil then
--		return nil
--	end

--	local outfitFolder: Instance? = nil
--	local roboModelsFolder: Instance? = nil
--	for _, child in ipairs(assetsFolder:GetChildren()) do
--		if child.Name == "RoleOutfits" then
--			outfitFolder = child
--		elseif child.Name == "RoboModels" then
--			roboModelsFolder = child
--		end
--	end

--	local asset: Instance? = nil
--	if roleName == "Mother" or roleName == "Father" then
--		asset = outfitFolder and outfitFolder:FindFirstChild(if roleName == "Mother" then "Apron" else "Cap")
--	elseif roleName == "Robot" then
--		asset = roboModelsFolder and roboModelsFolder:FindFirstChild("RobotHead")
--	end

--	return asset
--end

--local function equipOutfit(player: Player, character: Model, roleName: string)
--	cleanEquippedOutfit(player)

--	local asset = resolveOutfitAsset(roleName)
--	if asset == nil then
--		warn("[RoleManager] No outfit asset found for role: " .. tostring(roleName))
--		return
--	end

--	local equipped = asset:Clone() :: Accessory
--	equippedOutfit[player] = equipped

--	local humanoid = character:FindFirstChildOfClass("Humanoid") :: Humanoid
--	if roleName == "Mother" then
--		equipped.Parent = character
--	elseif humanoid.AddAccessory ~= nil then
--		humanoid:AddAccessory(equipped)
--	else
--		equipped.Parent = character
--	end
--end

--local characterConnections: { [Player]: RBXScriptConnection } = {}

--function RoleManager.ApplyRoleOutfit(player: Player, roleName: string)
--	local character = player.Character
--	if character ~= nil then
--		equipOutfit(player, character, roleName)
--	end

--	local existingConnection = characterConnections[player]
--	if existingConnection ~= nil then
--		existingConnection:Disconnect()
--	end

--	characterConnections[player] = player.CharacterAdded:Connect(function(newCharacter: Model)
--		equipOutfit(player, newCharacter, roleName)
--	end)
--end

--function RoleManager.InitiateRoleAssignment(players: { Player }): { [Player]: string }
--	local assignments: { [Player]: string } = {}

--	if #players < 3 then
--		warn("[RoleManager] InitiateRoleAssignment: expected at least 3 players, received " .. #players)
--		return assignments
--	end

--	for _, player in ipairs(players) do
--		if player.Parent == Players and roleRollEvent ~= nil then
--			roleRollEvent:FireClient(player, "Start", PRIMARY_ROLES, ROLL_DURATION)
--		end
--	end

--	task.wait(ROLL_DURATION)

--	local activePlayers: { Player } = {}
--	for _, player in ipairs(players) do
--		if player.Parent == Players then
--			table.insert(activePlayers, player)
--		end
--	end

--	if #activePlayers == 0 then
--		return assignments
--	end

--	local shuffledPlayers = shuffle(activePlayers)
--	local shuffledRoles = shuffle(PRIMARY_ROLES)

--	local assignedCount = math.min(#shuffledPlayers, #shuffledRoles)
--	for index = 1, assignedCount do
--		local player = shuffledPlayers[index]
--		local roleName = shuffledRoles[index]
--		player:SetAttribute("Role", roleName)
--		assignments[player] = roleName
--		setLeaderstatRole(player, roleName)

--		if roleRollEvent ~= nil then
--			roleRollEvent:FireClient(player, "Assigned", roleName)
--		end
--		Network.Events.RoleAssigned:FireClient(player, roleName)

--		RoleManager.ApplyRoleOutfit(player, roleName)
--	end

--	return assignments
--end

--function RoleManager.ClearRoles(players: { Player })
--	for _, player in ipairs(players) do
--		if player.Parent == Players then
--			player:SetAttribute("Role", nil)
--			setLeaderstatRole(player, LOBBY_ROLE)

--			if roleRollEvent ~= nil then
--				roleRollEvent:FireClient(player, "Clear")
--			end
--			Network.Events.RoleAssigned:FireClient(player, "")

--			local equipped = equippedOutfit[player]
--			if equipped ~= nil and equipped.Parent ~= nil then
--				equipped:Destroy()
--			end
--			equippedOutfit[player] = nil

--			local connection = characterConnections[player]
--			if connection ~= nil then
--				connection:Disconnect()
--				characterConnections[player] = nil
--			end
--		end
--	end
--end

--Players.PlayerRemoving:Connect(function(player: Player)
--	local equipped = equippedOutfit[player]
--	if equipped ~= nil and equipped.Parent ~= nil then
--		equipped:Destroy()
--	end
--	equippedOutfit[player] = nil

--	local connection = characterConnections[player]
--	if connection ~= nil then
--		connection:Disconnect()
--		characterConnections[player] = nil
--	end
--end)

--Players.PlayerAdded:Connect(function(player: Player)
--	setLeaderstatRole(player, LOBBY_ROLE)
--end)

--for _, player in ipairs(Players:GetPlayers()) do
--	setLeaderstatRole(player, LOBBY_ROLE)
--end

--return RoleManager


--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage.Shared.GameConfig)
local Network = require(ReplicatedStorage.Shared.Network)

local RoleManager = {}

local ROLL_DURATION = 3

-- Reuse the existing RoleRollEvent in ReplicatedStorage, or create it if missing
local roleRollEvent = ReplicatedStorage:FindFirstChild("RoleRollEvent") :: RemoteEvent?
if not roleRollEvent then
	local newEvent = Instance.new("RemoteEvent")
	newEvent.Name = "RoleRollEvent"
	newEvent.Parent = ReplicatedStorage
	roleRollEvent = newEvent
end

local function shuffle<T>(list: { T }): { T }
	local copy = table.clone(list)
	for i = #copy, 2, -1 do
		local j = math.random(1, i)
		copy[i], copy[j] = copy[j], copy[i]
	end
	return copy
end

local function setLeaderstatRole(player: Player, roleText: string)
	local leaderstats = player:FindFirstChild("leaderstats")
	if not leaderstats then
		leaderstats = Instance.new("Folder")
		leaderstats.Name = "leaderstats"
		leaderstats.Parent = player
	end

	local roleStat = leaderstats:FindFirstChild("Role") :: StringValue?
	if not roleStat then
		roleStat = Instance.new("StringValue")
		roleStat.Name = "Role"
		roleStat.Parent = leaderstats
	end

	roleStat.Value = roleText
end

function RoleManager.RollAndAssignRoles(players: { Player }): { [Player]: string }
	local assignments: { [Player]: string } = {}
	local allRoleNames = { "Mother", "Father", "Son", "Daughter", "Robot" }

	-- 1. Trigger the 3-second roulette spin on every participant's screen
	for _, player in ipairs(players) do
		if player.Parent == Players and roleRollEvent then
			roleRollEvent:FireClient(player, "Start", allRoleNames, ROLL_DURATION)
		end
	end

	-- Wait for the UI spin animation to finish
	task.wait(ROLL_DURATION)

	-- Filter out anyone who disconnected during the spin
	local activePlayers: { Player } = {}
	for _, player in ipairs(players) do
		if player.Parent == Players then
			table.insert(activePlayers, player)
		end
	end

	if #activePlayers == 0 then
		return assignments
	end

	-- 2. Assign roles:
	--    4 players -> Robot, Father, Mother, + 1 random child (Son OR Daughter)
	--    5 players -> Robot, Father, Mother, Son, AND Daughter
	if #activePlayers == 1 and GameConfig.DEBUG_SOLO_MODE then
		assignments[activePlayers[1]] = GameConfig.SOLO_TEST_ROLE
	else
		local shuffledPlayers = shuffle(activePlayers)
		local shuffledChildren = shuffle(GameConfig.CHILD_ROLES)

		local rolePool = {
			GameConfig.ROBOT_ROLE,
			"Father",
			"Mother",
			shuffledChildren[1],
			shuffledChildren[2],
		}

		for i, player in ipairs(shuffledPlayers) do
			assignments[player] = rolePool[i] or "Daughter"
		end
	end

	-- 3. Apply attributes, update scoreboard, and lock in the client UI
	for player, role in pairs(assignments) do
		player:SetAttribute("Role", role)
		setLeaderstatRole(player, role)

		if roleRollEvent then
			roleRollEvent:FireClient(player, "Assigned", role)
		end
		Network.Events.RoleAssigned:FireClient(player, role)
	end

	return assignments
end

function RoleManager.ClearRoles(players: { Player })
	for _, player in ipairs(players) do
		if player.Parent == Players then
			player:SetAttribute("Role", nil)
			setLeaderstatRole(player, "Lobby")

			if roleRollEvent then
				roleRollEvent:FireClient(player, "Clear")
			end
			Network.Events.RoleAssigned:FireClient(player, "")
		end
	end
end

-- Initialize scoreboard column when players first join the server
Players.PlayerAdded:Connect(function(player)
	setLeaderstatRole(player, "Lobby")
end)

for _, player in ipairs(Players:GetPlayers()) do
	setLeaderstatRole(player, "Lobby")
end

return RoleManager