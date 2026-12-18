--!strict
-- Réseau de métro : deux stations sont reliées si elles partagent une ligne.
export type Station = { id: string, name: string, lines: { string }, arrivalSpawnId: string }
export type Destination = { station: Station, directLine: string? }

local MetroNetwork = {}

local function sharedLine(a: Station, b: Station): string?
	for _, line in a.lines do
		if table.find(b.lines, line) then
			return line
		end
	end
	return nil
end

-- Stations accessibles depuis fromId, correspondances comprises, triées par nom.
function MetroNetwork.destinations(stations: { [string]: Station }, fromId: string): { Destination }
	local from = stations[fromId]
	if not from then
		return {}
	end
	local seen = { [fromId] = true }
	local queue, result = { from }, {}
	while #queue > 0 do
		local current = table.remove(queue) :: Station
		for id, station in stations do
			if not seen[id] and sharedLine(current, station) then
				seen[id] = true
				table.insert(queue, station)
				table.insert(result, { station = station, directLine = sharedLine(from, station) })
			end
		end
	end
	table.sort(result, function(a, b)
		return a.station.name < b.station.name
	end)
	return result
end

return MetroNetwork
