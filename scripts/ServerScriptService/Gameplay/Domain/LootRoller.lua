--!strict
-- Tirage pondéré. roll est un nombre dans [0, 1[.
type LootEntry = { itemId: string, weight: number }

return function(entries: { LootEntry }, roll: number): string
	local total = 0
	for _, entry in entries do
		total += entry.weight
	end
	assert(total > 0, "table de butin vide")
	local target = roll * total
	for _, entry in entries do
		target -= entry.weight
		if target < 0 then
			return entry.itemId
		end
	end
	return entries[#entries].itemId
end
