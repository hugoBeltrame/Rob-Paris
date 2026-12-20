--!strict
-- Annonces discrètes en haut de l'écran, l'une après l'autre (client).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local UiStyle = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UiStyle"))

local SHOW_SECONDS = 4

local gui = Instance.new("ScreenGui")
gui.Name = "Banner"
gui.ResetOnSpawn = false
gui.Enabled = false
local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.AnchorPoint = Vector2.new(0.5, 0)
panel.Position = UDim2.new(0.5, 0, 0, 128)
panel.Size = UDim2.fromOffset(320, 68)
UiStyle.box(panel)
panel.Parent = gui
local function label(name: string, y: number, height: number, size: number, color: Color3): TextLabel
	local text = Instance.new("TextLabel")
	text.Name = name
	text.BackgroundTransparency = 1
	text.Position = UDim2.fromOffset(8, y)
	text.Size = UDim2.new(1, -16, 0, height)
	text.TextWrapped = true
	UiStyle.text(text, size, color)
	text.Parent = panel
	return text
end
local title, detail = label("Title", 5, 22, 17, UiStyle.Accent), label("Detail", 28, 34, 13, UiStyle.Text)
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local queue: { { title: string, detail: string } } = {}
local showing = false

return function(newTitle: string, newDetail: string)
	table.insert(queue, { title = newTitle, detail = newDetail })
	if showing then
		return
	end
	showing = true
	task.spawn(function()
		while #queue > 0 do
			local item = table.remove(queue, 1) :: { title: string, detail: string }
			title.Text, detail.Text = item.title, item.detail
			gui.Enabled = true
			task.wait(SHOW_SECONDS)
		end
		gui.Enabled = false
		showing = false
	end)
end
