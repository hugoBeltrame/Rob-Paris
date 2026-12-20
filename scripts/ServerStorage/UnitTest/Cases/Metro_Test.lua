return function(t)
	local Network = require(game.ServerScriptService.Gameplay.Domain.MetroNetwork)
	local Config = require(game.ReplicatedStorage.Config.MetroLines)
	local expect = t.expect
	local function route(from, to)
		local legs = Network.route(Config.Lines, "metro_" .. from, "metro_" .. to)
		if not legs then return "aucun" end
		local list = {}
		for _, leg in legs do table.insert(list, leg.line .. ">" .. string.sub(leg.to, 7)) end
		return table.concat(list, " ")
	end
	t.test("chaque ligne ne cite que des stations connues, une seule fois", function()
		local used = {}
		for _, line in Config.Lines do
			local seen = {}
			for _, id in line.stations do
				expect.equal(Config.Stations[id] ~= nil, true)
				expect.equal(seen[id], nil)
				seen[id], used[id] = true, true
			end
		end
		for id in Config.Stations do expect.equal(used[id], true) end
	end)
	t.test("trajet direct", function()
		expect.equal(route("barbes_rochechouart", "la_chapelle"), "2>la_chapelle")
		expect.equal(route("denfert", "barbes_rochechouart"), "4>barbes_rochechouart")
	end)
	t.test("moins de changements, puis moins de stations", function()
		expect.equal(route("abbesses", "blanche"), "12>pigalle 2>blanche")
		expect.equal(route("etoile", "denfert"), "6>denfert")
		expect.equal(route("chatelet", "republique"), "1>bastille 8>republique")
	end)
	t.test("toutes les stations sont reliées", function()
		for id in Config.Stations do
			if id ~= "metro_la_chapelle" then
				expect.equal(Network.route(Config.Lines, "metro_la_chapelle", id) ~= nil, true)
			end
		end
	end)
	t.test("aucun trajet vers la même station ou une station inconnue", function()
		expect.equal(route("concorde", "concorde"), "aucun")
		expect.equal(route("concorde", "zzz"), "aucun")
		expect.equal(route("zzz", "concorde"), "aucun")
	end)
	t.test("correspondances d'une station", function()
		expect.equal(table.concat(Network.linesAt(Config.Lines, "metro_concorde"), ","), "1,8,12")
	end)
end
