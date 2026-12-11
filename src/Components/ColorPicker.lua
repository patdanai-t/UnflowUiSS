local root = script.Parent.Parent
local H = require(root.Utils.Helpers)
local UIS = game:GetService("UserInputService")

-- Options: Name, Default (Color3), Presets = {Color3,..} (circle row, like the reference), Callback(Color3), Flag
-- The last circle opens a custom H/S/V editor.
return function(Content, ctx, o)
	local T = ctx.Theme
	local color = o.Default or T.Colors.Accent
	local h, s, v = color:ToHSV()
	local presets = o.Presets
	local base = presets and 68 or 38
	local PANEL = 84
	local f = H.Row(Content, ctx, base, o.Name)
	f.ClipsDescendants = true
	local open = false

	H.Text(ctx, { Text = o.Name or "Color", Position = UDim2.fromOffset(12, presets and 6 or 0), Size = UDim2.new(0.6, 0, 0, presets and 22 or 38), Font = Enum.Font.GothamBold, Parent = f })
	local obj = { Frame = f }
	local function setHSV(nh, ns, nv, silent)
		h, s, v = nh, ns, nv
		color = Color3.fromHSV(h, s, v)
		if obj._refresh then obj._refresh() end
		if not silent and o.Callback then task.spawn(o.Callback, color) end
	end

	local function circle(parent, c, x, y, size)
		local b = H.New("TextButton", { Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(size, size), Position = UDim2.fromOffset(x, y), BackgroundColor3 = c, Parent = parent })
		H.Corner(size / 2, b)
		local st = H.Stroke(2, 1, b); st.Color = Color3.new(1, 1, 1)
		b.MouseEnter:Connect(function() H.Tween(st, { Transparency = 0.2 }, 0.1) end)
		b.MouseLeave:Connect(function() H.Tween(st, { Transparency = 1 }, 0.15) end)
		return b, st
	end

	local preview, pst
	if presets then
		for i, c in ipairs(presets) do
			local b = circle(f, c, 12 + (i - 1) * 40, 32, 28)
			b.MouseButton1Click:Connect(function() setHSV(c:ToHSV()) end)
		end
		preview = circle(f, color, 12 + #presets * 40, 32, 28)
	else
		preview = circle(f, color, 0, 0, 22); preview.AnchorPoint = Vector2.new(1, 0.5); preview.Position = UDim2.new(1, -12, 0, 19)
	end
	preview.MouseButton1Click:Connect(function()
		open = not open
		H.Tween(f, { Size = UDim2.new(1, 0, 0, base + (open and PANEL or 0)) }, 0.22)
	end)

	-- H / S / V bars
	local bars, active = {}, nil
	local function mkBar(i, grad)
		local bar = H.New("TextButton", { Text = "", AutoButtonColor = false, Position = UDim2.fromOffset(12, base + 8 + (i - 1) * 24), Size = UDim2.new(1, -24, 0, 12), BackgroundColor3 = Color3.new(1, 1, 1), Parent = f })
		H.Corner(6, bar)
		local g = H.New("UIGradient", { Parent = bar })
		local knob = H.New("Frame", { Size = UDim2.fromOffset(6, 18), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), BackgroundColor3 = Color3.new(1, 1, 1), Parent = bar })
		H.Corner(3, knob); H.Stroke(1, 0.2, knob).Color = Color3.new(0, 0, 0)
		bar.InputBegan:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then active = i; bars[i].set(inp.Position.X) end
		end)
		bars[i] = { bar = bar, grad = g, knob = knob, set = function(x)
			local a = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
			if i == 1 then setHSV(a, s, v) elseif i == 2 then setHSV(h, a, v) else setHSV(h, s, a) end
		end }
	end
	for i = 1, 3 do mkBar(i) end
	local rainbow = {}
	for i = 0, 6 do table.insert(rainbow, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6, 1, 1))) end
	bars[1].grad.Color = ColorSequence.new(rainbow)

	function obj._refresh()
		bars[2].grad.Color = ColorSequence.new(Color3.fromHSV(h, 0, v), Color3.fromHSV(h, 1, v))
		bars[3].grad.Color = ColorSequence.new(Color3.new(0, 0, 0), Color3.fromHSV(h, s, 1))
		bars[1].knob.Position = UDim2.fromScale(h, 0.5)
		bars[2].knob.Position = UDim2.fromScale(s, 0.5)
		bars[3].knob.Position = UDim2.fromScale(v, 0.5)
		H.Tween(preview, { BackgroundColor3 = color }, 0.1)
	end
	ctx.Maid:Give(UIS.InputChanged:Connect(function(i)
		if active and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then bars[active].set(i.Position.X) end
	end))
	ctx.Maid:Give(UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then active = nil end
	end))

	function obj:Get() return color end
	function obj:Set(c, silent) local a, b, d = c:ToHSV(); setHSV(a, b, d, silent) end
	obj._refresh()
	return obj
end
