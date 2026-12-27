--!strict
-- Panel admin : qui peut l'ouvrir, et où il téléporte.
-- Ajouter un lieu : une ligne dans Places. position = le sol ; lookAt = ce que le joueur regarde en arrivant.
export type Place = { id: string, name: string, position: Vector3, lookAt: Vector3 }

return {
	UserIds = {
		1132115506, -- Colin
	} :: { number },
	Key = Enum.KeyCode.K,
	CooldownSeconds = 1,
	StreamTimeoutSeconds = 8,
	Start = "start", -- point de départ normal du jeu
	Places = {
		{ id = "eiffel", name = "Tour Eiffel", position = Vector3.new(-2300, 0.4, 664), lookAt = Vector3.new(-2785, 0.4, 179) },
		{ id = "trocadero", name = "Trocadéro", position = Vector3.new(-4440, 85.9, -1530), lookAt = Vector3.new(-2785, 85.9, 179) },
		{ id = "louvre", name = "Louvre", position = Vector3.new(1600, 0.2, 32), lookAt = Vector3.new(1897, 0.2, 32) },
	} :: { Place },
}
