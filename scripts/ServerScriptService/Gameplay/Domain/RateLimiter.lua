--!strict
-- Limite de fréquence : une réserve de jetons qui se remplit avec le temps. Logique pure.
export type Limit = { perSecond: number, burst: number }

local RateLimiter = {}
RateLimiter.__index = RateLimiter

type Fields = { _now: () -> number, _buckets: { [string]: { tokens: number, at: number } } }
export type RateLimiter = typeof(setmetatable({} :: Fields, RateLimiter))

function RateLimiter.new(now: () -> number): RateLimiter
	return setmetatable({ _now = now, _buckets = {} } :: Fields, RateLimiter)
end

function RateLimiter.allow(self: RateLimiter, name: string, limit: Limit): boolean
	local now = self._now()
	local bucket = self._buckets[name] or { tokens = limit.burst, at = now }
	bucket.tokens = math.min(limit.burst, bucket.tokens + (now - bucket.at) * limit.perSecond)
	bucket.at = now
	self._buckets[name] = bucket
	if bucket.tokens < 1 then
		return false
	end
	bucket.tokens -= 1
	return true
end

return RateLimiter
