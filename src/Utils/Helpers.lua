local TweenService = game:GetService("TweenService")
local Assets = require(script.Parent.Parent.Assets.AssetConfig)
local H = { Animations = true }

function H.New(class, props, children)
	local o = Instance.new(class)
	local parent
	for k, v in pairs(props or {}) do
		if k == "Parent" then parent = v else o[k] = v end
	end
	for _, c in ipairs(children or {}) do c.Parent = o end
	if parent then o.Parent = parent end
	return o
end

function H.Tween(o, props, t, style, dir)
	local tw = TweenService:Create(o, TweenInfo.new(H.Animations and (t or 0.2) or 0, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end

function H.Corner(r, parent) return H.New("UICorner", { CornerRadius = typeof(r) == "UDim" and r or UDim.new(0, r), Parent = parent }) end
function H.Stroke(th, tr, parent) return H.New("UIStroke", { Thickness = th, Transparency = tr or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = parent }) end
function H.Pad(l, t, r, b, parent) return H.New("UIPadding", { PaddingLeft = UDim.new(0, l), PaddingTop = UDim.new(0, t or l), PaddingRight = UDim.new(0, r or l), PaddingBottom = UDim.new(0, b or t or l), Parent = parent }) end
function H.List(pad, parent, dir) return H.New("UIListLayout", { Padding = UDim.new(0, pad or 0), SortOrder = Enum.SortOrder.LayoutOrder, FillDirection = dir or Enum.FillDirection.Vertical, Parent = parent }) end
function H.Grad(c0, c1, rot, parent) return H.New("UIGradient", { Color = ColorSequence.new(c0, c1), Rotation = rot or 90, Parent = parent }) end

function H.Text(ctx, props, key)
	props.BackgroundTransparency = 1
	props.BorderSizePixel = 0
	props.Font = props.Font or Enum.Font.GothamMedium
	props.TextSize = props.TextSize or 13
	props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
	local t = H.New("TextLabel", props)
	ctx.Theme:Bind(t, { TextColor3 = key or "Text" })
	return t
end

-- Row: base card used by most components
function H.Row(parent, ctx, height, name)
	local f = H.New("Frame", { Name = name or "Row", Size = UDim2.new(1, 0, 0, height), BackgroundTransparency = 0.3, BorderSizePixel = 0, Parent = parent })
	ctx.Theme:Bind(f, { BackgroundColor3 = "Panel2" })
	H.Corner(10, f)
	local s = H.Stroke(1, 0.7, f)
	ctx.Theme:Bind(s, { Color = "Accent" })
	return f
end

-- Run fn now and whenever the theme changes (auto-disconnects with the instance)
function H.OnTheme(ctx, inst, fn)
	fn()
	local c = ctx.Theme.Changed:Connect(fn)
	inst.Destroying:Connect(function() c:Disconnect() end)
end

-- Icon: ImageLabel when an asset id is configured, lettered placeholder tile otherwise
function H.Icon(ctx, parent, name, size, props)
	props = props or {}
	local id = Assets.Icons[name]
	if id and id ~= "" then
		local i = H.New("ImageLabel", { Name = "Icon", Image = id, BackgroundTransparency = 1, Size = UDim2.fromOffset(size, size), Position = props.Position or UDim2.new(), AnchorPoint = props.AnchorPoint or Vector2.zero, Parent = parent })
		ctx.Theme:Bind(i, { ImageColor3 = props.Color or "Text" })
		return i
	end
	local f = H.New("Frame", { Name = "Icon", Size = UDim2.fromOffset(size, size), Position = props.Position or UDim2.new(), AnchorPoint = props.AnchorPoint or Vector2.zero, BackgroundTransparency = 0.6, BorderSizePixel = 0, Parent = parent })
	ctx.Theme:Bind(f, { BackgroundColor3 = "Electric" })
	H.Corner(size / 3, f)
	H.Text(ctx, { Text = string.upper(string.sub(name, 1, 1)), Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.GothamBold, TextSize = math.max(10, size * 0.5), Parent = f }, props.Color)
	return f
end

return H
