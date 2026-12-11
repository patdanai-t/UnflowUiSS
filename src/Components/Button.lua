local root = script.Parent.Parent
local H = require(root.Utils.Helpers)
local UIS_ = nil

-- Styles: Primary (cyan/blue), Light (white/light blue), Danger (red)
return function(Content, ctx, o)
	local T = ctx.Theme
	local style = o.Style or "Primary"
	local btn = H.New("TextButton", {
		Name = o.Name or "Button", Text = "", AutoButtonColor = false, BorderSizePixel = 0, ClipsDescendants = true,
		Size = o.Size or UDim2.new(1, 0, 0, 36), Position = o.Position or UDim2.new(), BackgroundColor3 = Color3.new(1, 1, 1), Parent = Content,
	})
	H.Corner(10, btn)
	local grad = H.New("UIGradient", { Rotation = 90, Parent = btn })
	local stroke = H.Stroke(1.5, 0.3, btn)
	local scale = H.New("UIScale", { Parent = btn })
	local label = H.Text(ctx, { Text = o.Name or "Button", Size = UDim2.fromScale(1, 1), Position = UDim2.fromOffset(o.Icon and 14 or 0, 0), TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.GothamBold, TextSize = 14, Parent = btn })
	local icon
	if o.Icon then
		icon = H.Icon(ctx, btn, o.Icon, 20, { Position = UDim2.new(0, 16, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5) })
		label.Position = UDim2.fromOffset(20, 0)
	end
	H.OnTheme(ctx, btn, function()
		local C = T.Colors
		if style == "Danger" then
			grad.Color = ColorSequence.new(Color3.fromRGB(255, 70, 85), Color3.fromRGB(170, 20, 40))
			stroke.Color = Color3.fromRGB(255, 120, 130)
			label.TextColor3 = Color3.new(1, 1, 1)
		elseif style == "Light" then
			grad.Color = ColorSequence.new(Color3.fromRGB(235, 250, 255), Color3.fromRGB(150, 205, 240))
			stroke.Color = Color3.new(1, 1, 1)
			label.TextColor3 = C.Background
		else
			grad.Color = ColorSequence.new(C.Electric:Lerp(C.AccentLight, 0.2), C.Electric:Lerp(C.Navy, 0.35))
			stroke.Color = C.Accent
			label.TextColor3 = C.Text
		end
	end)
	btn.MouseEnter:Connect(function()
		H.Tween(stroke, { Thickness = 3, Transparency = 0 }, 0.15)
		H.Tween(scale, { Scale = 1.03 }, 0.15)
	end)
	btn.MouseLeave:Connect(function()
		H.Tween(stroke, { Thickness = 1.5, Transparency = 0.3 }, 0.2)
		H.Tween(scale, { Scale = 1 }, 0.2)
	end)
	btn.MouseButton1Down:Connect(function() H.Tween(scale, { Scale = 0.95 }, 0.08) end)
	btn.MouseButton1Up:Connect(function() H.Tween(scale, { Scale = 1.03 }, 0.12, Enum.EasingStyle.Back) end)
	btn.MouseButton1Click:Connect(function() if o.Callback then task.spawn(o.Callback) end end)
	return { Frame = btn, SetText = function(_, t) label.Text = t end, Destroy = function() btn:Destroy() end }
end
