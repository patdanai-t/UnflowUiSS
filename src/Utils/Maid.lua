local Maid = {}
Maid.__index = Maid
function Maid.new() return setmetatable({ _t = {} }, Maid) end
function Maid:Give(x) table.insert(self._t, x) return x end
function Maid:Clean()
	for _, t in ipairs(self._t) do
		local ty = typeof(t)
		if ty == "RBXScriptConnection" then t:Disconnect()
		elseif ty == "Instance" then t:Destroy()
		elseif type(t) == "function" then t()
		elseif type(t) == "table" then
			if t.Disconnect then t:Disconnect() elseif t.Destroy then t:Destroy() elseif t.Cancel then t:Cancel() end
		end
	end
	table.clear(self._t)
end
return Maid
