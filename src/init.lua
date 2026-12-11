-- UNFLOW UI — Roblox Luau UI library. Place this ModuleScript with its folders (Core, Components, Pages, Assets, Utils) as children.
local UNFLOW = { Version = "1.0.0" }
UNFLOW.Theme = require(script.Core.Theme)
UNFLOW.Pages = require(script.Pages)

function UNFLOW:CreateWindow(o)
	return require(script.Core.Window).new(o)
end

return UNFLOW
