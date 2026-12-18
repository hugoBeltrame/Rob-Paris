--!strict
-- Affiche l'argent, la sacoche et les messages. N'affiche que ce que le serveur envoie.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Items = require(ReplicatedStorage:WaitForChild("Config"):WaitForChild("Items"))
local Wanted = require(ReplicatedStorage:WaitForChild("Config"):WaitForChild("Wanted"))
local UiStyle = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UiStyle"))
local LevelCurve = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("LevelCurve"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
Remotes:WaitForChild("DiscardItem")
local toggleAction = ReplicatedStorage:WaitForChild("Inputs"):WaitForChild("PlayContext"):WaitForChild("ToggleSatchel") :: InputAction

local TOAST_SECONDS = 2.5
local CONFIRM_SECONDS = 3
local COLUMN_WIDTH, SMALL_COLUMN_WIDTH = 200, 170
local SMALL_SCREEN_HEIGHT = 500 -- téléphone en paysage : laisser la place à l'objectif
local MARGIN = 12
local LIST_WIDTH = 290 -- plus large que la colonne, pour le bouton Jeter

type State = { cash: number, capacity: number, used: number, items: { { uid: number, itemId: string } }, xp: number }

local gui = Instance.new("ScreenGui")
gui.Name = "Hud"
gui.ResetOnSpawn = false
gui.DisplayOrder = 1 -- au-dessus des annonces, pour que la sacoche reste utilisable

local style, setText = UiStyle.box, UiStyle.text

local column = Instance.new("Frame")
column.Name = "Column"
column.BackgroundTransparency = 1
column.Position = UDim2.new(0, 12, 0, 12)
column.Size = UDim2.fromOffset(COLUMN_WIDTH, 0)
column.AutomaticSize = Enum.AutomaticSize.Y
column.Parent = gui
local columnLayout = Instance.new("UIListLayout")
columnLayout.Padding = UDim.new(0, 6)
columnLayout.SortOrder = Enum.SortOrder.LayoutOrder
columnLayout.Parent = column

local cashLabel = Instance.new("TextLabel")
cashLabel.Name = "Cash"
cashLabel.LayoutOrder = 1
cashLabel.Size = UDim2.new(1, 0, 0, 36)
style(cashLabel)
setText(cashLabel, 20)
cashLabel.Parent = column

local levelLabel = Instance.new("TextLabel")
levelLabel.Name = "Level"
levelLabel.LayoutOrder = 2
levelLabel.Size = UDim2.new(1, 0, 0, 28)
style(levelLabel)
setText(levelLabel, 13)
levelLabel.Parent = column
local levelBar = Instance.new("Frame")
levelBar.Name = "Bar"
levelBar.AnchorPoint = Vector2.new(0, 1)
levelBar.Position = UDim2.new(0, 8, 1, -3)
levelBar.BackgroundColor3 = UiStyle.Accent
levelBar.BorderSizePixel = 0
levelBar.Parent = levelLabel

local satchelButton = Instance.new("TextButton")
satchelButton.Name = "Satchel"
satchelButton.LayoutOrder = 3
satchelButton.Size = UDim2.new(1, 0, 0, 44)
satchelButton.AutoButtonColor = true
style(satchelButton)
setText(satchelButton, 16)
satchelButton.Parent = column

local list = Instance.new("ScrollingFrame")
list.Name = "Contents"
list.LayoutOrder = 6 -- sous le bouton Réglages (5)
list.Size = UDim2.fromOffset(LIST_WIDTH, 0)
list.CanvasSize = UDim2.new()
list.AutomaticCanvasSize = Enum.AutomaticSize.Y
list.ScrollBarThickness = 4
list.Visible = false
style(list)
list.Parent = column
local listLayout = Instance.new("UIListLayout")
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Parent = list
local padding = Instance.new("UIPadding")
padding.PaddingLeft = UDim.new(0, 8)
padding.PaddingRight = UDim.new(0, 8)
padding.PaddingTop = UDim.new(0, 6)
padding.PaddingBottom = UDim.new(0, 6)
padding.Parent = list

-- La liste prend la hauteur de son contenu, sans dépasser le bas de l'écran.
local function arrange()
	local small = gui.AbsoluteSize.Y < SMALL_SCREEN_HEIGHT
	column.Size = UDim2.fromOffset(if small then SMALL_COLUMN_WIDTH else COLUMN_WIDTH, 0)
	local top = list.AbsolutePosition.Y - gui.AbsolutePosition.Y
	local height = math.min(listLayout.AbsoluteContentSize.Y + 12, gui.AbsoluteSize.Y - top - MARGIN)
	list.Size = UDim2.fromOffset(LIST_WIDTH, math.max(0, height))
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(arrange)
list:GetPropertyChangedSignal("AbsolutePosition"):Connect(arrange)
list:GetPropertyChangedSignal("Visible"):Connect(arrange)
listLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(arrange)

local wantedLabel = Instance.new("TextLabel")
wantedLabel.Name = "Wanted"
wantedLabel.LayoutOrder = 0
wantedLabel.Size = UDim2.new(1, 0, 0, 30)
wantedLabel.Visible = false
style(wantedLabel)
setText(wantedLabel, 14, UiStyle.Accent)
wantedLabel.Parent = column

local function renderWanted()
	local level = (Players.LocalPlayer:GetAttribute("Wanted") :: number?) or 0
	local jail = (Players.LocalPlayer:GetAttribute("Jail") :: number?) or 0
	wantedLabel.Visible = level > 0 or jail > 0
	if jail > 0 then
		wantedLabel.Text = `Détention : {jail} s`
	elseif level > 0 then
		wantedLabel.Text = `Recherche : {Wanted.Names[level]} {string.rep("●", level)}{string.rep("○", #Wanted.Names - level)}`
	end
end
Players.LocalPlayer:GetAttributeChangedSignal("Wanted"):Connect(renderWanted)
Players.LocalPlayer:GetAttributeChangedSignal("Jail"):Connect(renderWanted)
renderWanted()

local toast = Instance.new("TextLabel")
toast.Name = "Toast"
toast.AnchorPoint = Vector2.new(0.5, 0)
toast.Position = UDim2.new(0.5, 0, 0, 12)
toast.Size = UDim2.fromOffset(260, 40)
toast.TextWrapped = true
toast.Visible = false
style(toast)
setText(toast, 16)
toast.Parent = gui

local state: State? = nil

-- Deux appuis pour jeter : l'objet est perdu.
local function addDiscardButton(row: TextLabel, uid: number)
	local button = Instance.new("TextButton")
	button.Name = "Discard"
	button.Text = "Jeter"
	button.AnchorPoint = Vector2.new(1, 0.5)
	button.Position = UDim2.fromScale(1, 0.5)
	button.Size = UDim2.fromOffset(64, 30)
	UiStyle.box(button, UiStyle.Button)
	setText(button, 13)
	button.Parent = row
	local confirming = false
	button.Activated:Connect(function()
		if confirming then
			Remotes.DiscardItem:FireServer(uid)
			return
		end
		confirming = true
		button.Text = "Sûr ?"
		button.TextColor3 = UiStyle.Accent
		task.delay(CONFIRM_SECONDS, function()
			confirming = false
			button.Text = "Jeter"
			button.TextColor3 = UiStyle.Text
		end)
	end)
end

local function addRow(text: string, order: number, color: Color3, uid: number?)
	local row = Instance.new("TextLabel")
	row.Name = "Row"
	row.Text = text
	row.LayoutOrder = order
	row.BackgroundTransparency = 1
	row.Size = UDim2.new(1, 0, 0, if uid then 34 else 24)
	row.TextXAlignment = Enum.TextXAlignment.Left
	setText(row, 14)
	row.TextColor3 = color
	if uid then
		addDiscardButton(row, uid)
	end
	row.Parent = list
end

-- À la manette : sélectionne le premier bouton « Jeter » quand la sacoche est ouverte.
local function selectRow()
	local selected = GuiService.SelectedObject
	if selected and not selected:IsDescendantOf(list) then
		return -- un autre menu est ouvert
	end
	local first: GuiObject?, order = nil, math.huge
	if list.Visible and UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		for _, row in list:GetChildren() do
			local button = row:FindFirstChild("Discard")
			if button and (row :: TextLabel).LayoutOrder < order then
				first, order = button :: GuiObject, (row :: TextLabel).LayoutOrder
			end
		end
	end
	GuiService.SelectedObject = first
end

local function render()
	if not state then
		cashLabel.Text = "…"
		levelLabel.Text = "…"
		satchelButton.Text = "Sacoche"
		return
	end
	cashLabel.Text = `{state.cash} €`
	local level, gained, needed = LevelCurve.fromXp(state.xp)
	levelLabel.Text = if needed > 0 then `Niveau {level} · {gained}/{needed} XP` else `Niveau {level} (maximum)`
	local share = if needed > 0 then gained / needed else 1
	levelBar.Size = UDim2.new(share, -16 * share, 0, 2)
	satchelButton.Text = `Sacoche {state.used}/{state.capacity}{UiStyle.hint(toggleAction)}`
	-- Libérer la sélection avant de supprimer la ligne qui la porte.
	local selected = GuiService.SelectedObject
	if selected and selected:IsDescendantOf(list) then
		GuiService.SelectedObject = nil
	end
	for _, child in list:GetChildren() do
		if child:IsA("TextLabel") then
			child:Destroy()
		end
	end
	if #state.items == 0 then
		addRow("Vide", 1, UiStyle.Muted)
	end
	local total = 0
	for index, entry in state.items do
		local item = Items[entry.itemId]
		total += item.value
		addRow(`{item.name} · {item.value} € · place {item.size}`, index, UiStyle.Text, entry.uid)
	end
	if total > 0 then
		addRow(`Valeur estimée : {total} €`, #state.items + 1, UiStyle.Muted)
	end
	if list.Visible then
		selectRow()
	end
end

local toastId = 0
Remotes:WaitForChild("Notify").OnClientEvent:Connect(function(message: string)
	toastId += 1
	local current = toastId
	toast.Text = message
	toast.Visible = true
	task.delay(TOAST_SECONDS, function()
		if toastId == current then
			toast.Visible = false
		end
	end)
end)

Remotes:WaitForChild("StateChanged").OnClientEvent:Connect(function(newState: State)
	state = newState
	render()
end)

-- Le même bouton sert au clic et au tactile.
local touchBinding = toggleAction:WaitForChild("TouchBinding") :: InputBinding
touchBinding.UIButton = satchelButton
toggleAction.Pressed:Connect(function()
	list.Visible = not list.Visible
	selectRow()
end)
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(render);
(toggleAction:WaitForChild("KeyboardBinding") :: InputBinding):GetPropertyChangedSignal("KeyCode"):Connect(render)

gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
render()
local initial = Remotes:WaitForChild("GetState"):InvokeServer()
-- Un StateChanged reçu entre-temps est plus récent que cette réponse.
if not state then
	state = initial
	render()
end
