--!strict
-- Visée du pistolet factice près d'une supérette. Le serveur décide de tout ; ici, commandes et affichage.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Config"):WaitForChild("Stores"))
local UiStyle = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UiStyle"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local Remote = Remotes:WaitForChild("Weapon") :: RemoteEvent
local Inputs = ReplicatedStorage:WaitForChild("Inputs")
local context = Inputs:WaitForChild("WeaponContext") :: InputContext
local aimAction = context:WaitForChild("Aim") :: InputAction
local fireAction = context:WaitForChild("Fire") :: InputAction
local menuContext = Inputs:WaitForChild("MenuContext") :: InputContext
local minigameContext = Inputs:WaitForChild("MinigameContext") :: InputContext
local player = Players.LocalPlayer

local STORE_DISTANCE = 30 -- studs : plus loin, les commandes de visée sont coupées
local SEND_SECONDS = 0.15

local gui = Instance.new("ScreenGui")
gui.Name = "Weapon"
gui.ResetOnSpawn = false
gui.Enabled = false

local hint = Instance.new("TextLabel")
hint.Name = "Hint"
hint.AnchorPoint = Vector2.new(0.5, 1)
hint.Position = UDim2.new(0.5, 0, 1, -12)
hint.Size = UDim2.fromOffset(300, 30)
UiStyle.box(hint)
UiStyle.text(hint, 14)
hint.Parent = gui

local dot = Instance.new("TextLabel")
dot.Name = "Crosshair"
dot.AnchorPoint = Vector2.new(0.5, 0.5)
dot.Position = UDim2.fromScale(0.5, 0.5)
dot.Size = UDim2.fromOffset(24, 24)
dot.BackgroundTransparency = 1
dot.Text = "+"
UiStyle.text(dot, 24)
dot.TextStrokeTransparency = 0.3
dot.Parent = gui

-- Tactile : à gauche du bouton de saut. « Viser » s'allume et s'éteint d'un appui, pour garder les pouces libres.
local function touchButton(name: string, text: string, y: number): TextButton
	local button = Instance.new("TextButton")
	button.Name = name
	button.AnchorPoint = Vector2.new(1, 1)
	button.Position = UDim2.new(1, -110, 1, y)
	button.Size = UDim2.fromOffset(84, 48)
	button.Text = text
	UiStyle.box(button, UiStyle.Button)
	UiStyle.text(button, 15)
	button.Parent = gui
	return button
end
local aimButton, fireButton = touchButton("Aim", "Viser", -20), touchButton("Fire", "Tirer", -76);
(fireAction:WaitForChild("TouchBinding") :: InputBinding).UIButton = fireButton

local owned, aiming, lastSent = false, false, 0

local function render()
	local touch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
	aimButton.Visible, fireButton.Visible = touch, touch and aiming
	aimButton.Text = if aiming then "Baisser" else "Viser"
	dot.Visible = aiming
	hint.Visible = not touch
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		hint.Text = if aiming then "RT : tirer à blanc" else "Maintenir LT : viser"
	else
		hint.Text = if aiming then `Clic gauche{UiStyle.hint(fireAction)} : tirer à blanc` else `Maintenir clic droit{UiStyle.hint(aimAction)} : viser`
	end
end

local function setAiming(value: boolean)
	if aiming == value then
		return
	end
	aiming, lastSent = value, 0
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.AutoRotate = not value
	end
	if not value then
		Remote:FireServer("stop")
	end
	render()
end

local function isNearStore(): boolean
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not character or not humanoid or humanoid.Health <= 0 then
		return false
	end
	local position = character:GetPivot().Position
	for _, marker in CollectionService:GetTagged("Interaction") do
		if marker:GetAttribute("Type") == "cash_register" and (marker.Position - position).Magnitude <= STORE_DISTANCE then
			return true
		end
	end
	return false
end

aimAction.Pressed:Connect(function()
	setAiming(true)
end)
aimAction.Released:Connect(function()
	setAiming(false)
end)
aimButton.Activated:Connect(function()
	setAiming(not aiming)
end)
fireAction.Pressed:Connect(function()
	if aiming then
		Remote:FireServer("fire")
	end
end)

RunService.RenderStepped:Connect(function()
	local camera, character = Workspace.CurrentCamera, player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not aiming or not camera or not root then
		return
	end
	local look = camera.CFrame.LookVector
	local flat = Vector3.new(look.X, 0, look.Z)
	if flat.Magnitude > 0.01 then
		root.CFrame = CFrame.lookAlong(root.Position, flat.Unit)
	end
	if os.clock() - lastSent >= SEND_SECONDS then
		lastSent = os.clock()
		Remote:FireServer("aim", look)
	end
end)

local function onState(state: any)
	owned = state ~= nil and state.owned[Config.RequiredItem] == true
end
Remotes:WaitForChild("StateChanged").OnClientEvent:Connect(onState)
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(render)
gui.Parent = player:WaitForChild("PlayerGui")
onState(Remotes:WaitForChild("GetState"):InvokeServer())

while true do
	local usable = owned and not menuContext.Enabled and not minigameContext.Enabled and isNearStore()
	if usable ~= gui.Enabled then
		gui.Enabled, context.Enabled = usable, usable
		render()
	end
	if not usable then
		setAiming(false)
	end
	task.wait(0.25)
end
