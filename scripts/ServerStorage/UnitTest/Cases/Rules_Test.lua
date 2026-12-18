return function(t)
	local Domain = game.ServerScriptService.Gameplay.Domain
	local rules = require(Domain.InteractionRules)
	local roll = require(Domain.LootRoller)
	local Validator = require(Domain.MarkerValidator)
	local expect = t.expect

	local function allowed(changes)
		local context = { alive = true, playerBusy = false, targetBusy = false, distance = 5, maxDistance = 10 }
		for key, value in changes do
			context[key] = value
		end
		return rules(context) == nil
	end
	t.test("interaction permise à la distance limite", function()
		expect.equal(allowed({}), true)
		expect.equal(allowed({ distance = 10 }), true)
	end)
	t.test("interaction refusée si mort, occupé, loin ou cible prise", function()
		expect.equal(allowed({ alive = false }), false)
		expect.equal(allowed({ playerBusy = true }), false)
		expect.equal(allowed({ targetBusy = true }), false)
		expect.equal(allowed({ distance = 10.1 }), false)
		expect.equal(allowed({ distance = 0 / 0 }), false)
	end)
	t.test("le tirage respecte les poids", function()
		local entries = { { itemId = "a", weight = 3 }, { itemId = "b", weight = 1 } }
		expect.equal(roll(entries, 0), "a")
		expect.equal(roll(entries, 0.74), "a")
		expect.equal(roll(entries, 0.75), "b")
		expect.equal(roll(entries, 0.999), "b")
		expect.throws(function() roll({}, 0) end)
	end)
	t.test("chaque table de butin ne contient que des objets connus", function()
		local Items = require(game.ReplicatedStorage.Config.Items)
		for name, entries in require(game.ReplicatedStorage.Config.LootTables) do
			for _, entry in entries do
				if not Items[entry.itemId] then error(`{name} : {entry.itemId}`) end
			end
		end
	end)

	t.test("passants automatiques seulement dans les réseaux sans passant", function()
		local plan = require(Domain.PasserbyPlanner)
		local nodes = { a1 = { links = { "a2" } }, a2 = { links = { "a1" } }, b1 = { links = { "b2" } }, b2 = { links = { "b1", "b3" } }, b3 = { links = { "b2" } } }
		expect.equal(table.concat(plan(nodes, { "a2" }, 2), ","), "b1,b3")
		expect.equal(#plan(nodes, { "a1", "b3" }, 2), 0)
		expect.equal(#plan(nodes, {}, 1), 5)
	end)

	local function district(id) return { tag = "District", path = "D", attributes = { Id = id, DisplayName = "D", RecommendedLevel = 1 } } end
	local function interaction(id, districtId) return { tag = "Interaction", path = "I", attributes = { Id = id, Type = "atm", DistrictId = districtId } } end
	t.test("une carte correcte ne donne aucune erreur", function()
		expect.equal(#Validator.validate({ district("d"), interaction("i", "d") }), 0)
	end)
	t.test("signale Id en double, référence cassée et Id manquant", function()
		expect.equal(#Validator.validate({ district("d"), interaction("i", "d"), interaction("i", "d") }), 1)
		expect.equal(#Validator.validate({ interaction("i", "nope") }), 1)
		expect.equal(#Validator.validate({ district("d"), interaction(nil, "d") }), 1)
	end)
end
