--!strict
-- Apparence des vendeurs immobiles, référencés par l'attribut Profile des NpcSpawn.
return {
	fence = { shirt = Color3.fromRGB(60, 60, 65), trousers = Color3.fromRGB(35, 35, 40) },
	cashier = { shirt = Color3.fromRGB(150, 55, 55), trousers = Color3.fromRGB(45, 45, 60) }, -- supérettes (StoreService)
	vendor_tools = { shirt = Color3.fromRGB(95, 80, 60), trousers = Color3.fromRGB(45, 45, 45) },
} :: { [string]: { shirt: Color3, trousers: Color3 } }
