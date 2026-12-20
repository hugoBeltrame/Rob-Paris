return function(t)
	local Domain = game.ServerScriptService.Gameplay.Domain
	local Tutorial = require(game.ReplicatedStorage.Config.Tutorial)
	local Progress, Objective = require(Domain.TutorialProgress), require(Domain.TutorialObjective)
	local expect = t.expect
	local Steps = Tutorial.Steps
	local function indexOf(id) for index, step in Steps do if step.id == id then return index end end end
	local function after(id, event, inBuilding, ownsKit)
		local index = Progress(Steps, indexOf(id), { cash = 0, kitPrice = 120, ownsKit = ownsKit == true }, event, inBuilding)
		return if Steps[index] then Steps[index].id else "fin"
	end
	local function target(id, cash, lootValue, full, jailed)
		return Objective(Steps[indexOf(id)], Steps[indexOf("earn")], Tutorial, { cash = cash, kitPrice = 120, lootValue = lootValue, satchelFull = full == true, jailed = jailed == true }).target
	end

	t.test("porte déjà ouverte par un autre joueur : fouiller suffit", function()
		expect.equal(after("open", "DoorUnlocked", true, true), "loot")
		expect.equal(after("open", "LootCollected", true, true), "resell")
		expect.equal(after("open", "LootCollected", false, true), "open")
		expect.equal(after("loot", "SaleCompleted", false, true), "loot")
	end)
	t.test("butin saisi : l'objectif renvoie voler", function()
		expect.equal(target("sell", 0, 20), "fence")
		expect.equal(target("sell", 0, 0), "pickpocket")
		expect.equal(target("resell", 50, 0), "pickpocket")
	end)
	t.test("sacoche pleine dans la maison : vendre d'abord", function()
		expect.equal(target("loot", 0, 60, false), "loot_container")
		expect.equal(target("loot", 0, 60, true), "fence")
	end)
	t.test("en prison : aucune flèche, quelle que soit l'étape", function()
		for _, step in Steps do
			expect.equal(target(step.id, 0, 0, false, true), "none")
		end
	end)
	t.test("étape des gains : vendre dès que le butin suffit ou que la sacoche est pleine", function()
		expect.equal(target("earn", 0, 0), "pickpocket")
		expect.equal(target("earn", 40, 45), "pickpocket")
		expect.equal(target("earn", 40, 80), "fence")
		expect.equal(target("earn", 0, 60, true), "fence")
	end)
	t.test("argent perdu avant l'achat du kit : retour aux gains", function()
		expect.equal(target("buy", 130, 0), "vendor")
		expect.equal(target("buy", 84, 0), "pickpocket")
	end)
end
