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

部品は Label / Paragraph / Section / Toggle / Slider / Button / Dropdown / MultiDropdown / Textbox / Keybind / Progress / ColorPicker / Code。

- `Tooltip`（ホバー説明）と `Depend` は全ての部品で使える。`Desc`（説明文）は Paragraph 以外の全ての部品で使える
- `Depend = { Flag = "フラグ名", Value = true }` で、他の設定の値に応じて表示・非表示を切り替えられる
- 全ての設定部品は `Set` / `Get` で後から操作できる。`Set(値, true)` でコールバックなしの無音変更。Slider は `Decimals` で小数対応
- Dropdown と MultiDropdown は戻り値の `SetOptions({ ... })` で選択肢を後から差し替えられる（今の値が消える場合は自動で先頭に移る）
- ライブラリの版は `OSAGE.Version` で確認できる
- Dropdown は選択肢が多いと自動で検索欄が出る
- Keybind は `Mode` で「実行」「切替」「長押し」の3方式。タッチでは方式ごとにタップ操作へ置き換わる
- テーマは `OSAGE:SetTheme("ダーク")` で生成済みのUIごと即切替（モノクロ / ダーク / ライト）
- 設定プロファイルは `OSAGE:SetProfile("名前")` でファイルごと切替、全ての部品が即再描画される
- 独自部品は `OSAGE:RegisterElement("名前", function(ctx, text, opt) ... end)` で追加できる（タブ作成前に登録。ctx.card / ctx.titleIn など標準の組み立て道具が使える）
- `CreateWindow` の `ToggleKey` にキー名を渡すと、そのキーで窓を開閉できる（PC用、モバイルは浮動ボタン）
- 窓は右下のつまみでリサイズできる。タブが多い場合はタブ欄がスクロールする
- 窓は `Window:Toggle()` / `Window:Select("タブ名")` / `Window:Destroy()` でも操作できる。背景は `Window:SetBackground("通常" / "薄く" / "オフ")`
- Keybind は戻り値に `GetState()`（切替・長押しの状態）と `SetValue("キー名", "モード")` がある
- 終了は `OSAGE:Unload()`
- 高度な色選択: 色相スライダー（虹グラデーション）+ RGB + 透明度 + 16進入力 + プリセット
- セクションは見出しタップで折りたたみ。ドロップダウンの選択肢は初回表示時にだけ生成される（起動が軽い）
- タブにアイコン画像を付けられる: `Window:Tab("名前", "rbxassetid://...")`。開閉コールバック `OnOpen` / `OnClose` 対応
- 互換: `AddToggle` 等の別名や、Fluent式の `Value` / `Rounding` / `Values` という引数名でも書ける。Dropdown の `Multi = true` も使える
- `Window:SetScale(1.2)` で拡大率を変更でき、自動で保存される。前回のプロファイルは自動で読み込まれる
- 色は透明度と16進入力（#RRGGBB）対応。`Code` 部品はワンタップコピー、二度押し確認ボタンは `DoubleClick = true`
- 確認ダイアログは `Window:Prompt({ Title = "確認", Text = "消しますか", Buttons = { { Text = "はい", Callback = function() end }, { Text = "いいえ" } } })`
- Slider は `Suffix` で単位、Textbox は `Number = true` で数値専用にできる
- ColorPicker にはプリセット色つき
Flagを付けた設定は `osage_config.json` に自動保存される。

## 背景画像

背景画像はスクリプトに内蔵されているので、置く物は何もない。差し替えたい場合は `CreateWindow` で `BackgroundAssetId` を指定するか、ワークスペースに `ui_bg.jpg` を置く（内蔵より優先されるのは AssetId のみ）。

## 対応環境

特定のexecutor専用の関数は使っていない。

- GUIの置き場所: PlayerGui → CoreGui → gethui → プレイヤー本体
- 取得: HttpGet → HttpGetAsync → request / syn.request
- 背景: getcustomasset → getsynasset → getasset
- 保存: writefile等が無い環境ではメモリ内のみ
- 入力: マウス、タッチ、パッド（Activated一本化、PreferredInputをライブ監視）

## モジュール

theme / core / input / storage / notify / elements / selects / pickers / window / main
