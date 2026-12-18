--!strict
-- État d'un joueur : sacoche et argent liquide. Logique pure, sans service Roblox.
-- Chaque gain ou retrait porte un identifiant de transaction (txId) : le même txId
-- n'est jamais appliqué deux fois. Les méthodes renvoient (succès, code d'erreur).
local SAVE_VERSION = 1

local PlayerState = {}
PlayerState.__index = PlayerState

type Item = { name: string, category: string, value: number, size: number }
export type Entry = { uid: number, itemId: string }
type Fields = {
	_items: { [string]: Item },
	_capacity: number,
	_cash: number,
	_entries: { Entry },
	_nextUid: number,
	_applied: { [string]: boolean },
	_owned: { [string]: boolean },
	_flags: { [string]: boolean },
	_tutorialStep: number,
	_jailSeconds: number,
	_bank: number,
	_xp: number,
	_settings: { [string]: any },
}
export type PlayerState = typeof(setmetatable({} :: Fields, PlayerState))

local function validAmount(amount: any): boolean
	return type(amount) == "number" and amount > 0 and amount < 2 ^ 53 and amount % 1 == 0
end

function PlayerState.new(items: { [string]: Item }, options: { capacity: number, cash: number }): PlayerState
	return setmetatable({
		_items = items,
		_capacity = options.capacity,
		_cash = options.cash,
		_entries = {},
		_nextUid = 1,
		_applied = {},
		_owned = {},
		_flags = {},
		_tutorialStep = 1,
		_jailSeconds = 0,
		_bank = 0,
		_xp = 0,
		_settings = {},
	} :: Fields, PlayerState)
end

function PlayerState.getCash(self: PlayerState): number
	return self._cash
end

function PlayerState.getUsedSpace(self: PlayerState): number
	local used = 0
	for _, entry in self._entries do
		used += self._items[entry.itemId].size
	end
	return used
end

function PlayerState.getLootValue(self: PlayerState): number
	local value = 0
	for _, entry in self._entries do
		value += self._items[entry.itemId].value
	end
	return value
end

function PlayerState.isFull(self: PlayerState): boolean
	return self:getUsedSpace() >= self._capacity
end

function PlayerState.canHold(self: PlayerState, itemId: string): boolean
	local item = self._items[itemId]
	return item ~= nil and self:getUsedSpace() + item.size <= self._capacity
end

function PlayerState.addItem(self: PlayerState, itemId: string, txId: string): (boolean, string?)
	if self._applied[txId] then
		return false, "duplicate"
	elseif not self._items[itemId] then
		return false, "unknown_item"
	elseif not self:canHold(itemId) then
		return false, "full"
	end
	self._applied[txId] = true
	table.insert(self._entries, { uid = self._nextUid, itemId = itemId })
	self._nextUid += 1
	return true, nil
end

-- Retire un exemplaire précis. Renvoie l'identifiant de l'objet retiré, ou nil.
function PlayerState.removeItem(self: PlayerState, uid: number): string?
	for index, entry in self._entries do
		if entry.uid == uid then
			table.remove(self._entries, index)
			return entry.itemId
		end
	end
	return nil
end

function PlayerState.credit(self: PlayerState, amount: number, txId: string): (boolean, string?)
	if not validAmount(amount) then
		return false, "invalid_amount"
	elseif self._applied[txId] then
		return false, "duplicate"
	end
	self._applied[txId] = true
	self._cash += amount
	return true, nil
end

function PlayerState.debit(self: PlayerState, amount: number, txId: string): (boolean, string?)
	if not validAmount(amount) then
		return false, "invalid_amount"
	elseif self._applied[txId] then
		return false, "duplicate"
	elseif amount > self._cash then
		return false, "insufficient_cash"
	end
	self._applied[txId] = true
	self._cash -= amount
	return true, nil
end

function PlayerState.getXp(self: PlayerState): number
	return self._xp
end

function PlayerState.addXp(self: PlayerState, amount: number, txId: string): (boolean, string?)
	if not validAmount(amount) then
		return false, "invalid_amount"
	elseif self._applied[txId] then
		return false, "duplicate"
	end
	self._applied[txId] = true
	self._xp += amount
	return true, nil
end

function PlayerState.getBank(self: PlayerState): number
	return self._bank
end

-- Liquide vers banque, en une seule opération.
function PlayerState.deposit(self: PlayerState, amount: number, txId: string): (boolean, string?)
	local ok, reason = self:debit(amount, txId)
	if ok then
		self._bank += amount
	end
	return ok, reason
end

-- Banque vers liquide, en une seule opération.
function PlayerState.withdraw(self: PlayerState, amount: number, txId: string): (boolean, string?)
	if validAmount(amount) and amount > self._bank then
		return false, "insufficient_bank"
	end
	local ok, reason = self:credit(amount, txId)
	if ok then
		self._bank -= amount
	end
	return ok, reason
end

