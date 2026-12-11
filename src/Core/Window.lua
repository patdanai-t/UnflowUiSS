local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")

local root = script.Parent.Parent
local H = require(root.Utils.Helpers)
local Maid = require(root.Utils.Maid)
local Signal = require(root.Utils.Signal)
local Assets = require(root.Assets.AssetConfig)
local Theme = require(script.Parent.Theme)
local State = require(script.Parent.StateManager)
local Tab = require(script.Parent.Tab)
local Section = require(script.Parent.Section)
local Water = require(script.Parent.Water)
local Notification = require(root.Components.Notification)
local Button = require(root.Components.Button)

local BASE_W, BASE_H = 1100, 720

local Window = {}
Window.__index = Window

function Window.new(o)
	o = o or {}
	local self = setmetatable({}, Window)
	self.Maid = Maid.new()
	self.State = State.new()
	self.Tabs = {}
	self.Visible = true
	self.ToggleKey = o.ToggleKey or Enum.KeyCode.RightShift
	self.UserScale = (o.Size and o.Size.X.Offset or BASE_W) / BASE_W
	self.Events = { Save = Signal.new(), Reset = Signal.new(), Unload = Signal.new(), Screenshot = Signal.new() }
	Theme:Apply(o.Theme or "Ocean")

	local function canParent(p)
		local f = Instance.new("Folder")
		local ok = pcall(function() f.Parent = p end)
		local good = ok and f.Parent == p
		f:Destroy()
		return good
	end
	local function pickParent() -- executor: gethui() > CoreGui > PlayerGui (Studio / normal client)
		local ok, h = pcall(function() return gethui() end)
		if ok and h then return h end
		local ok2, cg = pcall(game.GetService, game, "CoreGui")
		if ok2 and cg and canParent(cg) then return cg end
		return Players.LocalPlayer:WaitForChild("PlayerGui")
	end
	local parent = o.Parent or pickParent()
	local guiName = "UNFLOW_" .. (o.Name or "UI")
	local old = parent:FindFirstChild(guiName)
	if old then old:Destroy() end -- re-executing replaces the old window instead of stacking
	local gui = H.New("ScreenGui", { Name = guiName, ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 100, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = parent })
	self.Gui = gui
	self.Maid:Give(gui)
	self.Ctx = { Theme = Theme, Maid = self.Maid, Window = self, State = self.State, Gui = gui }
	local ctx = self.Ctx

	local main = H.New("Frame", { Name = "Main", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(BASE_W, BASE_H), BackgroundTransparency = 1, Parent = gui })
	self.Main = main
	self.Scale = H.New("UIScale", { Parent = main })

	-- ===== shell =====
	local shell = H.New("Frame", { Name = "Shell", Position = UDim2.fromOffset(0, 70), Size = UDim2.new(1, 0, 1, -70), BackgroundTransparency = 0.12, BorderSizePixel = 0, Parent = main })
	Theme:Bind(shell, { BackgroundColor3 = "Background" })
	H.Corner(26, shell)
	local ss = H.Stroke(3, 0, shell); Theme:Bind(ss, { Color = "Accent" })
	H.New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0, 0.18), Parent = shell })
	self.Shell = shell
	-- soft outer glow: two widening faint strokes
	for i, a in ipairs({ 6, 12 }) do
		local g = H.New("Frame", { Size = UDim2.new(1, a, 1, a), Position = UDim2.fromOffset(-a / 2, -a / 2), BackgroundTransparency = 1, ZIndex = 0, Parent = shell })
		H.Corner(26 + a / 2, g)
		local gs = H.Stroke(3, 0.7 + i * 0.1, g); Theme:Bind(gs, { Color = "Accent" })
	end

	local body = H.New("Frame", { Name = "Body", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = shell })
	self.Body = body

	-- drag region (header)
	local drag = H.New("Frame", { Name = "Drag", Size = UDim2.new(1, 0, 0, 128), BackgroundTransparency = 1, ZIndex = 2, Parent = main })
	local dragging, startPos, origin
	drag.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging, startPos, origin = true, i.Position, main.Position
		end
	end)
	self.Maid:Give(UIS.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - startPos
			main.Position = UDim2.new(origin.X.Scale, origin.X.Offset + d.X, origin.Y.Scale, origin.Y.Offset + d.Y)
		end
	end))
	self.Maid:Give(UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
	end))

	-- ===== header: logo + subtitle =====
	local logoId = o.Logo or Assets.Logo
	if logoId and logoId ~= "" then
		H.New("ImageLabel", { Name = "Logo", Image = logoId, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, -6), Size = UDim2.fromOffset(520, 150), ScaleType = Enum.ScaleType.Fit, ZIndex = 30, Parent = main })
	else
		local t = H.New("TextLabel", { Name = "Logo", Text = "UNFLOW", Font = Enum.Font.GothamBlack, TextSize = 84, TextColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 0), Size = UDim2.fromOffset(520, 100), ZIndex = 30, Parent = main })
		local gr = H.New("UIGradient", { Rotation = 90, Parent = t })
		local ts = H.Stroke(4, 0, t)
		H.OnTheme(ctx, t, function() gr.Color = ColorSequence.new(Color3.new(1, 1, 1), Theme.Colors.AccentLight); ts.Color = Theme.Colors.Electric end)
	end
	H.Text(ctx, { Text = "✦", Position = UDim2.new(0.5, -14, 0, -6), Size = UDim2.fromOffset(28, 28), TextXAlignment = Enum.TextXAlignment.Center, TextSize = 28, TextColor3 = Color3.fromRGB(255, 205, 70), ZIndex = 31, Parent = main }).TextColor3 = Color3.fromRGB(255, 205, 70)
	local pill = H.New("Frame", { Name = "Subtitle", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 82), Size = UDim2.fromOffset(240, 28), BackgroundTransparency = 0.2, ZIndex = 30, Parent = main })
	Theme:Bind(pill, { BackgroundColor3 = "Navy" }); H.Corner(14, pill)
	local ps = H.Stroke(1.5, 0.2, pill); Theme:Bind(ps, { Color = "Accent" })
	H.Text(ctx, { Text = "✦  " .. (o.Subtitle or "Flow Beyond Limits") .. "  ✦", Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, TextSize = 13, ZIndex = 31, Parent = pill })

	-- window controls
	local function ctl(glyph, x, cb)
		local b = H.New("TextButton", { Text = glyph, Font = Enum.Font.GothamBold, TextSize = 18, AutoButtonColor = false, Position = UDim2.new(1, x, 0, 86), Size = UDim2.fromOffset(44, 36), BackgroundTransparency = 0.35, ZIndex = 32, Parent = main })
		Theme:Bind(b, { BackgroundColor3 = "Navy", TextColor3 = "Text" }); H.Corner(9, b)
		local s = H.Stroke(1.5, 0.3, b); Theme:Bind(s, { Color = "Accent" })
		b.MouseEnter:Connect(function() H.Tween(b, { BackgroundTransparency = 0 }, 0.1); H.Tween(s, { Transparency = 0 }, 0.1) end)
		b.MouseLeave:Connect(function() H.Tween(b, { BackgroundTransparency = 0.35 }, 0.15); H.Tween(s, { Transparency = 0.3 }, 0.15) end)
		b.MouseButton1Click:Connect(cb)
	end
	ctl("–", -170, function() self:SetMinimized(not self.Minimized) end)
	ctl("□", -118, function() self:SetMaximized(not self.Maximized) end)
	ctl("×", -66, function() self:Hide(); self:Notify({ Title = "UI hidden", Content = "Press " .. self.ToggleKey.Name .. " to reopen." }) end)

	-- ===== left sidebar =====
	local side = H.New("Frame", { Name = "Sidebar", Position = UDim2.fromOffset(16, 64), Size = UDim2.fromOffset(190, 570), BackgroundTransparency = 1, Parent = body })
	local prof = H.New("Frame", { Size = UDim2.new(1, 0, 0, 116), BackgroundTransparency = 0.2, Parent = side })
	Theme:Bind(prof, { BackgroundColor3 = "Panel2" }); H.Corner(18, prof)
	local pst = H.Stroke(1.5, 0.2, prof); Theme:Bind(pst, { Color = "Accent" })
	local av = H.New("ImageLabel", { Image = o.Avatar or (Assets.Avatar ~= "" and Assets.Avatar) or ("rbxthumb://type=AvatarHeadShot&id=" .. Players.LocalPlayer.UserId .. "&w=150&h=150"), Position = UDim2.fromOffset(12, 14), Size = UDim2.fromOffset(60, 60), BackgroundTransparency = 0.3, Parent = prof })
	Theme:Bind(av, { BackgroundColor3 = "Navy" }); H.Corner(30, av)
	local avs = H.Stroke(2.5, 0, av); Theme:Bind(avs, { Color = "Accent" })
	H.Text(ctx, { Text = o.Username or "UNFLOW", Position = UDim2.fromOffset(82, 22), Size = UDim2.new(1, -90, 0, 18), Font = Enum.Font.GothamBold, TextSize = 14, Parent = prof })
	H.Text(ctx, { Text = o.UserSubtitle or "UI Library", Position = UDim2.fromOffset(82, 40), Size = UDim2.new(1, -90, 0, 14), TextSize = 11, Parent = prof }, "Muted")
	local badge = H.New("Frame", { Position = UDim2.new(0.5, -45, 1, -34), Size = UDim2.fromOffset(90, 22), Parent = prof })
	Theme:Bind(badge, { BackgroundColor3 = "Electric" }); H.Corner(11, badge)
	H.Text(ctx, { Text = o.Badge or "Premium", Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.GothamBold, TextSize = 11, Parent = badge })

	local sbox = H.Row(side, ctx, 34, "Search"); sbox.Position = UDim2.fromOffset(0, 126); H.Corner(17, sbox)
	H.Icon(ctx, sbox, "search", 16, { Position = UDim2.new(0, 12, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), Color = "Muted" })
	local stb = H.New("TextBox", { Text = "", PlaceholderText = "Search...", ClearTextOnFocus = false, Font = Enum.Font.GothamMedium, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1, Position = UDim2.fromOffset(36, 0), Size = UDim2.new(1, -44, 1, 0), Parent = sbox })
	Theme:Bind(stb, { TextColor3 = "Text", PlaceholderColor3 = "Muted" })
	stb:GetPropertyChangedSignal("Text"):Connect(function()
		local q = string.lower(stb.Text)
		for _, t in ipairs(self.Tabs) do t.Nav.Visible = q == "" or string.find(string.lower(t.Name), q, 1, true) ~= nil end
	end)

	self.NavList = H.New("ScrollingFrame", { Position = UDim2.fromOffset(0, 172), Size = UDim2.fromOffset(190, 336), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = side })
	H.List(6, self.NavList)

	local sess = H.Row(side, ctx, 52, "Session"); sess.Position = UDim2.fromOffset(0, 518); H.Corner(14, sess)
	H.Icon(ctx, sess, "clock", 22, { Position = UDim2.new(0, 12, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5) })
	H.Text(ctx, { Text = "Session", Position = UDim2.fromOffset(44, 8), Size = UDim2.fromOffset(80, 16), Font = Enum.Font.GothamBold, TextSize = 12, Parent = sess })
	local timer = H.Text(ctx, { Text = "00:00:00", Position = UDim2.fromOffset(44, 26), Size = UDim2.fromOffset(70, 16), TextSize = 11, Parent = sess }, "Muted")
	local dot = H.New("Frame", { Position = UDim2.new(1, -62, 0.5, -4), Size = UDim2.fromOffset(8, 8), BorderSizePixel = 0, Parent = sess })
	Theme:Bind(dot, { BackgroundColor3 = "Success" }); H.Corner(4, dot)
	H.Text(ctx, { Text = "Active", Position = UDim2.new(1, -50, 0, 0), Size = UDim2.fromOffset(44, 52), TextSize = 11, Parent = sess }, "Success")
	local alive, t0 = true, os.time()
	self.Maid:Give(function() alive = false end)
	task.spawn(function()
		while alive do
			local e = os.time() - t0
			timer.Text = string.format("%02d:%02d:%02d", e // 3600, (e % 3600) // 60, e % 60)
			task.wait(1)
		end
	end)

	-- ===== center pages + right sidebar =====
	self.PageHolder = H.New("Frame", { Name = "Pages", Position = UDim2.fromOffset(218, 64), Size = UDim2.fromOffset(600, 500), BackgroundTransparency = 1, ClipsDescendants = true, Parent = body })
	self.SideList = H.New("ScrollingFrame", { Name = "RightSidebar", Position = UDim2.fromOffset(828, 64), Size = UDim2.fromOffset(256, 500), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = body })
	Theme:Bind(self.SideList, { ScrollBarImageColor3 = "Accent" })
	H.List(12, self.SideList); H.Pad(0, 0, 4, 0, self.SideList)

	-- ===== bottom action bar =====
	local bar = H.Row(body, ctx, 62, "StatusBar"); bar.Position = UDim2.fromOffset(218, 572); bar.Size = UDim2.fromOffset(366, 62); H.Corner(14, bar)
	H.Icon(ctx, bar, "bell", 22, { Position = UDim2.new(0, 14, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), Color = "Muted" })
	local sd = H.New("Frame", { Position = UDim2.fromOffset(46, 14), Size = UDim2.fromOffset(8, 8), BorderSizePixel = 0, Parent = bar })
	Theme:Bind(sd, { BackgroundColor3 = "Success" }); H.Corner(4, sd)
	self.StatusTitle = H.Text(ctx, { Text = "UNFLOW UI Loaded!", Position = UDim2.fromOffset(62, 8), Size = UDim2.new(1, -70, 0, 18), Font = Enum.Font.GothamBold, TextSize = 13, Parent = bar })
	self.StatusBody = H.Text(ctx, { Text = "Enjoy and have fun. Stay safe!", Position = UDim2.fromOffset(62, 30), Size = UDim2.new(1, -70, 0, 16), TextSize = 11, Parent = bar }, "Muted")

	local function bb(name, style, icon, x, cb)
		Button(body, ctx, { Name = name, Style = style, Icon = icon, Position = UDim2.fromOffset(x, 576), Size = UDim2.fromOffset(150, 54), Callback = cb })
	end
	bb("Save", "Primary", "save", 600, function() local cfg = self.State:Export(); self.Events.Save:Fire(cfg); self:Notify({ Title = "Saved", Content = "Configuration captured.", Type = "Success" }) end)
	bb("Reset", "Light", "reset", 764, function() self.State:Reset(); self.Events.Reset:Fire(); self:Notify({ Title = "Reset", Content = "Defaults restored." }) end)
	bb("Unload", "Danger", "power", 928, function() self.Events.Unload:Fire(); self:Destroy() end)

	-- ===== water layer (above everything except toasts) =====
	self.Water = Water.build(main, ctx)

	-- ===== scaling, input =====
	local cam = workspace.CurrentCamera
	local function fit()
		local vp = cam.ViewportSize
		local f = math.min((vp.X - 40) / BASE_W, (vp.Y - 40) / BASE_H)
		self.BaseScale = self.Maximized and f or math.min(f, self.UserScale)
		self.Scale.Scale = self.BaseScale
	end
	self._fit = fit
	fit()
	self.Maid:Give(cam:GetPropertyChangedSignal("ViewportSize"):Connect(fit))

	self.Maid:Give(UIS.InputBegan:Connect(function(i, gpe)
		if self._capturing and i.UserInputType == Enum.UserInputType.Keyboard then
			local cb = self._capturing
			self._capturing = nil
			self._stamp = os.clock()
			cb(i.KeyCode ~= Enum.KeyCode.Escape and i.KeyCode or nil)
			return
		end
		if gpe or self:KeysLocked() then return end
		if i.KeyCode == self.ToggleKey or i.KeyCode == self.AltToggleKey then self:Toggle() end
	end))

	if not o.NoDefaultSidebar then self:_defaultSidebar() end
	self:Show(true)
	return self
end

-- ---- key capture (used by Keybind / Toggle chips) ----
function Window:CaptureKey(cb) self._capturing = cb end
function Window:KeysLocked() return self._capturing ~= nil or (self._stamp and os.clock() - self._stamp < 0.1) end
function Window:SetToggleKey(k) self.ToggleKey = k end

-- ---- visibility ----
function Window:Show(initial)
	self.Visible = true
	self.Main.Visible = true
	self.Scale.Scale = self.BaseScale * 0.88
	H.Tween(self.Scale, { Scale = self.BaseScale }, initial and 0.5 or 0.35, Enum.EasingStyle.Back)
end
function Window:Hide()
	self.Visible = false
	local tw = H.Tween(self.Scale, { Scale = self.BaseScale * 0.88 }, 0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
	tw.Completed:Once(function() if not self.Visible and self.Main then self.Main.Visible = false end end)
end
function Window:Toggle() if self.Visible then self:Hide() else self:Show() end end

function Window:SetMinimized(v)
	self.Minimized = v
	self.Body.Visible = not v
	self.Water.Bottom.Visible = not v
	H.Tween(self.Shell, { Size = v and UDim2.new(1, 0, 0, 64) or UDim2.new(1, 0, 1, -70) }, 0.3)
end
function Window:SetMaximized(v) self.Maximized = v; self._fit(); end

-- ---- API ----
function Window:CreateTab(o)
	local t = Tab.new(self, o or {})
	table.insert(self.Tabs, t)
	if #self.Tabs == 1 then self:SelectTab(t, true) end
	return t
end
function Window:SelectTab(t, instant)
	self.CurrentTab = t
	for _, x in ipairs(self.Tabs) do x:SetActive(x == t, instant) end
end
function Window:CreateSidebarSection(o) return Section.new(self.SideList, self.Ctx, o) end
function Window:Notify(o)
	Notification(self.Gui, self.Ctx, o)
	if o.Title then self.StatusTitle.Text = o.Title; self.StatusBody.Text = o.Content or "" end
end
function Window:GetConfig() return self.State:Export() end
function Window:LoadConfig(t) self.State:Import(t) end
function Window:SetTheme(name) return Theme:Apply(name) end

function Window:Destroy()
	if self.Destroyed then return end
	self.Destroyed = true
	if self._blur then self._blur:Destroy() end
	if self._rainbow then self._rainbow:Disconnect() end
	self.Water.Destroy()
	self.Maid:Clean()
end

-- ---- built-in right sidebar (Appearance + Keybinds, as in the reference) ----
function Window:_defaultSidebar()
	local ap = self:CreateSidebarSection({ Name = "Appearance", Subtitle = "Style & Theme", Icon = "palette", Order = 1 })
	ap:CreateDropdown({ Name = "Theme", Options = { "Ocean", "Midnight" }, Default = "Ocean", Callback = function(n) Theme:Apply(n) end })
	ap:CreateColorPicker({ Name = "Accent Color", Presets = { Color3.fromRGB(22, 139, 255), Color3.fromRGB(178, 107, 255), Color3.fromRGB(0, 217, 255), Color3.fromRGB(0, 170, 255), Color3.fromRGB(242, 252, 255) }, Default = Theme.Colors.Accent, Callback = function(c) if not self._rainbow then Theme:SetAccent(c) end end })
	ap:CreateToggle({ Name = "UI Blur", Default = true, Callback = function(on)
		if on then
			if not self._blur then self._blur = H.New("BlurEffect", { Size = 0, Parent = Lighting }) end
			H.Tween(self._blur, { Size = 12 }, 0.4)
		elseif self._blur then H.Tween(self._blur, { Size = 0 }, 0.3) end
	end })
	ap:CreateToggle({ Name = "Animations", Default = true, Callback = function(on) H.Animations = on; self.Water.SetAnimated(on) end })
	ap:CreateToggle({ Name = "Rainbow Mode", Default = false, Callback = function(on)
		if on and not self._rainbow then
			local acc, last = 0, 0
			self._rainbow = RunService.Heartbeat:Connect(function(dt)
				acc += dt; last += dt
				if last < 0.05 then return end -- 20 Hz is plenty
				last = 0
				Theme:SetAccent(Color3.fromHSV(acc * 0.15 % 1, 0.9, 1), true)
			end)
		elseif not on and self._rainbow then
			self._rainbow:Disconnect(); self._rainbow = nil
		end
	end })

	local kb = self:CreateSidebarSection({ Name = "Keybinds", Subtitle = "Quick controls", Icon = "keyboard", Order = 2 })
	kb:CreateKeybind({ Name = "Open/Close UI", Default = self.ToggleKey, OnConfig = function() end, Callback = function(k) self:SetToggleKey(k) end })
	self.AltToggleKey = Enum.KeyCode.Insert
	kb:CreateKeybind({ Name = "Toggle Menu", Default = Enum.KeyCode.Insert, OnConfig = function() end, Callback = function(k) self.AltToggleKey = k end })
	kb:CreateKeybind({ Name = "Screenshot", Default = Enum.KeyCode.P, OnConfig = function() end, OnPress = function()
		self.Events.Screenshot:Fire()
		pcall(function() game:GetService("CaptureService"):CaptureScreenshot(function() end) end)
	end })
end

return Window
