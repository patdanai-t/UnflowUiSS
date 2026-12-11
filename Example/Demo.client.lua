-- LocalScript. Put the `src` folder in ReplicatedStorage as a ModuleScript named "UNFLOW".
local UNFLOW = require(game:GetService("ReplicatedStorage"):WaitForChild("UNFLOW"))

local Window = UNFLOW:CreateWindow({
	Name = "UNFLOW", Subtitle = "Flow Beyond Limits", Theme = "Ocean",
	Size = UDim2.fromOffset(1100, 720), ToggleKey = Enum.KeyCode.RightShift,
	-- Logo = "rbxassetid://YOUR_LOGO",
})

UNFLOW.Pages.All(Window)             -- Home (reference page) + Combat/Visuals/Player/World/Utility/Settings

Window.Events.Save:Connect(function(cfg) print("save", cfg) end)   -- persist cfg yourself (DataStore etc.)
Window:Notify({ Title = "UNFLOW UI Loaded!", Content = "Enjoy and have fun. Stay safe!", Type = "Success" })

-- Custom page with the raw API:
local Tab = Window:CreateTab({ Name = "Custom", Icon = "utility" })
local Sec = Tab:CreateSection({ Name = "Hello", Subtitle = "Your own stuff" })
Sec:CreateButton({ Name = "Example Button", Callback = function() print("Clicked") end })
