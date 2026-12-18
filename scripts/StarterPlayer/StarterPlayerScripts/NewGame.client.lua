--!strict
-- Bouton « Nouvelle partie », visible uniquement dans Studio. Deux appuis pour confirmer.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

if not RunService:IsStudio() then
	return
end
local UiStyle = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UiStyle"))
local Remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("NewGame") :: RemoteEvent

local TEXT, CONFIRM, CONFIRM_SECONDS = "Nouvelle partie (Studio)", "Tout effacer ? Clique encore", 3

local gui = Instance.new("ScreenGui")
gui.Name = "NewGame"
gui.ResetOnSpawn = false
local button = Instance.new("TextButton")
button.Name = "Button"
button.AnchorPoint = Vector2.new(0, 1)
button.Position = UDim2.new(0, 12, 1, -12)
button.Size = UDim2.fromOffset(200, 30)
button.Text = TEXT
UiStyle.box(button)
UiStyle.text(button, 13, UiStyle.Muted)
button.Parent = gui

local armed = false
button.Activated:Connect(function()
	if armed then
		armed = false
		button.Text = TEXT
		Remote:FireServer()
		return
	end
	armed = true
	button.Text = CONFIRM
	task.delay(CONFIRM_SECONDS, function()
		if armed then
			armed = false
			button.Text = TEXT
		end
	end)
end)
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
