--!strict
-- Choisit l'objectif à afficher selon la situation : une arrestation peut vider la sacoche
-- ou l'argent au milieu d'une étape. Logique pure.
type Step = { text: string, target: string, event: string?, goal: string?, inBuilding: boolean? }
type Texts = { EmptySatchel: string, SellForKit: string, FullSatchel: string, Jailed: string }
export type Status = { cash: number, kitPrice: number, lootValue: number, satchelFull: boolean, jailed: boolean }
export type Objective = { text: string, target: string, inBuilding: boolean }

return function(step: Step, earnStep: Step, texts: Texts, status: Status): Objective
	if status.jailed then
		return { text = texts.Jailed, target = "none", inBuilding = false }
	end
	if step.event == "LootCollected" and status.satchelFull then
		return { text = texts.FullSatchel, target = "fence", inBuilding = false }
	end
	if step.event == "SaleCompleted" and status.lootValue == 0 then
		return { text = texts.EmptySatchel, target = "pickpocket", inBuilding = false }
	end
	-- Plus assez d'argent pour acheter le kit : revenir à l'étape des gains, sans perdre la progression.
	if step.goal == "kit_price" or (step.goal == "kit_owned" and status.cash < status.kitPrice) then
		local progress = ` ({status.cash}/{status.kitPrice} €)`
		if status.lootValue > 0 and (status.satchelFull or status.cash + status.lootValue >= status.kitPrice) then
			return { text = texts.SellForKit .. progress, target = "fence", inBuilding = false }
		end
		return { text = earnStep.text .. progress, target = earnStep.target, inBuilding = false }
	end
	return { text = step.text, target = step.target, inBuilding = step.inBuilding == true }
end
