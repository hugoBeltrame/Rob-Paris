--!strict
-- Articles de la boutique. Prix provisoires. capacity : nouvelle taille de sacoche. minLevel : niveau demandé.
-- lockWidth : outil de crochetage ; largeur de la zone de réussite, multipliée par cette valeur.
export type Product = { id: string, name: string, description: string, price: number, capacity: number?, minLevel: number?, lockWidth: number? }

return {
	{ id = "lockpick_kit", name = "Kit de crochetage", description = "Ouvre les serrures simples.", price = 120, lockWidth = 1 },
	{ id = "satchel_medium", name = "Sacoche moyenne", description = "10 places au lieu de 6.", price = 250, capacity = 10 },
	{ id = "fake_pistol", name = "Pistolet factice", description = "Fait peur aux caissiers. Tire à blanc.", price = 300, minLevel = 3 },
	{ id = "lockpick_kit_pro", name = "Kit de précision", description = "Serrures plus faciles : zone plus large.", price = 450, minLevel = 4, lockWidth = 1.35 },
	{ id = "satchel_large", name = "Grande sacoche", description = "16 places.", price = 600, capacity = 16, minLevel = 5 },
} :: { Product }
