local root = script.Parent.Parent
local H = require(root.Utils.Helpers)
-- Options: Placeholder, OnChange(query). Section:CreateSearch wires this to filter that section's items.
return function(Content, ctx, o)
	local T = ctx.Theme
	local f = H.Row(Content, ctx, 34, "Search")
	f.LayoutOrder = -1
	H.Icon(ctx, f, "search", 16, { Position = UDim2.new(0, 10, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), Color = "Muted" })
	local tb = H.New("TextBox", { Text = "", PlaceholderText = o.Placeholder or "Search...", ClearTextOnFocus = false, Font = Enum.Font.GothamMedium, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1, Position = UDim2.fromOffset(32, 0), Size = UDim2.new(1, -40, 1, 0), Parent = f })
	T:Bind(tb, { TextColor3 = "Text", PlaceholderColor3 = "Muted" })
	tb:GetPropertyChangedSignal("Text"):Connect(function() if o.OnChange then o.OnChange(tb.Text) end end)
	return { Frame = f, Get = function() return tb.Text end, Set = function(_, t) tb.Text = t end }
end
