--!strict
-- Déroulement d'un braquage fictif de supérette. Logique pure : le temps est fourni par l'appelant.
type Config = {
	PanicSeconds: number, TrancheSeconds: number, MaxTotal: number, StopSeconds: number,
	ShotMultiplier: number, ShotBoostSeconds: number, Reports: { { after: number, kind: string } },
}
export type State = "active" | "emptied" | "stopped"

local StoreRobbery = {}
StoreRobbery.__index = StoreRobbery

type Fields = {
	state: State, total: number, _config: Config,
	_elapsed: number, _idle: number, _boost: number, _untilTranche: number, _reported: number,
}
export type StoreRobbery = typeof(setmetatable({} :: Fields, StoreRobbery))

-- Le joueur vise-t-il cette cible ? Calcul à plat : la caméra regarde souvent un peu vers le bas.
function StoreRobbery.isAimedAt(look: Vector3, offset: Vector3, maxDistance: number, maxAngle: number): boolean
	local flatLook, flatOffset = Vector3.new(look.X, 0, look.Z), Vector3.new(offset.X, 0, offset.Z)
	if flatLook.Magnitude < 0.01 or flatOffset.Magnitude < 0.01 or offset.Magnitude > maxDistance then
		return false
	end
	return flatLook.Unit:Dot(flatOffset.Unit) >= math.cos(math.rad(maxAngle))
end

function StoreRobbery.new(config: Config): StoreRobbery
	return setmetatable({
		state = "active", total = 0, _config = config,
		_elapsed = 0, _idle = 0, _boost = 0, _untilTranche = config.PanicSeconds, _reported = 0,
	} :: Fields, StoreRobbery)
end

function StoreRobbery.isActive(self: StoreRobbery): boolean
	return self.state == "active"
end

-- Tir d'intimidation : le caissier se dépêche pendant quelques secondes.
function StoreRobbery.shoot(self: StoreRobbery)
	if self:isActive() then
		self._boost = self._config.ShotBoostSeconds
	end
end

-- Avance de dt secondes. Renvoie le nombre de tranches à donner et les délits à signaler.
function StoreRobbery.update(self: StoreRobbery, dt: number, aiming: boolean): (number, { string })
	local due: { string } = {}
	if not self:isActive() then
		return 0, due
	end
	self._elapsed += dt
	for index, report in self._config.Reports do
		if index > self._reported and self._elapsed >= report.after then
			self._reported = index
			table.insert(due, report.kind)
		end
	end
	local boosted = math.min(dt, self._boost)
	self._boost -= boosted
	if not aiming then
		self._idle += dt
		if self._idle >= self._config.StopSeconds then
			self.state = "stopped"
		end
		return 0, due
	end
	self._idle = 0
	self._untilTranche -= dt + boosted * (self._config.ShotMultiplier - 1)
	local tranches = 0
	while self._untilTranche <= 0 do
		tranches += 1
		self._untilTranche += self._config.TrancheSeconds
	end
	return tranches, due
end

-- Montant réellement donné pour une tranche : le plafond n'est jamais dépassé.
function StoreRobbery.take(self: StoreRobbery, amount: number): number
	if not self:isActive() then
		return 0
	end
	local given = math.clamp(amount, 0, self._config.MaxTotal - self.total)
	self.total += given
	if self.total >= self._config.MaxTotal then
		self.state = "emptied"
	end
	return given
end

-- Fuite, arrestation ou mort. L'argent déjà donné reste au joueur.
function StoreRobbery.stop(self: StoreRobbery)
	if self:isActive() then
		self.state = "stopped"
	end
end

-- À la fin, le caissier appelle toujours la police s'il ne l'a pas encore fait.
function StoreRobbery.lastReport(self: StoreRobbery): string?
	if self:isActive() or self._reported > 0 then
		return nil
	end
	self._reported = 1
	return self._config.Reports[1].kind
end

return StoreRobbery
