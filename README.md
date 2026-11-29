# OSAGE UI

Roblox用UIライブラリ。モノクロ基調、背景画像内蔵、モバイルとPC両対応。

## 読み込み

```lua
local OSAGE = loadstring(game:HttpGet("https://raw.githubusercontent.com/0rnx4/OSAGE-UI/main/main.lua"))()
```

単一ファイル版は `standalone.lua` を同じように読み込む。

## 使い方

```lua
local Window = OSAGE:CreateWindow({ Title = "OSAGE UI", Subtitle = "説明" })
local Tab = Window:Tab("メイン")
Tab:Toggle("機能", { Flag = "my_toggle", Default = false, Callback = function(v) end })
Tab:Slider("数値", { Flag = "my_slider", Min = 0, Max = 100, Default = 50, Callback = function(v) end })
Tab:Button("ボタン", function() end)
```

部品: Label / Paragraph / Section / Toggle / Slider / Button / Dropdown / MultiDropdown / Textbox / Keybind / Progress / ColorPicker / Code

## 主な仕様

- Flag付きの設定は自動保存（`osage_config.json`）。起動時、保存値でコールバックが1回発火する
- 全ての設定部品に `Set` / `Get`。`Set(値, true)` はコールバックなしの無音変更
- テーマ: `OSAGE:SetTheme("モノクロ" / "ダーク" / "ライト")`、プロファイル: `OSAGE:SetProfile("名前")`
- 背景は内蔵画像。`BackgroundAssetId` で差し替え可
- 終了は `OSAGE:Unload()`、版は `OSAGE.Version`

## モジュール構成

- 土台: theme / core / assetdata / input / storage
- 部品: kit / basics / toggle / slider / textbox / dropdown / keybind / colorpicker
- 窓と入口: window / main
