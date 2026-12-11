local root = script.Parent.Parent
local H = require(root.Utils.Helpers)
return function(Content, ctx)
	local d = H.New("Frame", { Name = "Divider", Size = UDim2.new(1, 0, 0, 1), BackgroundTransparency = 0.7, BorderSizePixel = 0, Parent = Content })
	ctx.Theme:Bind(d, { BackgroundColor3 = "Accent" })
	return { Frame = d }
end
