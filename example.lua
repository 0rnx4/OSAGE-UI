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
	Options = { "ガラス", "モノクロ", "ダーク", "ライト", "ミッドナイト" },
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

local Extra = Window:Tab("拡張")
Extra:SetBadge(2)
local Fps = Extra:Graph("FPSグラフ", { Min = 0, Max = 240 })
Extra:Stat("FPS", { Value = 60, Suffix = " fps" })
Extra:Toggle("バインド付きトグル", {
	Flag = "ex_bind",
	Bind = true,
	Default = false,
	Callback = function(v) print("バインド", v) end,
})
Extra:HoldButton("長押しボタン", {
	HoldTime = 0.6,
	Desc = "押し続けると実行される",
	Callback = function() print("長押し実行") end,
})
Extra:Button("入力ダイアログ", {
	Callback = function()
		Window:Prompt({
			Title = "入力",
			Text = "名前を入力してください",
			Input = true,
			Placeholder = "名前",
			Buttons = {
				{ Text = "やめる" },
				{ Text = "決定", Callback = function(t) print("入力", t) end },
			},
		})
	end,
})
local ExTable = Extra:Table("スコア表", { Columns = { "名前", "点数" } })
ExTable.SetRows({ { "プレイヤー1", 1200 }, { "プレイヤー2", 950 } })
Extra:DateInput("日付", { Flag = "ex_date", Default = "2026-12-03" })
Extra:NumberPad("暗証番号", { Callback = function(v) print("PIN", v) end })
Extra:Banner("新しい部品が増えました", { Dismiss = true })
Extra:Radio("モード選択", { Flag = "ex_radio", Options = { "通常", "高速", "省電力" }, Default = "通常" })
Extra:Stepper("回数", { Flag = "ex_step", Min = 0, Max = 10, Default = 3 })
local ExList = Extra:List("項目リスト", { Flag = "ex_list" })
ExList.Add("サンプル")
local ExLog = Extra:Log("ログ", {})
ExLog.Add("起動しました")
Extra:Rating("評価", { Flag = "ex_rating", Default = 3 })
Extra:Divider()
Extra:Button("設定をコピー", {
	Callback = function()
		local s = OSAGE:ExportConfig()
		if s and setclipboard then setclipboard(s) end
		print("設定", s)
	end,
})

local Design = Window:Tab("デザイン")

Design:Label("テーマ（最初からある5色）")
Design:Dropdown("テーマ", {
	Options = { "ガラス", "モノクロ", "ダーク", "ライト", "ミッドナイト" },
	Default = "ガラス",
	Callback = function(v) OSAGE:SetTheme(v) end,
})

Design:Label("自分の色を作る（足りない色はガラスで補完）")
Design:Button("紫テーマを作って使う", {
	Callback = function()
		OSAGE:RegisterTheme("むらさき", {
			Bg = Color3.fromRGB(24, 18, 38),
			Panel = Color3.fromRGB(88, 70, 140),
			PanelDark = Color3.fromRGB(196, 181, 253),
			Text = Color3.fromRGB(240, 238, 255),
			Sub = Color3.fromRGB(178, 168, 220),
		})
		OSAGE:SetTheme("むらさき")
	end,
})

Design:Label("背景と濃さ")
Design:Slider("ベールの濃さ", {
	Min = 0, Max = 1, Default = 0.74, Step = 0.02, Decimals = 2,
	Callback = function(v) Window:SetVeil(v) end,
})
Design:Dropdown("背景の見せ方", {
	Options = { "通常", "薄く", "オフ" },
	Default = "通常",
	Callback = function(v) Window:SetBackground(v) end,
})
