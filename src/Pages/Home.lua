-- Home page, mirrors the reference. All callbacks are demo stubs (UI only) — hook your own logic in.
local K = Enum.KeyCode
return function(window)
	local tab = window:CreateTab({ Name = "Home", Icon = "home", Columns = 2 })
	tab:CreateBanner({ Title = "Welcome back!", Subtitle = "Unlock your full potential with UNFLOW." })

	local feats = tab:CreateSection({ Name = "Main Features", Subtitle = "Essential game enhancements", Icon = "star", Column = 1 })
	for _, f in ipairs({
		{ "Auto Farm", "Automatically farm items", true, K.F }, { "Auto Quest", "Complete quests automatically", false, K.T },
		{ "Auto Collect", "Collect drops & chests", true, K.G }, { "Fast Attack", "Reduce attack cooldown", false, K.R },
		{ "Inf Stamina", "Unlimited stamina", true, K.V },
	}) do
		feats:CreateToggle({ Name = f[1], Description = f[2], Default = f[3], Key = f[4], Flag = f[1], OnConfig = function() window:Notify({ Title = f[1], Content = "Config opened (demo)." }) end, Callback = function(v) print(f[1], v) end })
	end

	local ps = tab:CreateSection({ Name = "Player Settings", Subtitle = "Customize your abilities", Icon = "user", Column = 2 })
	ps:CreateSlider({ Name = "Walk Speed", Min = 16, Max = 500, Default = 120, Flag = "WalkSpeed", Callback = print })
	ps:CreateSlider({ Name = "Jump Power", Min = 50, Max = 300, Default = 100, Flag = "JumpPower", Callback = print })
	ps:CreateSlider({ Name = "Gravity", Min = 0, Max = 400, Default = 196, Flag = "Gravity", Callback = print })

	local misc = tab:CreateSection({ Name = "Misc Settings", Subtitle = "Additional customization", Icon = "gear", Column = 2 })
	misc:CreateSlider({ Name = "FOV", Min = 30, Max = 120, Default = 90, Flag = "FOV", Callback = print })
	misc:CreateToggle({ Name = "No Clip", Key = K.C, Flag = "NoClip", OnConfig = function() end, Callback = print })
	misc:CreateToggle({ Name = "Fly", Key = K.Z, Flag = "Fly", OnConfig = function() end, Callback = print })
	return tab
end
