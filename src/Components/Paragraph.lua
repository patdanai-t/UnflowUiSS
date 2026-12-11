local root = script.Parent.Parent
local H = require(root.Utils.Helpers)
-- Options: Title, Content
return function(Content, ctx, o)
	local f = H.Row(Content, ctx, 0, o.Title)
	f.AutomaticSize = Enum.AutomaticSize.Y
	H.Pad(12, 10, 12, 10, f)
	H.List(4, f)
	local t = H.Text(ctx, { Text = o.Title or "", Size = UDim2.new(1, 0, 0, 16), Font = Enum.Font.GothamBold, LayoutOrder = 1, Parent = f })
	local c = H.Text(ctx, { Text = o.Content or "", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, TextSize = 12, TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = 2, Parent = f }, "Muted")
	return { Frame = f, SetTitle = function(_, x) t.Text = x end, SetContent = function(_, x) c.Text = x end }
end
