local root = script.Parent.Parent
local H = require(root.Utils.Helpers)
local UIS = game:GetService("UserInputService")

-- Options: Name, Default (KeyCode), Callback(Key) on rebind, OnPress(Key) when key is pressed, Flag
return function(Content, ctx, o)
	local T = ctx.Theme
	local key = o.Default or Enum.KeyCode.Unknown
	local f = H.Row(Content, ctx, 38, o.Name)
	H.Text(ctx, { Text = o.Name or "Keybind", Position = UDim2.fromOffset(12, 0), Size = UDim2.new(0.5, 0, 1, 0), Font = Enum.Font.GothamBold, Parent = f })

	local chip = H.New("TextButton", { Text = key.Name, AutoButtonColor = false, Font = Enum.Font.GothamBold, TextSize = 12, Size = UDim2.fromOffset(90, 26), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, o.OnConfig and -44 or -10, 0.5, 0), BackgroundTransparency = 0.4, Parent = f })
	T:Bind(chip, { BackgroundColor3 = "Navy", TextColor3 = "Text" }); H.Corner(8, chip)
	local cs = H.Stroke(1.2, 0.2, chip); T:Bind(cs, { Color = "Accent" })
	if o.OnConfig then
		local g = H.New("TextButton", { Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(26, 26), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), BackgroundTransparency = 0.5, Parent = f })
		T:Bind(g, { BackgroundColor3 = "Navy" }); H.Corner(13, g)
		H.Icon(ctx, g, "gear", 14, { Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Color = "Muted" })
		g.MouseButton1Click:Connect(function() task.spawn(o.OnConfig) end)
	end

	local obj = { Frame = f }
	function obj:Get() return key end
	function obj:Set(k, silent)
		key = k
		chip.Text = k.Name
		if not silent and o.Callback then task.spawn(o.Callback, k) end
	end
	chip.MouseButton1Click:Connect(function()
		chip.Text = "press a key..."
		H.Tween(cs, { Transparency = 0 }, 0.1)
		ctx.Window:CaptureKey(function(k)
			H.Tween(cs, { Transparency = 0.2 }, 0.1)
			if k then obj:Set(k) else chip.Text = key.Name end
		end)
	end)
	ctx.Maid:Give(UIS.InputBegan:Connect(function(i, gpe)
		if gpe or ctx.Window:KeysLocked() then return end
		if i.KeyCode == key and key ~= Enum.KeyCode.Unknown and o.OnPress then task.spawn(o.OnPress, key) end
	end))
	return obj
end
