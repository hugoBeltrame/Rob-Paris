--!strict
-- Catalogue des objets. Valeurs en euros fictifs, provisoires (à équilibrer).
-- size = place occupée dans la sacoche.
export type Item = { name: string, category: string, value: number, size: number }

local Items: { [string]: Item } = {
	wallet = { name = "Portefeuille", category = "stolen", value = 20, size = 1 },
	phone = { name = "Téléphone", category = "stolen", value = 45, size = 1 },
	watch = { name = "Montre", category = "stolen", value = 60, size = 1 },
	jewel = { name = "Bijou", category = "stolen", value = 90, size = 1 },
	ornament = { name = "Objet décoratif", category = "stolen", value = 35, size = 2 },
	small_electronics = { name = "Petit appareil", category = "stolen", value = 70, size = 2 },
	laptop = { name = "Ordinateur portable", category = "stolen", value = 140, size = 2 },
	antique = { name = "Objet de collection", category = "stolen", value = 120, size = 2 },
}

return Items
