local root = script.Parent.Parent
local H = require(root.Utils.Helpers)

-- Options: Name, Options = {..}, Default, Callback, Flag.  Methods: Get, Set, Refresh(newOptions)
return function(Content, ctx, o)
	local T = ctx.Theme
	local opts = o.Options or {}
	local cur = o.Default or opts[1]
	local open = false
	local f = H.Row(Content, ctx, 38, o.Name)
	f.ClipsDescendants = true

	local head = H.New("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 38), Parent = f })
	H.Text(ctx, { Text = o.Name or "Dropdown", Position = UDim2.fromOffset(12, 0), Size = UDim2.new(0.5, 0, 1, 0), Font = Enum.Font.GothamBold, Parent = head })
	local valLbl = H.Text(ctx, { Text = tostring(cur or ""), Position = UDim2.new(1, -30, 0, 0), AnchorPoint = Vector2.new(1, 0), Size = UDim2.new(0.45, 0, 1, 0), TextXAlignment = Enum.TextXAlignment.Right, TextSize = 12, Parent = head }, "AccentLight")
	local arrow = H.Text(ctx, { Text = "v", Position = UDim2.new(1, -12, 0.5, 0), AnchorPoint = Vector2.new(1, 0.5), Size = UDim2.fromOffset(12, 12), TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.GothamBold, TextSize = 11, Parent = head }, "Muted")

	local list = H.New("ScrollingFrame", { Position = UDim2.fromOffset(6, 42), Size = UDim2.new(1, -12, 1, -48), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = f })
	H.List(2, list)

	local obj = { Frame = f }
	local function height() return 38 + math.min(#opts, 6) * 28 + 8 end
	local function setOpen(v)
		open = v
		H.Tween(f, { Size = UDim2.new(1, 0, 0, v and height() or 38) }, 0.22)
		H.Tween(arrow, { Rotation = v and 180 or 0 }, 0.2)
	end
	function obj:Get() return cur end
	function obj:Set(v, silent)
		cur = v
		valLbl.Text = tostring(v)
		setOpen(false)
		if not silent and o.Callback then task.spawn(o.Callback, v) end
	end
	function obj:Refresh(newOpts)
		opts = newOpts
		for _, c in ipairs(list:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
		for i, name in ipairs(opts) do
			local b = H.New("TextButton", { Text = tostring(name), AutoButtonColor = false, Font = Enum.Font.GothamMedium, TextSize = 12, Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 0.6, LayoutOrder = i, Parent = list })
			T:Bind(b, { BackgroundColor3 = "Navy", TextColor3 = "Text" }); H.Corner(7, b)
			b.MouseEnter:Connect(function() H.Tween(b, { BackgroundTransparency = 0.2 }, 0.1) end)
			b.MouseLeave:Connect(function() H.Tween(b, { BackgroundTransparency = 0.6 }, 0.15) end)
			b.MouseButton1Click:Connect(function() obj:Set(name) end)
		end
		if open then setOpen(true) end
	end
	head.MouseButton1Click:Connect(function() setOpen(not open) end)
	obj:Refresh(opts)
	return obj
end
