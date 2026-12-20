return function(t)
	local Equipment = require(game.ServerScriptService.Gameplay.Domain.Equipment)
	local PlayerState = require(game.ServerScriptService.Gameplay.Domain.PlayerState)
	local Shop = require(game.ReplicatedStorage.Config.Shop)
	local expect = t.expect
	local function widthWith(...)
		local owned = {}
		for _, id in { ... } do owned[id] = true end
		return Equipment.lockWidth(Shop, function(id) return owned[id] == true end)
	end

	t.test("crochetage : aucun outil, outil simple, meilleur outil", function()
		expect.equal(widthWith("satchel_medium"), nil)
		expect.equal(widthWith("lockpick_kit"), 1)
		expect.equal(widthWith("lockpick_kit_pro") > 1, true)
		expect.equal(widthWith("lockpick_kit", "lockpick_kit_pro"), widthWith("lockpick_kit_pro"))
	end)
	t.test("une sacoche plus petite ne s'achète pas et ne coûte rien", function()
		local p = PlayerState.new({}, { capacity = 6, cash = 1000 })
		expect.equal((p:buy({ id = "large", price = 600, capacity = 16 }, "a")), true)
		local ok, reason = p:buy({ id = "medium", price = 250, capacity = 10 }, "b")
		expect.equal(ok, false)
		expect.equal(reason, "no_gain")
		expect.equal(p:getCash(), 400)
	end)
	t.test("butin : objets connus, maison plus rentable que n'importe quel passant", function()
		local Items, Tables = require(game.ReplicatedStorage.Config.Items), require(game.ReplicatedStorage.Config.LootTables)
		local average = {}
		for id, entries in Tables do
			local total, weight = 0, 0
			for _, entry in entries do
				total += Items[entry.itemId].value * entry.weight
				weight += entry.weight
			end
			average[id] = total / weight
		end
		for _, profile in require(game.ReplicatedStorage.Config.Npcs) do
			expect.equal(average.lch_house_modest > average[profile.lootTable], true)
		end
	end)
	t.test("boutique : identifiants uniques, sacoches de plus en plus chères", function()
		local seen, capacity, price = {}, 0, 0
		for _, product in Shop do
			expect.equal(seen[product.id], nil)
			seen[product.id] = true
			if product.capacity then
				expect.equal(product.capacity > capacity and product.price > price, true)
				capacity, price = product.capacity, product.price
			end
		end
	end)
end
