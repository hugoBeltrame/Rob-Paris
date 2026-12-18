--!strict
-- Effets du matériel possédé. Logique pure.
type Product = { id: string, lockWidth: number? }

local Equipment = {}

-- Meilleur outil de crochetage possédé, ou nil si le joueur n'en a aucun.
function Equipment.lockWidth(products: { Product }, owns: (string) -> boolean): number?
	local best: number? = nil
	for _, product in products do
		if product.lockWidth and owns(product.id) then
			best = math.max(best or 0, product.lockWidth)
		end
	end
	return best
end

return Equipment
