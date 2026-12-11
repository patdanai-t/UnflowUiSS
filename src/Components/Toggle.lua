local root = script.Parent.Parent
local H = require(root.Utils.Helpers)
local UIS = game:GetService("UserInputService")

-- Options: Name, Description, Default, Callback, Key (KeyCode chip, also triggers toggle), OnConfig (gear button), Flag
return function(Content, ctx, o)
	local T = ctx.Theme
	local card = o.Description ~= nil
	local f = H.Row(Content, ctx, card and 54 or 38, o.Name)
	local state = o.Default == true
	local key = o.Key

	local x = 10
	local gear
	if o.OnConfig then
		gear = H.New("TextButton", { Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(26, 26), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -x, 0.5, 0), BackgroundTransparency = 0.5, Parent = f })
		T:Bind(gear, { BackgroundColor3 = "Navy" }); H.Corner(13, gear)
		H.Icon(ctx, gear, "gear", 14, { Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Color = "Muted" })
		gear.MouseButton1Click:Connect(function() task.spawn(o.OnConfig) end)
		x += 32
	end
	local chip
	if key then
		chip = H.New("TextButton", { Text = key.Name, AutoButtonColor = false, Font = Enum.Font.GothamBold, TextSize = 12, Size = UDim2.fromOffset(34, 26), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -x, 0.5, 0), BackgroundTransparency = 0.4, Parent = f })
		T:Bind(chip, { BackgroundColor3 = "Navy", TextColor3 = "Text" }); H.Corner(7, chip)
		local cs = H.Stroke(1.2, 0.2, chip); T:Bind(cs, { Color = "Accent" })
		chip.Size = UDim2.fromOffset(math.max(34, #key.Name * 8 + 14), 26)
		x += chip.Size.X.Offset + 8
	end
	local sw = H.New("TextButton", { Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(46, 24), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -x, 0.5, 0), Parent = f })
	H.Corner(12, sw)
	local knob = H.New("Frame", { Size = UDim2.fromOffset(18, 18), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 0), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Parent = sw })
	H.Corner(9, knob)
	x += 54

	local title = H.Text(ctx, { Text = o.Name or "Toggle", Position = UDim2.new(0, 12, 0, card and 9 or 0), Size = UDim2.new(1, -x - 12, 0, card and 18 or 38), Font = Enum.Font.GothamBold, Parent = f })
	if card then H.Text(ctx, { Text = o.Description, Position = UDim2.new(0, 12, 0, 28), Size = UDim2.new(1, -x - 12, 0, 14), TextSize = 11, Parent = f }, "Muted") end

	local function render(instant)
		local col = state and T.Colors.Electric or T.Colors.Off
		local d = instant and 0 or 0.18
		H.Tween(sw, { BackgroundColor3 = col }, d)
		H.Tween(knob, { Position = state and UDim2.new(1, -21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0) }, d, Enum.EasingStyle.Back)
	end
	H.OnTheme(ctx, sw, function() render(true) end)

	local obj = { Frame = f }
	function obj:Get() return state end
	function obj:Set(v, silent)
		state = v and true or false
		render()
		if not silent and o.Callback then task.spawn(o.Callback, state) end
	end
	sw.MouseButton1Click:Connect(function() obj:Set(not state) end)
	if chip then
		chip.MouseButton1Click:Connect(function()
			chip.Text = "..."
			ctx.Window:CaptureKey(function(k)
				key = k or key
				chip.Text = key.Name
			end)
		end)
		ctx.Maid:Give(UIS.InputBegan:Connect(function(i, gpe)
			if gpe or ctx.Window:KeysLocked() then return end
			if i.KeyCode == key then obj:Set(not state) end
		end))
	end
	return obj
end
