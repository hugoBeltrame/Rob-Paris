--!strict
-- Lit une sauvegarde : convertit les anciens formats et vérifie chaque valeur. Logique pure.
-- Une valeur absente prend son défaut. Une valeur abîmée lève une erreur : la partie n'est
-- alors pas chargée, et surtout pas écrasée.
local SaveData = {}

SaveData.VERSION = 1
-- [n] transforme une sauvegarde de version n en version n + 1.
SaveData.Migrations = {} :: { [number]: (any) -> any }

local function isAmount(value: any): boolean
	return type(value) == "number" and value >= 0 and value < 2 ^ 53 and value % 1 == 0
end

local function isFlags(value: any): boolean
	if type(value) ~= "table" then
		return false
	end
	for key, enabled in value do
		if type(key) ~= "string" or type(enabled) ~= "boolean" then
			return false
		end
	end
	return true
end

local function isTable(value: any): boolean
	return type(value) == "table"
end

local FIELDS: { [string]: (any) -> boolean } = {
	cash = isAmount, bank = isAmount, xp = isAmount, capacity = isAmount, tutorialStep = isAmount,
	jailSeconds = function(value) return type(value) == "number" and value >= 0 and value < math.huge end,
	owned = isFlags, flags = isFlags, items = isTable, settings = isTable,
}

function SaveData.read(raw: any, version: number?, migrations: { [number]: (any) -> any }?): any
	local target = version or SaveData.VERSION
	local steps = migrations or SaveData.Migrations
	assert(type(raw) == "table" and isAmount(raw.version) and raw.version >= 1, "sauvegarde illisible")
	assert(raw.version <= target, "sauvegarde plus récente que ce serveur")
	local data = table.clone(raw)
	while data.version < target do
		local from = data.version
		data = assert(steps[from], `conversion absente depuis la version {from}`)(data)
		data.version = from + 1
	end
	for name, check in FIELDS do
		assert(data[name] == nil or check(data[name]), `sauvegarde abîmée : {name}`)
	end
	return data
end

return SaveData
