--!strict
-- Règles de perception d'un habitant. Logique pure et réglable.
type Profile = { viewDistance: number, viewAngle: number, closeDistance: number, noticeSeconds: number }

local Perception = {}

-- offset : de l'habitant vers le joueur. look : direction du regard.
function Perception.notices(profile: Profile, offset: Vector3, look: Vector3, blocked: boolean): boolean
	if blocked or offset.Magnitude > profile.viewDistance then
		return false
	elseif offset.Magnitude <= profile.closeDistance then
		return true
	end
	return offset.Unit:Dot(look) >= math.cos(math.rad(profile.viewAngle / 2))
end

-- Méfiance entre 0 et 1. Elle retombe deux fois moins vite qu'elle ne monte.
function Perception.suspicion(profile: Profile, current: number, noticed: boolean, dt: number): number
	local change = dt / profile.noticeSeconds
	return math.clamp(current + (if noticed then change else -change / 2), 0, 1)
end

return Perception
