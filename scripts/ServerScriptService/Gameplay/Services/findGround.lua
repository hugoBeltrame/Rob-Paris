--!strict
-- Renvoie le point du sol sous une position (les marqueurs sont parfois posés plus haut).
local Workspace = game:GetService("Workspace")

return function(position: Vector3): Vector3
	local hit = Workspace:Raycast(position + Vector3.yAxis, Vector3.new(0, -15, 0))
	return if hit then hit.Position else position
end
