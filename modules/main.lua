local S = _G.__OSAGE

local Lib = { Created = false }
S.Lib = Lib

local function buildDemo(win)
	local main = win:Tab("メイン")
	main:Label("背景つきオリジナルUI")
	main:Toggle("機能トグル", { Flag = "demo_toggle", Default = false, Callback = function(v) print("toggle", v) end })
	main:Slider("数値スライダー", { Flag = "demo_slider", Min = 0, Max = 100, Default = 50, Callback = function(v) print("slider", v) end })
	main:Dropdown("選択肢", { Flag = "demo_drop", Options = { "A", "B", "C" }, Callback = function(v) print("drop", v) end })
	main:Button("通知テスト", function() S.Notify.Push("テスト通知") end)
	local misc = win:Tab("その他")
	misc:Textbox("入力欄", { Flag = "demo_text", Placeholder = "入力", Callback = function(v) print("text", v) end })
	misc:Keybind("キー実行", { Flag = "demo_key", Default = "None", Callback = function() S.Notify.Push("キー実行") end })
	local cfg = win:Tab("設定")
	cfg:Dropdown("背景", { Options = { "通常", "薄く", "オフ" }, Default = "通常", Callback = function(v) S.Window.SetBackground(v) end })
	cfg:Slider("UIサイズ", { Min = 75, Max = 130, Default = 100, Callback = function(v) win.Scale.Scale = v / 100 end })
	cfg:Button("UIを閉じる", function() win.Gui:Destroy() end)
end

function Lib.CreateWindow(opts)
	Lib.Created = true
	return S.Window.Create(opts)
end

function Lib.Notify(text)
	S.Notify.Push(text)
end

task.spawn(function()
	task.wait(3)
	if not Lib.Created then
		local win = Lib.CreateWindow({ Title = "OSAGE UI" })
		buildDemo(win)
	end
end)

if getgenv then pcall(function() getgenv().OSAGEUI = Lib end) end
pcall(function() _G.OSAGEUI = Lib end)
return Lib
