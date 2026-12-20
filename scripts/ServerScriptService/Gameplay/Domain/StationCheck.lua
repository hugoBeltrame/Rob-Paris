--!strict
-- Décide si un policier contrôle le joueur au portique. Logique pure.
type Config = { CheckChance: number, CheckCooldownSeconds: number }
export type Context = { hasGuard: boolean, wanted: boolean, now: number, lastCheck: number?, roll: number }

return function(context: Context, config: Config): boolean
	if not context.hasGuard or context.wanted then
		return false -- un joueur recherché est poursuivi, pas contrôlé
	elseif context.lastCheck and context.now - context.lastCheck < config.CheckCooldownSeconds then
		return false
	end
	return context.roll < config.CheckChance
end