-- Vend exactement les objets demandés, ou aucun. Renvoie le montant reçu.
function PlayerState.sell(self: PlayerState, uids: { number }, txId: string): (boolean, string?, number?)
	local wanted: { [number]: boolean } = {}
	for _, uid in uids do
		if wanted[uid] then
			return false, "duplicate_item"
		end
		wanted[uid] = true
	end
	local total, found, kept = 0, 0, {}
	for _, entry in self._entries do
		if wanted[entry.uid] then
			total += self._items[entry.itemId].value
			found += 1
		else
			table.insert(kept, entry)
		end
	end
	if found == 0 or found ~= #uids then
		return false, "missing_item"
	end
	local ok, reason = self:credit(total, txId)
	if not ok then
		return false, reason
	end
	self._entries = kept
	return true, nil, total
end

function PlayerState.buy(self: PlayerState, product: { id: string, price: number, capacity: number? }, txId: string): (boolean, string?)
	if self._owned[product.id] then
		return false, "already_owned"
	elseif product.capacity and product.capacity <= self._capacity then
		return false, "no_gain"
	end
	local ok, reason = self:debit(product.price, txId)
	if not ok then
		return false, reason
	end
	self._owned[product.id] = true
	if product.capacity then
		self._capacity = math.max(self._capacity, product.capacity)
	end
	return true, nil
end

-- Arrestation : perd une part de l'argent liquide et tout le butin ; garde le matériel et la banque. Renvoie la somme perdue.
function PlayerState.arrest(self: PlayerState, cashShare: number, jailSeconds: number, txId: string): (boolean, string?, number?)
	if self._applied[txId] then
		return false, "duplicate"
	elseif self._jailSeconds > 0 then
		return false, "already_jailed"
	end
	self._applied[txId] = true
	local lost = math.floor(self._cash * math.clamp(cashShare, 0, 1))
	self._cash -= lost
	self._entries = {}
	self._jailSeconds = jailSeconds
	return true, nil, lost
end

-- Contrôle : saisit les objets volés et prend une amende, sans dépasser l'argent liquide.
-- Sans objet volé, rien ne change. Renvoie (nombre d'objets saisis, amende payée).
function PlayerState.confiscate(self: PlayerState, fine: number): (number, number)
	local kept = {}
	for _, entry in self._entries do
		if self._items[entry.itemId].category ~= "stolen" then
			table.insert(kept, entry)
		end
	end
	local seized = #self._entries - #kept
	if seized == 0 then
		return 0, 0
	end
	local paid = math.min(self._cash, fine)
	self._entries = kept
	self._cash -= paid
	return seized, paid
end

function PlayerState.getJailSeconds(self: PlayerState): number
	return self._jailSeconds
end

function PlayerState.setJailSeconds(self: PlayerState, seconds: number)
	self._jailSeconds = math.max(0, seconds)
end

function PlayerState.owns(self: PlayerState, productId: string): boolean
	return self._owned[productId] == true
end

function PlayerState.hasFlag(self: PlayerState, flag: string): boolean
	return self._flags[flag] == true
end

function PlayerState.setFlag(self: PlayerState, flag: string)
	self._flags[flag] = true
end

function PlayerState.getSettings(self: PlayerState): { [string]: any }
	return self._settings
end

-- settings : déjà vérifiés par SettingsRules.
function PlayerState.setSettings(self: PlayerState, settings: { [string]: any })
	self._settings = settings
end

function PlayerState.getTutorialStep(self: PlayerState): number
	return self._tutorialStep
end

function PlayerState.setTutorialStep(self: PlayerState, step: number)
	self._tutorialStep = step
end

-- Données à sauvegarder. Augmenter SAVE_VERSION et convertir dans restore si le format change.
function PlayerState.export(self: PlayerState)
	local items = {}
	for _, entry in self._entries do
		table.insert(items, entry.itemId)
	end
	return {
		version = SAVE_VERSION, cash = self._cash, capacity = self._capacity, items = items,
		owned = table.clone(self._owned), flags = table.clone(self._flags), tutorialStep = self._tutorialStep,
		jailSeconds = self._jailSeconds, bank = self._bank, xp = self._xp, settings = self._settings,
	}
end

-- Remplit un état neuf. Les valeurs manquantes gardent leur défaut ; un objet supprimé du jeu est ignoré.
function PlayerState.restore(self: PlayerState, data: any)
	assert(type(data) == "table" and type(data.version) == "number", "sauvegarde illisible")
	assert(data.version <= SAVE_VERSION, "sauvegarde plus récente que ce serveur")
	self._cash = data.cash or self._cash
	self._capacity = math.max(self._capacity, data.capacity or 0)
	self._owned = table.clone(data.owned or {})
	self._flags = table.clone(data.flags or {})
	self._tutorialStep = data.tutorialStep or 1
	self._jailSeconds = data.jailSeconds or 0
	self._bank = data.bank or 0
	self._xp = data.xp or 0
	self._settings = data.settings or {}
	for _, itemId in data.items or {} do
		if self._items[itemId] then
			table.insert(self._entries, { uid = self._nextUid, itemId = itemId })
			self._nextUid += 1
		end
	end
end

-- Copie envoyée au client : modifier cette copie ne change pas l'état.
function PlayerState.snapshot(self: PlayerState)
	local entries = {}
	for _, entry in self._entries do
		table.insert(entries, { uid = entry.uid, itemId = entry.itemId })
	end
	return {
		cash = self._cash, capacity = self._capacity, used = self:getUsedSpace(), items = entries,
		owned = table.clone(self._owned), xp = self._xp, settings = self._settings,
	}
end

return PlayerState
