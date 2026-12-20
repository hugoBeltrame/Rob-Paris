return function(t)
	local Domain = game.ServerScriptService.Gameplay.Domain
	local RateLimiter = require(Domain.RateLimiter)
	local SaveData = require(Domain.SaveData)
	local PlayerState = require(Domain.PlayerState)
	local expect = t.expect

	t.test("limite : rafale acceptée, excès refusé, puis réserve remplie", function()
		local time = 0
		local limiter, limit = RateLimiter.new(function() return time end), { perSecond = 2, burst = 3 }
		for _ = 1, 3 do expect.equal(limiter:allow("a", limit), true) end
		expect.equal(limiter:allow("a", limit), false)
		expect.equal(limiter:allow("b", limit), true) -- chaque demande a sa réserve
		time = 0.5
		expect.equal(limiter:allow("a", limit), true)
		expect.equal(limiter:allow("a", limit), false)
		time = 1000
		for _ = 1, 3 do expect.equal(limiter:allow("a", limit), true) end
		expect.equal(limiter:allow("a", limit), false)
	end)
	t.test("sauvegarde : les conversions s'enchaînent sans toucher l'original", function()
		local old = { version = 1, money = 5 }
		local steps = {
			[1] = function(d) d.cash = d.money d.money = nil return d end,
			[2] = function(d) d.bank = d.cash * 2 return d end,
		}
		local new = SaveData.read(old, 3, steps)
		expect.equal(new.version, 3)
		expect.equal(new.cash, 5)
		expect.equal(new.bank, 10)
		expect.equal(old.money, 5)
		expect.throws(function() SaveData.read(old, 3, { [1] = steps[1] }) end)
	end)
	t.test("sauvegarde : une valeur abîmée est refusée", function()
		for _, bad in {
			{ cash = -1 }, { cash = 0 / 0 }, { cash = math.huge }, { bank = "12" }, { xp = 1.5 }, { capacity = true },
			{ tutorialStep = {} }, { jailSeconds = -3 }, { owned = { kit = 1 } }, { flags = { "a" } }, { items = "a" }, { settings = 4 },
		} do
			bad.version = 1
			expect.throws(function() SaveData.read(bad) end)
		end
	end)
	t.test("chaque version a sa conversion", function()
		for version = 1, SaveData.VERSION - 1 do
			expect.equal(type(SaveData.Migrations[version]), "function")
		end
	end)
	t.test("un montant négatif ou non numérique ne change rien", function()
		local s = PlayerState.new({}, { capacity = 3, cash = 100 })
		for index, amount in { -5, 0, 1.5, 0 / 0, math.huge, "10" } do
			expect.equal(s:credit(amount, "c" .. index), false)
			expect.equal(s:debit(amount, "d" .. index), false)
			expect.equal(s:deposit(amount, "e" .. index), false)
			expect.equal(s:withdraw(amount, "f" .. index), false)
		end
		expect.equal(s:getCash(), 100)
		expect.equal(s:getBank(), 0)
	end)
end
