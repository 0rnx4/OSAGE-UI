# OSAGE-UI

なう original UI library for Roblox. Monochrome, background image, mobile and PC.

## Load

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/0rnx4/OSAGE-UI/main/main.lua"))()
```

## Background

Put `ui_bg.jpg` in the executor workspace folder, or set `BackgroundAssetId` in `modules/theme.lua`.

## Modules

theme / core / input / storage / notify / elements / window / main

- Layout switches by viewport size, input behaviour switches by PreferredInput (live).
- Compact: larger rows, top tab strip, floating open button.
- Wide: left sidebar, mouse hover and keybind capture, touch equivalents included.
- Settings with a Flag are saved to `osage_config.json`.
