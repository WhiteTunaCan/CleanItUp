--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

-- Initialize Network first so RemoteEvents exist before clients connect
local _Network = require(ReplicatedStorage.Shared.Network)
local RoundManager = require(ServerScriptService.Modules.RoundManager)

print("[ServerMain] Clean It Up! server initialized.")
RoundManager.StartLoop()