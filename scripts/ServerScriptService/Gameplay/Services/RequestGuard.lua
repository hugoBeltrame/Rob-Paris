--!strict
-- À appeler au début de chaque demande venue d'un client.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Limits = require(ReplicatedStorage.Config.Requests)
local RateLimiter = require(script.Parent.Parent.Domain.RateLimiter)

local RequestGuard = {}
local limiters: { [Player]: RateLimiter.RateLimiter } = {}

function RequestGuard.allow(player: Player, name: string): boolean
	if player.Parent ~= Players then
		return false
	end
	local limiter = limiters[player] or RateLimiter.new(os.clock)
	limiters[player] = limiter
	return limiter:allow(name, (Limits :: any)[name])
end

Players.PlayerRemoving:Connect(function(player)
	limiters[player] = nil
end)

return RequestGuard
