--!strict
-- Grande carte : tout le réseau de rues et la liste des lieux, pour choisir sa destination.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local UiStyle = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UiStyle"))
local Navigation = require(script.Parent:WaitForChild("Navigation"))
local MapView = require(script.Parent:WaitForChild("MapView"))
local Inputs = ReplicatedStorage:WaitForChild("Inputs")
local openAction = Inputs:WaitForChild("PlayContext"):WaitForChild("ToggleMap") :: InputAction
local menuContext = Inputs:WaitForChild("MenuContext") :: InputContext
local closeAction = menuContext:WaitForChild("Close") :: InputAction
local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local tradeGui = playerGui:WaitForChild("Trade") :: ScreenGui

local METERS_PER_STUD = 0.28
local LIST_WIDTH = 190
local MARGIN = 30 -- pixels libres autour des rues
local MAX_DISTANCE = 2500 -- studs : au-delà, le lieu n'est pas sur cette carte

local gui = Instance.new("ScreenGui")
gui.Name = "WorldMap"
gui.ResetOnSpawn = false
gui.Enabled = false
gui.DisplayOrder = 4

local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.fromScale(0.5, 0.5)
panel.Size = UDim2.fromScale(0.94, 0.9)
UiStyle.box(panel)
panel.BackgroundTransparency = 0
panel.Active = true
panel.Parent = gui
local limit = Instance.new("UISizeConstraint")
limit.MaxSize = Vector2.new(960, 620)
limit.Parent = panel

local canvas = Instance.new("Frame")
canvas.Name = "Map"
canvas.Position = UDim2.fromOffset(10, 10)
canvas.Size = UDim2.new(1, -LIST_WIDTH - 30, 1, -20)
canvas.Parent = panel

local list = Instance.new("ScrollingFrame")
list.Name = "List"
list.BackgroundTransparency = 1
list.BorderSizePixel = 0
list.Position = UDim2.new(1, -LIST_WIDTH - 10, 0, 10)
list.Size = UDim2.new(0, LIST_WIDTH, 1, -114)
list.CanvasSize = UDim2.new()
list.AutomaticCanvasSize = Enum.AutomaticSize.Y
list.ScrollBarThickness = 4
list.Parent = panel
local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 6)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = list

local function button(name: string, parent: Instance): TextButton
	local object = Instance.new("TextButton")
	object.Name = name
	object.Size = UDim2.new(1, -6, 0, 40)
	object.TextWrapped = true
	UiStyle.box(object, UiStyle.Button)
	UiStyle.text(object, 13)
	object.Parent = parent
	return object
end
local clearButton, closeButton = button("Clear", panel), button("Close", panel)
clearButton.Text = "Effacer la destination"
for index, object in { closeButton, clearButton } do
	object.AnchorPoint = Vector2.new(1, 1)
	object.Position = UDim2.new(1, -10, 1, -10 - 46 * (index - 1))
	object.Size = UDim2.fromOffset(LIST_WIDTH, 40)
end

-- Toute la carte tient dans la fenêtre.
local low, high = Vector2.new(math.huge, math.huge), Vector2.new(-math.huge, -math.huge)
for _, node in MapView.data.nodes do
	if node.road then
		low, high = low:Min(node.position), high:Max(node.position)
	end
end
local hasRoads = low.X < high.X

local function close()
	if gui.Enabled then
		gui.Enabled = false
		GuiService.SelectedObject = nil
		if not tradeGui.Enabled then
			menuContext.Enabled = false
		end
	end
end

local function choose(place: MapView.Place)
	Navigation.setDestination(place.position, place.name)
	close()
end
local draw = MapView.new(canvas, choose)

local function open()
	local position = Navigation.getPosition()
	if not position or not hasRoads or tradeGui.Enabled then
		return
	end
	for _, child in list:GetChildren() do
		if child:IsA("TextButton") then
			child:Destroy()
		end
	end
	local first: GuiObject = closeButton
	local nearest = math.huge
	for _, place in MapView.data.places do
		local distance = (place.position - position).Magnitude
		if distance <= MAX_DISTANCE then
			local row = button("Place", list)
			row.LayoutOrder = math.round(distance)
			row.Text = `{MapView.styleOf(place.kind).letter} · {place.name} · {math.round(distance * METERS_PER_STUD)} m`
			row.Activated:Connect(function()
				choose(place)
			end)
			if distance < nearest then
				first, nearest = row, distance
			end
		end
	end
	clearButton.Visible = Navigation.destinationName ~= nil
	closeButton.Text = "Fermer" .. UiStyle.hint(closeAction)
	gui.Enabled = true
	menuContext.Enabled = true
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService.SelectedObject = first
	end
end

openAction.Pressed:Connect(function()
	if gui.Enabled then
		close()
	else
		open()
	end
end)
closeAction.Pressed:Connect(close)
closeButton.Activated:Connect(close)
clearButton.Activated:Connect(function()
	Navigation.setDestination(nil, nil)
	close()
end)
tradeGui:GetPropertyChangedSignal("Enabled"):Connect(function()
	if tradeGui.Enabled then
		close()
	end
end)

RunService.RenderStepped:Connect(function()
	if gui.Enabled then
		local size, extent = canvas.AbsoluteSize - Vector2.new(MARGIN, MARGIN) * 2, high - low
		draw((low + high) / 2, math.min(size.X / extent.X, size.Y / extent.Y))
	end
end)
gui.Parent = playerGui
