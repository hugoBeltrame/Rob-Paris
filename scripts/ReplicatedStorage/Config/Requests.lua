--!strict
-- Nombre de demandes acceptées par joueur. Bien au-dessus d'un jeu normal : au-delà, la demande est ignorée.
return {
	Trade = { perSecond = 5, burst = 10 },
	DiscardItem = { perSecond = 5, burst = 20 },
	SaveSettings = { perSecond = 2, burst = 10 },
	GetState = { perSecond = 5, burst = 20 },
	GetMap = { perSecond = 0.5, burst = 5 },
	Minigame = { perSecond = 10, burst = 20 },
	Weapon = { perSecond = 20, burst = 40 },
}
