--!strict
-- Niveau de détail d'un personnage selon sa distance au joueur le plus proche. Logique pure.
export type Level = "near" | "mid" | "far"
type Config = { NearDistance: number, FarDistance: number }

return function(distance: number, config: Config): Level
	if distance <= config.NearDistance then
		return "near"
	end
	return if distance <= config.FarDistance then "mid" else "far"
end
