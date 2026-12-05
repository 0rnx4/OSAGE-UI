-- OSAGE probe2: capture the exact error that kills Slider construction
local OSAGE = loadstring(game:HttpGet("https://raw.githubusercontent.com/0rnx4/OSAGE-UI/main/main.lua"))()
local win = OSAGE:CreateWindow({ Title = "検証2", Subtitle = "probe2" })
local tab = win:Tab("検証")
local function chunks(st, tag, msg)
	msg = tostring(msg)
	for i = 1, 4 do
		local part = string.sub(msg, (i - 1) * 36 + 1, i * 36)
		if part == "" then break end
		tab:Stat(tag .. i, { Value = part })
	end
end
local ok1, err1 = pcall(function()
	return tab:Slider("テスト1", { Min = 0, Max = 100, Default = 30, Flag = "probe_s1" })
end)
tab:Stat("結果1", { Value = ok1 and "OK" or "ERR" })
if not ok1 then chunks(nil, "err", err1) end
local ok2, err2 = pcall(function()
	return tab:Slider("テスト2", { Min = 0.7, Max = 1.4, Step = 0.05, Decimals = 2, Default = 0.9 })
end)
tab:Stat("結果2", { Value = ok2 and "OK" or "ERR" })
if not ok2 then chunks(nil, "e2-", err2) end
local ok3, err3 = pcall(function()
	return tab:Toggle("トグル", { Default = true })
end)
tab:Stat("結果T", { Value = ok3 and "OK" or "ERR" })
if not ok3 then chunks(nil, "eT-", err3) end
