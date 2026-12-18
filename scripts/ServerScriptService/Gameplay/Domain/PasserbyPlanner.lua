--!strict
-- Choisit où placer des passants dans les réseaux piétons où la carte n'en prévoit aucun.
type Node = { links: { string } }

-- used : nœuds qui ont déjà un passant. every : un passant tous les « every » nœuds.
return function(nodes: { [string]: Node }, used: { string }, every: number): { string }
	local covered: { [string]: boolean } = {}
	local queue = table.clone(used)
	while #queue > 0 do
		local id = table.remove(queue) :: string
		if nodes[id] and not covered[id] then
			covered[id] = true
			for _, link in nodes[id].links do
				table.insert(queue, link)
			end
		end
	end
	local free = {}
	for id in nodes do
		if not covered[id] then
			table.insert(free, id)
		end
	end
	table.sort(free)
	local chosen = {}
	for index = 1, #free, every do
		table.insert(chosen, free[index])
	end
	return chosen
end
