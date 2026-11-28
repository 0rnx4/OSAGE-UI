# OSAGE-UI

OSAGE UI library for Roblox. Monochrome, background image, mobile and PC.

## Load and use (WindUI style)

```lua
local OSAGE = loadstring(game:HttpGet("https://raw.githubusercontent.com/0rnx4/OSAGE-UI/main/main.lua"))()

local Window = OSAGE:CreateWindow({
	Title = "OSAGE UI",
	Subtitle = "original",
})

local Tab = Window:Tab("メイン")
Tab:Toggle("機能", { Flag = "my_toggle", Default = false, Callback = function(v) print(v) end })
Tab:Slider("数値", { Flag = "my_slider", Min = 0, Max = 100, Default = 50, Callback = function(v) print(v) end })
Tab:Button("通知", function() OSAGE:Notify("テスト") end)
```

Running the loadstring alone also opens a demo window after a few seconds.

## Executor compatibility

No executor-specific function is required. Optional capabilities are detected and degrade gracefully:

- GUI parent: PlayerGui first, then CoreGui, then gethui, then the player instance.
- Module sharing: passed directly between modules, getgenv and _G are only fallbacks.
- Fetch: game:HttpGet, HttpGetAsync, then request / syn.request.
- Background file: getcustomasset, getsynasset, then getasset.
- Config save: writefile / readfile / isfile when present, otherwise in-memory only.
- Input: mouse, touch and gamepad through Activated, PreferredInput watched live.

## Background

Put `ui_bg.jpg` in the executor workspace folder, or set `BackgroundAssetId` in `modules/theme.lua`.

## Modules

theme / core / input / storage / notify / elements / window / main

- Layout switches by viewport size, input behaviour switches by PreferredInput (live).
- Compact: larger rows, top tab strip, floating open button.
- Wide: left sidebar, mouse hover and keybind capture, touch equivalents included.
- Settings with a Flag are saved to `osage_config.json`.
