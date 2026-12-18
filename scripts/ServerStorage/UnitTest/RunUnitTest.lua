-- Lance les tests de ServerStorage.UnitTest.Cases. Pendant un test en jeu (serveur) :
-- require(game.ServerStorage.UnitTest.RunUnitTest)(filtre)
local expect = {}
function expect.equal(actual, expected)
	if actual ~= expected then
		error(`attendu {expected}, obtenu {actual}`, 2)
	end
end
function expect.throws(fn)
	if pcall(fn) then
		error("une erreur était attendue", 2)
	end
end

return function(filter)
	local totals = { run = 0, passed = 0, failures = {} }
	for _, module in script.Parent.Cases:GetChildren() do
		if not filter or string.find(module.Name, filter, 1, true) then
			require(module)({
				expect = expect,
				test = function(name, fn)
					totals.run += 1
					local ok, err = pcall(fn)
					if ok then
						totals.passed += 1
					else
						table.insert(totals.failures, `{module.Name} > {name} : {err}`)
						warn(`[FAIL] {module.Name} > {name} : {err}`)
					end
				end,
			})
		end
	end
	print(`[SUMMARY] {totals.run} tests, {totals.passed} réussis, {#totals.failures} échoués`)
	return totals
end
