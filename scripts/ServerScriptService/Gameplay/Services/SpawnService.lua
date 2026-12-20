--!strict
-- Fait apparaître les joueurs sur le marqueur Spawn de type « initial ».
-- Pour tester dans la scène de test : mettre l'attribut StartHere à true sur Workspace.TestScene.
local CollectionService = game:GetService("CollectionService")
local Workspace = game:GetService("Workspace")

local findGround = require(script.Parent.findGround)

local SpawnService = {}

function SpawnService.start()
	local testScene = Workspace:FindFirstChild("TestScene")
	if testScene and testScene:GetAttribute("StartHere") == true then
		return
	end
	local marker: BasePart?
	for _, candidate in CollectionService:GetTagged("Spawn") do
		if candidate:GetAttribute("Type") == "initial" and candidate:IsDescendantOf(Workspace) then
			marker = candidate
		end
	end
	if not marker then
		warn("[Départ] aucun marqueur Spawn de type initial")
		return
	end
	for _, location in Workspace:GetDescendants() do
		if location:IsA("SpawnLocation") then
			location.Enabled = false
		end
	end
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "InitialSpawn"
	spawn.Size = Vector3.new(6, 1, 6)
	spawn.CFrame = CFrame.lookAlong(findGround(marker.Position) - Vector3.new(0, 0.5, 0), marker.CFrame.LookVector)
	spawn.Anchored = true
	spawn.CanCollide = false
	spawn.CanQuery = false
	spawn.Transparency = 1
	spawn.Duration = 0
	spawn.Parent = Workspace
end

return SpawnService
