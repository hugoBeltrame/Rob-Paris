--!strict
-- Fréquence de calcul des personnages selon la distance au joueur le plus proche (studs, secondes).
return {
	NearDistance = 80,
	FarDistance = 250, -- au-delà : simulation simplifiée, sans physique ni animation
	NearTick = 0.1,
	MidTick = 0.35,
	FarTick = 1,
}
