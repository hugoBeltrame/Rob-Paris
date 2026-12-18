--!strict
-- Jeter un objet de la sacoche. L'objet est perdu : il n'apparaît pas au sol.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Items = require(ReplicatedStorage.Config.Items)
local MetroService = require(script.Parent.MetroService)
local PlayerService = require(script.Parent.PlayerService)
local RequestGuard = require(script.Parent.RequestGuard)
local Remotes = ReplicatedStorage.Remotes

local SatchelService = {}

local function discard(player: Player, uid: unknown)
	if type(uid) ~= "number" or not RequestGuard.allow(player, "DiscardItem") then
		return
	elseif MetroService.isChecked(player) then
		Remotes.Notify:FireClient(player, "Impossible de jeter un objet pendant un contrôle.")
		return
	end
	local itemId = PlayerService.removeItem(player, uid)
	if itemId then
		Remotes.Notify:FireClient(player, `Jeté : {Items[itemId].name}`)
	end
end

function SatchelService.start()
	Remotes.DiscardItem.OnServerEvent:Connect(discard)
end

return SatchelService
