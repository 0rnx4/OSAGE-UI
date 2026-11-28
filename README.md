# OSAGE UI

Roblox用UIライブラリ。モノクロ、背景画像対応、モバイルとPC両対応。

## 使い方

```lua
local OSAGE = loadstring(game:HttpGet("https://raw.githubusercontent.com/0rnx4/OSAGE-UI/main/main.lua"))()

local Window = OSAGE:CreateWindow({
	Title = "OSAGE UI",
	Subtitle = "説明",
})

local Tab = Window:Tab("メイン")
Tab:Toggle("機能", { Flag = "my_toggle", Default = false, Callback = function(v) print(v) end })
Tab:Slider("数値", { Flag = "my_slider", Min = 0, Max = 100, Default = 50, Callback = function(v) print(v) end })
Tab:Button("通知", function() OSAGE:Notify("テスト") end)
```

部品は Label / Paragraph / Section / Toggle / Slider / Button / Dropdown / MultiDropdown / Textbox / Keybind / Progress / ColorPicker。
Toggle と Slider は `Desc` で説明文を付けられ、`Set` / `Get` で後から操作できる。
`CreateWindow` の `ToggleKey` にキー名を渡すと、そのキーで窓を開閉できる（PC用、モバイルは浮動ボタン）。
窓は `Window:Toggle()` / `Window:Select("タブ名")` / `Window:Destroy()` でも操作できる。
Flagを付けた設定は `osage_config.json` に自動保存される。

## 背景画像

executorのワークスペースに `ui_bg.jpg` を置くか、`CreateWindow` で `BackgroundAssetId` を指定する。

## 対応環境

特定のexecutor専用の関数は使っていない。

- GUIの置き場所: PlayerGui → CoreGui → gethui → プレイヤー本体
- 取得: HttpGet → HttpGetAsync → request / syn.request
- 背景: getcustomasset → getsynasset → getasset
- 保存: writefile等が無い環境ではメモリ内のみ
- 入力: マウス、タッチ、パッド（Activated一本化、PreferredInputをライブ監視）

## モジュール

theme / core / input / storage / notify / elements / window / main
