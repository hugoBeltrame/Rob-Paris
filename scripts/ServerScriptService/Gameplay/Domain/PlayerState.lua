--!strict
-- État d'un joueur : sacoche et argent liquide. Logique pure, sans service Roblox.
-- Chaque gain ou retrait porte un identifiant de transaction (txId) : le même txId
-- n'est jamais appliqué deux fois. Les méthodes renvoient (succès, code d'erreur).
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

function PlayerState.owns(self: PlayerState, productId: string): boolean
	return self._owned[productId] == true
end

function PlayerState.hasFlag(self: PlayerState, flag: string): boolean
	return self._flags[flag] == true
end

function PlayerState.setFlag(self: PlayerState, flag: string)
	self._flags[flag] = true
end

-- Copie envoyée au client : modifier cette copie ne change pas l'état.
function PlayerState.snapshot(self: PlayerState)
	local entries = {}
	for _, entry in self._entries do
		table.insert(entries, { uid = entry.uid, itemId = entry.itemId })
	end
	return { cash = self._cash, capacity = self._capacity, used = self:getUsedSpace(), items = entries, owned = table.clone(self._owned) }
end

return PlayerState
