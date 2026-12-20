--!strict
-- Position du curseur des mini-jeux, entre 0 et 1. Utilisé par le client pour
-- l'affichage et par le serveur pour juger l'appui : les deux doivent rester identiques.
export type Zone = { start: number, width: number }

local TimingGame = {}

function TimingGame.position(kind: string, speed: number, elapsed: number): number
	local turns = elapsed * speed
	if kind == "circle" then
		return turns % 1
	end
	local phase = turns % 2 -- aller puis retour
	return if phase <= 1 then phase else 2 - phase
end

function TimingGame.isInside(zone: Zone, position: number): boolean
	return position >= zone.start and position <= zone.start + zone.width
end

return TimingGame
