--!strict
-- Style et aides communs aux interfaces du jeu (client).
local UserInputService = game:GetService("UserInputService")

local UiStyle = {
	Panel = Color3.fromRGB(24, 28, 36),
	Button = Color3.fromRGB(52, 60, 76),
	Text = Color3.fromRGB(240, 240, 235),
	Muted = Color3.fromRGB(170, 176, 188),
	Accent = Color3.fromRGB(255, 200, 70),
}

local GAMEPAD_NAMES: { [Enum.KeyCode]: string } = {
	[Enum.KeyCode.ButtonX] = "X",
	[Enum.KeyCode.ButtonY] = "Y",
	[Enum.KeyCode.ButtonB] = "B",
	[Enum.KeyCode.DPadUp] = "croix haut",
	[Enum.KeyCode.DPadDown] = "croix bas",
}

function UiStyle.box(object: GuiObject, color: Color3?)
	object.BackgroundColor3 = color or UiStyle.Panel
	object.BackgroundTransparency = 0.15
	object.BorderSizePixel = 0
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = object
end

function UiStyle.text(label: TextLabel | TextButton, size: number, color: Color3?)
	label.Font = Enum.Font.GothamMedium
	label.TextSize = size
	label.TextColor3 = color or UiStyle.Text
end

-- Ex. "  [E]" au clavier ; vide au tactile, où le bouton lui-même suffit.
function UiStyle.hint(action: InputAction): string
	local preferred = UserInputService.PreferredInput
	if preferred == Enum.PreferredInput.Touch then
		return ""
	elseif preferred == Enum.PreferredInput.Gamepad then
		local key = (action:FindFirstChild("GamepadBinding") :: InputBinding).KeyCode
		return `  [{GAMEPAD_NAMES[key] or key.Name}]`
	end
	local key = (action:FindFirstChild("KeyboardBinding") :: InputBinding).KeyCode
	return `  [{UserInputService:GetStringForKeyCode(key)}]`
end

return UiStyle
