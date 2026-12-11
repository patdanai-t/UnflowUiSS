local root = script.Parent.Parent
local H = require(root.Utils.Helpers)
local UIS = game:GetService("UserInputService")

-- Options: Name, Min, Max, Default, Increment, Callback, Flag
return function(Content, ctx, o)
	local T = ctx.Theme
	local min, max, inc = o.Min or 0, o.Max or 100, o.Increment or 1
	local value = math.clamp(o.Default or min, min, max)
	local f = H.Row(Content, ctx, 48, o.Name)

	H.Text(ctx, { Text = o.Name or "Slider", Position = UDim2.fromOffset(12, 4), Size = UDim2.new(0.6, 0, 0, 18), Font = Enum.Font.GothamBold, Parent = f })
	local valLbl = H.Text(ctx, { Position = UDim2.new(1, -12, 0, 4), AnchorPoint = Vector2.new(1, 0), Size = UDim2.fromOffset(60, 18), TextXAlignment = Enum.TextXAlignment.Right, TextSize = 12, Parent = f }, "Muted")

	local track = H.New("Frame", { Position = UDim2.fromOffset(12, 33), Size = UDim2.new(1, -92, 0, 6), BorderSizePixel = 0, BackgroundTransparency = 0.4, Parent = f })
	T:Bind(track, { BackgroundColor3 = "Off" }); H.Corner(3, track)
	local fill = H.New("Frame", { Size = UDim2.fromScale(0, 1), BorderSizePixel = 0, Parent = track })
	T:Bind(fill, { BackgroundColor3 = "Accent" }); H.Corner(3, fill)
	local handle = H.New("Frame", { Size = UDim2.fromOffset(16, 16), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 2, Parent = track })
	H.Corner(8, handle)
	local hs = H.Stroke(2, 0, handle); T:Bind(hs, { Color = "Accent" })
	local hit = H.New("TextButton", { Text = "", BackgroundTransparency = 1, Position = UDim2.fromOffset(-6, -10), Size = UDim2.new(1, 12, 1, 20), ZIndex = 3, Parent = track })

	local function mkBtn(txt, xoff)
		local b = H.New("TextButton", { Text = txt, Font = Enum.Font.GothamBold, TextSize = 14, AutoButtonColor = false, Size = UDim2.fromOffset(22, 22), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, xoff, 0, 36), BackgroundTransparency = 0.4, Parent = f })
		T:Bind(b, { BackgroundColor3 = "Navy", TextColor3 = "Text" }); H.Corner(11, b)
		local s = H.Stroke(1, 0.4, b); T:Bind(s, { Color = "Accent" })
		b.MouseEnter:Connect(function() H.Tween(s, { Transparency = 0 }, 0.12) end)
		b.MouseLeave:Connect(function() H.Tween(s, { Transparency = 0.4 }, 0.15) end)
		return b
	end
	local minus, plus = mkBtn("–", -38), mkBtn("+", -10)

	local obj = { Frame = f }
	local dragging = false
	local function apply(v, silent, animate)
		v = math.clamp(math.floor(v / inc + 0.5) * inc, min, max)
		local changed = v ~= value
		value = v
		local a = (max == min) and 0 or (v - min) / (max - min)
		valLbl.Text = inc < 1 and string.format("%.2f", v) or tostring(v)
		local d = animate and 0.12 or 0
		H.Tween(fill, { Size = UDim2.fromScale(a, 1) }, d)
		H.Tween(handle, { Position = UDim2.fromScale(a, 0.5) }, d)
		if changed and not silent and o.Callback then task.spawn(o.Callback, v) end
	end
	function obj:Get() return value end
	function obj:Set(v, silent) apply(v, silent, true) end
	local function fromX(x) apply(min + (max - min) * math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)) end

	hit.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			H.Tween(handle, { Size = UDim2.fromOffset(20, 20) }, 0.1)
			fromX(i.Position.X)
		end
	end)
	ctx.Maid:Give(UIS.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then fromX(i.Position.X) end
	end))
	ctx.Maid:Give(UIS.InputEnded:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
			dragging = false
			H.Tween(handle, { Size = UDim2.fromOffset(16, 16) }, 0.12)
		end
	end))
	minus.MouseButton1Click:Connect(function() obj:Set(value - inc) end)
	plus.MouseButton1Click:Connect(function() obj:Set(value + inc) end)
	apply(value, true)
	return obj
end
