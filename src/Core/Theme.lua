local root = script.Parent.Parent
local H = require(root.Utils.Helpers)
local Signal = require(root.Utils.Signal)

local function hex(t) local r = {} for k, v in pairs(t) do r[k] = typeof(v) == "string" and Color3.fromHex(v) or v end return r end

local Theme = { Themes = {}, Colors = {}, Name = "Ocean", Changed = Signal.new() }
local binds = setmetatable({}, { __mode = "k" })

Theme.Themes.Ocean = hex({
	Background = "#031C3D", Navy = "#062B55", Panel = "#073D70", Panel2 = "#0B3158",
	Accent = "#00D9FF", AccentLight = "#63EFFF", Electric = "#168BFF",
	Text = "#F2FCFF", Muted = "#91C9E8", Danger = "#E5283C", Success = "#33E07A", Off = "#51667F",
})
Theme.Themes.Midnight = hex({
	Background = "#0A0716", Navy = "#150F2E", Panel = "#2A1B55", Panel2 = "#1B1238",
	Accent = "#B26BFF", AccentLight = "#D5A8FF", Electric = "#6F4BFF",
	Text = "#F6F0FF", Muted = "#B7A5E0", Danger = "#E5283C", Success = "#33E07A", Off = "#5A4F78",
})

function Theme:Register(name, partial) -- e.g. Theme:Register("Custom", {Accent="#FF8800"})
	local full = table.clone(self.Themes.Ocean)
	for k, v in pairs(partial) do full[k] = typeof(v) == "string" and Color3.fromHex(v) or v end
	self.Themes[name] = full
end

function Theme:Refresh(instant)
	for inst, map in pairs(binds) do
		if inst:IsDescendantOf(game) then
			for p, k in pairs(map) do
				if instant then inst[p] = self.Colors[k] else H.Tween(inst, { [p] = self.Colors[k] }, 0.35) end
			end
		end
	end
	self.Changed:Fire()
end

function Theme:Apply(name)
	local def = self.Themes[name]
	if not def then return false end
	self.Name = name
	table.clear(self.Colors)
	for k, v in pairs(def) do self.Colors[k] = v end
	self:Refresh()
	return true
end

function Theme:SetAccent(c, instant)
	self.Colors.Accent = c
	self.Colors.AccentLight = c:Lerp(Color3.new(1, 1, 1), 0.4)
	self:Refresh(instant)
end

function Theme:Bind(inst, map)
	local existing = binds[inst]
	if existing then for k, v in pairs(map) do existing[k] = v end else binds[inst] = table.clone(map) end
	for p, k in pairs(map) do inst[p] = self.Colors[k] end
end

Theme:Apply("Ocean")
return Theme
