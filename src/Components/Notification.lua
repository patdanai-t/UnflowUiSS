local root = script.Parent.Parent
local H = require(root.Utils.Helpers)
-- Toast: slides in from the right, slides out after Duration. Options: Title, Content, Duration, Type = "Info"|"Success"|"Error"
return function(gui, ctx, o)
	local T = ctx.Theme
	local holder = gui:FindFirstChild("Toasts")
	if not holder then
		holder = H.New("Frame", { Name = "Toasts", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -20, 0, 20), Size = UDim2.new(0, 300, 1, -40), BackgroundTransparency = 1, Parent = gui })
		H.New("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Right, Parent = holder })
	end
	local wrap = H.New("Frame", { Size = UDim2.fromOffset(300, 64), BackgroundTransparency = 1, Parent = holder })
	local card = H.New("Frame", { Size = UDim2.fromScale(1, 1), Position = UDim2.fromOffset(330, 0), BackgroundTransparency = 0.1, BorderSizePixel = 0, Parent = wrap })
	T:Bind(card, { BackgroundColor3 = "Navy" }); H.Corner(12, card)
	local st = H.Stroke(1.5, 0.2, card); T:Bind(st, { Color = "Accent" })
	local bar = H.New("Frame", { Size = UDim2.new(0, 4, 1, -16), Position = UDim2.fromOffset(8, 8), BorderSizePixel = 0, Parent = card })
	T:Bind(bar, { BackgroundColor3 = o.Type == "Success" and "Success" or o.Type == "Error" and "Danger" or "Accent" }); H.Corner(2, bar)
	H.Text(ctx, { Text = o.Title or "Notification", Position = UDim2.fromOffset(22, 8), Size = UDim2.new(1, -32, 0, 18), Font = Enum.Font.GothamBold, TextSize = 14, Parent = card })
	H.Text(ctx, { Text = o.Content or "", Position = UDim2.fromOffset(22, 28), Size = UDim2.new(1, -32, 0, 28), TextSize = 12, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Parent = card }, "Muted")
	H.Tween(card, { Position = UDim2.new() }, 0.4, Enum.EasingStyle.Back)
	task.delay(o.Duration or 4, function()
		if not card.Parent then return end
		local tw = H.Tween(card, { Position = UDim2.fromOffset(330, 0) }, 0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		tw.Completed:Once(function() wrap:Destroy() end)
	end)
	return { Frame = wrap }
end
