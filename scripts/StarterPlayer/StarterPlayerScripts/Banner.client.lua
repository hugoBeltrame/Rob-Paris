--!strict
-- Annonces discrètes : entrée dans un quartier et passage de niveau, l'une après l'autre.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local LevelCurve = require(Shared:WaitForChild("LevelCurve"))
local UiStyle = require(Shared:WaitForChild("UiStyle"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local Navigation = require(script.Parent:WaitForChild("Navigation"))
local MapView = require(script.Parent:WaitForChild("MapView"))

local SHOW_SECONDS = 3.5
local POLL_SECONDS = 0.5
local STABLE_SECONDS = 1.5 -- évite les annonces répétées le long d'une frontière

local gui = Instance.new("ScreenGui")
gui.Name = "Banner"
gui.ResetOnSpawn = false
gui.Enabled = false
local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.AnchorPoint = Vector2.new(0.5, 0)
panel.Position = UDim2.new(0.5, 0, 0, 124)
panel.Size = UDim2.fromOffset(300, 54)
UiStyle.box(panel)
panel.Parent = gui
local function label(name: string, y: number, height: number, size: number, color: Color3): TextLabel
	local text = Instance.new("TextLabel")
	text.Name = name
	text.BackgroundTransparency = 1
	text.Position = UDim2.fromOffset(8, y)
	text.Size = UDim2.new(1, -16, 0, height)
	UiStyle.text(text, size, color)
	text.Parent = panel
	return text
end
local title, detail = label("Title", 5, 24, 17, UiStyle.Accent), label("Detail", 29, 18, 13, UiStyle.Text)
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local queue: { { title: string, detail: string } } = {}
local showing = false
local function announce(newTitle: string, newDetail: string)
	table.insert(queue, { title = newTitle, detail = newDetail })
	if showing then
		return
	end
	showing = true
	while #queue > 0 do
		local item = table.remove(queue, 1) :: { title: string, detail: string }
		title.Text, detail.Text = item.title, item.detail
		gui.Enabled = true
		task.wait(SHOW_SECONDS)
	end
	gui.Enabled = false
	showing = false
end

local level: number? = nil
local function onState(state: { xp: number }?)
	if state then
		local newLevel = LevelCurve.fromXp(state.xp)
		if level and newLevel > level then
			task.spawn(announce, `Niveau {newLevel} !`, "Les mini-jeux deviennent un peu plus faciles.")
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
		task.spawn(announce, `Quartier : {district.name}`, `Niveau recommandé : {district.level}{advice}`)
	end
	task.wait(POLL_SECONDS)
end
