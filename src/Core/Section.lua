local root = script.Parent.Parent
local H = require(root.Utils.Helpers)
local Theme = require(script.Parent.Theme)

local Section = {}
Section.__index = Section

local Comps = {}
for _, n in ipairs({ "Button", "Toggle", "Slider", "Dropdown", "Keybind", "ColorPicker", "Textbox", "Label", "Paragraph", "Divider" }) do
	Comps[n] = require(root.Components[n])
end
local Search = require(root.Components.Search)

function Section.new(parent, ctx, o)
	local self = setmetatable({ Ctx = ctx, Items = {} }, Section)
	local f = H.New("Frame", { Name = o.Name or "Section", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BorderSizePixel = 0, BackgroundTransparency = 0.25, LayoutOrder = o.Order or 0, Parent = parent })
	Theme:Bind(f, { BackgroundColor3 = "Navy" })
	H.Corner(14, f)
	local st = H.Stroke(1.5, 0.35, f); Theme:Bind(st, { Color = "Accent" })
	H.New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0.0, 0.25), Parent = f })
	H.List(0, f)
	self.Frame = f

	local head = H.New("Frame", { Name = "Header", Size = UDim2.new(1, 0, 0, 54), BackgroundTransparency = 1, LayoutOrder = 0, Parent = f })
	H.Icon(ctx, head, o.Icon or "star", 26, { Position = UDim2.fromOffset(14, 14) })
	H.Text(ctx, { Text = o.Name or "Section", Position = UDim2.fromOffset(52, 8), Size = UDim2.new(1, -60, 0, 20), Font = Enum.Font.GothamBold, TextSize = 15, Parent = head })
	if o.Subtitle then H.Text(ctx, { Text = o.Subtitle, Position = UDim2.fromOffset(52, 29), Size = UDim2.new(1, -60, 0, 14), TextSize = 11, Parent = head }, "AccentLight") end
	local line = H.New("Frame", { Size = UDim2.new(1, -24, 0, 1), Position = UDim2.new(0, 12, 1, -1), BackgroundTransparency = 0.8, BorderSizePixel = 0, Parent = head })
	Theme:Bind(line, { BackgroundColor3 = "Accent" })

	local c = H.New("Frame", { Name = "Content", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 1, Parent = f })
	H.Pad(10, 8, 10, 10, c)
	H.List(6, c)
	self.Content = c
	return self
end

for name, mod in pairs(Comps) do
	Section["Create" .. name] = function(self, o)
		o = o or {}
		local obj = mod(self.Content, self.Ctx, o)
		if o.Name then table.insert(self.Items, { Name = o.Name, Frame = obj.Frame }) end
		if o.Flag and obj.Get then self.Ctx.State:Register(o.Flag, obj) end
		return obj
	end
end

function Section:CreateSearch(o)
	o = o or {}
	o.OnChange = function(q)
		q = string.lower(q)
		for _, it in ipairs(self.Items) do it.Frame.Visible = q == "" or string.find(string.lower(it.Name), q, 1, true) ~= nil end
	end
	return Search(self.Content, self.Ctx, o)
end

function Section:Destroy() self.Frame:Destroy() end
return Section
