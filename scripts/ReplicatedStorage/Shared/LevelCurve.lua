--!strict
-- Convertit l'expérience totale en niveau. Logique pure, commune au serveur et au client.
local Config = require(script.Parent.Parent.Config.Levels)

local LevelCurve = {}

-- Renvoie le niveau, l'expérience acquise dans ce niveau et celle qu'il demande (0 au niveau maximal).
function LevelCurve.fromXp(xp: number): (number, number, number)
	local level, rest = 1, xp
	while level < Config.MaxLevel and rest >= level * Config.XpPerLevel do
		rest -= level * Config.XpPerLevel
		level += 1
	end
	if level == Config.MaxLevel then
		return level, 0, 0
	end
	return level, rest, level * Config.XpPerLevel
end

-- Multiplicateur de la largeur de la zone de réussite.
function LevelCurve.zoneScale(level: number): number
	return 1 + math.min((level - 1) * Config.ZoneBonusPerLevel, Config.ZoneBonusMax)
end

return LevelCurve
