--!strict
-- Affiche les mini-jeux de timing et envoie le moment de chaque appui au serveur.
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local TimingGame = require(Shared:WaitForChild("TimingGame"))
local UiStyle = require(Shared:WaitForChild("UiStyle"))
local Remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Minigame") :: RemoteEvent
local context = ReplicatedStorage:WaitForChild("Inputs"):WaitForChild("MinigameContext") :: InputContext
local pressAction = context:WaitForChild("Press") :: InputAction
local cancelAction = context:WaitForChild("Cancel") :: InputAction

local IGNORE_SECONDS = 0.25 -- évite que l'appui qui lance le jeu compte aussi
local CIRCLE_SIZE = 180
local TICKS_PER_TURN = 72

type Game = {
	id: string, kind: string, label: string, speed: number,
	zones: { TimingGame.Zone }, maxMisses: number, seconds: number,
}

local gui = Instance.new("ScreenGui")
gui.Name = "Minigame"
gui.ResetOnSpawn = false
gui.Enabled = false
gui.DisplayOrder = 10

local panel = Instance.new("Frame")
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.fromScale(0.5, 0.5)
panel.Size = UDim2.fromOffset(300, 320)
UiStyle.box(panel)
panel.BackgroundTransparency = 0
panel.Parent = gui
-- Réduit la fenêtre sur les petits écrans de téléphone.
local scale = Instance.new("UIScale")
scale.Parent = panel
local function fitScreen()
	scale.Scale = math.clamp((gui.AbsoluteSize.Y - 16) / 320, 0.5, 1)
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitScreen)

local status = Instance.new("TextLabel")
status.Name = "Status"
status.BackgroundTransparency = 1
status.Position = UDim2.fromOffset(0, 8)
status.Size = UDim2.new(1, 0, 0, 24)
UiStyle.text(status, 16)
status.Parent = panel

local board = Instance.new("Frame")
board.Name = "Board"
board.BackgroundTransparency = 1
board.AnchorPoint = Vector2.new(0.5, 0)
board.Position = UDim2.new(0.5, 0, 0, 38)
board.Size = UDim2.fromOffset(CIRCLE_SIZE, CIRCLE_SIZE)
board.Parent = panel

local function button(name: string, y: number, height: number, action: InputAction): TextButton
	local b = Instance.new("TextButton")
	b.Name = name
	b.Position = UDim2.new(0, 16, 0, y)
	b.Size = UDim2.new(1, -32, 0, height)
	UiStyle.box(b, UiStyle.Button)
	UiStyle.text(b, 18)
	b.Parent = panel
	local binding = action:... (truncated)
