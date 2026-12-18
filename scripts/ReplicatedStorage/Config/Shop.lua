--!strict
-- Articles de la boutique. Prix provisoires. capacity : nouvelle taille de sacoche.
export type Product = { id: string, name: string, description: string, price: number, capacity: number? }

return {
	{ id = "lockpick_kit", name = "Kit de crochetage", description = "Ouvre les serrures simples.", price = 120 },
	{ id = "satchel_medium", name = "Sacoche moyenne", description = "10 places au lieu de 6.", price = 250, capacity = 10 },
} :: { Product }
