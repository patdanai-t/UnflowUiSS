local root = script.Parent.Parent
local H = require(root.Utils.Helpers)
return function(Content, ctx, o)
	local lbl = H.Text(ctx, { Text = o.Text or o.Name or "", Size = UDim2.new(1, 0, 0, 22), Parent = Content }, o.Muted and "Muted" or "Text")
	lbl.Name = "Label"
	return { Frame = lbl, Set = function(_, t) lbl.Text = t end, Get = function() return lbl.Text end }
end
