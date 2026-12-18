--!strict
-- Réseau de métro : lignes, correspondances et trajet le plus simple. Logique pure.
export type Line = { id: string, color: Color3, stations: { string } }
export type Leg = { line: string, to: string }

local CHANGE_COST = 1000 -- un changement compte toujours plus que des stations en plus

local MetroNetwork = {}

-- Numéros des lignes qui passent par la station, dans l'ordre du réseau.
function MetroNetwork.linesAt(lines: { Line }, stationId: string): { string }
	local ids = {}
	for _, line in lines do
		if table.find(line.stations, stationId) then
			table.insert(ids, line.id)
		end
	end
	return ids
end

-- Trajet avec le moins de changements, puis le moins de stations. nil si rien ne relie les deux.
-- Une correspondance peut se faire dans une station encore fermée au public.
function MetroNetwork.route(lines: { Line }, fromId: string, toId: string): { Leg }?
	local best: { [string]: { cost: number, legs: { Leg } } } = { [fromId] = { cost = 0, legs = {} } }
	local queue = { fromId }
	while #queue > 0 do
		local id = table.remove(queue, 1) :: string
		local here = best[id]
		for _, line in lines do
			local from = table.find(line.stations, id)
			if from then
				for index, nextId in line.stations do
					local cost = here.cost + CHANGE_COST + math.abs(index - from)
					if not best[nextId] or cost < best[nextId].cost then
						local legs = table.clone(here.legs)
						table.insert(legs, { line = line.id, to = nextId })
						best[nextId] = { cost = cost, legs = legs }
						table.insert(queue, nextId)
					end
				end
			end
		end
	end
	local found = best[toId]
	return if found and fromId ~= toId then found.legs else nil
end

return MetroNetwork
