--!strict
-- Envoie au client les données de la mini-carte : le streaming lui cache les marqueurs lointains.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local PLACE_NAMES = { fence = "Receleur", vendor = "Boutique", atm = "Distributeur", cash_register = "Supérette" }

local RequestGuard = require(script.Parent.RequestGuard)

local MapService = {}

local function flat(v: Vector3): Vector2
	return Vector2.new(v.X, v.Z)
end

local function tagged(tag: string): { BasePart }
	local parts = {}
	for _, instance in CollectionService:GetTagged(tag) do
		if instance:IsA("BasePart") and instance:IsDescendantOf(Workspace) then
			table.insert(parts, instance)
		end
	end
	return parts
end

local function build()
	local map = { nodes = {}, places = {}, districts = {} }
	for _, tag in { "RoadNode", "PedNode" } do
		for _, marker in tagged(tag) do
			table.insert(map.nodes, {
				id = marker:GetAttribute("Id"),
				position = flat(marker.Position),
				links = string.split(marker:GetAttribute("Links") or "", ","),
				-- Les précisions entre parenthèses sont des notes de travail.
				road = if tag == "RoadNode" then (string.gsub(marker:GetAttribute("RoadName") or "", "%s*%b()", "")) else nil,
			})
		end
	end
	for _, marker in tagged("Interaction") do
		local kind = marker:GetAttribute("Type")
		if PLACE_NAMES[kind] then
			table.insert(map.places, { kind = kind, name = PLACE_NAMES[kind], position = flat(marker.Position) })
		end
	end
	for _, marker in tagged("MetroStation") do
		table.insert(map.places, { kind = "metro", name = `Métro {marker:GetAttribute("DisplayName")}`, position = flat(marker.Position) })
	end
	for _, volume in tagged("District") do
		table.insert(map.districts, {
			name = volume:GetAttribute("DisplayName"), level = volume:GetAttribute("RecommendedLevel") or 1,
			priority = volume:GetAttribute("Priority") or 0,
			 position = flat(volume.Position), size = flat(volume.Size),
		})
	end
	return map
end

function MapService.start()
	local map = build()
	ReplicatedStorage.Remotes.GetMap.OnServerInvoke = function(player: Player)
		return if RequestGuard.allow(player, "GetMap") then map else nil
	end
end

return MapService
