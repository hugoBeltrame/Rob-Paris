--!strict
-- Lecture et écriture d'une sauvegarde avec verrou : un seul serveur possède la partie
-- d'un joueur à la fois, ce qui évite de dupliquer argent ou objets.
local LOCK_SECONDS = 180 -- un verrou plus vieux vient d'un serveur arrêté brutalement

export type Store = { UpdateAsync: (self: any, key: string, transform: (any) -> (any, { number }?)) -> any }

local SessionStore = {}
SessionStore.__index = SessionStore

type Fields = { _store: Store, _id: string, _now: () -> number }
export type SessionStore = typeof(setmetatable({} :: Fields, SessionStore))

function SessionStore.new(store: Store, sessionId: string, now: () -> number): SessionStore
	return setmetatable({ _store = store, _id = sessionId, _now = now } :: Fields, SessionStore)
end

-- Renvoie ("ok", données ou nil) ou ("locked"). Lève une erreur si le service échoue.
function SessionStore.load(self: SessionStore, key: string, userId: number): (string, any)
	local status, data = "locked", nil
	self._store:UpdateAsync(key, function(old)
		local record = old or {}
		local lock = record.lock
		if lock and lock.id ~= self._id and self._now() - lock.at < LOCK_SECONDS then
			status, data = "locked", nil
			return nil
		end
		status, data = "ok", record.data
		record.lock = { id = self._id, at = self._now() }
		return record, { userId }
	end)
	return status, data
end

-- release : vrai quand le joueur part. Renvoie faux si un autre serveur a repris la partie.
function SessionStore.save(self: SessionStore, key: string, userId: number, data: any, release: boolean): boolean
	local saved = false
	self._store:UpdateAsync(key, function(old)
		local record = old or {}
		if not record.lock or record.lock.id ~= self._id then
			saved = false
			return nil
		end
		saved = true
		record.data = data
		record.lock = if release then nil else { id = self._id, at = self._now() }
		return record, { userId }
	end)
	return saved
end

return SessionStore
