--!strict
-- Point d'entrée serveur : vérifie la carte, enregistre les actions, puis ouvre le jeu.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Balance = require(ReplicatedStorage.Config.Balance)
local MarkerValidator = require(script.Parent.Domain.MarkerValidator)
local InteractionService = require(script.Parent.Services.InteractionService)
local LootService = require(script.Parent.Services.LootService)
local PlayerService = require(script.Parent.Services.PlayerService)
local DoorService = require(script.Parent.Services.DoorService)
local MinigameService = require(script.Parent.Services.MinigameService)
local NpcService = require(script.Parent.Services.NpcService)
local StoreService = require(script.Parent.Services.StoreService)
local TradeService = require(script.Parent.Services.TradeService)
local ProgressService = require(script.Parent.Services.ProgressService)
local StudioTools = require(script.Parent.Services.StudioTools)
local MapService = require(script.Parent.Services.MapService)
local BankService = require(script.Parent.Services.BankService)
local JailService = require(script.Parent.Services.JailService)
local PoliceService = require(script.Parent.Services.PoliceService)
local MetroService = require(script.Parent.Services.MetroService)
local SatchelService = require(script.Parent.Services.SatchelService)
local SpawnService = require(script.Parent.Services.SpawnService)
local TutorialService = require(script.Parent.Services.TutorialService)
local ResidentService = require(script.Parent.Services.ResidentService)
local WantedService = require(script.Parent.Services.WantedService)
local WeaponService = require(script.Parent.Services.WeaponService)
local WindowService = require(script.Parent.Services.WindowService)

SpawnService.start() -- avant l'arrivée du premier joueur
InteractionService.start()
MinigameService.start()
TradeService.start()
LootService.start()
InteractionService.registerHandler("fence", TradeService.open)
InteractionService.registerHandler("vendor", TradeService.open)
DoorService.start()
WindowService.start()
MetroService.start()
SatchelService.start()
JailService.start()
BankService.start()
WeaponService.start()
StoreService.start()
MapService.start()
StudioTools.start()
ProgressService.start()

-- Argent gratuit : uniquement dans Studio, jamais sur un vrai serveur.
if RunService:IsStudio() then
	InteractionService.registerHandler("test_cash", function(player)
		PlayerService.credit(player, Balance.TestCashAmount, PlayerService.newTransactionId())
		return `+ {Balance.TestCashAmount} €`
	end)
end

local markers = {}
for _, tag in MarkerValidator.Tags do
	for _, instance in CollectionService:GetTagged(tag) do
		if instance:IsDescendantOf(Workspace) then
			table.insert(markers, { tag = tag, path = instance:GetFullName(), attributes = instance:GetAttributes() })
		end
	end
end
local errors = MarkerValidator.validate(markers)
for _, message in errors do
	warn(`[Carte] {message}`)
end
print(`[Carte] {#markers} marqueurs, {#errors} erreur(s)`)

for _, marker in CollectionService:GetTagged("Interaction") do
	if marker:IsA("BasePart") and marker:IsDescendantOf(Workspace) and marker:GetAttribute("Type") then
		InteractionService.addMarker(marker)
	end
end
NpcService.start()
WantedService.start()
PoliceService.start()
ResidentService.start()
TutorialService.start()
PlayerService.start() -- en dernier : tout doit être prêt quand une partie se charge
