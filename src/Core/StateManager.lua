-- Flag registry: lets Save / Reset / Load work across every component that has a `Flag`.
local SM = {}
SM.__index = SM
function SM.new() return setmetatable({ items = {} }, SM) end
function SM:Register(flag, obj) self.items[flag] = { obj = obj, default = obj:Get() } end
function SM:Reset() for _, it in pairs(self.items) do it.obj:Set(it.default) end end
function SM:Export()
	local t = {}
	for flag, it in pairs(self.items) do
		local v = it.obj:Get()
		if typeof(v) == "Color3" then v = { __c = { v.R, v.G, v.B } }
		elseif typeof(v) == "EnumItem" then v = { __e = v.Name } end
		t[flag] = v
	end
	return t
end
function SM:Import(t)
	for flag, v in pairs(t) do
		local it = self.items[flag]
		if it then
			if type(v) == "table" and v.__c then v = Color3.new(v.__c[1], v.__c[2], v.__c[3])
			elseif type(v) == "table" and v.__e then v = Enum.KeyCode[v.__e] end
			it.obj:Set(v)
		end
	end
end
return SM
