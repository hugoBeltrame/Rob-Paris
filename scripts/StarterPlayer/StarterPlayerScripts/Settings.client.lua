--!strict
-- Menu des réglages : aide aux mini-jeux et touches du clavier. Le serveur vérifie et sauvegarde.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Config"):WaitForChild("Settings"))
local Help = require(ReplicatedStorage.Config:WaitForChild("Help"))
local Shared = ReplicatedStorage:WaitForChild("Shared")
local SettingsRules = require(Shared:WaitForChild("SettingsRules"))
local UiStyle = require(Shared:WaitForChild("UiStyle"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local Inputs = ReplicatedStorage:WaitForChild("Inputs")
local playContext = Inputs:WaitForChild("PlayContext") :: InputContext
local menuContext = Inputs:WaitForChild("MenuContext") :: InputContext
local openAction = playContext:WaitForChild("ToggleSettings") :: InputAction
local closeAction = menuContext:WaitForChild("Close") :: InputAction
local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local tradeGui = playerGui:WaitForChild("Trade") :: ScreenGui
local column = playerGui:WaitForChild("Hud"):WaitForChild("Column")

local ROW_HEIGHT, KEY_RELEASE_SECONDS = 40, 2
local settings = SettingsRules.clean(nil)
local showingHelp = false
local listening: string? = nil -- action dont on attend la nouvelle touche

local gui = Instance.new("ScreenGui")
gui.Name = "Settings"
gui.ResetOnSpawn = false
gui.Enabled = false
gui.DisplayOrder = 5
local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.fromScale(0.5, 0.5)
panel.Size = UDim2.fromOffset(340, 0)
panel.AutomaticSize = Enum.AutomaticSize.Y
panel.Active = true
UiStyle.box(panel)
panel.BackgroundTransparency = 0
panel.Parent = gui
local scale = Instance.new("UIScale")
scale.Parent = panel
local padding = Instance.new("UIPadding")
padding.PaddingTop, padding.PaddingBottom = UDim.new(0, 10), UDim.new(0, 10)
padding.PaddingLeft, padding.PaddingRight = UDim.new(0, 12), UDim.new(0, 12)
padding.Parent = panel
local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 6)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = panel

-- Le menu entier tient dans l'écran, quel que soit le nombre de lignes affichées.
local function fit()
	local wanted = math.clamp((gui.AbsoluteSize.Y - 16) / math.max(1, panel.AbsoluteSize.Y / scale.Scale), 0.4, 1)
	if math.abs(wanted - scale.Scale) > 0.01 then
		scale.Scale = wanted
	end
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
gui:GetPropertyChangedSignal("Enabled"):Connect(fit)
panel:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)

local function text(name: string, order: number, size: number, height: number, color: Color3?): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = name
	label.LayoutOrder = order
	label.BackgroundTransparency = 1
	label.Size = UDim2.new(1, 0, 0, height)
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextWrapped = true
	UiStyle.text(label, size, color)
	label.Parent = panel
	return label
end
local function button(name: string, order: number, parent: Instance): TextButton
	local object = Instance.new("TextButton")
	object.Name = name
	object.LayoutOrder = order
	object.Size = UDim2.new(1, 0, 0, ROW_HEIGHT)
	UiStyle.box(object, UiStyle.Button)
	UiStyle.text(object, 14)
	object.Parent = parent
	return object
end

local title = text("Title", 1, 18, 24)
local assistButton = button("Assist", 2, panel)
local assistHelp = text("AssistHelp", 3, 12, 30, UiStyle.Muted)
assistHelp.Text = "Curseur plus lent, zone plus large et signal au bon moment. Tes gains restent les mêmes."
local keyButtons: { [string]: TextButton } = {}
for index, key in Config.Keys do
	local object = button(key.id, 3 + index, panel)
	keyButtons[key.id] = object
end
local message = text("Message", 20, 13, 18, UiStyle.Accent)
local resetButton = button("Reset", 21, panel)
resetButton.Text = "Remettre les touches par défaut"
local helpButton = button("Help", 22, panel)
local closeButton = button("Close", 23, panel)
local helpList = Instance.new("ScrollingFrame")
helpList.Name = "HelpList"
helpList.LayoutOrder = 2
helpList.BackgroundTransparency = 1
helpList.BorderSizePixel = 0
helpList.Size = UDim2.new(1, 0, 0, 250)
helpList.CanvasSize = UDim2.new()
helpList.AutomaticCanvasSize = Enum.AutomaticSize.Y
helpList.ScrollBarThickness = 6
helpList.Parent = panel
local helpText = text("HelpText", 1, 14, 0)
helpText.AutomaticSize = Enum.AutomaticSize.Y
helpText.Size = UDim2.new(1, -10, 0, 0)
helpText.TextYAlignment = Enum.TextYAlignment.Top
helpText.Parent = helpList

local openButton = button("Settings", 5, column)
openButton.Size = UDim2.new(1, 0, 0, 30)
UiStyle.text(openButton, 13, UiStyle.Muted);
(openAction:WaitForChild("TouchBinding") :: InputBinding).UIButton = openButton

local function keyName(id: string): string
	return UserInputService:GetStringForKeyCode((Enum.KeyCode :: any)[settings.keys[id]])
end

-- Commandes de l'appareil utilisé, puis conseils.
local function helpContent(): string
	local preferred = UserInputService.PreferredInput
	local lines = table.clone(if preferred == Enum.PreferredInput.Gamepad then Help.Gamepad elseif preferred == Enum.PreferredInput.Touch then Help.Touch else Help.Keyboard)
	if preferred == Enum.PreferredInput.KeyboardAndMouse then
		for _, key in Config.Keys do
			table.insert(lines, `{key.label} : {keyName(key.id)}`)
		end
	end
	return "COMMANDES\n" .. table.concat(lines, "\n") .. "\n\nCONSEILS\n• " .. table.concat(Help.Tips, "\n• ")
