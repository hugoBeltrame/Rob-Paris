--!strict
-- Trajet à pied sur le réseau de rues et de trottoirs. Logique pure, en plan (X, Z).
export type Node = { id: string, position: Vector2, links: { string }, road: string? }
type Edge = { a: number, b: number, road: boolean }
export type Graph = { positions: { Vector2 }, names: { string | false }, edges: { Edge }, neighbors: { { number } } }

local CONNECT_DISTANCE = 80 -- trottoir relié à la rue la plus proche
local ATTACH_DISTANCE = 200 -- au-delà du réseau : ligne droite
local DIRECT_DISTANCE = 25

local RouteGraph = {}

local function project(p: Vector2, a: Vector2, b: Vector2): (Vector2, number)
	local ab = b - a
	local lengthSquared = ab:Dot(ab)
	local t = if lengthSquared == 0 then 0 else math.clamp((p - a):Dot(ab) / lengthSquared, 0, 1)
	return a + ab * t, t
end

local function nearestEdge(graph: Graph, p: Vector2, roadOnly: boolean): (Edge?, Vector2, number)
	local best: Edge?, bestPoint, bestDistance = nil, p, math.huge
	for _, edge in graph.edges do
		if edge.road or not roadOnly then
			local point = project(p, graph.positions[edge.a], graph.positions[edge.b])
			local distance = (point - p).Magnitude
			if distance < bestDistance then
				best, bestPoint, bestDistance = edge, point, distance
			end
		end
	end
	return best, bestPoint, bestDistance
end

function RouteGraph.build(nodes: { Node }): Graph
	local graph: Graph = { positions = {}, names = {}, edges = {}, neighbors = {} }
	local indexOf: { [string]: number } = {}
	for index, node in nodes do
		indexOf[node.id] = index
		graph.positions[index] = node.position
		graph.names[index] = node.road or false
	end
	local known: { [string]: boolean } = {}
	for a, node in nodes do
		for _, link in node.links do
			local b = indexOf[link]
			local key = if b then `{math.min(a, b)}-{math.max(a, b)}` else ""
			if b and b ~= a and not known[key] then
				known[key] = true
				table.insert(graph.edges, { a = a, b = b, road = node.road ~= nil and nodes[b].road ~= nil })
			end
		end
	end

	-- Relier chaque nœud piéton à la rue voisine, en coupant la rue à cet endroit.
	for index, node in nodes do
		if not node.road then
			local edge, point, distance = nearestEdge(graph, node.position, true)
			if edge and distance <= CONNECT_DISTANCE then
				local joint = #graph.positions + 1
				graph.positions[joint] = point
				graph.names[joint] = graph.names[edge.a]
				table.insert(graph.edges, { a = joint, b = edge.b, road = true })
				table.insert(graph.edges, { a = index, b = joint, road = false })
				edge.b = joint
			end
		end
	end

	for index in graph.positions do
		graph.neighbors[index] = {}
	end
	for _, edge in graph.edges do
		table.insert(graph.neighbors[edge.a], edge.b)
		table.insert(graph.neighbors[edge.b], edge.a)
	end
	return graph
end

-- Renvoie le trajet, départ et arrivée compris. Ligne droite si aucun chemin n'est connu.
function RouteGraph.route(graph: Graph, from: Vector2, to: Vector2): { Vector2 }
	local direct = { from, to }
	if (to - from).Magnitude < DIRECT_DISTANCE then
		return direct
	end
	local startEdge, startPoint, startDistance = nearestEdge(graph, from, false)
	local endEdge, endPoint, endDistance = nearestEdge(graph, to, false)
	if not startEdge or not endEdge or startDistance > ATTACH_DISTANCE or endDistance > ATTACH_DISTANCE then
		return direct
	elseif startEdge == endEdge then
		return { from, startPoint, endPoint, to }
	end

	local positions = graph.positions
	local cost: { [number]: number }, previous: { [number]: number }, done: { [number]: boolean } = {}, {}, {}
	for _, index in { startEdge.a, startEdge.b } do
		cost[index] = (positions[index] - startPoint).Magnitude
	end
	while true do
		local current: number?, currentCost = nil, math.huge
		for index, value in cost do
			if not done[index] and value < currentCost then
				current, currentCost = index, value
			end
		end
		if not current then
			break
		end
		done[current] = true
		for _, neighbor in graph.neighbors[current] do
			local value = currentCost + (positions[neighbor] - positions[current]).Magnitude
			if value < (cost[neighbor] or math.huge) then
				cost[neighbor] = value
				previous[neighbor] = current
			end
		end
	end

	local last: number?, lastCost = nil, math.huge
	for _, index in { endEdge.a, endEdge.b } do
		local value = (cost[index] or math.huge) + (positions[index] - endPoint).Magnitude
		if value < lastCost then
			last, lastCost = index, value
		end
	end
	if not last then
		return direct
	end
	local points = { to, endPoint }
	while last do
		table.insert(points, positions[last])
		last = previous[last]
	end
	table.insert(points, startPoint)
	table.insert(points, from)
	local route = {}
	for index = #points, 1, -1 do
		table.insert(route, points[index])
	end
	return route
end

-- Nom de la rue la plus proche et distance au réseau.
function RouteGraph.locate(graph: Graph, p: Vector2): (string?, number)
	local _, _, distance = nearestEdge(graph, p, false)
	local edge, _, roadDistance = nearestEdge(graph, p, true)
	if not edge or roadDistance > 90 then
		return nil, distance
	end
	local near, far = edge.a, edge.b
	if (graph.positions[far] - p).Magnitude < (graph.positions[near] - p).Magnitude then
		near, far = far, near
	end
	return graph.names[near] or graph.names[far] or nil, distance
end

return RouteGraph
