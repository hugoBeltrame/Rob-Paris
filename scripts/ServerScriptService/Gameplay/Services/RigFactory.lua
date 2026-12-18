--!strict
-- Crée les personnages non joueurs et leurs animations standard de Roblox.
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local SKIN_TONES = { Color3.fromRGB(241, 206, 176), Color3.fromRGB(198, 145, 105), Color3.fromRGB(112, 74, 52) }

local RigFactory = {
	Idle = "rbxassetid://507766388",
	Walk = "rbxassetid://507777826",
	Run = "rbxassetid://507767714",
}
local GROUND_TIMEOUT = 20
local random = Random.new()
local folder: Folder? = nil

local function getFolder(): Folder
	if not folder then
		local created = Instance.new("Folder")
		created.Name = "Npcs"
		created.Parent = Workspace
		folder = created
	end
	return folder :: Folder
end

-- Au démarrage, un sol en maillage n'est pas solide tout de suite : sans attendre, le personnage passe au travers.
local function waitForGround(position: Vector3): Vector3
	local params = RaycastParams.new()
	params.RespectCanCollide = true
	params.FilterDescendantsInstances = { getFolder() }
	local started = os.clock()
	while os.clock() - started < GROUND_TIMEOUT do
		local hit = Workspace:Raycast(position + Vector3.yAxis, Vector3.new(0, -15, 0), params)
		if hit then
			return hit.Position
		end
		task.wait(0.1)
	end
	warn(`[Personnages] aucun sol solide sous {position}`)
	return position
end

-- pivot : position au sol.
function RigFactory.create(name: string, shirt: Color3, trousers: Color3, pivot: CFrame): (Model, BasePart, Humanoid)
	local skin = SKIN_TONES[random:NextInteger(1, #SKIN_TONES)]
	local description = Instance.new("HumanoidDescription")
	description.HeadColor = skin
	description.LeftArmColor = shirt
	description.RightArmColor = shirt
	description.TorsoColor = shirt
	description.LeftLegColor = trousers
	description.RightLegColor = trousers
	local model = Players:CreateHumanoidModelFromDescriptionAsync(description, Enum.HumanoidRigType.R15)
	model.Name = name
	local humanoid = model:FindFirstChildOfClass("Humanoid") :: Humanoid
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	model:PivotTo(pivot.Rotation + waitForGround(pivot.Position) + Vector3.new(0, 3, 0))
	model.Parent = getFolder()
	return model, model:FindFirstChild("HumanoidRootPart") :: BasePart, humanoid
end

function RigFactory.loadTrack(humanoid: Humanoid, id: string): AnimationTrack
	local animation = Instance.new("Animation")
	animation.AnimationId = id
	local track = (humanoid:FindFirstChildOfClass("Animator") :: Animator):LoadAnimation(animation)
	track.Looped = true
	return track
end

function RigFactory.playOnly(tracks: { [string]: AnimationTrack }, name: string)
	for key, track in tracks do
		if key == name and not track.IsPlaying then
			track:Play()
		elseif key ~= name and track.IsPlaying then
			track:Stop()
		end
	end
end

-- Texte au-dessus de la tête. Renvoie le texte pour pouvoir le modifier.
function RigFactory.addLabel(root: BasePart, text: string): TextLabel
	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.fromOffset(140, 36)
	billboard.StudsOffset = Vector3.new(0, 3.5, 0)
	billboard.AlwaysOnTop = true
	billboard.MaxDistance = 80
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.TextSize = 22
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0
	label.Text = text
	label.Parent = billboard
	billboard.Parent = root
	return label
end

return RigFactory
