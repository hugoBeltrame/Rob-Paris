--!strict
-- Événements de jeu côté serveur (voir docs/INTERFACES.md §5).
export type Listener = (player: Player, data: { [string]: any }) -> ()

local GameEvents = {}
local listeners: { [string]: { Listener } } = {}

function GameEvents.on(name: string, listener: Listener)
	listeners[name] = listeners[name] or {}
	table.insert(listeners[name], listener)
end

function GameEvents.fire(name: string, player: Player, data: { [string]: any }?)
	for _, listener in listeners[name] or {} do
		task.spawn(listener, player, data or {})
	end
end

return GameEvents
