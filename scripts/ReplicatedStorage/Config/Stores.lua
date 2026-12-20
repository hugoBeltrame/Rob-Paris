--!strict
-- Braquage fictif des supérettes. Valeurs provisoires, à équilibrer.
-- Viser le caissier : il panique, puis donne l'argent par tranches tant qu'il est visé.
return {
	RequiredItem = "fake_pistol",
	-- Visée
	AimDistance = 16, -- studs
	AimAngle = 20, -- degrés, de chaque côté du caissier
	PanicSeconds = 2, -- avant la première tranche
	TrancheSeconds = 1.5,
	TrancheAmount = NumberRange.new(12, 20), -- argent liquide, gardé même si le joueur s'enfuit
	MaxTotal = 260, -- plafond par braquage
	StopSeconds = 3, -- sans viser, le braquage s'arrête
	-- Tir d'intimidation, à blanc : il accélère la distribution, mais attire la police.
	ShotCooldown = 1.5,
	ShotMultiplier = 2,
	ShotBoostSeconds = 5,
	-- Plus le braquage dure, plus la recherche monte (types de délit de Config.Wanted ; un tir : « shot »).
	Reports = {
		{ after = 4, kind = "robbery" },
		{ after = 15, kind = "robbery_long" },
	},
	CooldownSeconds = 300, -- caisse entamée, pour tous les joueurs
	FailedCooldownSeconds = 60, -- rien n'a été donné
	CalmSeconds = 20, -- le caissier garde les mains levées après le départ
}
