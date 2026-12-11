-- Replace YOUR_USER/YOUR_REPO with your GitHub path (repo must be public).
local UNFLOW = loadstring(game:HttpGet("https://raw.githubusercontent.com/YOUR_USER/YOUR_REPO/main/dist/UNFLOW.lua"))()

local Window = UNFLOW:CreateWindow({
	Name = "UNFLOW", Subtitle = "Flow Beyond Limits", Theme = "Ocean",
	ToggleKey = Enum.KeyCode.RightShift,
	-- Logo = "rbxassetid://YOUR_LOGO",
})

UNFLOW.Pages.All(Window)
Window.Events.Save:Connect(function(cfg) print("save", cfg) end)
Window:Notify({ Title = "UNFLOW UI Loaded!", Content = "Enjoy and have fun. Stay safe!", Type = "Success" })
