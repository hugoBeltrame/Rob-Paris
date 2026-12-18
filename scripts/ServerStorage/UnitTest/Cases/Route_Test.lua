return function(t)
	local RouteGraph = require(game.ReplicatedStorage.Shared.RouteGraph)
	local expect = t.expect
	-- Une rue en L (a-b-c), un trottoir p relié à la rue a-b, une rue isolée x-y.
	local graph = RouteGraph.build({
		{ id = "a", position = Vector2.new(0, 0), links = { "b" }, road = "Rue A" },
		{ id = "b", position = Vector2.new(400, 0), links = { "a", "c" }, road = "Rue A" },
		{ id = "c", position = Vector2.new(400, 400), links = { "b", "inconnu" }, road = "Rue C" },
		{ id = "p", position = Vector2.new(200, 50), links = { "q" } },
		{ id = "q", position = Vector2.new(200, 300), links = { "p" } },
		{ id = "x", position = Vector2.new(5000, 0), links = { "y" }, road = "Rue X" },
		{ id = "y", position = Vector2.new(5400, 0), links = { "x" }, road = "Rue X" },
	})
	local function length(route)
		local total = 0
		for i = 1, #route - 1 do total += (route[i + 1] - route[i]).Magnitude end
		return math.round(total)
	end

	t.test("le trajet suit les rues", function()
		expect.equal(length(RouteGraph.route(graph, Vector2.new(0, 0), Vector2.new(400, 400))), 800)
	end)
	t.test("passe de la rue au trottoir", function()
		expect.equal(length(RouteGraph.route(graph, Vector2.new(0, 0), Vector2.new(200, 300))), 500)
	end)
	t.test("ligne droite si aucun chemin, trop loin ou tout près", function()
		expect.equal(#RouteGraph.route(graph, Vector2.new(0, 0), Vector2.new(5400, 0)), 2)
		expect.equal(#RouteGraph.route(graph, Vector2.new(0, 0), Vector2.new(0, 2000)), 2)
		expect.equal(#RouteGraph.route(graph, Vector2.new(0, 0), Vector2.new(10, 0)), 2)
		expect.equal(#RouteGraph.route(RouteGraph.build({}), Vector2.new(0, 0), Vector2.new(400, 0)), 2)
	end)
	t.test("nom de la rue proche", function()
		expect.equal((RouteGraph.locate(graph, Vector2.new(390, 380))), "Rue C")
		expect.equal((RouteGraph.locate(graph, Vector2.new(1500, 1500))), nil)
	end)
end
