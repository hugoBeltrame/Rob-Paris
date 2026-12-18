--!strict
-- Vérifie les marqueurs posés par la carte (voir docs/INTERFACES.md).
-- Renvoie la liste des erreurs lisibles ; une liste vide signifie que tout est correct.
export type Marker = { tag: string, path: string, attributes: { [string]: any } }

local REQUIRED: { [string]: { string } } = {
	District = { "Id", "DisplayName", "RecommendedLevel" },
	Building = { "Id", "Type", "DistrictId" },
	Interaction = { "Id", "Type" },
	Door = { "Id", "InteractionId" },
	Window = { "Id", "InteractionId" },
	Spawn = { "Id", "Type" },
	PedNode = { "Id", "Links" },
	NpcSpawn = { "Id", "Profile" },
	ResidentZone = { "Id", "Profile" },
	MetroStation = { "Id", "DisplayName", "Lines", "ArrivalSpawnId" },
	LootSpawn = { "Id", "BuildingId", "LootTable" },
}
-- Attribut de référence -> tag attendu.
local REFERENCES = { DistrictId = "District", BuildingId = "Building", InteractionId = "Interaction", NodeId = "PedNode", StationId = "MetroStation", ArrivalSpawnId = "Spawn" }

local MarkerValidator = {}

MarkerValidator.Tags = {}
for tag in REQUIRED do
	table.insert(MarkerValidator.Tags, tag)
end

function MarkerValidator.validate(markers: { Marker }): { string }
	local errors = {}
	local byId: { [string]: Marker } = {}
	for _, marker in markers do
		for _, name in REQUIRED[marker.tag] or {} do
			local value = marker.attributes[name]
			if value == nil or value == "" then
				table.insert(errors, `{marker.path} : attribut {name} manquant`)
			end
		end
		local id = marker.attributes.Id
		if id ~= nil and id ~= "" then
			if byId[id] then
				table.insert(errors, `{marker.path} : Id "{id}" déjà utilisé par {byId[id].path}`)
			else
				byId[id] = marker
			end
		end
		if marker.tag == "Interaction" and not marker.attributes.BuildingId and not marker.attributes.DistrictId then
			table.insert(errors, `{marker.path} : BuildingId ou DistrictId manquant`)
		end
	end
	for _, marker in markers do
		if type(marker.attributes.Links) == "string" then
			for _, link in string.split(marker.attributes.Links, ",") do
				if not byId[link] or byId[link].tag ~= marker.tag then
					table.insert(errors, `{marker.path} : lien "{link}" inconnu`)
				end
			end
		end
		for name, tag in REFERENCES do
			local ref = marker.attributes[name]
			if ref ~= nil and ref ~= "" and (not byId[ref] or byId[ref].tag ~= tag) then
				table.insert(errors, `{marker.path} : {name} "{ref}" ne correspond à aucun {tag}`)
			end
		end
	end
	return errors
end

return MarkerValidator
