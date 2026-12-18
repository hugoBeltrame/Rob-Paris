--!strict
-- Fenêtre du receleur, de la boutique et des menus simples. Le serveur valide chaque action.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Config = ReplicatedStorage:WaitForChild("Config")
local Items = require(Config:WaitForChild("Items"))
local Shop = require(Config:WaitForChild("Shop"))
local LevelCurve = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("LevelCurve"))
local UiStyle = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UiStyle"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local context = ReplicatedStorage:WaitForChild("Inputs"):WaitForChild("MenuContext") :: InputContext
local closeAction = context:WaitForChild("Close") :: InputAction
local player = Players.LocalPlayer

type State = { cash: number, capacity: number, items: { { uid: number, itemId: string } }, owned: { [string]: boolean }, xp: number }

type Row = { text: string, detail: string?, button: string?, argument: any, other: { button: string, argument: any }?, muted: boolean?, focus: boolean? }
type Menu = { title: string, rows: { Row }, empty: string, tabs: { { text: string, color: Color3, rows: { Row } } }?, note: string? }

local PANEL_SIZE = Vector2.new(420, 380)
local TABS_PANEL_SIZE = Vector2.new(540, 420)
local TAB_WIDTH, TAB_GAP = 36, 4
local ROW_HEIGHT, ROW_GAP = 44, 6

local gui = Instance.new("ScreenGui")
gui.Name = "Trade"
gui.ResetOnSpawn = false
gui.Enabled = false
gui.DisplayOrder = 5

local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.fromScale(0.5, 0.5)
panel.Size = UDim2.new(0.9, 0, 0.8, 0)
UiStyle.box(panel)
panel.BackgroundTransparency = 0
panel.Parent = gui
local limit = Instance.new("UISizeConstraint")
limit.MaxSize = PANEL_SIZE
limit.Parent = panel

local title = Instance.new("TextLabel")
title.Name = "Title"
title.BackgroundTransparency = 1
title.Position = UDim2.fromOffset(16, 8)
title.Size = UDim2.new(1, -32, 0, 30)
title.TextXAlignment = Enum.TextXAlignment.Left
UiStyle.text(title, 20)
title.TextTruncate = Enum.TextTruncate.AtEnd
title.Parent = panel

-- Onglets à droite du titre (lignes de métro).
local tabBar = Instance.new("Frame")
tabBar.Name = "Tabs"
tabBar.BackgroundTransparency = 1
tabBar.AnchorPoint = Vector2.new(1, 0)
tabBar.Position = UDim2.new(1, -16, 0, 6)
tabBar.Parent = panel
local tabLayout = Instance.new("UIListLayout")
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
tabLayout.Padding = UDim.new(0, TAB_GAP)
tabLayout.Parent = tabBar

local message = Instance.new("TextLabel")
message.Name = "Message"
message.BackgroundTransparency = 1
message.Position = UDim2.fromOffset(16, 38)
message.Size = UDim2.new(1, -32, 0, 22)
message.TextXAlignment = Enum.TextXAlignment.Left
UiStyle.text(message, 15, UiStyle.Accent)
message.Parent = panel

local list = Instance.new("ScrollingFrame")
list.Name = "List"
list.BackgroundTransparency = 1
list.BorderSizePixel = 0
list.Position = UDim2.fromOffset(16, 66)
list.Size = UDim2.new(1, -32, 1, -122)
list.CanvasSize = UDim2.new()
list.AutomaticCanvasSize = Enum.AutomaticSize.Y
list.ScrollBarThickness = 6
list.Parent = panel
local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, ROW_GAP)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = list

local closeButton = Instance.new("TextButton")
closeButton.Name = "Close"
closeButton.AnchorPoint = Vector2.new(0, 1)
closeButton.Position = UDim2.new(0, 16, 1, -10)
closeButton.Size = UDim2.new(1, -32, 0, 40)
UiStyle.box(closeButton, UiStyle.Button)
UiStyle.text(closeButton, 16)
closeButton.Parent = panel;
(closeAction:WaitForChild("TouchBinding") :: InputBinding).UIButton = closeButton

