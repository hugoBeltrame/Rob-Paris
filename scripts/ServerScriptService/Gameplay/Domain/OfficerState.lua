--!strict
-- Passage d'un état à l'autre pour un policier. Logique pure.
export type State = "patrol" | "investigate" | "chase" | "search"
type Context = {
	visible: boolean, -- voit un joueur recherché
	wanted: boolean, -- la cible est toujours recherchée
	arrived: boolean, -- a atteint le dernier endroit connu, ou a renoncé
	searchDone: boolean,
}

return function(state: State, context: Context): State
	if context.visible then
		return "chase"
	elseif state == "patrol" or not context.wanted then
		return "patrol"
	elseif state == "search" then
		return if context.searchDone then "patrol" else "search"
	end
	return if context.arrived then "search" else state
end
