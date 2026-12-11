# UNFLOW UI (Roblox / Luau)

Reusable ocean-glass UI library. Runs as a normal LocalScript/ModuleScript — no executor APIs.

## Executor / GitHub usage
1. Push this repo to GitHub (public). 2. `python3 build.py` regenerates `dist/UNFLOW.lua` (single-file bundle with a built-in `require`) — commit it.
3. Load it: `loadstring(game:HttpGet("https://raw.githubusercontent.com/YOUR_USER/YOUR_REPO/main/dist/UNFLOW.lua"))()` (see `Example/Executor.lua`).
GUI parent order: `gethui()` > CoreGui > PlayerGui. Re-executing replaces the old window. Raw GitHub is cached ~5 min after a push.

## Install (Studio / Rojo)
Copy `src/` into Studio as a ModuleScript named `UNFLOW` (children: Core, Components, Pages, Assets, Utils), e.g. in `ReplicatedStorage`, or sync with Rojo. Run `Example/Demo.client.lua` as a LocalScript.

## API
`UNFLOW:CreateWindow{Name,Subtitle,Logo,Theme,Size,ToggleKey,Username,Badge,Avatar,Parent}` →
`Window:CreateTab{Name,Icon,Columns}` → `Tab:CreateBanner{}` / `Tab:CreateSection{Name,Subtitle,Icon,Column}` →
`Section:Create{Button,Toggle,Slider,Dropdown,Keybind,ColorPicker,Textbox,Label,Paragraph,Divider,Search}`.
Also: `Window:Notify{}`, `Window:SetTheme()`, `Window:GetConfig()/LoadConfig()` (components with `Flag`), `Window.Events.Save/Reset/Unload/Screenshot`, `Window:CreateSidebarSection{}`, `UNFLOW.Theme:Register(name, {Accent="#..."})`.
Toggle extras: `Description`, `Key` (shows chip, also triggers), `OnConfig` (gear button).

## Replacing art (`src/Assets/AssetConfig.lua`)
Upload PNGs and paste `rbxassetid://ID`: `Logo`, `Banner`, `Avatar`, `Water.{TopLeft,TopRight,BottomLeft,BottomRight,BottomMid}`, `Icons.<name>`.
Anything left `""` uses a procedural fallback (text logo with stroke, capsule splashes + floating droplets, lettered icon tiles). These fallbacks are NOT pixel-matched to the reference — the 3D-water logo, character banner and splash art must come from real image assets.

## Notes
- Layout is authored at 1100x720 and scaled with UIScale (fits any viewport, `Size` sets preferred scale).
- Save/Reset work on `Flag`ged components; persisting the config (DataStore) is up to you.
- Screenshot keybind calls CaptureService in a pcall; it may do nothing depending on context.
- Demo callbacks (Auto Farm, Walk Speed, etc.) are UI-only stubs.