local kind: string? = nil
local state: State? = nil
local menu: Menu? = nil
local busy = false
local openId = 0
local tab = 1
local render: () -> ()

local function close()
	kind = nil
	gui.Enabled = false
	context.Enabled = false
	GuiService.SelectedObject = nil
end

local function request(argument: any)
	if busy then
		return
	end
	busy = true
	local requestId = openId
	local ok, success, text, newMenu = pcall(function()
		return Remotes.Trade:InvokeServer(argument)
	end)
	busy = false
	message.Text = if ok then text else "Le serveur n'a pas répondu."
	if ok and newMenu and requestId == openId then
		menu = newMenu
	end
	if ok and success then
		state = Remotes.GetState:InvokeServer()
	end
	if kind then
		render()
	end
end

local function addButton(row: Frame, text: string, argument: any, width: number, right: number)
	local button = Instance.new("TextButton")
	button.Name = "Action"
	button.AnchorPoint = Vector2.new(1, 0)
	button.Position = UDim2.new(1, -right, 0, 0)
	button.Size = UDim2.new(0, width, 1, 0)
	button.Text = text
	UiStyle.box(button, UiStyle.Button)
	UiStyle.text(button, 15)
	button.Activated:Connect(function()
		request(argument)
	end)
	button.Parent = row
end

local function addLabel(row: Frame, text: string, size: number, y: number, height: number, used: number, muted: boolean?)
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Position = UDim2.fromScale(0, y)
	label.Size = UDim2.new(1, -used, height, 0)
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextWrapped = true
	label.Text = text
	UiStyle.text(label, size)
	label.TextTransparency = if muted then 0.5 else 0
	label.Parent = row
end

local function addMenuRow(order: number, data: Row)
	local row = Instance.new("Frame")
	row.Name = "Row"
	row.LayoutOrder = order
	row.BackgroundTransparency = 1
	row.Size = UDim2.new(1, -8, 0, ROW_HEIGHT)
	local used = 0
	if data.button and data.other then
		addButton(row, data.other.button, data.other.argument, 80, 0)
		addButton(row, data.button, data.argument, 96, 86)
		used = 190
	elseif data.button then
		addButton(row, data.button, data.argument, 130, 0)
		used = 140
	end
	if data.detail then
		addLabel(row, data.text, 15, 0, 0.5, used, data.muted)
		addLabel(row, data.detail, 12, 0.5, 0.5, used, data.muted)
	else
		addLabel(row, data.text, 15, 0, 1, used, data.muted)
	end
	row.Parent = list
end

local function addRow(order: number, text: string, buttonText: string?, argument: any)
	addMenuRow(order, { text = text, button = buttonText, argument = argument })
end

-- Place la ligne « focus » en deuxième position, une fois la hauteur de la liste calculée.
local function scrollToFocus()
	local current = menu and menu.tabs and menu.tabs[tab]
	local position = 0
	for order, row in if current then current.rows else {} do
		if row.focus then
			position = math.max(0, order - 2) * (ROW_HEIGHT + ROW_GAP)
		end
	end
	task.delay(0.05, function()
		list.CanvasPosition = Vector2.new(0, position)
	end)
end

