--!strict
-- Police, arrestation et détention. Toutes les valeurs sont provisoires (questions 15 et 16).
return {
	-- Patrouilles
	PatrolCount = 2,
	MaxOfficers = 8,
	Responders = { 1, 2, 3, 4 }, -- agents envoyés, par niveau de recherche
	ResponseDelaySeconds = 4,
	ReinforcementMinDistance = 120, -- studs : jamais d'apparition près d'un joueur
	ActiveDistance = 400, -- au-delà de tout joueur, la patrouille est en pause
	DespawnDistance = 150, -- un renfort sans mission disparaît si personne n'est plus près
	-- Contrôles aux portiques du métro
	ControlChance = 0.5, -- par station et par période
	ControlPeriodSeconds = 60,
	ControlMinDistance = 60, -- un contrôleur n'apparaît ni ne part sous les yeux d'un joueur
	ControlOffset = 8, -- studs entre le portique et le contrôleur
	WitnessDistance = 45, -- un policier plus proche, sans mur entre les deux, voit la fraude
	-- Perception
	View = { viewDistance = 70, viewAngle = 130, closeDistance = 8, noticeSeconds = 1 },
	LowLevelViewFactor = 0.5, -- au niveau Faible, la police ne te reconnaît que de près
	SearchSeconds = 10,
	GiveUpSeconds = 20, -- destination impossible à atteindre
	-- Vitesses (joueur : 16)
	PatrolSpeed = 8,
	InvestigateSpeed = 14,
	ChaseSpeed = 17,
	-- Arrestation
	ArrestDistance = 5,
	ArrestSeconds = 1.2,
	CashLossShare = 0.3, -- part de l'argent liquide perdue ; le butin est saisi, le matériel gardé
	JailSeconds = 30,
}
