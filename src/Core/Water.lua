-- Water decoration layer. Uses AssetConfig.Water sprites when set, otherwise builds
-- capsule "splash fingers" + droplets procedurally. Kept separate from functional UI.
local root = script.Parent.Parent
local H = require(root.Utils.Helpers)
local Assets = require(root.Assets.AssetConfig)

local Water = {}

local function blob(parent, ctx, x, y, w, h, rot, z)
	local f = H.New("Frame", { Size = UDim2.fromOffset(w, h), Position = UDim2.fromOffset(x, y), AnchorPoint = Vector2.new(0.5, 0.5), Rotation = rot or 0, BorderSizePixel = 0, BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = z or 21, Parent = parent })
	H.Corner(UDim.new(0.5, 0), f)
	local g = H.New("UIGradient", { Rotation = 90, Parent = f })
	local s = H.Stroke(1.5, 0.15, f)
	H.OnTheme(ctx, f, function()
		local C = ctx.Theme.Colors
		g.Color = ColorSequence.new(Color3.new(1, 1, 1):Lerp(C.AccentLight, 0.3), C.Accent:Lerp(C.Electric, 0.4))
		s.Color = C.AccentLight
	end)
	return f
end

-- finger layout (dx, dy, w, h, rot) in a local 120x120 box, opening "up-right"
local FINGERS = { { 0, 0, 34, 74, 20 }, { 22, -16, 22, 62, 38 }, { 40, 6, 18, 48, 62 }, { -16, -6, 16, 44, -6 }, { 8, 14, 44, 30, 80 } }
local DROPS = { { 52, -34, 10 }, { 66, -10, 7 }, { -22, -38, 8 }, { 34, -56, 6 } }

local function splash(layer, ctx, anims, x, y, scale, flipX, flipY)
	local fx, fy = flipX and -1 or 1, flipY and -1 or 1
	for _, f in ipairs(FINGERS) do
		blob(layer, ctx, x + f[1] * scale * fx, y + f[2] * scale * fy, f[3] * scale, f[4] * scale, f[5] * fx * fy, 21)
	end
	for _, d in ipairs(DROPS) do
		local b = blob(layer, ctx, x + d[1] * scale * fx, y + d[2] * scale * fy, d[3] * scale, d[3] * scale * 1.25, 0, 22)
		local base = b.Position
		local tw = game:GetService("TweenService"):Create(b, TweenInfo.new(1.6 + math.random() * 1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true, math.random()), { Position = base + UDim2.fromOffset(0, -7) })
		table.insert(anims, tw)
	end
end

local function sprite(layer, id, x, y, w, h)
	return H.New("ImageLabel", { Image = id, BackgroundTransparency = 1, Size = UDim2.fromOffset(w, h), Position = UDim2.fromOffset(x, y), ZIndex = 21, Parent = layer })
end

-- parent is the 1100x720 Main frame
function Water.build(parent, ctx)
	local layer = H.New("Frame", { Name = "Water", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 20, Parent = parent })
	local bottom = H.New("Frame", { Name = "Bottom", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 20, Parent = layer })
	local anims = {}
	local W = Assets.Water
	local hasSprites = W.TopLeft ~= "" or W.TopRight ~= "" or W.BottomLeft ~= "" or W.BottomRight ~= ""
	if hasSprites then
		if W.TopLeft ~= "" then sprite(layer, W.TopLeft, -20, 20, 260, 220) end
		if W.TopRight ~= "" then sprite(layer, W.TopRight, 860, 20, 260, 220) end
		if W.BottomLeft ~= "" then sprite(bottom, W.BottomLeft, -20, 500, 260, 240) end
		if W.BottomRight ~= "" then sprite(bottom, W.BottomRight, 860, 500, 260, 240) end
		if W.BottomMid ~= "" then sprite(bottom, W.BottomMid, 700, 640, 120, 90) end
	else
		-- crest along the top border (taller toward the logo)
		for i = 0, 34 do
			local x = 60 + i * 28.5
			local nearCenter = 1 - math.abs(x - 550) / 550
			local h = 14 + nearCenter * 16 + math.sin(i * 1.3) * 5
			blob(layer, ctx, x, 70 - h / 4, 34, h + 8, math.sin(i) * 12, 21)
		end
		splash(layer, ctx, anims, 30, 110, 1.0, false, false)   -- top-left
		splash(layer, ctx, anims, 1070, 110, 1.0, true, false)  -- top-right
		splash(bottom, ctx, anims, 40, 640, 0.9, false, true)   -- bottom-left
		splash(bottom, ctx, anims, 1060, 640, 0.9, true, true)  -- bottom-right
		splash(bottom, ctx, anims, 790, 692, 0.5, false, true)  -- small one by the Save button
	end
	local obj = { Layer = layer, Bottom = bottom }
	function obj.SetAnimated(on) for _, t in ipairs(anims) do if on then t:Play() else t:Pause() end end end
	function obj.Destroy() for _, t in ipairs(anims) do t:Cancel() end end
	obj.SetAnimated(true)
	return obj
end

return Water
