local OSAGE = loadstring(game:HttpGet("https://raw.githubusercontent.com/0rnx4/OSAGE-UI/main/main.lua"))()

local Window = OSAGE:CreateWindow({
	Title = "サンプル",
	Subtitle = "OSAGE UI",
	Config = "sample",
	ToggleKey = "RightShift",
})

local Main = Window:Tab("メイン")

Main:Label("基本の部品")
Main:Toggle("トグル", {
	Flag = "ex_toggle",
	Default = false,
	Desc = "オンオフを切り替える",
	Callback = function(v) print("トグル", v) end,
})
Main:Slider("スライダー", {
	Flag = "ex_slider",
	Min = 0, Max = 100, Default = 50, Step = 1, Suffix = "%",
	Callback = function(v) print("スライダー", v) end,
})
Main:Dropdown("ドロップダウン", {
	Flag = "ex_drop",
	Options = { "りんご", "みかん", "ぶどう" },
	Default = "りんご",
	Callback = function(v) print("選択", v) end,
})
Main:MultiDropdown("複数選択", {
	Flag = "ex_multi",
	Options = { "A", "B", "C", "D" },
	Callback = function(v) print("複数", table.concat(v, ",")) end,
})
Main:Textbox("テキスト", {
	Flag = "ex_text",
	Default = "",
	Placeholder = "入力してください",
	Callback = function(v) print("テキスト", v) end,
})
Main:Textbox("数値", {
	Flag = "ex_num",
	Number = true,
	Default = 10,
	Callback = function(v) print("数値", v) end,
})
Main:Keybind("キーバインド", {
	Flag = "ex_key",
	Default = "Q",
	Mode = "切替",
	Callback = function(v) print("キー", v) end,
})
Main:ColorPicker("色", {
	Flag = "ex_color",
	Default = Color3.fromRGB(90, 140, 255),
	Callback = function(c, a) print("色", c, a) end,
})
Main:Button("ボタン", {
	Desc = "押すと実行される",
	Callback = function() print("押された") end,
})
Main:Button("危険なボタン", {
	DoubleClick = true,
	Callback = function() print("2回押しで実行") end,
})

local Bar = Main:Progress("進捗", { Default = 0 })
Main:Slider("進捗連動", {
	Min = 0, Max = 100, Default = 0,
	Callback = function(v) Bar.Set(v) end,
})

local Sec = Main:Section("折りたたみ")
Sec:Toggle("中のトグル", { Flag = "ex_sec", Default = true })
Sec:Label("セクションの中身")

Main:Paragraph("段落テキスト。説明文をそのまま置ける。")
Main:Code("print('hello')")

local Settings = Window:Tab("設定")
Settings:Dropdown("テーマ", {
	Options = { "モノクロ", "ダーク", "ライト", "ミッドナイト" },
	Default = "モノクロ",
	Callback = function(v) OSAGE:SetTheme(v) end,
})
Settings:Slider("大きさ", {
	Min = 50, Max = 150, Default = 90, Suffix = "%",
	Callback = function(v) Window:SetScale(v / 100) end,
})
Settings:Button("確認ダイアログ", {
	Callback = function()
		Window:Prompt({
			Title = "確認",
			Text = "実行しますか？",
			Buttons = {
				{ Text = "やめる" },
				{ Text = "実行", Callback = function() print("実行した") end },
			},
		})
	end,
})
Settings:Button("アンロード", {
	Callback = function() OSAGE:Unload() end,
})
