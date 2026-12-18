--!strict
-- Mini-carte : rues, lieux utiles, trajet et quartier. Le nord est toujours en haut.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local RouteGraph = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("RouteGraph"))
local UiStyle = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UiStyle"))
local Navigation = require(script.Parent:WaitForChild("Navigation"))

local SCALE = 0.3 -- pixels par stud
local HIDE_DISTANCE = 250 -- loin de toute rue et de tout quartier (cellule) : carte masquée
local ROAD, PATH = Color3.fromRGB(96, 106, 124), Color3.fromRGB(64, 72, 88)
-- Une lettre en plus de la couleur, pour ne pas dépendre de la couleur seule.
local PLACES: { [string]: { letter: string, color: Color3 } } = {
	fence = { letter = "R", color = Color3.fromRGB(150, 80, 190) },
	vendor = { letter = "B", color = Color3.fromRGB(200, 110, 40) },
	atm = { letter = "€", color = Color3.fromRGB(30, 130, 90) },
	metro = { letter = "M", color = Color3.fromRGB(40, 95, 190) },
}

local gui = Instance.new("ScreenGui")
gui.Name = "Minimap"
gui.ResetOnSpawn = false
gui.Enabled = false

local panel = Instance.new("Frame")
panel.Name = "Panel"
UiStyle.box(panel)
panel.Parent = gui

local canvas = Instance.new("Frame")
canvas.Name = "Map"
canvas.BackgroundColor3 = Color3.fromRGB(34, 39, 50)
canvas.BorderSizePixel = 0
canvas.Position = UDim2.fromOffset(6, 6)
canvas.Parent = panel
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 6)
corner.Parent = canvas

local function layer(name: string, zIndex: number): Frame
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.BackgroundTransparency = 1
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.Size = UDim2.fromOffset(0, 0)
	frame.ZIndex = zIndex
	frame.Parent = canvas
	return frame
end
local streets, routeLayer, places = layer("Streets", 1), layer("Route", 2), layer("Places", 3)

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

local function badge(name: string, text: string, color: Color3, parent: Instance): TextLabel
	local icon = Instance.new("TextLabel")
	icon.Name = name
	icon.AnchorPoint = Vector2.new(0.5, 0.5)
	icon.Size = UDim2.fromOffset(18, 18)
	icon.BackgroundColor3 = color
	icon.BorderSizePixel = 0
	icon.Text = text
	UiStyle.text(icon, 12)
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(1, 0)
	round.Parent = icon
	icon.Parent = parent
	return icon
end

local goal = badge("Goal", "★", UiStyle.Accent, canvas)
goal.TextColor3 = UiStyle.Panel
goal.ZIndex = 4
local me = badge("Player", "↑", UiStyle.Text, canvas)
me.TextColor3 = UiStyle.Panel
me.TextSize = 16
me.Position = UDim2.fromScale(0.5, 0.5)
me.ZIndex = 5

type Line = { a: Vector2, b: Vector2, width: number, frame: Frame }

local function line(a: Vector2, b: Vector2, width: number, color: Color3, parent: Instance): Line
	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.BackgroundColor3 = color
	frame.BorderSizePixel = 0
	local delta = b - a
	frame.Rotation = math.deg(math.atan2(delta.Y, delta.X))
	frame.Parent = parent
	return { a = a, b = b, width = width, frame = frame }
end

-- Place un trait autour du joueur et le coupe au bord : ClipsDescendants ne coupe pas les traits inclinés.
local function drawLine(item: Line, center: Vector2)
	local limit = canvas.Size.X.Offset / 2 - item.width / 2
	local from, to = (item.a - center) * SCALE, (item.b - center) * SCALE
	local delta = to - from
	local first, last = 0, 1
	for _, axis in { { from.X, delta.X }, { from.Y, delta.Y } } do
		local start, change = axis[1], axis[2]
		if change == 0 then
			if math.abs(start) > limit then
				last = -1
			end
		else
			local t1, t2 = (-limit - start) / change, (limit - start) / change
			first, last = math.max(first, math.min(t1, t2)), math.min(last, math.max(t1, t2))
		end
	end
	item.frame.Visible = last > first
	if last > first then
		local middle = from + delta * (first + last) / 2
		local overlap = if first == 0 and last == 1 then item.width else 0 -- évite les trous aux croisements
		item.frame.Position = UDim2.fromOffset(middle.X, middle.Y)
		item.frame.Size = UDim2.fromOffset(delta.Magnitude * (last - first) + overlap, item.width)
	end
end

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
end
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(arrange)
arrange()
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local map = (ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("GetMap") :: RemoteFunction):InvokeServer()
local graph = RouteGraph.build(map.nodes)
Navigation.setGraph(graph)
local streetLines: { Line }, routeLines: { Line } = {}, {}
for _, edge in graph.edges do
	table.insert(streetLines, line(graph.positions[edge.a], graph.positions[edge.b], if edge.road then 8 else 3, if edge.road then ROAD else PATH, streets))
end
local icons: { { position: Vector2, icon: TextLabel } } = {}
for _, place in map.places do
	local style = PLACES[place.kind]
	table.insert(icons, { position = place.position, icon = badge(place.kind, style.letter, style.color, places) })
end

local function districtAt(p: Vector2): string?
	for _, district in map.districts do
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
			local road, distance = RouteGraph.locate(graph, position)
			gui.Enabled = district ~= nil or distance < HIDE_DISTANCE
			districtLabel.Text = district or "Paris"
			roadLabel.Text = road or ""
		end
		task.wait(0.5)
	end
end)

local drawnVersion = -1
RunService.RenderStepped:Connect(function()
	local character, position = Players.LocalPlayer.Character, Navigation.getPosition()
	if not gui.Enabled or not character or not position then
		return
	end
	if drawnVersion ~= Navigation.version then
		drawnVersion = Navigation.version
		routeLayer:ClearAllChildren()
		routeLines = {}
		for index = 1, #Navigation.route - 1 do
			table.insert(routeLines, line(Navigation.route[index], Navigation.route[index + 1], 4, UiStyle.Accent, routeLayer))
		end
	end
	for _, item in streetLines do
		drawLine(item, position)
	end
	for _, item in routeLines do
		drawLine(item, position)
	end
	local limit = canvas.Size.X.Offset / 2 - 10
	for _, item in icons do
		local offset = (item.position - position) * SCALE
		item.icon.Visible = math.max(math.abs(offset.X), math.abs(offset.Y)) <= limit
		item.icon.Position = UDim2.fromOffset(offset.X, offset.Y)
	end
	local look = character:GetPivot().LookVector
	me.Rotation = math.deg(math.atan2(look.X, -look.Z))
	local target = Navigation.target
	goal.Visible = target ~= nil
	if target then
		local offset = (target - position) * SCALE
		-- Hors de la carte : l'étoile reste au bord, dans la bonne direction.
		offset *= math.min(1, limit / math.max(math.abs(offset.X), math.abs(offset.Y), 1))
		goal.Position = UDim2.new(0.5, offset.X, 0.5, offset.Y)
	end
end)
