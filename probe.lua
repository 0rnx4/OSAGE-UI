-- OSAGE slider probe: visual diagnostics (screenshot-based)
local OSAGE = loadstring(game:HttpGet("https://raw.githubusercontent.com/0rnx4/OSAGE-UI/main/main.lua"))()
local win = OSAGE:CreateWindow({ Title = "検証", Subtitle = "slider probe" })
local tab = win:Tab("検証")
local s1 = tab:Slider("テスト1", { Min = 0, Max = 100, Default = 30, Flag = "probe_s1" })
local s2 = tab:Slider("テスト2", { Min = 0.7, Max = 1.4, Step = 0.05, Decimals = 2, Default = 0.9 })
local function parts(s)
	local lab, knob, fill
	for _, d in ipairs(s.Frame:GetDescendants()) do
		if d:IsA("TextLabel") and d.Size.X.Offset == 48 then lab = d end
		if d:IsA("Frame") and d.Size.X.Offset == 18 and d.Size.Y.Offset == 18 then knob = d end
		if d:IsA("Frame") and d.Size.Y.Scale == 1 and d.Size.Y.Offset == 0 and d.Size.X.Offset == 0 then fill = d end
	end
	return lab, knob, fill
end
local st = tab:Stat("状態", { Value = "..." })
tab:Button("42にする", function() s1.Set(42) end)
tab:Button("閉じる", function() win:Destroy() end)
task.spawn(function()
	while true do
		local l1, k1, f1 = parts(s1)
		local l2 = parts(s2)
		st.Set(("1 Get=%s lab=%s knob=%s fill=%s | 2 Get=%s lab=%s"):format(
			tostring(s1.Get()), l1 and l1.Text or "?",
			k1 and tostring(math.floor(k1.Position.X.Scale * 100 + 0.5)) or "?",
			f1 and tostring(math.floor(f1.Size.X.Scale * 100 + 0.5)) or "?",
			tostring(s2.Get()), l2 and l2.Text or "?"))
		task.wait(0.3)
	end
end)
