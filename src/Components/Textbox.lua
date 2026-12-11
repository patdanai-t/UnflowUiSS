local root = script.Parent.Parent
local H = require(root.Utils.Helpers)
-- Options: Name, Default, Placeholder, ClearOnFocus, Callback(text, enterPressed), Flag
return function(Content, ctx, o)
	local T = ctx.Theme
	local f = H.Row(Content, ctx, 38, o.Name)
	H.Text(ctx, { Text = o.Name or "Textbox", Position = UDim2.fromOffset(12, 0), Size = UDim2.new(0.4, 0, 1, 0), Font = Enum.Font.GothamBold, Parent = f })
	local tb = H.New("TextBox", { Text = o.Default or "", PlaceholderText = o.Placeholder or "type here...", ClearTextOnFocus = o.ClearOnFocus == true, Font = Enum.Font.GothamMedium, TextSize = 12, Size = UDim2.new(0.5, -10, 0, 26), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), BackgroundTransparency = 0.4, Parent = f })
	T:Bind(tb, { BackgroundColor3 = "Navy", TextColor3 = "Text", PlaceholderColor3 = "Muted" }); H.Corner(8, tb)
	local st = H.Stroke(1.2, 0.5, tb); T:Bind(st, { Color = "Accent" })
	tb.Focused:Connect(function() H.Tween(st, { Transparency = 0 }, 0.12) end)
	tb.FocusLost:Connect(function(enter)
		H.Tween(st, { Transparency = 0.5 }, 0.15)
		if o.Callback then task.spawn(o.Callback, tb.Text, enter) end
	end)
	local obj = { Frame = f }
	function obj:Get() return tb.Text end
	function obj:Set(t, silent) tb.Text = t; if not silent and o.Callback then task.spawn(o.Callback, t, false) end end
	return obj
end
