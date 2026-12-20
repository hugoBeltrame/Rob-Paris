return function(t)
	local Domain = game.ServerScriptService.Gameplay.Domain
	local PlayerState = require(Domain.PlayerState)
	local SessionStore = require(Domain.SessionStore)
	local advance = require(Domain.TutorialProgress)
	local Steps = require(game.ReplicatedStorage.Config.Tutorial).Steps
	local expect = t.expect
	local items = { a = { name = "A", category = "stolen", value = 10, size = 1 } }
	local function make() return PlayerState.new(items, { capacity = 3, cash = 0 }) end
	local function fakeStore()
		local data = {}
		return { UpdateAsync = function(_, key, transform)
			local new = transform(data[key])
			if new ~= nil then data[key] = new end
		end }
	end

	t.test("une partie sauvegardée est restaurée à l'identique", function()
		local s = make()
		s:credit(80, "c")
		s:addItem("a", "i")
		s:buy({ id = "kit", price = 30, capacity = 5 }, "b")
		s:setFlag("f")
		s:setTutorialStep(4)
		local r = make()
		r:restore(s:export())
		expect.equal(r:getCash(), 50)
		expect.equal(r:snapshot().capacity, 5)
		expect.equal(#r:snapshot().items, 1)
		expect.equal(r:owns("kit"), true)
		expect.equal(r:hasFlag("f"), true)
		expect.equal(r:getTutorialStep(), 4)
	end)
	t.test("les données manquantes prennent leur défaut, un objet inconnu est ignoré", function()
		local r = make()
		r:restore({ version = 1, items = { "a", "supprimé" } })
		expect.equal(r:getCash(), 0)
		expect.equal(r:getTutorialStep(), 1)
		expect.equal(#r:snapshot().items, 1)
	end)
	t.test("refuse une sauvegarde plus récente ou illisible", function()
		expect.throws(function() make():restore({ version = 999 }) end)
		expect.throws(function() make():restore("x") end)
	end)
	t.test("un second serveur attend que le premier libère la partie", function()
		local store, time = fakeStore(), 0
		local now = function() return time end
		local one, two = SessionStore.new(store, "1", now), SessionStore.new(store, "2", now)
		expect.equal(one:load("k", 1), "ok")
		expect.equal(two:load("k", 1), "locked")
		expect.equal(one:save("k", 1, { cash = 5 }, true), true)
		local status, data = two:load("k", 1)
		expect.equal(status, "ok")
		expect.equal(data.cash, 5)
	end)
	t.test("un verrou abandonné expire et l'ancien serveur n'écrase plus rien", function()
		local store, time = fakeStore(), 0
		local now = function() return time end
		local one, two = SessionStore.new(store, "1", now), SessionStore.new(store, "2", now)
		one:load("k", 1)
		time = 1000
		expect.equal(two:load("k", 1), "ok")
		expect.equal(one:save("k", 1, {}, true), false)
	end)

	local function status(cash, kit) return { cash = cash, kitPrice = 120, ownsKit = kit or false } end
	t.test("le tutoriel avance dans l'ordre jusqu'à la fin", function()
		local step = advance(Steps, 1, status(0), "TheftSucceeded")
		expect.equal(step, 2)
		step = advance(Steps, step, status(20), "SaleCompleted")
		expect.equal(step, 3)
		step = advance(Steps, step, status(120))
		expect.equal(step, 4)
		step = advance(Steps, step, status(0, true))
		expect.equal(step, 5)
		step = advance(Steps, step, status(0, true), "DoorUnlocked", true)
		step = advance(Steps, step, status(0, true), "LootCollected", true)
		expect.equal(step, 7)
		expect.equal(advance(Steps, step, status(50, true), "SaleCompleted"), 8)
	end)
	t.test("un mauvais événement ne fait pas avancer", function()
		expect.equal(advance(Steps, 1, status(0), "SaleCompleted"), 1)
		expect.equal(advance(Steps, 6, status(0, true), "LootCollected", false), 6)
		expect.equal(advance(Steps, 8, status(0, true), "SaleCompleted"), 8)
	end)
	t.test("saute les étapes déjà remplies", function()
		expect.equal(advance(Steps, 2, status(500), "SaleCompleted"), 4)
		expect.equal(advance(Steps, 2, status(0, true), "SaleCompleted"), 5)
	end)
end
