return function(t)
	local Network = require(game.ServerScriptService.Gameplay.Domain.MetroNetwork)
	local expect = t.expect
	local function station(id, lines) return { id = id, name = id, lines = lines, arrivalSpawnId = "s" } end
	local stations = {
		a = station("a", { "2", "4" }), b = station("b", { "2" }),
		c = station("c", { "4", "6" }), d = station("d", { "6" }), e = station("e", { "9" }),
	}
	local function ids(from)
		local list = {}
		for _, destination in Network.destinations(stations, from) do
			table.insert(list, destination.station.id .. (destination.directLine or "-"))
		end
		return table.concat(list, " ")
	end
	t.test("propose les stations reliées, directes ou par correspondance", function()
		expect.equal(ids("a"), "b2 c4 d-")
		expect.equal(ids("d"), "a- b- c6")
	end)
	t.test("station isolée ou inconnue : aucune destination", function()
		expect.equal(ids("e"), "")
		expect.equal(ids("zzz"), "")
	end)
end
