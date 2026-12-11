-- Replace "" with "rbxassetid://<id>" to use real art. Empty = built-in procedural fallback.
return {
	Logo   = "",  -- 3D-water "UNFLOW" logo (≈ 640x200 PNG)
	Banner = "",  -- welcome banner art (≈ 600x120, character/water)
	Avatar = "",  -- sidebar avatar; empty = local player's headshot
	Water = {     -- splash sprites. Empty = procedural capsules + droplets
		TopLeft = "", TopRight = "", BottomLeft = "", BottomRight = "", BottomMid = "", Droplet = "",
	},
	-- Icon ids by name. Empty = lettered placeholder tile.
	Icons = {
		home = "", combat = "", visuals = "", player = "", world = "", utility = "", settings = "",
		star = "", user = "", palette = "", keyboard = "", gear = "", clock = "", bell = "",
		save = "", reset = "", power = "", search = "",
	},
}
