----!strict
--local ReplicatedStorage = game:GetService("ReplicatedStorage")
--local RunService = game:GetService("RunService")

--local REMOTE_EVENTS = {
--	"GameStateChanged", -- Server -> All: (state: string, timeLeft: number, level: number)
--	"RoleAssigned",     -- Server -> Client: (role: string)
--	"ProgressUpdated",  -- Server -> All: (tasksDone: number, totalTasks: number, messCount: number)
--	"TaskListUpdated",  -- Server -> Client: (tasks: { any })
--}

--local Network = {}
--Network.Events = {} :: { [string]: RemoteEvent }

--local remotesFolder: Folder

--if RunService:IsServer() then
--	remotesFolder = Instance.new("Folder")
--	remotesFolder.Name = "Remotes"
--	remotesFolder.Parent = ReplicatedStorage

--	for _, eventName in ipairs(REMOTE_EVENTS) do
--		local remote = Instance.new("RemoteEvent")
--		remote.Name = eventName
--		remote.Parent = remotesFolder
--		Network.Events[eventName] = remote
--	end
--else
--	remotesFolder = ReplicatedStorage:WaitForChild("Remotes") :: Folder
--	for _, eventName in ipairs(REMOTE_EVENTS) do
--		Network.Events[eventName] = remotesFolder:WaitForChild(eventName) :: RemoteEvent
--	end
--end

--return Network

--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local REMOTE_EVENTS = {
	"GameStateChanged", -- Server -> All: (state: string, timeLeft: number, level: number)
	"RoleAssigned",     -- Server -> Client: (role: string)
	"ProgressUpdated",  -- Server -> All: (tasksDone: number, totalTasks: number, messCount: number)
	"TaskListUpdated",  -- Server -> Client: (tasks: { any })
	"HazardAlert",      -- Server -> All: (active: boolean, message: string)
	"HostCommand",      -- Client -> Server: (command: string, value: any)
	"LevelVoteOpened",  -- Server -> Client: (won: boolean, level: number, options: { string }, seconds: number)
	"LevelVoteCast",    -- Client -> Server: (choice: string)
	"LevelVoteUpdated", -- Server -> Client: (counts: { [string]: number }, voterCount: number)
	"LevelVoteClosed",  -- Server -> Client: (result: string)
}

local Network = {}
Network.Events = {} :: { [string]: RemoteEvent }

local remotesFolder: Folder

if RunService:IsServer() then
	remotesFolder = Instance.new("Folder")
	remotesFolder.Name = "Remotes"
	remotesFolder.Parent = ReplicatedStorage

	for _, eventName in ipairs(REMOTE_EVENTS) do
		local remote = Instance.new("RemoteEvent")
		remote.Name = eventName
		remote.Parent = remotesFolder
		Network.Events[eventName] = remote
	end
else
	remotesFolder = ReplicatedStorage:WaitForChild("Remotes") :: Folder
	for _, eventName in ipairs(REMOTE_EVENTS) do
		Network.Events[eventName] = remotesFolder:WaitForChild(eventName) :: RemoteEvent
	end
end

return Network