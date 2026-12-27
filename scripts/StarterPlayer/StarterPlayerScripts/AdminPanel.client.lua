--!strict
-- Panel admin (touche K ou bouton « Admin ») : téléportation vers les lieux de la carte.
-- Affiché seulement aux admins ; le serveur (AdminServer) vérifie à chaque demande.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Config"):WaitForChild("Admin"))
local player = Players.LocalPlayer
if not table.find(Config.UserIds, player.UserId) then
	return
end
local UiStyle = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UiStyle"))
local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("AdminTeleport") :: RemoteFunction
local playerGui = player:WaitForChild("PlayerGui")
local column = playerGui:WaitForChild("Hud"):WaitForChild("Column")

local gui = Instance.new("ScreenGui")
gui.Name = "AdminPanel"
gui.ResetOnSpawn = false
gui.Enabled = false
gui.DisplayOrder = 6
local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.fromScale(0.5, 0.5)
panel.Size = UDim2.fromOffset(320, 0)
panel.AutomaticSize = Enum.AutomaticSize.Y
panel.Active = true
UiStyle.box(panel)
panel.BackgroundTransparency = 0.08
panel.Parent = gui
UiStyle.menu(panel, gui)
local padding = Instance.new("UIPadding")
padding.PaddingTop, padding.PaddingBottom = UDim.new(0, 16), UDim.new(0, 16)
padding.PaddingLeft, padding.PaddingRight = UDim.new(0, 16), UDim.new(0, 16)
padding.Parent = panel
local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 8)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = panel

local function label(name: string, order: number, height: number): TextLabel
	local object = Instance.new("TextLabel")
	object.Name = name
	object.LayoutOrder = order
	object.BackgroundTransparency = 1
	object.Size = UDim2.new(1, 0, 0, height)
	object.TextXAlignment = Enum.TextXAlignment.Left
	object.Parent = panel
	return object
end
local title = label("Title", 1, 44)
title.Text = "Admin"
title.TextYAlignment = Enum.TextYAlignment.Top
UiStyle.bold(title, 30)
UiStyle.underline(title, panel, gui)
local message = label("Message", 90, 20)
UiStyle.text(message, 14, UiStyle.Muted)
message.Text = "Choisis un lieu."

local busy = false
local first: TextButton

local function setOpen(open: boolean)
	gui.Enabled = open
	if open and not busy then
		message.Text, message.TextColor3 = "Choisis un lieu.", UiStyle.Muted
	end
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService.SelectedObject = if open then first else nil
	end
end

local function go(id: string)
	if busy then
		return
	end
	busy = true
	message.Text, message.TextColor3 = "Chargement du lieu…", UiStyle.Muted
	local ran, ok, text = pcall(function()
		return remote:InvokeServer(id)
	end)
	busy = false
	if not ran or not ok then
		message.Text = if ran then text else "Le serveur ne répond pas."
		message.TextColor3 = UiStyle.Danger
		return
	end
	setOpen(false)
	-- La caméra regarde dans le même sens que le personnage.
	RunService.Heartbeat:Wait()
	local camera, character = Workspace.CurrentCamera, player.Character
	if camera and character then
		camera.CFrame = CFrame.lookAlong(camera.CFrame.Position, character:GetPivot().LookVector)
	end
end

local function button(name: string, text: string, order: number, kind: string): TextButton
	local object = Instance.new("TextButton")
	object.Name = name
	object.LayoutOrder = order
	object.Size = UDim2.new(1, 0, 0, 44)
	object.Text = text
	UiStyle.actionButton(object, kind, 18)
	object.Parent = panel
	return object
end
for index, place in Config.Places do
	local object = button(place.id, place.name, 10 + index, "gold")
	object.Activated:Connect(function()
		go(place.id)
	end)
	first = first or object
end
button(Config.Start, "Retour au départ", 80, "night").Activated:Connect(function()
	go(Config.Start)
end)
button("Close", "Fermer", 91, "night").Activated:Connect(function()
	setOpen(false)
end)

local keyName = UserInputService:GetStringForKeyCode(Config.Key)
local openButton = UiStyle.iconButton(column, "Admin", "", `Admin  [{keyName}]`, 6)
openButton.Activated:Connect(function()
	setOpen(not gui.Enabled)
end)
UserInputService.InputBegan:Connect(function(input, processed)
	if input.KeyCode == Config.Key and not processed and not UserInputService:GetFocusedTextBox() then
		setOpen(not gui.Enabled)
	end
end)
gui.Parent = playerGui