end

local function render()
	local hasKeyboard = UserInputService.KeyboardEnabled and UserInputService.PreferredInput ~= Enum.PreferredInput.Touch and not showingHelp
	title.Text = if showingHelp then "Commandes et conseils" else "Réglages"
	helpButton.Text = if showingHelp then "Retour aux réglages" else "Commandes et conseils"
	helpList.Visible = showingHelp
	assistButton.Visible, assistHelp.Visible, message.Visible = not showingHelp, not showingHelp, not showingHelp
	if showingHelp then
		helpText.Text = helpContent()
	end
	assistButton.Text = `Aide aux mini-jeux : {if settings.assist then "activée ✓" else "désactivée"}`
	for _, key in Config.Keys do
		local object = keyButtons[key.id]
		object.Visible = hasKeyboard
		object.Text = if listening == key.id then `{key.label} : appuie sur une touche…` else `{key.label} : {keyName(key.id)}`
	end
	resetButton.Visible = hasKeyboard
	closeButton.Text = "Fermer" .. UiStyle.hint(closeAction)
	openButton.Text = "Réglages" .. UiStyle.hint(openAction)
end

local function applyPromptKey(object: Instance)
	if object:IsA("ProximityPrompt") then
		object.KeyboardKeyCode = (Enum.KeyCode :: any)[settings.keys.interact]
	end
end

local function applySettings(raw: any)
	settings = SettingsRules.clean(raw)
	for _, key in Config.Keys do
		for _, path in key.actions do
			local binding = Inputs:WaitForChild(path[1]):WaitForChild(path[2]):WaitForChild("KeyboardBinding") :: InputBinding
			binding.KeyCode = (Enum.KeyCode :: any)[settings.keys[key.id]]
		end
	end
	for _, object in Workspace:GetDescendants() do
		applyPromptKey(object)
	end
	render()
end

local function save(assist: boolean, keys: { [string]: string })
	Remotes.SaveSettings:FireServer({ assist = assist, keys = keys })
end

local function close()
	if not gui.Enabled then
		return
	end
	gui.Enabled = false
	listening, showingHelp = nil, false
	GuiService.SelectedObject = nil
	playContext.Enabled = true
	ProximityPromptService.Enabled = true
	menuContext.Enabled = tradeGui.Enabled
end

openAction.Pressed:Connect(function()
	local mapGui = playerGui:FindFirstChild("WorldMap") :: ScreenGui? -- créée après le chargement de la carte
	if gui.Enabled or tradeGui.Enabled or (mapGui and mapGui.Enabled) or not ProximityPromptService.Enabled then
		return
	end
	message.Text = ""
	gui.Enabled = true
	playContext.Enabled = false
	menuContext.Enabled = true
	ProximityPromptService.Enabled = false
	render()
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService.SelectedObject = assistButton
	end
end)
closeAction.Pressed:Connect(close)
closeButton.Activated:Connect(close)
-- Un menu ouvert par le serveur (sortie de prison) passe devant.
tradeGui:GetPropertyChangedSignal("Enabled"):Connect(function()
	if tradeGui.Enabled then
		close()
	end
end)

assistButton.Activated:Connect(function()
	save(not settings.assist, settings.keys)
end)
helpButton.Activated:Connect(function()
	showingHelp, listening = not showingHelp, nil
	menuContext.Enabled = true
	helpList.CanvasPosition = Vector2.zero
	render()
end)
resetButton.Activated:Connect(function()
	message.Text = "Touches par défaut remises."
	save(settings.assist, SettingsRules.defaultKeys())
end)
for id, object in keyButtons do
	object.Activated:Connect(function()
		listening = if listening == id then nil else id
		menuContext.Enabled = listening == nil
		message.Text = ""
		render()
	end)
end
UserInputService.InputBegan:Connect(function(input)
	local id = listening
	if not id or input.UserInputType ~= Enum.UserInputType.Keyboard then
		return
	end
	listening = nil
	local refusal = SettingsRules.refuseKey(settings.keys, id, input.KeyCode.Name)
	if refusal then
		message.Text = refusal
	else
		local keys = table.clone(settings.keys)
		keys[id] = input.KeyCode.Name
		message.Text = "Touche enregistrée."
		save(settings.assist, keys)
	end
	render()
	-- Attendre le relâchement : la touche choisie ne doit pas fermer le menu aussitôt.
	local pressedAt = os.clock()
	while UserInputService:IsKeyDown(input.KeyCode) and os.clock() - pressedAt < KEY_RELEASE_SECONDS do
		task.wait()
	end
	if gui.Enabled and not listening then
		menuContext.Enabled = true
	end
end)

local signature = ""
local function onState(state: any)
	if not state then
		return
	end
	local clean = SettingsRules.clean(state.settings)
	local newSignature = tostring(clean.assist)
	for _, key in Config.Keys do
		newSignature ..= clean.keys[key.id]
	end
	if newSignature ~= signature then
		signature = newSignature
		applySettings(clean)
	end
end

Workspace.DescendantAdded:Connect(applyPromptKey)
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(render)
gui.Parent = playerGui
render()
Remotes:WaitForChild("StateChanged").OnClientEvent:Connect(onState)
onState(Remotes:WaitForChild("GetState"):InvokeServer())
