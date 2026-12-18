--!strict
-- Décide si une interaction est permise. Renvoie nil si oui, sinon le message pour le joueur.
export type Context = {
	alive: boolean,
	playerBusy: boolean,
	targetBusy: boolean,
	distance: number,
	maxDistance: number,
}

return function(context: Context): string?
	if not context.alive then
		return "Impossible pour le moment."
	elseif context.playerBusy then
		return "Tu es déjà occupé."
	elseif not (context.distance <= context.maxDistance) then
		return "Tu es trop loin."
	elseif context.targetBusy then
		return "Déjà utilisé par quelqu'un."
	end
	return nil
end
