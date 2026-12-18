--!strict
-- Objectif du tutoriel : texte, flèche vers la cible et distance.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local UiStyle = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UiStyle"))
local Navigation = require(script.Parent:WaitForChild("Navigation"))
local Remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Objective") :: RemoteEvent
local player = Players.LocalPlayer

local METERS_PER_STUD = 0.28
local END_SECONDS = 10

type Objective = { text: string, target: string?, position: Vector3?, number: number?, total: number?, finished: boolean? }

local gui = Instance.new("ScreenGui")
gui.Name = "Objective"
gui.ResetOnSpawn = false
gui.Enabled = false

local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.AnchorPoint = Vector2.new(0.5, 0)
panel.Position = UDim2.new(0.5, 0, 0, 58)
panel.Size = UDim2.fromOffset(270, 56)
UiStyle.box(panel)
panel.Parent = gui

local arrow = Instance.new("TextLabel")
arrow.Name = "Arrow"
arrow.BackgroundTransparency = 1
arrow.Position = UDim2.fromOffset(6, 4)
arrow.Size = UDim2.fromOffset(34, 30)
arrow.Text = "↑"
UiStyle.text(arrow, 32, UiStyle.Accent)
arrow.Parent = panel

local distanceLabel = Instance.new("TextLabel")
distanceLabel.Name = "Distance"
distanceLabel.BackgroundTransparency = 1
distanceLabel.Position = UDim2.fromOffset(0, 34)
distanceLabel.Size = UDim2.fromOffset(46, 16)
UiStyle.text(distanceLabel, 12, UiStyle.Muted)
distanceLabel.Parent = panel

local label = Instance.new("TextLabel")
label.Name = "Text"
label.BackgroundTransparency = 1
label.TextXAlignment = Enum.TextXAlignment.Left
label.TextWrapped = true
UiStyle.text(label, 14)
label.Parent = panel

local current: Objective? = nil

local function nearestPasserby(origin: Vector3): Vector3?
	local folder = Workspace:FindFirstChild("Npcs")
	local best: Vector3?, bestDistance = nil, math.huge
	for _, model in if folder then folder:GetChildren() else {} do
		local root = model:FindFirstChild("HumanoidRootPart") :: BasePart?
		local prompt = root and root:FindFirstChildOfClass("ProximityPrompt")
		if root and prompt and prompt.Enabled then
			local distance = (root.Position - origin).Magnitude
			if distance < bestDistance then
				best, bestDistance = root.Position, distance
			end
		end
	end
	return best
end

RunService.RenderStepped:Connect(function()
	local objective, destinationName = current, Navigation.destinationName
	gui.Enabled = objective ~= nil or destinationName ~= nil
	if destinationName then
		label.Text = `Destination : {destinationName}`
	elseif objective then
		label.Text = if objective.number then `{objective.number}/{objective.total} · {objective.text}` else objective.text
	else
		return
	end
	local character, camera = player.Character, Workspace.CurrentCamera
	local origin = character and character:GetPivot().Position
	local target: Vector3?, distance = nil, 0
	if origin and not destinationName and objective and objective.target == "pickpocket" then
		target = nearestPasserby(origin)
		distance = if target then (target - origin).Magnitude else 0
	elseif origin then
		local point, remaining = Navigation.getNext()
		target = if point then Vector3.new(point.X, origin.Y, point.Y) else nil
		distance = remaining
	end
	local visible = target ~= nil and camera ~= nil
	arrow.Visible, distanceLabel.Visible = visible, visible
	label.Position = UDim2.fromOffset(if visible then 48 else 12, 4)
	label.Size = UDim2.new(1, if visible then -56 else -24, 1, -8)
	if target and origin and camera then
		local offset = target - origin
		local look, right = camera.CFrame.LookVector, camera.CFrame.RightVector
		arrow.Rotation = math.deg(math.atan2(
			offset.X * right.X + offset.Z * right.Z,
			offset.X * look.X + offset.Z * look.Z
		))
		distanceLabel.Text = `{math.round(distance * METERS_PER_STUD)} m`
	end
end)

Remote.OnClientEvent:Connect(function(objective: Objective)
	current = objective
	Navigation.setObjective(if objective.target == "pickpocket" then nil else objective.position)
	if objective.finished then
		task.delay(END_SECONDS, function()
			if current == objective then
				current = nil
			end
		end)
	end
end)

gui.Parent = player:WaitForChild("PlayerGui")
