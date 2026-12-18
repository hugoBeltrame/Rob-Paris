--!strict
-- Articles de la boutique. Prix provisoires. capacity : nouvelle taille de sacoche. minLevel : niveau demandé.
export type Product = { id: string, name: string, description: string, price: number, capacity: number?, minLevel: number? }

return {
	{ id = "lockpick_kit", name = "Kit de crochetage", description = "Ouvre les serrures simples.", price = 120 },
	{ id = "satchel_medium", name = "Sacoche moyenne", description = "10 places au lieu de 6.", price = 250, capacity = 10 },
	{ id = "fake_pistol", name = "Pistolet factice", description = "Fait peur aux caissiers. Tire à blanc.", price = 300, minLevel = 3 },
} :: { Product }
