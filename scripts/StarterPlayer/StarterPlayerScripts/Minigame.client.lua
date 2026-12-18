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
	zones: { TimingGame.Zone }, maxMisses: number, seconds: number, assist: boolean,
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
	local binding = action:WaitForChild("TouchBinding") :: InputBinding
	binding.UIButton = b
	return b
end
local pressButton = button("Press", 226, 48, pressAction)
local cancelButton = button("Cancel", 280, 32, cancelAction)

local current: Game? = nil
local startedAt = 0
local index, misses = 1, 0
local frozen: number? = nil -- position figée du curseur après un appui au cercle
local cursor: GuiObject? = nil
local cued = false -- avec l'aide, le bouton annonce le bon moment

-- Un trait sur le cercle : le support tourne autour du centre.
local function spoke(position: number, width: number, length: number, color: Color3): Frame
	local holder = Instance.new("Frame")
	holder.BackgroundTransparency = 1
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Position = UDim2.fromScale(0.5, 0.5)
	holder.Size = UDim2.fromScale(1, 1)
	holder.Rotation = position * 360
	local line = Instance.new("Frame")
	line.AnchorPoint = Vector2.new(0.5, 0)
	line.Position = UDim2.fromScale(0.5, 0)
	line.Size = UDim2.fromOffset(width, length)
	line.BackgroundColor3 = color
	line.BorderSizePixel = 0
	line.Parent = holder
	holder.Parent = board
	return holder
end

local function bar(position: UDim2, size: UDim2, color: Color3): Frame
	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0, 0.5)
	frame.Position = position
	frame.Size = size
	frame.BackgroundColor3 = color
	frame.BorderSizePixel = 0
	frame.Parent = board
	return frame
end

local function draw(game_: Game)
	board:ClearAllChildren()
	local zone = game_.zones[math.min(index, #game_.zones)]
	if game_.kind == "circle" then
		for tick = 0, TICKS_PER_TURN - 1 do
			local position = tick / TICKS_PER_TURN
			local inside = TimingGame.isInside(zone, position)
			spoke(position, if inside then 8 else 3, if inside then 26 else 10, if inside then UiStyle.Accent else UiStyle.Muted)
		end
		cursor = spoke(0, 4, CIRCLE_SIZE / 2, UiStyle.Text)
	else
		bar(UDim2.fromScale(0, 0.5), UDim2.new(1, 0, 0, 16), UiStyle.Button)
		bar(UDim2.fromScale(zone.start, 0.5), UDim2.new(zone.width, 0, 0, 34), UiStyle.Accent)
		cursor = bar(UDim2.fromScale(0, 0.5), UDim2.fromOffset(4, 60), UiStyle.Text)
	end
	local goal = if #game_.zones > 1 then `Cran {math.min(index, #game_.zones)}/{#game_.zones} · ` else ""
	local remaining = game_.maxMisses - misses
	status.Text = if game_.maxMisses > 0 then `{goal}erreurs permises : {remaining}` else "Appuie dans la zone large"
	cued = false
	pressButton.Text = game_.label .. UiStyle.hint(pressAction)
	cancelButton.Text = "Annuler" .. UiStyle.hint(cancelAction)
end

local function close()
	current = nil
	gui.Enabled = false
	context.Enabled = false
	ProximityPromptService.Enabled = true
end

RunService.RenderStepped:Connect(function()
	local game_, pointer = current, cursor
	if not game_ or not pointer then
		return
	end
	local position = frozen or TimingGame.position(game_.kind, game_.speed, os.clock() - startedAt)
	if game_.assist then
		local zone = game_.zones[math.min(index, #game_.zones)]
		local now = not frozen and TimingGame.isInside(zone, position)
		if now ~= cued then
			cued = now
			pressButton.Text = (if now then "► Maintenant ! ◄" else game_.label) .. UiStyle.hint(pressAction)
		end
	end
	if game_.kind == "circle" then
		pointer.Rotation = position * 360
	else
		pointer.Position = UDim2.fromScale(position, 0.5)
	end
end)

pressAction.Pressed:Connect(function()
	local game_ = current
	local elapsed = os.clock() - startedAt
	if not game_ or frozen or elapsed < IGNORE_SECONDS then
		return
	end
	if game_.kind == "circle" then
		frozen = TimingGame.position(game_.kind, game_.speed, elapsed)
	end
	Remote:FireServer(game_.id, "press", elapsed)
end)

cancelAction.Pressed:Connect(function()
	if current then
		Remote:FireServer(current.id, "cancel")
	end
end)

Remote.OnClientEvent:Connect(function(kind: string, data: any)
	if kind == "start" then
		current = data
		startedAt = os.clock()
		index, misses, frozen = 1, 0, nil
		draw(data)
		gui.Enabled = true
		context.Enabled = true
		ProximityPromptService.Enabled = false
		return
	end
	local game_ = current
	if not game_ or game_.id ~= data.id then
		return
	elseif kind == "end" then
		close()
	elseif kind == "step" then
		index, misses = data.index, data.misses
		if data.result == "won" and game_.kind == "circle" then
			-- Premier vol garanti : montrer le curseur dans la zone même si l'appui était décalé.
			local zone = game_.zones[#game_.zones]
			if not frozen or not TimingGame.isInside(zone, frozen) then
				frozen = zone.start + zone.width / 2
			end
		elseif data.result == "hit" or data.result == "miss" then
			draw(game_)
		end
	end
end)

gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
fitScreen()
