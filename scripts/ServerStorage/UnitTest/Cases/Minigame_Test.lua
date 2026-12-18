return function(t)
	local Session = require(game.ServerScriptService.Gameplay.Domain.MinigameSession)
	local TimingGame = require(game.ReplicatedStorage.Shared.TimingGame)
	local expect = t.expect
	local function make(changes)
		local options = { kind = "circle", speed = 1, zones = { { start = 0.4, width = 0.2 } }, maxMisses = 0, guaranteed = false }
		for key, value in changes or {} do options[key] = value end
		return Session.new(options)
	end
	t.test("un appui dans la zone gagne, hors zone perd", function()
		expect.equal(make():press(0.5), "won")
		expect.equal(make():press(0.9), "lost")
		expect.equal(make():press(1.5), "won")
	end)
	t.test("la réussite garantie gagne même hors zone", function()
		expect.equal(make({ guaranteed = true }):press(0.9), "won")
	end)
	t.test("la barre fait un aller-retour", function()
		expect.equal(TimingGame.position("bar", 1, 0.25), 0.25)
		expect.equal(TimingGame.position("bar", 1, 1.75), 0.25)
	end)
	t.test("il faut valider tous les crans", function()
		local zone = { start = 0.4, width = 0.2 }
		local s = make({ zones = { zone, zone }, maxMisses = 1 })
		expect.equal(s:press(0.5), "hit")
		expect.equal(s:press(0.9), "miss")
		expect.equal(s:press(1.5), "won")
	end)
	t.test("perd après trop d'erreurs, puis ignore les appuis", function()
		local s = make({ maxMisses = 1 })
		expect.equal(s:press(0.1), "miss")
		expect.equal(s:press(0.9), "lost")
		expect.equal(s:press(1.5), "ignored")
	end)
	t.test("ignore un double appui et un temps invalide", function()
		local s = make({ maxMisses = 2 })
		s:press(0.1)
		expect.equal(s:press(0.15), "ignored")
		expect.equal(s:press(0 / 0), "ignored")
		expect.equal(s.misses, 1)
	end)
	t.test("les zones restent dans le parcours", function()
		for _, roll in { 0, 0.5, 0.999 } do
			for _, zone in Session.makeZones(4, 0.2, function() return roll end) do
				expect.equal(zone.start >= 0.2 and zone.start + zone.width <= 1, true)
			end
		end
	end)
end
