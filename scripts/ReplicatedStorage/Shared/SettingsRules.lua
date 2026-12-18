--!strict
-- Vérifie les réglages d'un joueur. Logique pure, commune au serveur et au client.
local Config = require(script.Parent.Parent.Config.Settings)

export type Settings = { assist: boolean, keys: { [string]: string } }

local SettingsRules = {}

function SettingsRules.defaultKeys(): { [string]: string }
	local keys = {}
	for _, key in Config.Keys do
		keys[key.id] = key.default
	end
	return keys
end

-- Renvoie nil si la touche est utilisable pour cette action, sinon le message pour le joueur.
function SettingsRules.refuseKey(keys: { [string]: string }, id: string, name: string): string?
	if not string.match(name, "^%u$") then
		return "Choisis une lettre."
	elseif Config.Reserved[name] then
		return "Cette touche est déjà prise par le jeu."
	end
	for _, key in Config.Keys do
		if key.id ~= id and keys[key.id] == name then
			return `Déjà utilisée : {key.label}.`
		end
	end
	return nil
end

-- Renvoie toujours des réglages complets et valides. Des touches incohérentes sont remises par défaut.
function SettingsRules.clean(raw: any): Settings
	local source = if type(raw) == "table" then raw else {}
	local given = if type(source.keys) == "table" then source.keys else {}
	local keys = {}
	for _, key in Config.Keys do
		local name = given[key.id]
		keys[key.id] = if type(name) == "string" then name else key.default
	end
	for _, key in Config.Keys do
		if SettingsRules.refuseKey(keys, key.id, keys[key.id]) then
			keys = SettingsRules.defaultKeys()
			break
		end
	end
	return { assist = source.assist == true, keys = keys }
end

return SettingsRules
