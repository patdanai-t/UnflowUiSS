-- Generic pages for the remaining nav items — shows every component type. Replace with your own content.
return function(window, name)
	local tab = window:CreateTab({ Name = name, Icon = string.lower(name), Columns = 1 })
	local s = tab:CreateSection({ Name = name, Subtitle = "Components demo", Icon = string.lower(name) })
	s:CreateSearch({ Placeholder = "Filter " .. name .. " options..." })
	s:CreateToggle({ Name = name .. " Toggle", Description = "Example toggle", Flag = name .. "T", Callback = print })
	s:CreateButton({ Name = "Example Button", Callback = function() window:Notify({ Title = name, Content = "Clicked", Type = "Success" }) end })
	s:CreateDropdown({ Name = "Select Option", Options = { "Option 1", "Option 2", "Option 3" }, Default = "Option 1", Flag = name .. "D", Callback = print })
	s:CreateTextbox({ Name = "Textbox", Placeholder = "type...", Callback = print })
	s:CreateKeybind({ Name = "Keybind", Default = Enum.KeyCode.H, Callback = print })
	s:CreateColorPicker({ Name = "Color", Default = Color3.fromRGB(0, 217, 255), Callback = print })
	s:CreateDivider()
	s:CreateLabel({ Text = "A label", Muted = true })
	s:CreateParagraph({ Title = "Paragraph", Content = "Wrapped text block for descriptions, changelogs and notes." })
	return tab
end
