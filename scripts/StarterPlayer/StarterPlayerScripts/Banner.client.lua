--!strict
-- Annonce l'entrée dans un quartier et le passage de niveau.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LevelCurve = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("LevelCurve"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local Navigation = require(script.Parent:WaitForChild("Navigation"))
local MapView = require(script.Parent:WaitForChild("MapView"))
local announce = require(script.Parent:WaitForChild("Announcer"))

local POLL_SECONDS = 0.5
local STABLE_SECONDS = 1.5 -- évite les annonces répétées le long d'une frontière

local level: number? = nil
local function onState(state: { xp: number }?)
	if state then
		local newLevel = LevelCurve.fromXp(state.xp)
		if level and newLevel > level then
			announce(`Niveau {newLevel} !`, "Les mini-jeux deviennent un peu plus faciles.")
		end
		level = newLevel
	end
end
Remotes:WaitForChild("StateChanged").OnClientEvent:Connect(onState)
local initial = Remotes:WaitForChild("GetState"):InvokeServer()
if not level then
	onState(initial)
end

local announced: string?, candidate: string?, since = nil, nil, 0
while true do
	local position = Navigation.getPosition()
	local district = if position then MapView.districtAt(position) else nil
	local name = if district then district.name else nil
	if name ~= candidate then
		candidate, since = name, os.clock()
	elseif district and level and name ~= announced and os.clock() - since >= STABLE_SECONDS then
		announced = name
		local advice = if level < district.level then " · difficile pour toi" else ""
		announce(`Quartier : {district.name}`, `Niveau recommandé : {district.level}{advice}`)
	end
	task.wait(POLL_SECONDS)
end