local function renderTabs()
	for _, child in tabBar:GetChildren() do
		if child:IsA("TextButton") then
			child:Destroy()
		end
	end
	local tabs = if menu and menu.tabs then menu.tabs else {}
	local width = #tabs * (TAB_WIDTH + TAB_GAP)
	tabBar.Size = UDim2.fromOffset(width, 34)
	title.Size = UDim2.new(1, -32 - width, 0, 30)
	limit.MaxSize = if #tabs > 0 then TABS_PANEL_SIZE else PANEL_SIZE
	panel.Size = UDim2.fromScale(0.9, if #tabs > 0 then 0.96 else 0.8) -- plus haut : utile sur téléphone
	for index, entry in tabs do
		local button = Instance.new("TextButton")
		button.Name = `Tab{entry.text}`
		button.LayoutOrder = index
		button.Size = UDim2.fromOffset(TAB_WIDTH, 34)
		button.Text = entry.text
		UiStyle.box(button, entry.color)
		UiStyle.text(button, 16)
		local bright = entry.color.R * 0.3 + entry.color.G * 0.59 + entry.color.B * 0.11 > 0.55
		button.TextColor3 = if bright then Color3.new(0, 0, 0) else Color3.new(1, 1, 1)
		button.BackgroundTransparency = if index == tab then 0 else 0.55
		if index == tab then
			local stroke = Instance.new("UIStroke")
			stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			stroke.Color = Color3.new(1, 1, 1)
			stroke.Thickness = 2
			stroke.Parent = button
		end
		button.Activated:Connect(function()
			tab = index
			render()
			scrollToFocus()
			if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
				GuiService.SelectedObject = tabBar:FindFirstChild(`Tab{entry.text}`) :: GuiObject
			end
		end)
		button.Parent = tabBar
	end
end

function render()
	for _, child in list:GetChildren() do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end
	renderTabs()
	closeButton.Text = "Fermer" .. UiStyle.hint(closeAction)
	if not state then
		return
	end
	if menu then
		title.Text = menu.title
		local current = menu.tabs and menu.tabs[tab]
		local rows = if current then current.rows else menu.rows
		for order, row in rows do
			addMenuRow(order, row)
		end
		if #rows == 0 then
			addRow(1, menu.empty, nil, nil)
		end
	elseif kind == "fence" then
		title.Text = "Receleur"
		local uids, total = {}, 0
		for order, entry in state.items do
			local item = Items[entry.itemId]
			table.insert(uids, entry.uid)
			total += item.value
			addRow(order + 1, item.name, `Vendre {item.value} €`, { entry.uid })
		end
		if #uids == 0 then
			addRow(1, "Tu n'as rien à vendre pour l'instant.", nil, nil)
		else
			addRow(1, `Tout ton butin ({#uids})`, `Tout : {total} €`, uids)
		end
	else
		title.Text = `Boutique · tu as {state.cash} €`
		local level = LevelCurve.fromXp(state.xp)
		for order, product in Shop do
			local owned = state.owned[product.id]
			local detail = `{product.name} : {product.description}`
			if owned then
				addRow(order, `{detail} (possédé)`, nil, nil)
			elseif product.capacity and product.capacity <= state.capacity then
				addRow(order, `{detail} (tu as déjà mieux)`, nil, nil)
			elseif product.minLevel and level < product.minLevel then
				addRow(order, `{detail} {product.price} €, niveau {product.minLevel} requis.`, nil, nil)
			else
				addRow(order, detail, `{product.price} €`, product.id)
			end
		end
	end
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService.SelectedObject = list:FindFirstChild("Action", true) or closeButton
	end
end

closeAction.Pressed:Connect(close)
Remotes:WaitForChild("StateChanged").OnClientEvent:Connect(function(newState: State)
	state = newState
end)

Remotes:WaitForChild("OpenTrade").OnClientEvent:Connect(function(newKind: string, position: Vector3, maxDistance: number, newMenu: Menu?)
	openId += 1
	local thisOpen = openId
	kind = newKind
	menu = newMenu
	tab = 1
	message.Text = if newMenu and newMenu.note then newMenu.note else ""
	state = Remotes.GetState:InvokeServer()
	render()
	gui.Enabled = true
	scrollToFocus()
	context.Enabled = true
	-- Se ferme si le joueur s'éloigne du vendeur ou meurt.
	while kind and openId == thisOpen do
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not character or not humanoid or humanoid.Health <= 0
			or (character:GetPivot().Position - position).Magnitude > maxDistance then
			close()
			break
		end
		task.wait(0.25)
	end
end)

gui.Parent = player:WaitForChild("PlayerGui")
