--!strict
-- Calcule l'étape suivante du tutoriel. step = index en cours ; #steps + 1 = terminé.
type Step = { event: string?, goal: string?, inBuilding: boolean? }
export type Status = { cash: number, kitPrice: number, ownsKit: boolean }

local function goalReached(step: Step, status: Status): boolean
	if step.goal == "kit_owned" then
		return status.ownsKit
	end
	return step.goal == "kit_price" and (status.ownsKit or status.cash >= status.kitPrice)
end

-- event et inBuilding décrivent ce qui vient de se passer (nil si seul l'état a changé).
return function(steps: { Step }, step: number, status: Status, event: string?, inBuilding: boolean?): number
	local current = steps[step]
	if current and current.event and current.event == event and (not current.inBuilding or inBuilding) then
		step += 1
	end
	while steps[step] and goalReached(steps[step], status) do
		step += 1
	end
	return step
end
