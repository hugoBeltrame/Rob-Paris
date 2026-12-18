--!strict
-- Mini-carte centrée sur le joueur, avec le quartier et la rue. Un appui ouvre la grande carte.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local RouteGraph = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("RouteGraph"))
local UiStyle = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UiStyle"))
local Navigation = require(script.Parent:WaitForChild("Navigation"))
local MapView = require(script.Parent:WaitForChild("MapView"))
local openAction = ReplicatedStorage:WaitForChild("Inputs"):WaitForChild("PlayContext"):WaitForChild("ToggleMap") :: InputAction

local SCALE = 0.3 -- pixels par stud
local HIDE_DISTANCE = 250 -- loin de toute rue et de tout quartier (cellule) : carte masquée

local gui = Instance.new("ScreenGui")
gui.Name = "Minimap"
gui.ResetOnSpawn = false
gui.Enabled = false

local panel = Instance.new("TextButton")
panel.Name = "Panel"
panel.Text = ""
panel.AutoButtonColor = false
panel.Selectable = false
UiStyle.box(panel)
panel.Parent = gui;
(openAction:WaitForChild("TouchBinding") :: InputBinding).UIButton = panel

local canvas = Instance.new("Frame")
canvas.Name = "Map"
canvas.Position = UDim2.fromOffset(6, 6)
canvas.Parent = panel
local draw = MapView.new(canvas)

local function label(name: string, size: number, color: Color3): TextLabel
	local text = Instance.new("TextLabel")
	text.Name = name
	text.BackgroundTransparency = 1
	text.TextTruncate = Enum.TextTruncate.AtEnd
	UiStyle.text(text, size, color)
	text.Parent = panel
	return text
end
local districtLabel = label("District", 13, UiStyle.Text)
local roadLabel = label("Road", 11, UiStyle.Muted)
local hintLabel = label("Hint", 11, UiStyle.Muted)
hintLabel.AnchorPoint = Vector2.new(1, 0)
hintLabel.Position = UDim2.new(1, -10, 0, 8)
hintLabel.Size = UDim2.fromOffset(80, 14)
hintLabel.TextXAlignment = Enum.TextXAlignment.Right
hintLabel.ZIndex = 6

-- Au tactile, le bas de l'écran est pris par le saut ; ailleurs, le haut l'est par la liste des joueurs.
local function arrange()
	local touch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
	local side = if touch then 110 else 180
	panel.AnchorPoint = Vector2.new(1, if touch then 0 else 1)
	panel.Position = if touch then UDim2.new(1, -12, 0, 12) else UDim2.new(1, -12, 1, -12)
	panel.Size = UDim2.fromOffset(side + 12, side + 46)
	canvas.Size = UDim2.fromOffset(side, side)
	districtLabel.Position, districtLabel.Size = UDim2.fromOffset(6, side + 9), UDim2.fromOffset(side, 17)
	roadLabel.Position, roadLabel.Size = UDim2.fromOffset(6, side + 26), UDim2.fromOffset(side, 15)
	hintLabel.Text = UiStyle.hint(openAction)
end
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(arrange)
arrange()
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local function districtAt(p: Vector2): string?
	for _, district in MapView.data.districts do
		local offset = p - district.position
		if math.abs(offset.X) <= district.size.X / 2 and math.abs(offset.Y) <= district.size.Y / 2 then
			return district.name
		end
	end
	return nil
end

task.spawn(function()
	while true do
		local position = Navigation.getPosition()
		if position then
			local district = districtAt(position)
			local road, distance = RouteGraph.locate(MapView.graph, position)
			gui.Enabled = district ~= nil or distance < HIDE_DISTANCE
			districtLabel.Text = district or "Paris"
			roadLabel.Text = road or ""
		end
		task.wait(0.5)
	end
end)

RunService.RenderStepped:Connect(function()
	local position = Navigation.getPosition()
	if gui.Enabled and position then
		draw(position, SCALE)
	end
end)
