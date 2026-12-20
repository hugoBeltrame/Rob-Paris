--!strict
-- Panneau de débogage des personnages, visible uniquement dans Studio.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

if not RunService:IsStudio() then
	return
end
local UiStyle = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UiStyle"))
local Remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("DebugStats") :: RemoteEvent

local gui = Instance.new("ScreenGui")
gui.Name = "DebugPanel"
gui.ResetOnSpawn = false
local button = Instance.new("TextButton")
button.Name = "Button"
button.AnchorPoint = Vector2.new(0, 1)
button.Position = UDim2.new(0, 12, 1, -48)
button.Size = UDim2.fromOffset(200, 30)
button.Text = "Personnages (Studio)"
UiStyle.box(button)
UiStyle.text(button, 13, UiStyle.Muted)
button.Parent = gui
local panel = Instance.new("TextLabel")
panel.Name = "Panel"
panel.AnchorPoint = Vector2.new(0, 1)
panel.Position = UDim2.new(0, 12, 1, -84)
panel.Size = UDim2.fromOffset(470, 130)
panel.TextXAlignment = Enum.TextXAlignment.Left
panel.Text = "…"
panel.Visible = false
UiStyle.box(panel)
UiStyle.text(panel, 12)
local padding = Instance.new("UIPadding")
padding.PaddingLeft = UDim.new(0, 10)
padding.Parent = panel
panel.Parent = gui

button.Activated:Connect(function()
	panel.Visible = not panel.Visible
	Remote:FireServer(panel.Visible)
end)
Remote.OnClientEvent:Connect(function(text: string)
	panel.Text = text
end)
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
