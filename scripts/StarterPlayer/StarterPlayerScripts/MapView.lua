--!strict
-- Dessin de la carte, commun à la mini-carte et à la grande carte. Le nord est toujours en haut.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RouteGraph = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("RouteGraph"))
local UiStyle = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UiStyle"))
local Navigation = require(script.Parent:WaitForChild("Navigation"))

local ROAD, PATH = Color3.fromRGB(96, 106, 124), Color3.fromRGB(64, 72, 88)
local ICON_MARGIN = 10
-- Une lettre en plus de la couleur, pour ne pas dépendre de la couleur seule.
local STYLES: { [string]: { letter: string, color: Color3 } } = {
	fence = { letter = "R", color = Color3.fromRGB(150, 80, 190) },
	vendor = { letter = "B", color = Color3.fromRGB(200, 110, 40) },
	atm = { letter = "€", color = Color3.fromRGB(30, 130, 90) },
	cash_register = { letter = "S", color = Color3.fromRGB(185, 60, 70) },
	metro = { letter = "M", color = Color3.fromRGB(40, 95, 190) },
}

export type Place = { kind: string, name: string, position: Vector2 }
export type District = { name: string, level: number, priority: number, position: Vector2, size: Vector2 }
type Line = { a: Vector2, b: Vector2, width: number, frame: Frame }

local MapView = {}
MapView.data = (ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("GetMap") :: RemoteFunction):InvokeServer() :: {
	nodes: { RouteGraph.Node }, places: { Place }, districts: { District },
}
MapView.graph = RouteGraph.build(MapView.data.nodes)
Navigation.setGraph(MapView.graph)

local function badge(name: string, text: string, color: Color3, zIndex: number, parent: Instance): TextButton
	local icon = Instance.new("TextButton")
	icon.Name = name
	icon.AnchorPoint = Vector2.new(0.5, 0.5)
	icon.Size = UDim2.fromOffset(18, 18)
	icon.BackgroundColor3 = color
	icon.BorderSizePixel = 0
	icon.AutoButtonColor = false
	icon.Active = false
	icon.Selectable = false
	icon.Text = text
	icon.ZIndex = zIndex
	UiStyle.text(icon, 12)
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(1, 0)
	round.Parent = icon
	icon.Parent = parent
	return icon
end

-- Quartier à cette position ; le plus prioritaire si deux se chevauchent.
function MapView.districtAt(p: Vector2): District?
	local best: District? = nil
	for _, district in MapView.data.districts do
		local offset = p - district.position
		if math.abs(offset.X) <= district.size.X / 2 and math.abs(offset.Y) <= district.size.Y / 2
			and (not best or district.priority > best.priority) then
			best = district
		end
	end
	return best
end

function MapView.styleOf(kind: string): { letter: string, color: Color3 }
	return STYLES[kind]
end

-- Renvoie une fonction draw(centre, pixels par stud) à appeler à chaque image.
function MapView.new(canvas: Frame, onPlace: ((Place) -> ())?): (Vector2, number) -> ()
	canvas.BackgroundColor3 = Color3.fromRGB(34, 39, 50)
	canvas.BorderSizePixel = 0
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
	local goal = badge("Goal", "★", UiStyle.Accent, 4, canvas)
	goal.TextColor3 = UiStyle.Panel
	local me = badge("Player", "↑", UiStyle.Text, 5, canvas)
	me.TextColor3 = UiStyle.Panel
	me.TextSize = 16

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

	local streetLines: { Line }, routeLines: { Line } = {}, {}
	local graph = MapView.graph
	for _, edge in graph.edges do
		table.insert(streetLines, line(graph.positions[edge.a], graph.positions[edge.b], if edge.road then 8 else 3, if edge.road then ROAD else PATH, streets))
	end
	local icons: { { position: Vector2, icon: TextButton } } = {}
	for _, place in MapView.data.places do
		local icon = badge(place.kind, STYLES[place.kind].letter, STYLES[place.kind].color, 1, places)
		if onPlace then
			icon.Active = true
			icon.Activated:Connect(function()
				onPlace(place)
			end)
		end
		table.insert(icons, { position = place.position, icon = icon })
	end

	local half = Vector2.zero
	-- Coupe le trait au bord : ClipsDescendants ne coupe pas les traits inclinés.
	local function drawLine(item: Line, center: Vector2, scale: number)
		local from, to = (item.a - center) * scale, (item.b - center) * scale
		local delta = to - from
		local first, last = 0, 1
		for _, axis in { { from.X, delta.X, half.X }, { from.Y, delta.Y, half.Y } } do
			local start, change, limit = axis[1], axis[2], axis[3] - item.width / 2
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

	-- Hors de la carte, le repère reste au bord, dans la bonne direction.
	local function pin(icon: TextButton, offset: Vector2)
		local shrink = math.min(1, (half.X - ICON_MARGIN) / math.max(math.abs(offset.X), 1), (half.Y - ICON_MARGIN) / math.max(math.abs(offset.Y), 1))
		icon.Position = UDim2.new(0.5, offset.X * shrink, 0.5, offset.Y * shrink)
	end

	local drawnVersion = -1
	return function(center: Vector2, scale: number)
		half = canvas.AbsoluteSize / 2
		if drawnVersion ~= Navigation.version then
			drawnVersion = Navigation.version
			routeLayer:ClearAllChildren()
			routeLines = {}
			for index = 1, #Navigation.route - 1 do
				table.insert(routeLines, line(Navigation.route[index], Navigation.route[index + 1], 4, UiStyle.Accent, routeLayer))
			end
		end
		for _, item in streetLines do
			drawLine(item, center, scale)
		end
		for _, item in routeLines do
			drawLine(item, center, scale)
		end
		for _, item in icons do
			local offset = (item.position - center) * scale
			item.icon.Visible = math.abs(offset.X) <= half.X - ICON_MARGIN and math.abs(offset.Y) <= half.Y - ICON_MARGIN
			item.icon.Position = UDim2.fromOffset(offset.X, offset.Y)
		end
		local character, position = Players.LocalPlayer.Character, Navigation.getPosition()
		if character and position then
			local look = character:GetPivot().LookVector
			me.Rotation = math.deg(math.atan2(look.X, -look.Z))
			pin(me, (position - center) * scale)
		end
		goal.Visible = Navigation.target ~= nil
		if Navigation.target then
			pin(goal, (Navigation.target - center) * scale)
		end
	end
end

return MapView
