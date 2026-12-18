return function(t)
	local Robbery = require(game.ServerScriptService.Gameplay.Domain.StoreRobbery)
	local RS = game.ReplicatedStorage
	local expect = t.expect
	local config = {
		PanicSeconds = 2, TrancheSeconds = 1, MaxTotal = 50, StopSeconds = 3, ShotMultiplier = 2, ShotBoostSeconds = 4,
		Reports = { { after = 4, kind = "a" }, { after = 10, kind = "b" } },
	}
	-- Avance par pas de 0,5 s ; renvoie les tranches et les délits.
	local function run(r, seconds, aiming)
		local tranches, crimes = 0, {}
		for _ = 1, seconds * 2 do
			local n, due = r:update(0.5, aiming)
			tranches += n
			for _, kind in due do table.insert(crimes, kind) end
		end
		return tranches, table.concat(crimes, ",")
	end

	t.test("visée : bonne direction, assez près", function()
		local front = Vector3.new(0, 0, -10)
		expect.equal(Robbery.isAimedAt(Vector3.new(0, -0.6, -0.8), front, 16, 20), true)
		expect.equal(Robbery.isAimedAt(Vector3.new(1, 0, 0), front, 16, 20), false)
		expect.equal(Robbery.isAimedAt(Vector3.new(0, 0, 1), front, 16, 20), false)
		expect.equal(Robbery.isAimedAt(Vector3.new(0, 0, -1), front * 2, 16, 20), false)
		expect.equal(Robbery.isAimedAt(Vector3.new(0, 1, 0), front, 16, 20), false)
	end)
	t.test("le caissier panique d'abord, puis donne par tranches", function()
		local r = Robbery.new(config)
		expect.equal((run(r, 1.5, true)), 0)
		expect.equal((run(r, 0.5, true)), 1)
		expect.equal((run(r, 3, true)), 3)
	end)
	t.test("sans viser : rien, puis arrêt ; l'argent reçu reste compté", function()
		local r = Robbery.new(config)
		run(r, 2, true)
		expect.equal(r:take(15), 15)
		expect.equal((run(r, 2, false)), 0)
		expect.equal(r.state, "active")
		run(r, 0.5, true)
		run(r, 3, false)
		expect.equal(r.state, "stopped")
		expect.equal(r.total, 15)
		expect.equal(r:take(15), 0)
		expect.equal((run(r, 5, true)), 0)
	end)
	t.test("un tir accélère la distribution, pendant un temps limité", function()
		local r = Robbery.new(config)
		run(r, 2, true)
		r:shoot()
		expect.equal((run(r, 4, true)), 8)
		expect.equal((run(r, 4, true)), 4)
	end)
	t.test("le plafond n'est jamais dépassé", function()
		local r = Robbery.new(config)
		expect.equal(r:take(40), 40)
		expect.equal(r:take(40), 10)
		expect.equal(r.state, "emptied")
		expect.equal(r:take(40), 0)
		expect.equal(r.total, 50)
	end)
	t.test("chaque signalement part une seule fois, selon la durée", function()
		local r = Robbery.new(config)
		local _, crimes = run(r, 20, true)
		expect.equal(crimes, "a,b")
	end)
	t.test("le caissier appelle la police à la fin s'il ne l'a pas fait", function()
		local r = Robbery.new(config)
		expect.equal(r:lastReport(), nil)
		r:stop()
		expect.equal(r:lastReport(), "a")
		expect.equal(r:lastReport(), nil)
	end)
	t.test("configuration : délits et article existent, un tir aggrave la recherche", function()
		local Stores, Crimes = require(RS.Config.Stores), require(RS.Config.Wanted).Crimes
		local last = 0
		for _, report in Stores.Reports do
			expect.equal(Crimes[report.kind] > last, true)
			last = Crimes[report.kind]
		end
		expect.equal(Crimes.shot > Crimes[Stores.Reports[1].kind], true)
		local found = false
		for _, product in require(RS.Config.Shop) do
			found = found or product.id == Stores.RequiredItem
		end
		expect.equal(found, true)
	end)
end
