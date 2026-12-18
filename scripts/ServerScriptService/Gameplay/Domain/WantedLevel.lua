--!strict
-- Niveau de recherche d'un joueur, de 0 à max.
local WantedLevel = {}
WantedLevel.__index = WantedLevel

type Fields = { level: number, _max: number, _decay: number, _lastChange: number }
export type WantedLevel = typeof(setmetatable({} :: Fields, WantedLevel))

function WantedLevel.new(max: number, decaySeconds: number): WantedLevel
	return setmetatable({ level = 0, _max = max, _decay = decaySeconds, _lastChange = 0 } :: Fields, WantedLevel)
end

-- Un délit au moins aussi grave que le niveau actuel ajoute un cran ; sinon il relance seulement le délai.
function WantedLevel.report(self: WantedLevel, severity: number, now: number)
	local raised = if severity > self.level then severity elseif severity == self.level then self.level + 1 else self.level
	self.level = math.min(raised, self._max)
	self._lastChange = now
end

-- Ajoute des crans, quel que soit le niveau actuel.
function WantedLevel.raise(self: WantedLevel, steps: number, now: number)
	self.level = math.min(self.level + steps, self._max)
	self._lastChange = now
end

-- La police voit le joueur : le niveau ne baisse pas.
function WantedLevel.refresh(self: WantedLevel, now: number)
	self._lastChange = now
end

function WantedLevel.clear(self: WantedLevel)
	self.level = 0
end

function WantedLevel.update(self: WantedLevel, now: number)
	if self.level > 0 and now - self._lastChange >= self._decay then
		self.level -= 1
		self._lastChange = now
	end
end

return WantedLevel
