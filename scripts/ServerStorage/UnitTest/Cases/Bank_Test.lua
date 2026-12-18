return function(t)
	local PlayerState = require(game.ServerScriptService.Gameplay.Domain.PlayerState)
	local expect = t.expect
	local function player(cash) return PlayerState.new({}, { capacity = 3, cash = cash }) end
	local function balances(state) return `{state:getCash()}/{state:getBank()}` end

	t.test("dépôt et retrait conservent le total", function()
		local state = player(100)
		expect.equal(state:deposit(70, "a"), true)
		expect.equal(balances(state), "30/70")
		expect.equal(state:withdraw(20, "b"), true)
		expect.equal(balances(state), "50/50")
	end)
	t.test("refuse négatif, zéro, décimal, infini, trop élevé et doublon", function()
		local state = player(100)
		state:deposit(50, "a")
		for index, amount in { -10, 0, 1.5, 0 / 0, math.huge, 51 } do
			expect.equal(state:deposit(amount, "d" .. index), false)
			expect.equal(state:withdraw(amount, "w" .. index), false)
		end
		expect.equal(state:deposit(10, "a"), false)
		expect.equal(state:withdraw(10, "a"), false)
		expect.equal(balances(state), "50/50")
	end)
	t.test("la banque résiste à l'arrestation et à la sauvegarde", function()
		local state = player(100)
		state:deposit(60, "a")
		state:arrest(1, 30, "b")
		local again = player(0)
		again:restore(state:export())
		expect.equal(balances(again), "0/60")
	end)
end
