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

type Menu = { title: string, rows: { { text: string, button: string, argument: any } }, empty: string }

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
limit.MaxSize = Vector2.new(420, 380)
limit.Parent = panel

local title = Instance.new("TextLabel")
title.Name = "Title"
title.BackgroundTransparency = 1
title.Position = UDim2.fromOffset(16, 8)
title.Size = UDim2.new(1, -32, 0, 30)
title.TextXAlignment = Enum.TextXAlignment.Left
UiStyle.text(title, 20)
title.Parent = panel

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
layout.Padding = UDim.new(0, 6)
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

local function addRow(order: number, text: string, buttonText: string?, argument: any)
	local row = Instance.new("Frame")
	row.Name = "Row"
	row.LayoutOrder = order
	row.BackgroundTransparency = 1
	row.Size = UDim2.new(1, -8, 0, 44)
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.new(1, if buttonText then -140 else 0, 1, 0)
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextWrapped = true
	label.Text = text
	UiStyle.text(label, 15)
	label.Parent = row
	if buttonText then
		local button = Instance.new("TextButton")
		button.Name = "Action"
		button.AnchorPoint = Vector2.new(1, 0)
		button.Position = UDim2.fromScale(1, 0)
		button.Size = UDim2.new(0, 130, 1, 0)
		button.Text = buttonText
		UiStyle.box(button, UiStyle.Button)
		UiStyle.text(button, 15)
		button.Activated:Connect(function()
			request(argument)
		end)
		button.Parent = row
	end
	row.Parent = list
end

function render()
	for _, child in list:GetChildren() do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end
	closeButton.Text = "Fermer" .. UiStyle.hint(closeAction)
	if not state then
		return
	end
	if menu then
		title.Text = menu.title
		for order, row in menu.rows do
			addRow(order, row.text, row.button, row.argument)
		end
		if #menu.rows == 0 then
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
	message.Text = ""
	state = Remotes.GetState:InvokeServer()
	render()
	gui.Enabled = true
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
