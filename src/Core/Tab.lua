local root = script.Parent.Parent
local H = require(root.Utils.Helpers)
local Theme = require(script.Parent.Theme)
local Section = require(script.Parent.Section)
local Assets = require(root.Assets.AssetConfig)

local Tab = {}
Tab.__index = Tab

function Tab.new(window, o)
	local self = setmetatable({ Window = window, Name = o.Name or "Tab", Sections = {}, Columns = o.Columns or 1 }, Tab)
	local ctx = window.Ctx

	local nav = H.New("TextButton", { Name = self.Name, Text = "", AutoButtonColor = false, Size = UDim2.new(1, 0, 0, 42), BackgroundTransparency = 1, BorderSizePixel = 0, LayoutOrder = #window.Tabs + 1, Parent = window.NavList })
	H.Corner(12, nav)
	Theme:Bind(nav, { BackgroundColor3 = "Electric" })
	local ns = H.Stroke(1.5, 1, nav); Theme:Bind(ns, { Color = "Accent" })
	local icon = H.Icon(ctx, nav, o.Icon or string.lower(self.Name), 22, { Position = UDim2.new(0, 14, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5) })
	local lbl = H.Text(ctx, { Text = self.Name, Position = UDim2.fromOffset(48, 0), Size = UDim2.new(1, -56, 1, 0), Font = Enum.Font.GothamBold, TextSize = 14, Parent = nav }, "Muted")
	self.Nav, self.NavStroke, self.NavLabel = nav, ns, lbl

	local page = H.New("ScrollingFrame", { Name = self.Name, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y, Visible = false, Parent = window.PageHolder })
	Theme:Bind(page, { ScrollBarImageColor3 = "Accent" })
	H.List(12, page)
	H.Pad(0, 0, 6, 8, page)
	self.Page = page

	nav.MouseEnter:Connect(function() if window.CurrentTab ~= self then H.Tween(nav, { BackgroundTransparency = 0.8 }, 0.12) end end)
	nav.MouseLeave:Connect(function() if window.CurrentTab ~= self then H.Tween(nav, { BackgroundTransparency = 1 }, 0.15) end end)
	nav.MouseButton1Click:Connect(function() window:SelectTab(self) end)
	return self
end

function Tab:SetActive(on, instant)
	local d = instant and 0 or 0.22
	H.Tween(self.Nav, { BackgroundTransparency = on and 0.05 or 1 }, d)
	H.Tween(self.NavStroke, { Transparency = on and 0.1 or 1 }, d)
	self.Window.Ctx.Theme:Bind(self.NavLabel, { TextColor3 = on and "Text" or "Muted" })
	self.Page.Visible = on
	if on and not instant then
		self.Page.Position = UDim2.fromOffset(18, 0)
		H.Tween(self.Page, { Position = UDim2.new() }, 0.3)
	end
end

function Tab:CreateBanner(o)
	local b = H.New("Frame", { Name = "Banner", Size = UDim2.new(1, 0, 0, 120), BorderSizePixel = 0, LayoutOrder = 0, ClipsDescendants = true, Parent = self.Page })
	Theme:Bind(b, { BackgroundColor3 = "Electric" })
	H.Corner(14, b)
	H.Grad(Color3.fromRGB(10, 70, 140), Color3.fromRGB(30, 170, 255), 0, b)
	local st = H.Stroke(2, 0.1, b); Theme:Bind(st, { Color = "Accent" })
	local img = o.Image or Assets.Banner
	if img and img ~= "" then H.New("ImageLabel", { Image = img, Size = UDim2.fromScale(1, 1), ScaleType = Enum.ScaleType.Crop, BackgroundTransparency = 1, Parent = b }) end
	H.Text(self.Window.Ctx, { Text = o.Title or "Welcome back!", Position = UDim2.fromOffset(40, 28), Size = UDim2.new(0.6, 0, 0, 36), Font = Enum.Font.GothamBlack, TextSize = 28, Parent = b })
	H.Text(self.Window.Ctx, { Text = o.Subtitle or "", Position = UDim2.fromOffset(40, 68), Size = UDim2.new(0.7, 0, 0, 18), TextSize = 13, Parent = b }, "AccentLight")
	return b
end

function Tab:_columns()
	if self.ColFrames then return self.ColFrames end
	local holder = H.New("Frame", { Name = "Columns", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 1, Parent = self.Page })
	H.New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder, Parent = holder })
	self.ColFrames = {}
	for i = 1, self.Columns do
		local col = H.New("Frame", { Name = "Col" .. i, Size = UDim2.new(1 / self.Columns, -12 * (self.Columns - 1) / self.Columns, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = i, Parent = holder })
		H.List(12, col)
		self.ColFrames[i] = col
	end
	return self.ColFrames
end

function Tab:CreateSection(o)
	o = o or {}
	local cols = self:_columns()
	local s = Section.new(cols[math.clamp(o.Column or 1, 1, self.Columns)], self.Window.Ctx, o)
	table.insert(self.Sections, s)
	return s
end

return Tab
