-- Prebuilt pages matching the reference. Usage: UNFLOW.Pages.Home(window), UNFLOW.Pages.Build(window, "Combat")
local Pages = {}
Pages.Home = require(script.Home)
function Pages.Build(window, name) return require(script.Others)(window, name) end
function Pages.All(window)
	Pages.Home(window)
	for _, n in ipairs({ "Combat", "Visuals", "Player", "World", "Utility", "Settings" }) do Pages.Build(window, n) end
end
return Pages
