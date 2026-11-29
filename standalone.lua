local Lib = (function(...)
local S = select(1, ...) or _G.__OSAGE
if not S then S = {} end
pcall(function() _G.__OSAGE = S end)
if getgenv then pcall(function() getgenv().__OSAGE = S end) end

local Palettes = {
	["モノクロ"] = {
		Bg = Color3.fromRGB(154, 154, 154), Panel = Color3.fromRGB(255, 255, 255),
		PanelDark = Color3.fromRGB(14, 14, 14), Header = Color3.fromRGB(0, 0, 0), Text = Color3.fromRGB(12, 12, 12),
		TextOnDark = Color3.fromRGB(242, 242, 242), Sub = Color3.fromRGB(70, 70, 70),
		SubOnDark = Color3.fromRGB(184, 184, 184), Line = Color3.fromRGB(30, 30, 30),
		Track = Color3.fromRGB(110, 110, 110), Off = Color3.fromRGB(120, 120, 120),
		Veil = Color3.fromRGB(235, 235, 235),
	},
	["ダーク"] = {
		Bg = Color3.fromRGB(18, 18, 18), Panel = Color3.fromRGB(30, 30, 30),
		PanelDark = Color3.fromRGB(240, 240, 240), Header = Color3.fromRGB(228, 228, 228), Text = Color3.fromRGB(242, 242, 242),
		TextOnDark = Color3.fromRGB(14, 14, 14), Sub = Color3.fromRGB(170, 170, 170),
		SubOnDark = Color3.fromRGB(40, 40, 40), Line = Color3.fromRGB(74, 74, 74),
		Track = Color3.fromRGB(70, 70, 70), Off = Color3.fromRGB(80, 80, 80),
		Veil = Color3.fromRGB(10, 10, 10),
	},
	["ライト"] = {
		Bg = Color3.fromRGB(225, 225, 225), Panel = Color3.fromRGB(255, 255, 255),
		PanelDark = Color3.fromRGB(30, 30, 30), Header = Color3.fromRGB(0, 0, 0), Text = Color3.fromRGB(20, 20, 20),
		TextOnDark = Color3.fromRGB(250, 250, 250), Sub = Color3.fromRGB(100, 100, 100),
		SubOnDark = Color3.fromRGB(200, 200, 200), Line = Color3.fromRGB(160, 160, 160),
		Track = Color3.fromRGB(190, 190, 190), Off = Color3.fromRGB(180, 180, 180),
		Veil = Color3.fromRGB(254, 254, 254),
	},
}

local Theme = { Radius = 12, RowWide = 44, RowCompact = 52, Current = "モノクロ", Palettes = Palettes }
S.Theme = Theme

local function applyPalette(name)
	local pal = Palettes[name]
	if not pal then return false end
	for k, v in pairs(pal) do Theme[k] = v end
	Theme.Current = name
	return true
end
applyPalette("モノクロ")

function Theme.Swap(root, name, from)
	local old = Palettes[from or Theme.Current]
	local new = Palettes[name]
	if not old or not new or not root then return false end
	local map = {}
	for k, nc in pairs(new) do
		local oc = old[k]
		if oc then
			local r = math.floor(oc.R * 255 + 0.5)
			local g = math.floor(oc.G * 255 + 0.5)
			local b = math.floor(oc.B * 255 + 0.5)
			map[r] = map[r] or {}
			map[r][g] = map[r][g] or {}
			if map[r][g][b] == nil then map[r][g][b] = nc end
		end
	end
	local function swapColor(cur)
		if not cur then return nil end
		local rm = map[math.floor(cur.R * 255 + 0.5)]
		if not rm then return nil end
		local gm = rm[math.floor(cur.G * 255 + 0.5)]
		if not gm then return nil end
		return gm[math.floor(cur.B * 255 + 0.5)]
	end
	local function visit(o)
		if o:GetAttribute("NoTheme") then return end
		if o:IsA("GuiObject") then
			local bg = swapColor(o.BackgroundColor3)
			if bg then o.BackgroundColor3 = bg end
		end
		if o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox") then
			local tc = swapColor(o.TextColor3)
			if tc then o.TextColor3 = tc end
		end
		if o:IsA("UIStroke") then
			local sc = swapColor(o.Color)
			if sc then o.Color = sc end
		end
		if o:IsA("ScrollingFrame") then
			local sc = swapColor(o.ScrollBarImageColor3)
			if sc then o.ScrollBarImageColor3 = sc end
		end
		if o:IsA("TextBox") then
			local pc = swapColor(o.PlaceholderColor3)
			if pc then o.PlaceholderColor3 = pc end
		end
	end
	visit(root)
	for _, o in ipairs(root:GetDescendants()) do visit(o) end
	applyPalette(name)
	return true
end

S.Settings = {
	Title = "OSAGE UI",
	Subtitle = "",
	Footer = "OSAGE UI",
	BackgroundAssetId = "",
	BackgroundFile = "ui_bg.jpg",
	ConfigFile = "osage_config.json",
}

local S = select(1, ...) or _G.__OSAGE

local Core = {}
S.Core = Core

function Core.mk(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props or {}) do
		if k ~= "Parent" then
			pcall(function() o[k] = v end)
		end
	end
	o.Parent = parent
	return o
end

function Core.corner(parent, r)
	return Core.mk("UICorner", { CornerRadius = UDim.new(0, r or S.Theme.Radius) }, parent)
end

function Core.stroke(parent, a)
	return Core.mk("UIStroke", { Color = S.Theme.Line, Transparency = a or 0.6, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, parent)
end

function Core.grad(parent, bottom)
	return Core.mk("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(bottom, bottom, bottom)),
		}),
		Rotation = 90,
	}, parent)
end

function Core.sheen(parent)
	local f = Core.mk("Frame", {
		Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderSizePixel = 0, ZIndex = 13,
	}, parent)
	f:SetAttribute("NoTheme", true)
	Core.mk("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.88),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Rotation = 90,
	}, f)
	return f
end

function S.Safe(fn, ...)
	if type(fn) ~= "function" then return end
	local ok, err = pcall(fn, ...)
	if not ok then warn("OSAGE UI: " .. tostring(err)) end
end

function Core.dualize(obj)
	for k, fn in pairs(obj) do
		if type(fn) == "function" then
			obj[k] = function(a, ...)
				if a == obj then return fn(...) end
				return fn(a, ...)
			end
		end
	end
	return obj
end

local orderCounter = 0
function Core.nextOrder()
	orderCounter += 1
	return orderCounter
end

local b64rev = {}
do
	local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
	for i = 1, #chars do b64rev[chars:sub(i, i)] = i - 1 end
end

local function b64decode(data)
	data = data:gsub("%s", ""):gsub("=", "")
	local out = {}
	for i = 1, #data, 4 do
		local a = b64rev[data:sub(i, i)] or 0
		local b = b64rev[data:sub(i + 1, i + 1)] or 0
		local cs = data:sub(i + 2, i + 2)
		local ds = data:sub(i + 3, i + 3)
		local c = b64rev[cs] or 0
		local d = b64rev[ds] or 0
		local n = a * 262144 + b * 4096 + c * 64 + d
		out[#out + 1] = string.char(math.floor(n / 65536) % 256)
		if cs ~= "" then out[#out + 1] = string.char(math.floor(n / 256) % 256) end
		if ds ~= "" then out[#out + 1] = string.char(n % 256) end
	end
	return table.concat(out)
end

local function tryGetters(name)
	local getters = { getcustomasset, getsynasset, getasset }
	for i = 1, 3 do
		local getter = getters[i]
		if getter then
			local ok, res = pcall(getter, name)
			if ok and type(res) == "string" and res ~= "" then
				return res
			end
		end
	end
	return nil
end

function Core.bgSourceFor(assetId, file)
	if assetId and assetId ~= "" then
		if type(assetId) == "string" and string.find(assetId, "://", 1, true) then return assetId end
		return "rbxassetid://" .. tostring(assetId)
	end
	if S.Asset and S.Asset.B64 and writefile then
		local name = S.Asset.Name or "ui_bg.jpg"
		local need = true
		if isfile and readfile then
			local okF, exists = pcall(isfile, name)
			if okF and exists then
				local okR, cur = pcall(readfile, name)
				if okR and type(cur) == "string" and #cur == (S.Asset.Size or -1) then need = false end
			end
		end
		if need then pcall(writefile, name, b64decode(S.Asset.B64)) end
		local embedded = tryGetters(name)
		if embedded then return embedded end
	end
	local seen = {}
	for _, name in ipairs({ file or S.Settings.BackgroundFile, "ui_bg.jpg", "ui_bg.png", "ui_bg.jpeg" }) do
		if name and not seen[name] then
			seen[name] = true
			local got = tryGetters(name)
			if got then return got end
		end
	end
	return ""
end

function Core.bgSource()
	return Core.bgSourceFor(S.Settings.BackgroundAssetId, S.Settings.BackgroundFile)
end

function Core.guiParents(lp)
	local list = {}
	local pg = lp:FindFirstChildOfClass("PlayerGui") or lp:WaitForChild("PlayerGui", 5)
	if pg then table.insert(list, pg) end
	pcall(function()
		local cg = game:GetService("CoreGui")
		if cg then table.insert(list, cg) end
	end)
	if gethui then
		local ok, hui = pcall(gethui)
		if ok and hui then table.insert(list, hui) end
	end
	table.insert(list, lp)
	return list
end

function Core.clampGuiParent(lp)
	return Core.guiParents(lp)[1]
end

function Core.destroyStale(name)
	local lp = game:GetService("Players").LocalPlayer
	if not lp then return end
	local main = Core.clampGuiParent(lp)
	for _, parent in ipairs(Core.guiParents(lp)) do
		if parent ~= main then
			local stale = parent:FindFirstChild(name)
			if stale then stale:Destroy() end
		end
	end
end

function S.Delay(t, fn, ...)
	if task and task.delay then
		task.delay(t, fn, ...)
		return true
	end
	return false
end

function S.Tween(obj, props, dur)
	if S._tweenOk == nil then
		S._tweenOk = false
		pcall(function()
			local ts = game:GetService("TweenService")
			if ts and ts.Create and TweenInfo and TweenInfo.new then
				S._tweenSvc = ts
				S._tweenOk = true
			end
		end)
	end
	local done = false
	if S._tweenOk then
		pcall(function()
			local tw = S._tweenSvc:Create(obj, TweenInfo.new(dur or 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
			if tw and tw.Play then
				tw:Play()
				done = true
			end
		end)
	end
	if not done then
		for k, v in pairs(props) do
			pcall(function() obj[k] = v end)
		end
	end
end

local S = select(1, ...) or _G.__OSAGE

S.Asset = {
	Name = "ui_bg.jpg",
	Size = 32467,
	B64 = table.concat({
		"/9j/4AAQSkZJRgABAQAAAQABAAD/4gHYSUNDX1BST0ZJTEUAAQEAAAHIAAAAAAQwAABtbnRyUkdCIFhZWiAH4AABAAEAAAAAAABhY3NwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQAA9tYAAQAAAADTLQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA",
		"AAAAAAAAAAAAAAAAAAAAAAAAAAlkZXNjAAAA8AAAACRyWFlaAAABFAAAABRnWFlaAAABKAAAABRiWFlaAAABPAAAABR3dHB0AAABUAAAABRyVFJDAAABZAAAAChnVFJDAAABZAAAAChiVFJDAAABZAAAAChjcHJ0AAABjAAAADxtbHVjAAAAAAAAAAEAAAAMZW5VUwAA",
		"AAgAAAAcAHMAUgBHAEJYWVogAAAAAAAAb6IAADj1AAADkFhZWiAAAAAAAABimQAAt4UAABjaWFlaIAAAAAAAACSgAAAPhAAAts9YWVogAAAAAAAA9tYAAQAAAADTLXBhcmEAAAAAAAQAAAACZmYAAPKnAAANWQAAE9AAAApbAAAAAAAAAABtbHVjAAAAAAAAAAEAAAAM",
		"ZW5VUwAAACAAAAAcAEcAbwBvAGcAbABlACAASQBuAGMALgAgADIAMAAxADb/2wBDAAUDBAQEAwUEBAQFBQUGBwwIBwcHBw8LCwkMEQ8SEhEPERETFhwXExQaFRERGCEYGh0dHx8fExciJCIeJBweHx7/2wBDAQUFBQcGBw4ICA4eFBEUHh4eHh4eHh4eHh4eHh4eHh4e",
		"Hh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh7/wAARCALOBP4DASIAAhEBAxEB/8QAHQABAAIDAQEBAQAAAAAAAAAAAAIGBQcIBAMBCf/EAFwQAQABAwMBAwgFBQsIBggFBQACAwQFAQYSByIyQggRExRSYnKCFSGSorIjMUHC0hYkM0NRU2FxgZGhFyU0RFRj",
		"scEmc4Oz4vAYNWSEhZPR8kVVlKPDNjdldOH/xAAWAQEBAQAAAAAAAAAAAAAAAAAAAgH/xAAWEQEBAQAAAAAAAAAAAAAAAAAAAhH/2gAMAwEAAhEDEQA/ANnJAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA",
		"AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACIkiCQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA",
		"AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA",
		"AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA",
		"AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAIgkIgJCPFLzSBEefIZHHY2hKvkshaWUO9yrVYw/Eo2e609OMPLWnLP6Xs9PDZU5Vfvd0GwTi0PmPKYwVGMtMRt6+u5fy3FSNLT7vJV77ymtxz8/qe3cXQ+OpOf/0B1BxS4uPsh5QnUS501jSr4200/wBza/tSkr91",
		"1d6kXEpaz3ZeR8/6IRhH/hEHcJxcKw6pdQYT5abryWuv9NTzt4eT/wBYbzO3cdubmr06l9LtW1zLjH0vuy94G+gjGUkvNKIIhxAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA",
		"AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAASjCWoPmlwlqqea6h4Szyf0JhaV3ubOa93H4uHppaS9+cezD5mt9/9Sc3Y86Wf3PYbZl4sThtI3t/8M6vcpSBuzKZHGYi3lc5fJWljSj47irGH4mudy9d+n+I0lG2ubvLzj/sdLsS+eXGLmLc27ra+u51cfjpzl/t",
		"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",
		"7JjsnYdGhcw45W/43V/KXejOUezT+WP3uQL1GEacIwpxjGEY8Yxj3Yx9lFKWqIAAAAAAAACKQBFq63uv8nPUPXD3OvDbO5K+tWyn4LO7l36Xuxn+ds9Xuo+1bTee0bvB3PYnOPO3reKlVj3ZAsaLXXRDeF5mcbdba3D+T3Hg5+r3UJd6rGPZjP8A8/rNigkAACICSIAw",
		"PUXcVLaexctuGfHna0JRoaS/TVl2YR+1KLPRc/eWTuL0djhtp0J9qrrK/uIx1/RHlCn+vr/YDmqtUnXrTq1pynOeuuspa/n11fIAAAAWXpngddz78w+E48oXFzH0v/Vx7U/u6ag618njbWu2ul9jGrTjG6v/AN91+z2u33Yy+GPF7etu6au0ent7e2eummQutdLSx007",
		"3pZ+L5Y8pLpwjThClCPGEI8Yx9mLVHUHH1929cdrbfjLlY4W1ll7zTWXZ5c+MPm5Rj9qQLP0d2hHZuybayq6ee/uf31f1Ne9OtLvfZ7q4JSAAAAeLOZnEYGwlfZrJW2PtY+OtPjy+H2vlB7eKUY+dqW46xV87dTx/TfaWS3JcRlxldVYSpW0PelL9rilU2N1L3bHlvPe",
		"8cRaVO9jsJDjxj7Mp/8A3Au24t7bT29Lhl89ZUK38zGfOrL5I9phKPVraVSEpxoZ/hHx/RNWUXt2F012lsqrUuMTZ1a97Vjxnd3k/S1fl7PGPyrn6aWnikCubX3rtfc85UMLmaFe4j3rafKlXj8ku0zyv782fit242cKlCnbZWEeVjkaUeFe3q+GXKPa48vC+PTHP3W4",
		"toUbnJ0vQZWzqzssjS9m4pS4y+12ZfMCzAAAAAAiACUdWv8AqBZ3+1s9DqNt6hUrSpU40s7Z0v8AW7X24+/D8K/JR7XZl3Qax3BdW218zadTcDP1name4RzWlLu0py7MLqMfD7M2y6c4VaUatKpGpCceUZR7sotbxp2nT3P1tv5WhGr0/wB0TlS0hV7mOup96EvZpT+7",
		"L4Xr2HUvNobhuOm+Zq1KsaEJXGCu6v8ArVny7nxw7oNgCKQAAAAIgAkoPVy+zNW92/tPH3UsTabguZWt1lId+lGMeXooezKUfEvijdeISjsWllYR/K4m/t7uMvZ4z4y/EC27dwuO29iLfEYi0p21pQjxhCP3pSl4pS9p7jnGpGNWPdnHlH5gAAAAAAAAAAAAAAAAAAAA",
		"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",
		"tLyprjspSjHWN/SnLn6KtS7tSEeXe732X33Z1k3Bsyle4fPbS9Jm6UP3teW0pSs6sZd2p2u18qReOo2847Zp2+LxNprldzZDXjj8fDTlLX35+zCLwdNOnmmDvK+6Ny3Ucvuy97dxeT7UaHLwUvZj4eX6rUHRXcNzQ3Tr1AyuTjlaeRl6hm686Uozxk6kvyUuXd9FLjpH",
		"6u66dqKCWqIAAAAAAAAAAAikiAAAAAKD16lz2DGzjLtXmRtbfj7XKa/KH1W43Wc2Th+96xnYV5R92lHkC/cPRRjTj4Y8UUqmvKXL2gEUgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABEEgAAAAAAABGpOFGl",
		"OrVqU6VKHanOcuMY/FJR77qbiK17PHbTx99uvIQlxlDHw/IQl71WXZiC9cXizGXxWGtpXOXyNpYUo9rlcVYwVGOK6l5+PLK56x2paS71ti4enuePvVZdmPyvXh+mezsfcRvLuxq5m+70rvLVZXU+XtcZdmP2QeSXU7HX9WVDaeDzO5qvd52ltwof/Nl2T0PVbO96rhNp",
		"W8vDDld3P7MV9jwp0o0qVOnTpR7sIR4xj8sUeQKFHpXiryXPc+f3FuCt4vTX0qUPsQTl0k2TCXpMfSymNq+3aZGrCX6y8JAoktn7xxEue2t/3deEe7aZmlG4hL3ece1FCW+9w4OPot37FyUZd2Fzh4+tUKsvh70fmX4jKWndlxBr/wBD1B3j/pM5bHwk/wCJpSjPI14+",
		"9Lu0vxLHtPZm2trxlUxWOp+tS797cS9Lcz+Kcu0zvIBKWqIAAiCoZ7YVCrkp57auQntvNy7VStbx5ULj3a9Luy+LvPhhd6X1lmbfbm+sZTxGSuJcLO8pS5WN7L3J+CXuSXbkx26MFjNz4O4w+Xoeltq8fhlCXhnGXhlH2gZMULZOfyeKzMdj7xq8snGMpYzI69mGUpR/",
		"/lj4o+JfeIAAAAAAIpAAIpAAAAAAAAAiAAkikCKSICRFFIDkSjTnHjOFOpH2ZR5RAGOzmEsMntnIYPSzoU7a9t50ZwpQjCPaj3uz8rEdJcvc5vpthL68lyuY23oK8peKdKUoSl91ld3Zu223tXJZy8lxpWdCU+PtS8MY+9KXGLGdKcPXwHTvDY667N3G29Lcx9mrOUpy",
		"j9qQLMAAAAAAAAAAikiACQIgAAAKHnIxvuuu2rTlyjjsVdXco+zKUuEV+i1/tGUsl1p3lkuPKGOtbfGwl7Mu/IF+kHiASREgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEUgEUkQEhEBIRASEQEhEBIRASEQEhEBIRASEQEhEBJEfgP1ru16h7g",
		"v41svh9gZDL7ahXnRpXtpcwlXq8JcZTjQ73Hl3Ww6tPSpbVKXKUdZ05aaa6fo7KmdB6UbbpBtynD82tGpP8AvqzBkNp782vuerK2x+Q9FkIdmdjdw9Bcwl8Eu98qzS+phN0bO23vCEaebxlKvXh/BXMPydel8NTT62CwUc3tLdtrs/J5ipncdd2U7qxua8fNc28YSjp6",
		"Oev5qmmvn/P2QXbkkhJ+x+sEo/X3U+EvZl9lrrTG32+d1bhtrvdOcw+Nwt5Cxo2mKqaUfSy1h59Zzn3v0/mfWfS+08/GjvXe1P8A+Kef9UF7vKtKztZ3d5XpW1vDtSq1pxhTj80lDuOotXM3E8f09wdXcVaEuE76ryo4+h8U5d/5WEx3SzF3nUi6stw53O7gsLOxoXVt",
		"a5C71nDWpUlU015/yx/J6/V7zatrb21nQp2llQpULelpwp06dPSnGnp/RpoCh0ent9nqsLzqJuCrm5RlzhjLTlRsaXyx7U/mXvH2djjbKFnjrOhZWsI8Y0qMIwjH5Yp8gEuQiAAAkIgAAJCICQiAAAD8AYreW2cbuvBzxmQ9JDWMvS21zS7NW1qx7tWEvDKLGdN8/fZK",
		"1u8HuDhHceGqRt7/AE07tWMu5Xj7s49r4uS1x1UzeVjpi9+7U3Xaz9HWvLrTDXsNP4+hWhUnT8/9MJU/P/aC5iICQjyASBEEkQASRAEkQEhE5AkInIEhHk/Afo/AH6kjyAAAB+cn7yASijyYPqHnKm29iZnO29PlWtLefo9P95rpr5tf6vProCuZ7z716h0NvU9YzwW3",
		"Jwu8p7Nxed6lQ+GPfk2DKXnYHYW3LbbO17SyoVZ169XTS5vLmffuK9T65zl83+DNg/Q5AAAJCICQjyASEQAORyASR5AAHIAfgCdPjHtS7MY9qUlC6IyjeYbO7h70svm7ivGXtQjLhH8K5ZfTXTAZGcdfNrpZ1dfuSV3o5b07TpTtunS0+qVjGrL+nWpy11/4gtY/H6AA",
		"CSIAkiACSICQiAkIgJCICQiAkIgJCICQiAkIgJCICQiAkIgJCICQiAkIgJCICQiAkIgJCICQiAkIgJCICQiAAA//2Q==",
	}),
}

local S = select(1, ...) or _G.__OSAGE
local UIS = game:GetService("UserInputService")

local Input = { Callbacks = {}, Compact = false, Touch = false }
S.Input = Input

local active = nil

function Input.Start(input, move, done)
	if active then
		local prev = active.done
		active = nil
		if prev then pcall(prev) end
	end
	active = { input = input, move = move, done = done }
	move(input)
end

UIS.InputChanged:Connect(function(input)
	if active and (input == active.input or input.UserInputType == Enum.UserInputType.MouseMovement) then
		active.move(input)
	end
end)

UIS.InputEnded:Connect(function(input)
	if active and input == active.input then
		local d = active.done
		active = nil
		if d then d() end
	end
end)

local function evaluate()
	local cam = workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(1024, 768)
	local compact = vp.X < 600 or vp.Y < 400
	local touch = false
	pcall(function() touch = UIS.PreferredInput == Enum.PreferredInput.Touch end)
	if not touch and UIS.TouchEnabled and not UIS.KeyboardEnabled then touch = true end
	if compact ~= Input.Compact or touch ~= Input.Touch then
		Input.Compact = compact
		Input.Touch = touch
		for _, cb in ipairs(Input.Callbacks) do
			pcall(cb, compact, touch)
		end
	end
	return compact, touch
end

function Input.Get()
	return Input.Compact, Input.Touch
end

function Input.OnChange(cb)
	table.insert(Input.Callbacks, cb)
	return function()
		for i, v in ipairs(Input.Callbacks) do
			if v == cb then table.remove(Input.Callbacks, i) break end
		end
	end
end

Input.KeyHandlers = {}

function Input.OnKey(cb)
	table.insert(Input.KeyHandlers, cb)
	return function()
		for i, v in ipairs(Input.KeyHandlers) do
			if v == cb then table.remove(Input.KeyHandlers, i) break end
		end
	end
end

UIS.InputBegan:Connect(function(input, gpe)
	for _, cb in ipairs(Input.KeyHandlers) do
		local ok, stop = pcall(cb, input, gpe, false)
		if ok and stop then break end
	end
end)

UIS.InputEnded:Connect(function(input, gpe)
	for _, cb in ipairs(Input.KeyHandlers) do
		local ok, stop = pcall(cb, input, gpe, true)
		if ok and stop then break end
	end
end)

pcall(function()
	UIS:GetPropertyChangedSignal("PreferredInput"):Connect(evaluate)
end)
local function bindCamera()
	local cam = workspace.CurrentCamera
	if cam then
		pcall(function()
			cam:GetPropertyChangedSignal("ViewportSize"):Connect(evaluate)
		end)
	end
end
pcall(function()
	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindCamera)
end)
bindCamera()
evaluate()

local S = select(1, ...) or _G.__OSAGE
local Http = game:GetService("HttpService")

local Store = { Data = {}, Defaults = {}, Loaded = false, Pending = false, Profile = nil, Listeners = {} }
S.Store = Store
S.Refreshers = S.Refreshers or {}

local function fileFor(name)
	if name and name ~= "" then
		local safe = string.gsub(tostring(name), "[/\\:*?\"<>|]", "")
		safe = string.gsub(safe, "^%.+", "")
		if safe ~= "" then return "osage_" .. safe .. ".json" end
		return S.Settings.ConfigFile
	end
	return S.Settings.ConfigFile
end

function Store.Load()
	if Store.Loaded then return end
	Store.Loaded = true
	if readfile and isfile then
		local file = fileFor(Store.Profile)
		local ok, isf = pcall(isfile, file)
		if ok and isf then
			local okR, raw = pcall(readfile, file)
			if okR and type(raw) == "string" then
				local okJ, data = pcall(function() return Http:JSONDecode(raw) end)
				if okJ and type(data) == "table" then Store.Data = data end
			end
		end
	end
end

local function writeNow()
	if writefile then
		pcall(function()
			writefile(fileFor(Store.Profile), Http:JSONEncode(Store.Data))
		end)
	end
end

function Store.Save()
	Store.Dirty = true
	if Store.Pending then return end
	Store.Pending = true
	local ok = S.Delay(0.4, function()
		Store.Pending = false
		if Store.Dirty then
			Store.Dirty = false
			writeNow()
		end
	end)
	if not ok then
		Store.Pending = false
		Store.Dirty = false
		writeNow()
	end
end

function Store.Flush()
	if Store.Dirty then
		Store.Dirty = false
		writeNow()
	end
end

local function notify(flag, value)
	local copy = {}
	for i, cb in ipairs(Store.Listeners) do copy[i] = cb end
	for _, cb in ipairs(copy) do pcall(cb, flag, value) end
end

function Store.Get(flag, default)
	Store.Load()
	local v = Store.Data[flag]
	if v == nil then
		if flag ~= nil and default ~= nil and Store.Defaults[flag] == nil then
			Store.Defaults[flag] = default
			notify(flag, default)
		end
		return default
	end
	return v
end

function Store.Peek(flag)
	Store.Load()
	local v = Store.Data[flag]
	if v == nil then return Store.Defaults[flag] end
	return v
end

function Store.Recheck()
	local seen = {}
	for k in pairs(Store.Data) do seen[k] = true end
	for k in pairs(Store.Defaults) do seen[k] = true end
	for k in pairs(seen) do notify(k, Store.Peek(k)) end
end

function Store.Set(flag, value)
	if flag == nil then return end
	Store.Data[flag] = value
	Store.Save()
	notify(flag, value)
end

function Store.OnChange(cb)
	table.insert(Store.Listeners, cb)
	return function()
		for i, v in ipairs(Store.Listeners) do
			if v == cb then table.remove(Store.Listeners, i) break end
		end
	end
end

function Store.RememberProfile()
	if writefile then
		pcall(function() writefile("osage_profile.txt", Store.Profile or "") end)
	end
end

function Store.LoadRemembered()
	if readfile and isfile then
		local ok, isf = pcall(isfile, "osage_profile.txt")
		if ok and isf then
			local okR, raw = pcall(readfile, "osage_profile.txt")
			if okR and type(raw) == "string" and raw ~= "" and raw ~= "default" then
				Store.Profile = raw
				Store.Loaded = false
			end
		end
	end
end

function Store.SetProfile(name)
	Store.Flush()
	if name == "" or name == "default" then name = nil end
	Store.Profile = name
	Store.RememberProfile()
	Store.Data = {}
	Store.Loaded = false
	Store.Load()
	for _, fn in ipairs(S.Refreshers) do
		pcall(fn)
	end
	Store.Recheck()
end

local S = select(1, ...) or _G.__OSAGE
local Core = S.Core
local T = S.Theme

local Elements = { All = {} }
S.Elements = Elements

local function rowH(base)
	if S.Input and S.Input.Compact then
		return math.ceil(base * T.RowCompact / T.RowWide)
	end
	return base
end

function Elements.ResizeAll()
	for _, f in ipairs(Elements.All) do
		local base = f:GetAttribute("BaseH")
		if base then f.Size = UDim2.new(1, 0, 0, rowH(base) + (f:GetAttribute("Extra") or 0)) end
	end
end

function Elements.UpdateVisible(f)
	f.Visible = not (f:GetAttribute("DepHidden") or f:GetAttribute("SearchHidden"))
end

local function makeApi(container, scrollPage)
	local api = {}

	local function regRef(f, fn)
		table.insert(S.Refreshers, fn)
		f.Destroying:Connect(function()
			for i, v in ipairs(S.Refreshers) do
				if v == fn then table.remove(S.Refreshers, i) break end
			end
		end)
	end

	local function trackAll(f)
		table.insert(Elements.All, f)
		f.Destroying:Connect(function()
			for i, v in ipairs(Elements.All) do
				if v == f then table.remove(Elements.All, i) break end
			end
		end)
	end

	local function card(name, baseH)
		local f = Core.mk("Frame", {
			Size = UDim2.new(1, 0, 0, rowH(baseH)), BackgroundColor3 = T.Panel,
			BackgroundTransparency = 0.35, ZIndex = 15, LayoutOrder = Core.nextOrder(),
		}, container)
		Core.corner(f, 10)
		Core.grad(f, 208)
		f:SetAttribute("SearchName", name)
		f:SetAttribute("BaseH", baseH)
		f.MouseEnter:Connect(function()
			if not (S.Input and S.Input.Touch) then S.Tween(f, { BackgroundTransparency = 0.28 }, 0.1) end
		end)
		f.MouseLeave:Connect(function() S.Tween(f, { BackgroundTransparency = 0.35 }, 0.1) end)
		trackAll(f)
		return f
	end

	local function titleIn(f, text, right)
		return Core.mk("TextLabel", {
			Size = UDim2.new(1, -(right or 16), 0, 22), Position = UDim2.new(0, 10, 0, 3),
			BackgroundTransparency = 1, Text = text, TextColor3 = T.Text,
			Font = Enum.Font.BuilderSansBold, TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 16,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, f)
	end

	local function descIn(f, text, y, right)
		if not text then return end
		return Core.mk("TextLabel", {
			Size = UDim2.new(1, -(right or 20), 0, 30), Position = UDim2.new(0, 10, 0, y),
			BackgroundTransparency = 1, Text = text, TextColor3 = T.Sub,
			Font = Enum.Font.BuilderSans, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, ZIndex = 16,
		}, f)
	end

	local function norm(opt)
		if type(opt) == "table" then
			if opt.Default == nil then opt.Default = opt.Value end
			if opt.Decimals == nil then opt.Decimals = opt.Rounding end
			if opt.Options == nil then opt.Options = opt.Values end
		end
		return opt
	end

	local function extraH(opt)
		return (opt and opt.Desc) and 30 or 0
	end

	local function depend(f, opt)
		if not (opt and opt.Depend and opt.Depend.Flag) then return end
		local flag, want = opt.Depend.Flag, opt.Depend.Value
		if want == nil then want = true end
		local function check()
			f:SetAttribute("DepHidden", S.Store.Peek(flag) ~= want)
			Elements.UpdateVisible(f)
		end
		local off = S.Store.OnChange(function(fl)
			if fl == flag then check() end
		end)
		f.Destroying:Connect(off)
		check()
	end

	local tip = nil
	local function tooltip(f, opt)
		if not (opt and opt.Tooltip) then return end
		f.MouseEnter:Connect(function()
			local root = f:FindFirstAncestorOfClass("ScreenGui")
			if not root then return end
			if not tip or not tip.Parent then
				tip = Core.mk("TextLabel", {
					BackgroundColor3 = T.PanelDark, TextColor3 = T.TextOnDark,
					Font = Enum.Font.BuilderSans, TextSize = 12, ZIndex = 90,
				}, root)
				Core.corner(tip, 6)
			end
			tip.Text = opt.Tooltip
			tip.Size = UDim2.new(0, math.max(90, (utf8.len(opt.Tooltip) or 6) * 13 + 16), 0, 24)
			tip.Position = UDim2.new(0, f.AbsolutePosition.X, 0, math.max(0, f.AbsolutePosition.Y - 28))
			tip.Visible = true
		end)
		f.MouseLeave:Connect(function()
			if tip then tip.Visible = false end
		end)
		local pressing = false
		f.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.Touch then
				pressing = true
				S.Delay(0.5, function()
					if pressing and f.Parent then
						local root = f:FindFirstAncestorOfClass("ScreenGui")
						if root then
							if not tip or not tip.Parent then
								tip = Core.mk("TextLabel", {
									BackgroundColor3 = T.PanelDark, TextColor3 = T.TextOnDark,
									Font = Enum.Font.BuilderSans, TextSize = 12, ZIndex = 90,
								}, root)
								Core.corner(tip, 6)
							end
							tip.Text = opt.Tooltip
							tip.Size = UDim2.new(0, math.max(90, (utf8.len(opt.Tooltip) or 6) * 13 + 16), 0, 24)
							tip.Position = UDim2.new(0, f.AbsolutePosition.X, 0, math.max(0, f.AbsolutePosition.Y - 28))
							tip.Visible = true
							S.Delay(2, function() if tip then tip.Visible = false end end)
						end
					end
				end)
			end
		end)
		f.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.Touch then pressing = false end
		end)
	end

	local ctx = { makeApi = makeApi, container = container, card = card, titleIn = titleIn, descIn = descIn, depend = depend, tooltip = tooltip, norm = norm, extraH = extraH, regRef = regRef, trackAll = trackAll, rowH = rowH, scrollPage = scrollPage, Store = S.Store, Theme = T, Core = Core }
	for _, part in pairs(S.ElementsParts or {}) do
		local t = part(ctx)
		for k, v in pairs(t) do api[k] = v end
	end

	for name, fn in pairs(S.CustomElements or {}) do
		if type(fn) == "function" and api[name] == nil then
			local raw = function(text, opt) return fn(ctx, text, opt) end
			api[name] = function(a, b, c)
				if a == api then return raw(b, c) end
				return raw(a, b, c)
			end
		end
	end

	for _, k in ipairs({ "Label", "Paragraph", "Section", "Button", "Toggle", "Slider", "Dropdown", "MultiDropdown", "Textbox", "Keybind", "Progress", "ColorPicker", "Code" }) do
		local fn = api[k]
		api[k] = function(a, b, c)
			if a == api then return fn(b, c) end
			return fn(a, b, c)
		end
	end

	api.AddToggle = api.Toggle
	api.AddSlider = api.Slider
	api.AddButton = api.Button
	api.AddDropdown = api.Dropdown
	api.AddInput = api.Textbox
	api.AddParagraph = api.Paragraph
	api.AddSection = api.Section
	api.AddKeybind = api.Keybind
	api.AddColorPicker = api.ColorPicker
	api.AddLabel = api.Label
	return api
end

function Elements.New(page)
	return makeApi(page, page)
end

local S = select(1, ...) or _G.__OSAGE
local Core = S.Core
local T = S.Theme

S.ElementsParts = S.ElementsParts or {}

S.ElementsParts.Basics = function(ctx)
	local card = ctx.card
	local titleIn = ctx.titleIn
	local descIn = ctx.descIn
	local depend = ctx.depend
	local tooltip = ctx.tooltip
	local norm = ctx.norm
	local extraH = ctx.extraH
	local regRef = ctx.regRef
	local trackAll = ctx.trackAll
	local rowH = ctx.rowH
	local scrollPage = ctx.scrollPage
	local makeApi = ctx.makeApi
	local container = ctx.container
	local P = {}

	function P.Label(text, opt)
		opt = norm(opt or {})
		local f = card(text, 34)
		local l = titleIn(f, text)
		l.Font = Enum.Font.BuilderSans
		l.Size = UDim2.new(1, -16, 1, 0)
		l.Position = UDim2.new(0, 8, 0, 0)
		depend(f, opt)
		tooltip(f, opt)
		return f
	end

	function P.Paragraph(text, opt)
		opt = norm(opt or {})
		if type(text) == "table" then
			text = tostring(text.Title or "") .. (text.Content and ("\n" .. tostring(text.Content)) or "")
		end
		text = tostring(text)
		local f = card(text, 30)
		f:SetAttribute("BaseH", nil)
		f.Size = UDim2.new(1, 0, 0, 0)
		f.AutomaticSize = Enum.AutomaticSize.Y
		Core.mk("UIPadding", { PaddingTop = UDim.new(0, 7), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, f)
		local l = titleIn(f, text)
		l.Font = Enum.Font.BuilderSans
		l.TextSize = 12
		l.TextColor3 = T.Sub
		l.Size = UDim2.new(1, 0, 0, 0)
		l.Position = UDim2.new(0, 0, 0, 0)
		l.AutomaticSize = Enum.AutomaticSize.Y
		l.TextTruncate = Enum.TextTruncate.None
		l.TextWrapped = true
		l.TextYAlignment = Enum.TextYAlignment.Top
		depend(f, opt)
		tooltip(f, opt)
		return f
	end

	function P.Section(text, opt)
		opt = norm(opt or {})
		local f = Core.mk("Frame", {
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = T.Panel, BackgroundTransparency = 0.45, ZIndex = 15,
			LayoutOrder = Core.nextOrder(),
		}, container)
		Core.corner(f, 9)
		f:SetAttribute("SearchName", text)
		trackAll(f)
		local head = Core.mk("TextLabel", {
			Size = UDim2.new(1, -16, 0, 26), Position = UDim2.new(0, 8, 0, 2),
			BackgroundTransparency = 1, Text = text, TextColor3 = T.Text,
			Font = Enum.Font.BuilderSansBold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 16,
		}, f)
		Core.mk("UIPadding", { PaddingLeft = UDim.new(0, 10) }, head)
		local bar = Core.mk("Frame", {
			Position = UDim2.new(0, -10, 0, 6), Size = UDim2.new(0, 3, 0, 14),
			BackgroundColor3 = T.PanelDark, ZIndex = 16,
		}, head)
		Core.mk("Frame", {
			Position = UDim2.new(0, 2, 1, 1), Size = UDim2.new(1, -4, 0, 1),
			BackgroundColor3 = T.Line, BackgroundTransparency = 0.6, BorderSizePixel = 0, ZIndex = 16,
		}, head)
		local content = Core.mk("Frame", {
			Position = UDim2.new(0, 6, 0, 30), Size = UDim2.new(1, -12, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, ZIndex = 15,
		}, f)
		Core.mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, content)
		Core.mk("UIPadding", { PaddingBottom = UDim.new(0, 6) }, content)
		local chev = Core.mk("TextLabel", {
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 2), Size = UDim2.new(0, 26, 0, 26),
			BackgroundTransparency = 1, Text = "▼", TextColor3 = T.Sub,
			Font = Enum.Font.BuilderSansBold, TextSize = 12, ZIndex = 16,
		}, f)
		local hbtn = Core.mk("TextButton", {
			Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, Text = "", ZIndex = 17,
		}, f)
		local collapsed = false
		hbtn.Activated:Connect(function()
			collapsed = not collapsed
			content.Visible = not collapsed
			chev.Text = collapsed and "▶" or "▼"
		end)
		depend(f, opt)
		tooltip(f, opt)
		return makeApi(content, scrollPage)
	end

	function P.Button(text, cb)
		local opt = nil
		if type(cb) == "table" then
			opt = cb
			cb = opt.Callback
		end
		local hasDesc = opt and opt.Desc
		local f = card(text, 44 + (opt and extraH(opt) or 0))
		local b = Core.mk("TextButton", {
			Size = UDim2.new(1, 0, 1, hasDesc and -18 or 0), BackgroundTransparency = 1, Text = text,
			TextColor3 = T.Text, Font = Enum.Font.BuilderSansBold, TextSize = 14, ZIndex = 16,
		}, f)
		b.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				f.BackgroundTransparency = 0.22
			end
		end)
		b.InputEnded:Connect(function() f.BackgroundTransparency = 0.35 end)
		if opt then
			local dl = descIn(f, opt.Desc, 26)
			if dl then dl.Position = UDim2.new(0, 10, 1, -36) dl.Size = UDim2.new(1, -20, 0, 30) end
			depend(f, opt)
			tooltip(f, opt)
		end
		if opt and opt.DoubleClick then
			local armed = false
			b.Activated:Connect(function()
				if not armed then
					armed = true
					b.Text = "もう一度押すと実行"
					S.Delay(1.2, function()
						armed = false
						if b.Parent then b.Text = text end
					end)
				else
					armed = false
					b.Text = text
					S.Safe(cb)
				end
			end)
		else
			b.Activated:Connect(function() S.Safe(cb) end)
		end
		return f
	end

	function P.Code(text, opt)
		opt = norm(opt or {})
		local f = card(text, 44 + extraH(opt))
		descIn(f, opt.Desc, 26)
		local l = titleIn(f, text, 116)
		l.Font = Enum.Font.Code
		l.TextSize = 12
		local b = Core.mk("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0),
			Size = UDim2.new(0, 74, 0, 30), BackgroundColor3 = T.PanelDark, Text = "コピー",
			TextColor3 = T.TextOnDark, Font = Enum.Font.BuilderSansBold, TextSize = 12, ZIndex = 16,
		}, f)
		Core.corner(b, 7)
		depend(f, opt)
		tooltip(f, opt)
		b.Activated:Connect(function()
			local setter = setclipboard or toclipboard or writeclipboard
			local ok = setter ~= nil and pcall(setter, text)
			b.Text = ok and "コピー済み" or "未対応"
			S.Delay(1.2, function() if b.Parent then b.Text = "コピー" end end)
		end)
		return f
	end

	return P
end

local S = select(1, ...) or _G.__OSAGE
local Core = S.Core
local T = S.Theme

S.ElementsParts = S.ElementsParts or {}

S.ElementsParts.Toggle = function(ctx)
	local card = ctx.card
	local titleIn = ctx.titleIn
	local descIn = ctx.descIn
	local depend = ctx.depend
	local tooltip = ctx.tooltip
	local norm = ctx.norm
	local extraH = ctx.extraH
	local regRef = ctx.regRef
	local trackAll = ctx.trackAll
	local rowH = ctx.rowH
	local scrollPage = ctx.scrollPage
	local makeApi = ctx.makeApi
	local P = {}

	function P.Toggle(text, opt)
		opt = norm(opt or {})
		local function read()
			local sv = S.Store.Get(opt.Flag, opt.Default and true or false)
			if type(sv) ~= "boolean" then sv = opt.Default and true or false end
			return sv
		end
		local state = read()
		local f = card(text, 44 + extraH(opt))
		local hit = Core.mk("TextButton", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", ZIndex = 16 }, f)
		titleIn(f, text, 70)
		descIn(f, opt.Desc, 37, 20)
		local sw = Core.mk("Frame", {
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 10),
			Size = UDim2.new(0, 44, 0, 24), ZIndex = 16,
		}, f)
		Core.corner(sw, 12)
		local knob = Core.mk("Frame", {
			AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.new(0, 20, 0, 20),
			BackgroundColor3 = T.Panel, ZIndex = 17,
		}, sw)
		Core.corner(knob, 10)
		Core.stroke(knob, 0.8)
		local function render(instant)
			local col = state and T.PanelDark or T.Off
			local pos = state and UDim2.new(1, -22, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)
			if instant then
				sw.BackgroundColor3 = col
				knob.Position = pos
			else
				S.Tween(sw, { BackgroundColor3 = col }, 0.12)
				S.Tween(knob, { Position = pos }, 0.12)
			end
		end
		hit.Activated:Connect(function()
			state = not state
			render()
			S.Store.Set(opt.Flag, state)
			S.Store.Flush()
			S.Safe(opt.Callback, state)
		end)
		render(true)
		if opt.Flag then
			regRef(f, function()
				state = read()
				render()
			end)
		end
		depend(f, opt)
		tooltip(f, opt)
		local obj = { Frame = f }
		function obj.Set(v, silent)
			state = v and true or false
			render()
			S.Store.Set(opt.Flag, state)
			S.Store.Flush()
			if not silent then S.Safe(opt.Callback, state) end
		end
		function obj.Get() return state end
		S.Safe(opt.Callback, state)
		return Core.dualize(obj)
	end

	return P
end

local S = select(1, ...) or _G.__OSAGE
local Core = S.Core
local T = S.Theme

S.ElementsParts = S.ElementsParts or {}

S.ElementsParts.Slider = function(ctx)
	local card = ctx.card
	local titleIn = ctx.titleIn
	local descIn = ctx.descIn
	local depend = ctx.depend
	local tooltip = ctx.tooltip
	local norm = ctx.norm
	local extraH = ctx.extraH
	local regRef = ctx.regRef
	local trackAll = ctx.trackAll
	local rowH = ctx.rowH
	local scrollPage = ctx.scrollPage
	local makeApi = ctx.makeApi
	local P = {}

	local function decimalsOf(step)
		local d = 0
		while d < 6 and math.abs(step * 10 ^ d - math.floor(step * 10 ^ d + 0.5)) > 1e-9 do d += 1 end
		return d
	end

	function P.Slider(text, opt)
		opt = norm(opt or {})
		local minV, maxV = opt.Min or 0, opt.Max or 100
		local step = opt.Step or (opt.Decimals and opt.Decimals > 0 and (10 ^ -opt.Decimals) or 1)
		if step <= 0 then step = 1 end
		local dec = opt.Decimals or decimalsOf(step)
		local function snap(v)
			v = minV + math.floor((v - minV) / step + 0.5) * step
			v = math.floor(v * 10 ^ dec + 0.5) / 10 ^ dec
			return math.clamp(v, minV, maxV)
		end
		local function sane(v)
			if type(v) ~= "number" or v ~= v then return minV end
			return math.clamp(v, minV, maxV)
		end
		local function storedOrDefault()
			local rv = S.Store.Get(opt.Flag, opt.Default or minV)
			if type(rv) ~= "number" then rv = opt.Default or minV end
			return sane(rv)
		end
		local value = storedOrDefault()
		local f = card(text, 56 + extraH(opt))
		titleIn(f, text, 112)
		descIn(f, opt.Desc, 24)
		local lab = Core.mk("TextLabel", {
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -60, 0, 3),
			Size = UDim2.new(0, 48, 0, 22), BackgroundTransparency = 1, TextColor3 = T.Text,
			Font = Enum.Font.BuilderSansBold, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 16,
		}, f)
		local hitbox = Core.mk("Frame", {
			AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 10, 1, -6),
			Size = UDim2.new(1, -20, 0, 26), BackgroundTransparency = 1, Active = true, ZIndex = 16,
		}, f)
		local track = Core.mk("Frame", {
			AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
			Size = UDim2.new(1, 0, 0, 10), BackgroundColor3 = T.Track, ZIndex = 16,
		}, hitbox)
		Core.corner(track, 5)
		local fill = Core.mk("Frame", { BackgroundColor3 = T.PanelDark, ZIndex = 17 }, track)
		Core.corner(fill, 5)
		local knob = Core.mk("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(0, 16, 0, 16),
			BackgroundColor3 = T.Panel, ZIndex = 18,
		}, track)
		Core.corner(knob, 8)
		Core.stroke(knob, 0.35)
		local function stepBtn(txt, off)
			return Core.mk("TextButton", {
				AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, off, 0, 4), Size = UDim2.new(0, 20, 0, 18),
				BackgroundColor3 = T.PanelDark, Text = txt, TextColor3 = T.TextOnDark,
				Font = Enum.Font.BuilderSansBold, TextSize = 13, ZIndex = 17,
			}, f)
		end
		local minus = stepBtn("-", -34)
		local plus = stepBtn("+", -10)
		Core.corner(minus, 5)
		Core.corner(plus, 5)
		local function render()
			local p = (value - minV) / math.max(0.000001, maxV - minV)
			fill.Size = UDim2.new(p, 0, 1, 0)
			knob.Position = UDim2.new(p, 0, 0.5, 0)
			if dec > 0 then
				lab.Text = string.format("%." .. dec .. "f", value) .. (opt.Suffix or "")
			else
				lab.Text = tostring(value) .. (opt.Suffix or "")
			end
		end
		local function commit(silent)
			S.Store.Set(opt.Flag, value)
			if not silent then S.Safe(opt.Callback, value) end
		end
		local function setFromX(x)
			local p = math.clamp((x - hitbox.AbsolutePosition.X) / math.max(1, hitbox.AbsoluteSize.X), 0, 1)
			local nv = (p >= 1) and maxV or snap(minV + (maxV - minV) * p)
			if nv ~= value then value = nv render() end
		end
		hitbox.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				scrollPage.ScrollingEnabled = false
				S.Input.Start(input, function(i) setFromX(i.Position.X) end, function()
					scrollPage.ScrollingEnabled = true
					commit()
				end)
			end
		end)
		minus.Activated:Connect(function() value = snap(value - step) render() commit() end)
		plus.Activated:Connect(function() value = snap(value + step) render() commit() end)
		render()
		if opt.Flag then
			regRef(f, function()
				value = storedOrDefault()
				render()
			end)
		end
		depend(f, opt)
		tooltip(f, opt)
		local obj = { Frame = f }
		function obj.Set(v, silent)
			value = snap(sane(v))
			render()
			commit(silent)
		end
		function obj.Get() return value end
		S.Safe(opt.Callback, value)
		return Core.dualize(obj)
	end

	function P.Progress(text, opt)
		opt = norm(opt or {})
		local value = math.clamp(opt.Default or 0, 0, 100)
		local f = card(text, 48 + extraH(opt))
		descIn(f, opt.Desc, 24)
		titleIn(f, text, 60)
		local lab = Core.mk("TextLabel", {
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 3),
			Size = UDim2.new(0, 50, 0, 22), BackgroundTransparency = 1, TextColor3 = T.Text,
			Font = Enum.Font.BuilderSansBold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 16,
		}, f)
		local track = Core.mk("Frame", {
			AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 10, 1, -10),
			Size = UDim2.new(1, -20, 0, 12), BackgroundColor3 = T.Track, ZIndex = 16,
		}, f)
		Core.corner(track, 6)
		local fill = Core.mk("Frame", { BackgroundColor3 = T.PanelDark, ZIndex = 17 }, track)
		Core.corner(fill, 6)
		local obj = { Frame = f }
		function obj.Set(v)
			if type(v) ~= "number" or v ~= v then v = 0 end
			value = math.clamp(v, 0, 100)
			fill.Size = UDim2.new(value / 100, 0, 1, 0)
			lab.Text = tostring(math.floor(value + 0.5)) .. "%"
		end
		function obj.Get() return value end
		obj.Set(value)
		depend(f, opt)
		tooltip(f, opt)
		return Core.dualize(obj)
	end

	return P
end

local S = select(1, ...) or _G.__OSAGE
local Core = S.Core
local T = S.Theme

S.ElementsParts = S.ElementsParts or {}

S.ElementsParts.Textbox = function(ctx)
	local card = ctx.card
	local titleIn = ctx.titleIn
	local descIn = ctx.descIn
	local depend = ctx.depend
	local tooltip = ctx.tooltip
	local norm = ctx.norm
	local extraH = ctx.extraH
	local regRef = ctx.regRef
	local trackAll = ctx.trackAll
	local rowH = ctx.rowH
	local scrollPage = ctx.scrollPage
	local makeApi = ctx.makeApi
	local P = {}

	function P.Textbox(text, opt)
		opt = norm(opt or {})
		local f = card(text, 44 + extraH(opt))
		titleIn(f, text, 190)
		descIn(f, opt.Desc, 26, 190)
		local function stored()
			return S.Store.Get(opt.Flag, opt.Default or (opt.Number and 0 or ""))
		end
		local box = Core.mk("TextBox", {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0),
			Size = UDim2.new(0, 170, 0, 32), BackgroundColor3 = T.Panel, BackgroundTransparency = 0.05,
			Text = tostring(stored()), PlaceholderText = opt.Placeholder or "", PlaceholderColor3 = T.Sub,
			TextColor3 = T.Text, Font = Enum.Font.BuilderSans, TextSize = 14, ClearTextOnFocus = false, ZIndex = 16,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, f)
		Core.corner(box, 7)
		Core.stroke(box, 0.8)
		local lastText = box.Text
		local function commit(silent)
			local v = box.Text
			if opt.Number then
				v = tonumber(v)
				if v == nil then
					box.Text = opt.Flag and tostring(stored()) or lastText
					return
				end
				box.Text = tostring(v)
				lastText = box.Text
			end
			S.Store.Set(opt.Flag, v)
			if not silent then S.Safe(opt.Callback, v) end
		end
		box.FocusLost:Connect(function() commit() end)
		if opt.Flag then
			regRef(f, function() box.Text = tostring(stored()) end)
		end
		depend(f, opt)
		tooltip(f, opt)
		local obj = { Frame = f }
		function obj.Set(v, silent)
			box.Text = tostring(v)
			commit(silent)
		end
		function obj.Get()
			if opt.Number then return tonumber(box.Text) end
			return box.Text
		end
		return Core.dualize(obj)
	end

	return P
end

local S = select(1, ...) or _G.__OSAGE
local Core = S.Core
local T = S.Theme

S.ElementsParts = S.ElementsParts or {}

local ROW = 34
local MAXLIST = 210

S.ElementsParts.Dropdown = function(ctx)
	local card = ctx.card
	local titleIn = ctx.titleIn
	local descIn = ctx.descIn
	local depend = ctx.depend
	local tooltip = ctx.tooltip
	local norm = ctx.norm
	local extraH = ctx.extraH
	local regRef = ctx.regRef
	local rowH = ctx.rowH
	local P = {}

	local function dropShell(text, baseH)
		local f = card(text, baseH)
		f.ClipsDescendants = true
		titleIn(f, text, 148)
		local btn = Core.mk("TextButton", {
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 8),
			Size = UDim2.new(0, 132, 0, 28), BackgroundColor3 = T.PanelDark, TextColor3 = T.TextOnDark,
			Font = Enum.Font.BuilderSansBold, TextSize = 13, ZIndex = 16, TextTruncate = Enum.TextTruncate.AtEnd,
		}, f)
		Core.corner(btn, 7)
		local list = Core.mk("ScrollingFrame", {
			Position = UDim2.new(0, 8, 0, baseH - 2), Size = UDim2.new(1, -16, 0, 0),
			BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = T.Line,
			CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
			Visible = false, ZIndex = 16,
		}, f)
		Core.mk("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, list)
		local ctl = { open = false }
		function ctl.Layout(rows)
			local h = math.min(rows * ROW, MAXLIST)
			list.Size = UDim2.new(1, -16, 0, h)
			list.Visible = ctl.open
			local extra = ctl.open and (h + 6) or 0
			f:SetAttribute("Extra", extra)
			f.Size = UDim2.new(1, 0, 0, rowH(baseH) + extra)
		end
		return f, btn, list, ctl
	end

	local function build(text, opt, multi)
		local options = opt.Options or {}
		local value, chosen
		if multi then
			local saved = S.Store.Get(opt.Flag, opt.Default or {})
			if type(saved) ~= "table" then saved = {} end
			chosen = {}
			for _, v in ipairs(saved) do chosen[v] = true end
		else
			local function fallback() return (type(opt.Default) == "string" or type(opt.Default) == "number") and opt.Default or (options[1] or "") end
			local function inOptions(v)
				for _, o in ipairs(options) do if o == v then return true end end
				return false
			end
			value = S.Store.Get(opt.Flag, opt.Default or options[1] or "")
			if (type(value) ~= "string" and type(value) ~= "number") or not inOptions(value) then value = fallback() end
		end
		local baseH = 44 + extraH(opt)
		local f, btn, list, ctl = dropShell(text, baseH)
		descIn(f, opt.Desc, 38, 20)

		local btns = {}
		local built = false
		local sb = nil

		local function selectedList()
			local out = {}
			for _, name in ipairs(options) do
				if chosen[name] then table.insert(out, name) end
			end
			return out
		end
		local function isSel(name)
			if multi then return chosen[name] == true end
			return name == value
		end
		local function renderBtn()
			local arrow = ctl.open and "  ▲" or "  ▼"
			if multi then
				local n = #selectedList()
				btn.Text = (n == 0 and "未選択" or (n .. "個選択")) .. arrow
			else
				btn.Text = tostring(value) .. arrow
			end
		end
		local function paint(name)
			local ob = btns[name]
			if not ob then return end
			local sel = isSel(name)
			ob.Text = (sel and "✓ " or "　") .. tostring(name)
			ob.BackgroundColor3 = sel and T.PanelDark or T.Panel
			ob.TextColor3 = sel and T.TextOnDark or T.Text
		end
		local function paintAll() for name in pairs(btns) do paint(name) end end
		local function relayout()
			local n = sb and 1 or 0
			for _, ob in pairs(btns) do
				if ob.Visible then n += 1 end
			end
			ctl.Layout(built and n or (#options + (sb and 1 or 0)))
		end
		local function applyFilter()
			local q = sb and string.lower(sb.Text or "") or ""
			for _, name in ipairs(options) do
				local ob = btns[name]
				if ob then
					ob.Visible = (q == "") or (string.find(string.lower(tostring(name)), q, 1, true) ~= nil)
				end
			end
			relayout()
		end
		local buildOpts
		buildOpts = function()
			if built then return end
			built = true
			for i, name in ipairs(options) do
				local ob = Core.mk("TextButton", {
					Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = T.Panel, BackgroundTransparency = 0.22,
					TextColor3 = T.Text, Font = Enum.Font.BuilderSans, TextSize = 13, ZIndex = 17, LayoutOrder = i,
					TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
				}, list)
				Core.corner(ob, 6)
				ob.MouseEnter:Connect(function() ob.BackgroundTransparency = 0.4 end)
				ob.MouseLeave:Connect(function() ob.BackgroundTransparency = 0.22 end)
				btns[name] = ob
				paint(name)
				ob.Activated:Connect(function()
					if multi then
						chosen[name] = (not chosen[name]) or nil
						paint(name)
						renderBtn()
						local out = selectedList()
						S.Store.Set(opt.Flag, out)
						S.Safe(opt.Callback, out)
					else
						value = name
						paintAll()
						ctl.open = false
						ctl.Layout(0)
						renderBtn()
						S.Store.Set(opt.Flag, value)
						S.Safe(opt.Callback, value)
					end
				end)
			end
		end
		local function syncSearch()
			local want = #options > 6
			if want and not sb then
				sb = Core.mk("TextBox", {
					Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = T.Panel, BackgroundTransparency = 0.22,
					Text = "", PlaceholderText = "検索", PlaceholderColor3 = T.Sub, TextColor3 = T.Text,
					Font = Enum.Font.BuilderSans, TextSize = 13, ClearTextOnFocus = false, ZIndex = 17, LayoutOrder = 0,
				}, list)
				Core.corner(sb, 6)
				Core.stroke(sb, 0.8)
				sb:GetPropertyChangedSignal("Text"):Connect(applyFilter)
			elseif not want and sb then
				sb:Destroy()
				sb = nil
			end
		end

		btn.Activated:Connect(function()
			ctl.open = not ctl.open
			if ctl.open then
				buildOpts()
				applyFilter()
			else
				ctl.Layout(0)
			end
			renderBtn()
		end)
		syncSearch()
		renderBtn()

		local function reload()
			if multi then
				local sv = S.Store.Get(opt.Flag, opt.Default or {})
				if type(sv) ~= "table" then sv = {} end
				for k in pairs(chosen) do chosen[k] = nil end
				for _, v in ipairs(sv) do chosen[v] = true end
			else
				local sv = S.Store.Get(opt.Flag, opt.Default or options[1] or "")
				if (type(sv) ~= "string" and type(sv) ~= "number") or not inOptions(sv) then
					sv = (type(opt.Default) == "string" or type(opt.Default) == "number") and opt.Default or (options[1] or "")
				end
				value = sv
			end
			paintAll()
			ctl.open = false
			ctl.Layout(0)
			renderBtn()
		end
		if opt.Flag then regRef(f, reload) end
		depend(f, opt)
		tooltip(f, opt)

		local obj = { Frame = f }
		function obj.Get()
			if multi then return selectedList() end
			return value
		end
		function obj.Set(v, silent)
			if multi then
				for k in pairs(chosen) do chosen[k] = nil end
				for _, x in ipairs(v or {}) do chosen[x] = true end
				paintAll()
				renderBtn()
				local out = selectedList()
				S.Store.Set(opt.Flag, out)
				if not silent then S.Safe(opt.Callback, out) end
			else
				value = v
				paintAll()
				renderBtn()
				S.Store.Set(opt.Flag, value)
				if not silent then S.Safe(opt.Callback, value) end
			end
		end
		function obj.SetOptions(newOpts)
			options = newOpts or {}
			for _, ob in pairs(btns) do ob:Destroy() end
			btns = {}
			built = false
			syncSearch()
			if multi then
				local valid = {}
				for _, n in ipairs(options) do valid[n] = true end
				for k in pairs(chosen) do
					if not valid[k] then chosen[k] = nil end
				end
				S.Store.Set(opt.Flag, selectedList())
			else
				local found = false
				for _, n in ipairs(options) do
					if n == value then found = true break end
				end
				if not found then
					value = options[1] or ""
					S.Store.Set(opt.Flag, value)
				end
			end
			if ctl.open then
				buildOpts()
				applyFilter()
			else
				ctl.Layout(0)
			end
			renderBtn()
		end
		if multi then
			S.Safe(opt.Callback, selectedList())
		else
			S.Safe(opt.Callback, value)
		end
		return Core.dualize(obj)
	end

	function P.Dropdown(text, opt)
		opt = norm(opt or {})
		return build(text, opt, opt.Multi and true or false)
	end

	function P.MultiDropdown(text, opt)
		opt = norm(opt or {})
		return build(text, opt, true)
	end

	return P
end

local S = select(1, ...) or _G.__OSAGE
local Core = S.Core
local T = S.Theme

S.ElementsParts = S.ElementsParts or {}
local Input = S.Input

S.ElementsParts.Keybind = function(ctx)
	local card = ctx.card
	local titleIn = ctx.titleIn
	local descIn = ctx.descIn
	local depend = ctx.depend
	local tooltip = ctx.tooltip
	local norm = ctx.norm
	local extraH = ctx.extraH
	local regRef = ctx.regRef
	local trackAll = ctx.trackAll
	local rowH = ctx.rowH
	local scrollPage = ctx.scrollPage
	local P = {}
	function P.Keybind(text, opt)
		opt = norm(opt or {})
		local mode = opt.Mode or "実行"
		local f = card(text, 44 + extraH(opt))
		titleIn(f, text, 170)
		descIn(f, opt.Desc, 26, 166)
		local btn = Core.mk("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0),
			Size = UDim2.new(0, 150, 0, 32), BackgroundColor3 = T.PanelDark, TextColor3 = T.TextOnDark,
			Font = Enum.Font.BuilderSansBold, TextSize = 13, ZIndex = 16,
		}, f)
		Core.corner(btn, 7)
		local function keyStr(k)
			if k == nil then return "None" end
			if type(k) == "string" then return k end
			return tostring(k.Name or k)
		end
		local keyName = keyStr(S.Store.Get(opt.Flag, keyStr(opt.Default)))
		local capturing = false
		local held = false
		local function render()
			local _, touch = S.Input.Get()
			if capturing then btn.Text = "入力待ち"
			elseif touch then
				if mode == "切替" then btn.Text = held and "タップ: オン" or "タップ: オフ"
				elseif mode == "長押し" then btn.Text = "長押しで実行"
				else btn.Text = "タップで実行" end
			elseif keyName == "None" then btn.Text = "未設定"
			else btn.Text = keyName .. (mode == "切替" and (held and " オン" or " オフ") or "") end
		end
		local function fire(v)
			S.Safe(opt.Callback, v)
		end
		local function press()
			if mode == "切替" then
				held = not held
				render()
				fire(held)
			elseif mode == "長押し" then
				if not held then held = true render() fire(true) end
			else
				fire()
			end
		end
		local function release()
			if mode == "長押し" and held then
				held = false
				render()
				fire(false)
			end
		end
		btn.Activated:Connect(function()
			local _, touch = S.Input.Get()
			if touch then
				if mode ~= "長押し" then press() end
			else
				capturing = true
				render()
			end
		end)
		btn.InputBegan:Connect(function(input)
			local _, touch = S.Input.Get()
			if touch and mode == "長押し" and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then
				press()
			end
		end)
		btn.InputEnded:Connect(function(input)
			local _, touch = S.Input.Get()
			if touch and mode == "長押し" then release() end
		end)
		local offKey = S.Input.OnKey(function(input, gpe, ended)
			if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
			if not ended and capturing then
				capturing = false
				local kn = input.KeyCode.Name
				if kn == "Escape" then render() return true end
				keyName = (kn == "Backspace" or kn == "Delete") and "None" or kn
				S.Store.Set(opt.Flag, keyName)
				render()
				return true
			end
			if keyName == "None" or input.KeyCode.Name ~= keyName then return end
			if ended then
				release()
			elseif not gpe then
				press()
			end
		end)
		local offChange = S.Input.OnChange(render)
		f.Destroying:Connect(function()
			offKey()
			offChange()
		end)
		render()
		if opt.Flag then
			regRef(f, function()
				local sv = S.Store.Get(opt.Flag, keyStr(opt.Default))
				if type(sv) == "string" then keyName = sv end
				render()
			end)
		end
		depend(f, opt)
		tooltip(f, opt)
		local obj = { Frame = f }
		function obj.GetState() return held end
		function obj.SetValue(key, m)
			if key then
				keyName = keyStr(key)
				S.Store.Set(opt.Flag, keyName)
			end
			if m then mode = m end
			render()
		end
		function obj.Get() return keyName end
		function obj.Set(key) obj.SetValue(key) end
		return Core.dualize(obj)
	end

	return P
end

local S = select(1, ...) or _G.__OSAGE
local Core = S.Core
local T = S.Theme

S.ElementsParts = S.ElementsParts or {}
local Input = S.Input

S.ElementsParts.ColorPicker = function(ctx)
	local card = ctx.card
	local titleIn = ctx.titleIn
	local descIn = ctx.descIn
	local depend = ctx.depend
	local tooltip = ctx.tooltip
	local norm = ctx.norm
	local extraH = ctx.extraH
	local regRef = ctx.regRef
	local trackAll = ctx.trackAll
	local rowH = ctx.rowH
	local scrollPage = ctx.scrollPage
	local P = {}
	function P.ColorPicker(text, opt)
		opt = norm(opt or {})
		local saved = S.Store.Get(opt.Flag, nil)
		local col = opt.Default or Color3.fromRGB(20, 20, 20)
		if type(saved) == "table" and saved[1] then
			col = Color3.fromRGB(math.clamp(saved[1], 0, 255), math.clamp(saved[2] or 0, 0, 255), math.clamp(saved[3] or 0, 0, 255))
		end
		local baseH = 44 + extraH(opt)
		local f = card(text, baseH)
		descIn(f, opt.Desc, 26, 72)
		f.ClipsDescendants = true
		titleIn(f, text, 70)
		local swatch = Core.mk("TextButton", {
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 9),
			Size = UDim2.new(0, 52, 0, 30), BackgroundColor3 = col, Text = "", ZIndex = 16,
		}, f)
		swatch:SetAttribute("NoTheme", true)
		Core.corner(swatch, 7)
		Core.stroke(swatch, 0.5)
		local panel = Core.mk("Frame", {
			Position = UDim2.new(0, 8, 0, baseH), Size = UDim2.new(1, -16, 0, 250),
			BackgroundTransparency = 1, Visible = false, ZIndex = 16,
		}, f)
		local alpha = 1
		if type(saved) == "table" and saved[4] then alpha = math.clamp(saved[4] / 255, 0, 1) end
		local channels = { { "色相", "H" }, { "赤", "R" }, { "緑", "G" }, { "青", "B" }, { "透明", "A" } }
		local markers = {}
		local hueState = 0
		local hexBox = nil
		local hexEditing = false
		local lastSent = nil
		local function commit(silent)
			local q = { math.floor(col.R * 255 + 0.5), math.floor(col.G * 255 + 0.5), math.floor(col.B * 255 + 0.5), math.floor(alpha * 255 + 0.5) }
			if lastSent and lastSent[1] == q[1] and lastSent[2] == q[2] and lastSent[3] == q[3] and lastSent[4] == q[4] then return end
			lastSent = q
			S.Store.Set(opt.Flag, q)
			if not silent then S.Safe(opt.Callback, col, alpha) end
		end
		local function paint()
			swatch.BackgroundColor3 = col
			swatch.BackgroundTransparency = 1 - alpha
			local hNow, sNow = col:ToHSV()
			if sNow > 0.001 then hueState = hNow end
			local vals = { hueState, col.R, col.G, col.B, alpha }
			for i, mk in ipairs(markers) do
				mk(vals[i])
			end
			if hexBox and not hexEditing then
				hexBox.Text = string.format("#%02X%02X%02X", math.floor(col.R * 255 + 0.5), math.floor(col.G * 255 + 0.5), math.floor(col.B * 255 + 0.5))
			end
		end

		local builtPanel = false
		local function buildPanel()
			if builtPanel then return end
			builtPanel = true
			for i, ch in ipairs(channels) do
				Core.mk("TextLabel", {
					Position = UDim2.new(0, 2, 0, (i - 1) * 36), Size = UDim2.new(0, 26, 0, 24),
					BackgroundTransparency = 1, Text = ch[1], TextColor3 = T.Text,
					Font = Enum.Font.BuilderSansBold, TextSize = 12, ZIndex = 16,
				}, panel)
				local colorTrack = i <= 4
				local track = Core.mk("Frame", {
					Position = UDim2.new(0, 32, 0, (i - 1) * 36 + 6), Size = UDim2.new(1, -34, 0, 12),
					BackgroundColor3 = colorTrack and Color3.new(1, 1, 1) or T.Track, Active = true, ZIndex = 16,
				}, panel)
				if colorTrack then track:SetAttribute("NoTheme", true) end
				Core.corner(track, 6)
				if i >= 2 and i <= 4 then
					local ends = { Color3.fromRGB(255, 0, 0), Color3.fromRGB(0, 255, 0), Color3.fromRGB(0, 0, 255) }
					Core.mk("UIGradient", {
						Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0, Color3.new(0, 0, 0)),
							ColorSequenceKeypoint.new(1, ends[i - 1]),
						}),
					}, track)
				end
				if i == 1 then
					Core.mk("UIGradient", {
						Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
							ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
							ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
							ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 255, 255)),
							ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
							ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
							ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0)),
						}),
					}, track)
				end
				local fill
				if not colorTrack then
					fill = Core.mk("Frame", { BackgroundColor3 = T.PanelDark, ZIndex = 17 }, track)
					Core.corner(fill, 6)
				end
				local knob = Core.mk("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(0, 14, 0, 14),
					BackgroundColor3 = T.Panel, ZIndex = 18,
				}, track)
				Core.corner(knob, 7)
				Core.stroke(knob, 0.35)
				markers[i] = function(p)
					if fill then fill.Size = UDim2.new(p, 0, 1, 0) end
					knob.Position = UDim2.new(p, 0, 0.5, 0)
				end
				track.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
						scrollPage.ScrollingEnabled = false
						S.Input.Start(input, function(inp)
							local p = math.clamp((inp.Position.X - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)
							if i == 5 then
								alpha = p
							elseif i == 1 then
								local _, sv, vv = col:ToHSV()
								hueState = p
								col = Color3.fromHSV(p, sv, vv)
							else
								local r, g, b = col.R, col.G, col.B
								if i == 2 then r = p elseif i == 3 then g = p else b = p end
								col = Color3.new(r, g, b)
							end
							paint()
						end, function()
							scrollPage.ScrollingEnabled = true
							commit()
						end)
					end
				end)
			end
			local presets = {
				Color3.fromRGB(0, 0, 0), Color3.fromRGB(80, 80, 80), Color3.fromRGB(160, 160, 160), Color3.fromRGB(255, 255, 255),
				Color3.fromRGB(220, 60, 60), Color3.fromRGB(60, 200, 90), Color3.fromRGB(60, 120, 230), Color3.fromRGB(240, 200, 60),
			}
			for i, pc in ipairs(presets) do
				local pb = Core.mk("TextButton", {
					Position = UDim2.new(0, (i - 1) * 34 + 2, 0, 182), Size = UDim2.new(0, 28, 0, 28),
					BackgroundColor3 = pc, Text = "", ZIndex = 16,
				}, panel)
				pb:SetAttribute("NoTheme", true)
				Core.corner(pb, 6)
				Core.stroke(pb, 0.6)
				pb.Activated:Connect(function()
					col = pc
					paint()
					commit()
				end)
			end
			hexBox = Core.mk("TextBox", {
				Position = UDim2.new(0, 2, 0, 218), Size = UDim2.new(0, 110, 0, 28),
				BackgroundColor3 = T.Panel, BackgroundTransparency = 0.05, Text = "",
				TextColor3 = T.Text, Font = Enum.Font.Code, TextSize = 13, ClearTextOnFocus = false, ZIndex = 16,
			}, panel)
			Core.corner(hexBox, 6)
			Core.stroke(hexBox, 0.8)
			hexBox.Focused:Connect(function() hexEditing = true end)
			hexBox.FocusLost:Connect(function(enter)
				hexEditing = false
				do
					local h = string.gsub(hexBox.Text, "#", "")
					local r, g, b = string.match(h, "^(%x%x)(%x%x)(%x%x)$")
					if r then
						col = Color3.fromRGB(tonumber(r, 16), tonumber(g, 16), tonumber(b, 16))
						paint()
						commit()
					else
						paint()
					end
				end
			end)
		end

		local open = false
		swatch.Activated:Connect(function()
			open = not open
			if open then buildPanel() paint() end
			panel.Visible = open
			f:SetAttribute("Extra", open and 254 or 0)
			f.Size = UDim2.new(1, 0, 0, rowH(baseH) + (open and 254 or 0))
		end)
		paint()
		if opt.Flag then
			regRef(f, function()
				local sv = S.Store.Get(opt.Flag, nil)
				if type(sv) == "table" and sv[1] then
					col = Color3.fromRGB(math.clamp(sv[1], 0, 255), math.clamp(sv[2] or 0, 0, 255), math.clamp(sv[3] or 0, 0, 255))
					alpha = sv[4] and math.clamp(sv[4] / 255, 0, 1) or 1
				else
					col = opt.Default or Color3.fromRGB(20, 20, 20)
					alpha = 1
				end
				paint()
			end)
		end
		depend(f, opt)
		tooltip(f, opt)
		local obj = { Frame = f }
		function obj.Set(c, silent)
			if type(c) ~= "table" and type(c) ~= "userdata" then return end
			col = c
			paint()
			commit(silent)
		end
		function obj.Get() return col, alpha end
		lastSent = { math.floor(col.R * 255 + 0.5), math.floor(col.G * 255 + 0.5), math.floor(col.B * 255 + 0.5), math.floor(alpha * 255 + 0.5) }
		S.Safe(opt.Callback, col, alpha)
		return Core.dualize(obj)
	end

	return P
end

local S = select(1, ...) or _G.__OSAGE
local Core = S.Core
local T = S.Theme
local Players = game:GetService("Players")
local LP = Players.LocalPlayer

local Window = {}
S.Window = Window

function Window.Create(opts)
	opts = opts or {}
	local cfg = {
		Title = opts.Title or S.Settings.Title,
		Subtitle = opts.Subtitle or S.Settings.Subtitle,
		Footer = opts.Footer or S.Settings.Footer,
	}
	local parent = Core.clampGuiParent(LP)
	Core.destroyStale("OSAGE UI")
	for _, old in ipairs(parent:GetChildren()) do
		if old.Name == "OSAGE UI" and old:IsA("ScreenGui") then
			local live = false
			for _, w in ipairs(S.Windows or {}) do
				if w.Gui == old then live = true break end
			end
			if not live then old:Destroy() end
		end
	end

	local gui = Core.mk("ScreenGui", { Name = "OSAGE UI", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 50 }, parent)
	local cam = workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(1024, 768)
	local compact, _ = S.Input.Get()
	local winW = compact and (vp.X - 16) or math.min(440, vp.X - 24)
	local winH = compact and (vp.Y - 230) or math.min(320, vp.Y - 90)
	winW = math.max(320, winW)
	winH = math.max(300, winH)
	if vp.X > 120 then winW = math.min(winW, vp.X - 8) end
	if vp.Y > 120 then winH = math.min(winH, vp.Y - 8) end

	local win = Core.mk("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(0, winW, 0, winH), BackgroundColor3 = T.Bg, ClipsDescendants = true, ZIndex = 10,
	}, gui)
	Core.corner(win, 18)
	Core.stroke(win, 0.5)
	local winScale = Core.mk("UIScale", { Scale = 1 }, win)

	local bgSrc = Core.bgSourceFor(opts.BackgroundAssetId, opts.BackgroundFile)
	local bgImg = Core.mk("ImageLabel", {
		Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Image = bgSrc,
		ScaleType = Enum.ScaleType.Crop, ImageTransparency = 0.5, ZIndex = 11,
	}, win)
	Core.corner(bgImg, 18)
	local veil = Core.mk("Frame", {
		Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = T.Veil,
		BackgroundTransparency = 0.85, ZIndex = 12,
	}, win)
	Core.corner(veil, 18)
	Core.mk("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.45),
			NumberSequenceKeypoint.new(0.45, 0.8),
			NumberSequenceKeypoint.new(1, 0.95),
		}),
	}, veil)
	Window.Bg = { Img = bgImg, Veil = veil }

	local header = Core.mk("Frame", {
		Size = UDim2.new(1, 0, 0, 42), BackgroundTransparency = 1, BorderSizePixel = 0,
		ClipsDescendants = true, ZIndex = 13,
	}, win)
	local headerBg = Core.mk("Frame", {
		Size = UDim2.new(1, 0, 0, 42 + 18), BackgroundColor3 = T.Header, BackgroundTransparency = 0.5,
		BorderSizePixel = 0, ZIndex = 13,
	}, header)
	Core.corner(headerBg, 18)
	Core.sheen(header)
	Core.mk("Frame", {
		AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = T.Line, BackgroundTransparency = 0.75, BorderSizePixel = 0, ZIndex = 14,
	}, header)
	local titleX = 14
	if bgSrc ~= "" then
		local chip = Core.mk("ImageLabel", {
			Position = UDim2.new(0, 8, 0, 5), Size = UDim2.new(0, 32, 0, 32), BackgroundColor3 = T.PanelDark,
			BackgroundTransparency = 0.3, Image = bgSrc, ScaleType = Enum.ScaleType.Crop, ZIndex = 14,
		}, header)
		Core.corner(chip, 9)
		titleX = 48
	end
	local titleLbl = Core.mk("TextLabel", {
		Position = UDim2.new(0, titleX, 0, 0), Size = UDim2.new(0, 180 - (titleX - 14), 0, 24), BackgroundTransparency = 1,
		Text = cfg.Title, TextColor3 = T.TextOnDark, Font = Enum.Font.BuilderSansBold, TextSize = 21,
		TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 14,
	}, header)
	local verText = "v" .. tostring((S.Lib and S.Lib.Version) or "1.4")
	local subText = (cfg.Subtitle ~= "" and (cfg.Subtitle .. "   ") or "") .. verText
	local subLbl = Core.mk("TextLabel", {
		Position = UDim2.new(0, titleX, 0, 25), Size = UDim2.new(0, 180 - (titleX - 14), 0, 16), BackgroundTransparency = 1,
		Text = subText, TextColor3 = T.SubOnDark, Font = Enum.Font.BuilderSans, TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 14,
	}, header)

	local search = Core.mk("TextBox", {
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -86, 0.5, 0),
		Size = UDim2.new(0, 110, 0, 24), BackgroundColor3 = T.Panel, BackgroundTransparency = 0.4,
		Text = "", PlaceholderText = "検索", PlaceholderColor3 = T.Sub, TextColor3 = T.Text,
		Font = Enum.Font.BuilderSans, TextSize = 12, ClearTextOnFocus = false, ZIndex = 14,
	}, header)
	Core.corner(search, 8)
	Core.stroke(search, 0.85)
	Core.grad(search, 215)

	local function headBtn(txt, off, color)
		local b = Core.mk("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, off, 0.5, 0),
			Size = UDim2.new(0, 28, 0, 28), BackgroundColor3 = T.Panel, BackgroundTransparency = 0.4,
			Text = txt, TextColor3 = color, Font = Enum.Font.BuilderSansBold, TextSize = 15, ZIndex = 14,
		}, header)
		Core.corner(b, 8)
		return b
	end
	local minBtn = headBtn("-", -42, T.Text)
	local closeBtn = headBtn("X", -8, Color3.fromRGB(170, 30, 30))

	local function layoutHeader(w)
		local sw = math.clamp(math.floor(w * 0.28), 64, 110)
		local tw = math.max(40, w - titleX - 86 - sw - 8)
		search.Size = UDim2.new(0, sw, 0, 24)
		titleLbl.Size = UDim2.new(0, tw, 0, 24)
		subLbl.Size = UDim2.new(0, tw, 0, 16)
	end

	local strip = Core.mk("Frame", {
		Position = UDim2.new(0, 0, 0, 42), Size = UDim2.new(1, 0, 0, 38),
		BackgroundColor3 = T.PanelDark, BackgroundTransparency = 0.5, ZIndex = 13, Visible = false,
	}, win)
	local sidebar = Core.mk("Frame", {
		Position = UDim2.new(0, 0, 0, 42), Size = UDim2.new(0, 120, 1, -42),
		BackgroundTransparency = 1, BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 13,
	}, win)
	local sidebarBg = Core.mk("Frame", {
		Position = UDim2.new(0, 0, 0, -18), Size = UDim2.new(1, 18, 1, 18),
		BackgroundColor3 = T.PanelDark, BackgroundTransparency = 0.5, BorderSizePixel = 0, ZIndex = 13,
	}, sidebar)
	Core.corner(sidebarBg, 18)
	Core.mk("Frame", {
		AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.new(0, 1, 1, 0),
		BackgroundColor3 = T.Line, BackgroundTransparency = 0.75, BorderSizePixel = 0, ZIndex = 14,
	}, sidebar)
	local tabHolder = Core.mk("ScrollingFrame", {
		BackgroundTransparency = 1, ZIndex = 14, BorderSizePixel = 0, ScrollBarThickness = 0,
		CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, sidebar)
	local tabLayout = Core.mk("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, tabHolder)

	local pageHolder = Core.mk("Frame", { BackgroundTransparency = 1, ZIndex = 13 }, win)

	local floatBtn = Core.mk("ImageButton", {
		AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 12), Size = UDim2.new(0, 48, 0, 48),
		BackgroundColor3 = T.PanelDark, BackgroundTransparency = 0.1,
		Image = bgSrc, ScaleType = Enum.ScaleType.Crop, Visible = false, ZIndex = 40,
	}, gui)
	Core.corner(floatBtn, 24)
	Core.stroke(floatBtn, 0.45)
	Core.stroke(floatBtn, 0.35)
	if bgSrc == "" then
		Core.mk("TextLabel", {
			Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "OS", TextColor3 = T.TextOnDark,
			Font = Enum.Font.BuilderSansBold, TextSize = 16, ZIndex = 41,
		}, floatBtn)
	end

	local function clampPos(pos, h, margin)
		local camNow = workspace.CurrentCamera
		local v = camNow and camNow.ViewportSize or Vector2.new(1024, 768)
		if v.X <= 120 or v.Y <= 120 then return pos end
		local cx = pos.X.Scale * v.X + pos.X.Offset
		local cy = pos.Y.Scale * v.Y + pos.Y.Offset
		cx = math.clamp(cx, margin, v.X - margin)
		cy = math.clamp(cy, h, v.Y - margin)
		return UDim2.new(pos.X.Scale, cx - pos.X.Scale * v.X, pos.Y.Scale, cy - pos.Y.Scale * v.Y)
	end


	local isOpen = true
	local function setOpen(open)
		if isOpen == open then return end
		isOpen = open
		win.Visible = open
		if open then
			local target = winScale.Scale
			winScale.Scale = target * 0.94
			S.Tween(winScale, { Scale = target }, 0.16)
		end
		floatBtn.Visible = not open
		if open then
			for _, fn in ipairs(S.Refreshers) do pcall(fn) end
			if opts.OnOpen then pcall(opts.OnOpen) end
		else
			if opts.OnClose then pcall(opts.OnClose) end
		end
	end
	minBtn.Activated:Connect(function() setOpen(false) end)
	floatBtn.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			local startPos = floatBtn.Position
			local startIn = input.Position
			local moved = false
			S.Input.Start(input, function(i)
				local d = i.Position - startIn
				if math.abs(d.X) + math.abs(d.Y) > 8 then moved = true end
				local np = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
				local cam2 = workspace.CurrentCamera
				local v2 = cam2 and cam2.ViewportSize or Vector2.new(1024, 768)
				if v2.X > 120 and v2.Y > 120 then
					np = UDim2.new(np.X.Scale, math.clamp(np.X.Offset + np.X.Scale * v2.X, 24, v2.X - 24) - np.X.Scale * v2.X, np.Y.Scale, math.clamp(np.Y.Offset + np.Y.Scale * v2.Y, 0, v2.Y - 48) - np.Y.Scale * v2.Y)
				end
				floatBtn.Position = np
			end, function()
				if not moved then setOpen(true) end
			end)
		end
	end)
	closeBtn.Activated:Connect(function() gui:Destroy() end)

	local function dragify(handle)
		handle.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				local targets = { win }
				local starts = {}
				for i, t in ipairs(targets) do starts[i] = t.Position end
				local startIn = input.Position
				S.Input.Start(input, function(i)
					local d = i.Position - startIn
					for j, t in ipairs(targets) do
						local sp = starts[j]
						local np2 = UDim2.new(sp.X.Scale, sp.X.Offset + d.X, sp.Y.Scale, sp.Y.Offset + d.Y)
						t.Position = clampPos(np2, win.Size.Y.Offset * winScale.Scale / 2, 60)
					end
				end, nil)
			end
		end)
	end
	dragify(header)
	dragify(titleLbl)
	dragify(subLbl)

	local tabs = {}
	local lib = { Tabs = tabs, Gui = gui, Scale = winScale }

	local function relayout()
		local camNow = workspace.CurrentCamera
		if camNow then vp = camNow.ViewportSize end
		local cs = win.Size
		local sc = math.max(0.5, winScale.Scale)
		local nw = (vp.X > 120) and math.min(cs.X.Offset, (vp.X - 8) / sc) or cs.X.Offset
		local nh = (vp.Y > 120) and math.min(cs.Y.Offset, (vp.Y - 8) / sc) or cs.Y.Offset
		if nw ~= cs.X.Offset or nh ~= cs.Y.Offset then win.Size = UDim2.new(0, nw, 0, nh) end
		layoutHeader(nw)
		local isCompact = S.Input.Compact
		if isCompact then
			sidebar.Visible = false
			strip.Visible = true
			tabHolder.Parent = strip
			tabHolder.Position = UDim2.new(0, 6, 0, 4)
			tabHolder.Size = UDim2.new(1, -12, 1, -8)
			tabLayout.FillDirection = Enum.FillDirection.Horizontal
			tabHolder.AutomaticCanvasSize = Enum.AutomaticSize.X
			pageHolder.Position = UDim2.new(0, 0, 0, 80)
			pageHolder.Size = UDim2.new(1, 0, 1, -80)
		else
			sidebar.Visible = true
			strip.Visible = false
			tabHolder.Parent = sidebar
			tabHolder.Position = UDim2.new(0, 8, 0, 10)
			tabHolder.Size = UDim2.new(1, -16, 1, -20)
			tabLayout.FillDirection = Enum.FillDirection.Vertical
			tabHolder.AutomaticCanvasSize = Enum.AutomaticSize.Y
			pageHolder.Position = UDim2.new(0, 120, 0, 42)
			pageHolder.Size = UDim2.new(1, -120, 1, -42)
		end
		for _, t in ipairs(tabs) do
			if isCompact then
				t.Button.Size = UDim2.new(0, 88, 1, 0)
			else
				t.Button.Size = UDim2.new(1, 0, 0, 32)
			end
		end
		S.Elements.ResizeAll()
	end

	local function makeTab(name, icon, order)
		local btn = Core.mk("TextButton", {
			BackgroundColor3 = T.Panel, BackgroundTransparency = 1, TextColor3 = T.SubOnDark, AutoButtonColor = true, Text = name,
			Font = Enum.Font.BuilderSansBold, TextSize = 13, LayoutOrder = order, ZIndex = 15,
		}, tabHolder)
		Core.corner(btn, 10)
		Core.grad(btn, 212)
		if icon then
			Core.mk("ImageLabel", {
				Size = UDim2.new(0, 18, 0, 18), Position = UDim2.new(0, 8, 0.5, -9),
				BackgroundTransparency = 1, Image = tostring(icon), ZIndex = 16,
			}, btn)
		end
		local page = Core.mk("ScrollingFrame", {
			Size = UDim2.new(1, -8, 1, -8), Position = UDim2.new(0, 4, 0, 4),
			BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4,
			ScrollBarImageColor3 = T.Line, CanvasSize = UDim2.new(0, 0, 0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false, ZIndex = 14,
		}, pageHolder)
		Core.mk("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, page)
		Core.mk("UIPadding", { PaddingTop = UDim.new(0, 1), PaddingLeft = UDim.new(0, 1), PaddingRight = UDim.new(0, 2), PaddingBottom = UDim.new(0, 26) }, page)
		local tab = { Button = btn, Page = page, Name = name }
		local function deselect(t)
			t.Page.Visible = false
			t.Button.BackgroundTransparency = 1
			t.Button.TextColor3 = T.SubOnDark
		end
		local function select()
			for _, t in ipairs(tabs) do deselect(t) end
			page.Visible = true
			S.Tween(btn, { BackgroundTransparency = 0.05 }, 0.12)
			btn.TextColor3 = T.Text
		end
		tab.Select = select
		btn.Activated:Connect(select)
		btn.MouseEnter:Connect(function() if not page.Visible then btn.BackgroundTransparency = 0.82 end end)
		btn.MouseLeave:Connect(function() if not page.Visible then btn.BackgroundTransparency = 1 end end)
		return tab
	end

	function lib.Tab(a, b, c)
		local name, icon
		if type(a) == "table" then
			name, icon = b, c
		else
			name, icon = a, b
		end
		local tab = makeTab(name, icon, #tabs + 1)
		table.insert(tabs, tab)
		if #tabs == 1 then tab.Select() end
		relayout()
		return S.Elements.New(tab.Page)
	end

	local applySearch
	local searchToken = 0
	search:GetPropertyChangedSignal("Text"):Connect(function()
		searchToken += 1
		local my = searchToken
		local ok = S.Delay(0.15, function()
			if my ~= searchToken or not search.Parent then return end
			if applySearch then applySearch() end
		end)
		if not ok and applySearch then applySearch() end
	end)

	applySearch = function()
		local q = string.lower(search.Text or "")
		local function inWindow(e)
			local node = e
			while node do
				if node == gui then return true end
				node = node.Parent
			end
			return false
		end
		local function nameHit(e)
			return string.find(string.lower(e:GetAttribute("SearchName") or ""), q, 1, true) ~= nil
		end
		local function matches(e)
			if nameHit(e) then return true end
			local par = e.Parent
			while par and par ~= pageHolder do
				if par:GetAttribute("SearchName") and nameHit(par) then return true end
				par = par.Parent
			end
			return false
		end
		local mine = {}
		for _, e in ipairs(S.Elements.All) do
			if inWindow(e) then
				table.insert(mine, e)
				e:SetAttribute("SearchHidden", q ~= "" and not matches(e))
			end
		end
		if q ~= "" then
			for _, e in ipairs(mine) do
				if not e:GetAttribute("SearchHidden") then
					local par = e.Parent
					while par and par ~= pageHolder do
						if par:GetAttribute("SearchName") then par:SetAttribute("SearchHidden", false) end
						par = par.Parent
					end
				end
			end
		end
		for _, e in ipairs(mine) do S.Elements.UpdateVisible(e) end
	end

	function lib.Prompt(a, b)
		local opts = (a == lib) and b or a
		opts = opts or {}
		local overlay = Core.mk("Frame", {
			Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 0.45, Active = true, ZIndex = 80,
		}, gui)
		local boxW = math.min(360, win.Size.X.Offset - 32)
		local card = Core.mk("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
			Size = UDim2.new(0, boxW, 0, 150), BackgroundColor3 = T.Panel, ZIndex = 81,
		}, overlay)
		Core.corner(card, 12)
		Core.mk("TextLabel", {
			Position = UDim2.new(0, 14, 0, 10), Size = UDim2.new(1, -28, 0, 24), BackgroundTransparency = 1,
			Text = opts.Title or "確認", TextColor3 = T.Text, Font = Enum.Font.BuilderSansBold,
			TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 82,
		}, card)
		Core.mk("TextLabel", {
			Position = UDim2.new(0, 14, 0, 38), Size = UDim2.new(1, -28, 0, 52), BackgroundTransparency = 1,
			Text = opts.Text or "", TextColor3 = T.Sub, Font = Enum.Font.BuilderSans,
			TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true,
			TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 82,
		}, card)
		local holder = Core.mk("Frame", {
			AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 14, 1, -12),
			Size = UDim2.new(1, -28, 0, 36), BackgroundTransparency = 1, ZIndex = 82,
		}, card)
		Core.mk("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right }, holder)
		local function close() overlay:Destroy() end
		local pbuttons = opts.Buttons
		if type(pbuttons) ~= "table" or #pbuttons == 0 then pbuttons = { { Text = "閉じる" } } end
		for i, b in ipairs(pbuttons) do
			local btn = Core.mk("TextButton", {
				Size = UDim2.new(0, 96, 0, 36), BackgroundColor3 = T.PanelDark, Text = b.Text,
				TextColor3 = T.TextOnDark, Font = Enum.Font.BuilderSansBold, TextSize = 13,
				LayoutOrder = i, ZIndex = 83,
			}, holder)
			Core.corner(btn, 8)
			btn.Activated:Connect(function()
				close()
				S.Safe(b.Callback)
			end)
		end
		return close
	end

	local grip = Core.mk("Frame", {
		AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -3, 1, -3),
		Size = UDim2.new(0, 26, 0, 26), BackgroundColor3 = T.PanelDark, BackgroundTransparency = 0.45,
		Active = true, ZIndex = 20,
	}, win)
	Core.corner(grip, 10)
	local gripBars = {}
	for i = 0, 2 do
		local bar = Core.mk("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 20 - i * 5.5, 0, 20 - i * 5.5),
			Size = UDim2.new(0, 8 + i * 4, 0, 3), BackgroundColor3 = T.Sub, BackgroundTransparency = 0.25,
			BorderSizePixel = 0, Rotation = -45, ZIndex = 21,
		}, grip)
		Core.corner(bar, 1)
		gripBars[i + 1] = bar
	end
	grip.MouseEnter:Connect(function()
		grip.BackgroundTransparency = 0.3
		for _, b in ipairs(gripBars) do b.BackgroundColor3 = T.Text b.BackgroundTransparency = 0 end
	end)
	grip.MouseLeave:Connect(function()
		grip.BackgroundTransparency = 0.45
		for _, b in ipairs(gripBars) do b.BackgroundColor3 = T.Sub b.BackgroundTransparency = 0.25 end
	end)
	grip.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			local startSize = win.Size
			local startPos = win.Position
			local startIn = input.Position
			S.Input.Start(input, function(i)
				local sc = math.max(0.5, winScale.Scale)
				local d = (i.Position - startIn) / sc
				local camNow = workspace.CurrentCamera
				local v = camNow and camNow.ViewportSize or Vector2.new(1024, 768)
				local maxW = (v.X > 120) and math.min(980, (v.X - 8) / sc) or 980
				local maxH = (v.Y > 120) and math.min(760, (v.Y - 8) / sc) or 760
				local nw = math.clamp(startSize.X.Offset + d.X, math.min(340, maxW), maxW)
				local nh = math.clamp(startSize.Y.Offset + d.Y, math.min(300, maxH), maxH)
				win.Size = UDim2.new(0, nw, 0, nh)
				layoutHeader(nw)
				local moved = UDim2.new(
					startPos.X.Scale, startPos.X.Offset + (nw - startSize.X.Offset) * sc / 2,
					startPos.Y.Scale, startPos.Y.Offset + (nh - startSize.Y.Offset) * sc / 2
				)
				win.Position = clampPos(moved, nh * sc / 2, 60)
			end, nil)
		end
	end)

	function lib.SetTheme(a, b, c)
		local name, from
		if a == lib then name, from = b, c else name, from = a, b end
		if S.Theme.Swap(gui, name, from) then
			if lib._bg then
				lib._bg.Veil.BackgroundColor3 = S.Theme.Veil
			end
			return true
		end
		return false
	end

	function lib.SetBackground(a, b)
		local mode = (a == lib) and b or a
		local bg = lib._bg
		if not bg then return end
		if mode == "オフ" then
			bg.Img.Visible = false
		elseif mode == "薄く" then
			bg.Img.Visible = true
			bg.Img.ImageTransparency = 0.5
			bg.Veil.BackgroundTransparency = 0.92
		else
			bg.Img.Visible = true
			bg.Img.ImageTransparency = 0.5
			bg.Veil.BackgroundTransparency = 0.85
		end
	end

	function lib.Toggle()
		setOpen(not isOpen)
	end

	function lib.Destroy()
		S.Store.Flush()
		gui:Destroy()
	end

	function lib.Select(a, b)
		local nameOrIndex = (a == lib) and b or a
		for _, t in ipairs(tabs) do
			if t.Name == nameOrIndex or tabs[nameOrIndex] == t then
				if t.Select then t.Select() end
				return
			end
		end
	end

	local keyConn
	if opts.ToggleKey then
		local UIS = game:GetService("UserInputService")
		keyConn = UIS.InputBegan:Connect(function(input, gpe)
			if gpe then return end
			if UIS:GetFocusedTextBox() then return end
			if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode.Name == opts.ToggleKey then
				setOpen(not isOpen)
			end
		end)
	end

	function lib.SetScale(a, b)
		local v = (a == lib) and b or a
		winScale.Scale = math.clamp(v, 0.5, 2)
		S.Store.Set("__osage_scale", winScale.Scale)
		relayout()
	end
	local savedScale = S.Store.Get("__osage_scale", nil)
	if savedScale then winScale.Scale = math.clamp(savedScale, 0.5, 2) end
	if opts.Scale then winScale.Scale = math.clamp(opts.Scale, 0.5, 2) end
	if not savedScale and not opts.Scale then winScale.Scale = 0.9 end

	local offRelayout = S.Input.OnChange(function() relayout() end)
	local function fitToViewport()
		local c = workspace.CurrentCamera
		local v = c and c.ViewportSize or Vector2.new(1024, 768)
		if v.X <= 120 or v.Y <= 120 then return end
		local sc = math.max(0.5, winScale.Scale)
		local hw, hh = win.Size.X.Offset * sc / 2, win.Size.Y.Offset * sc / 2
		local p = win.Position
		local cx = p.X.Scale * v.X + p.X.Offset
		local cy = p.Y.Scale * v.Y + p.Y.Offset
		cx = math.clamp(cx, math.min(hw, v.X / 2), math.max(v.X - hw, v.X / 2))
		cy = math.clamp(cy, math.min(hh, v.Y / 2), math.max(v.Y - hh, v.Y / 2))
		win.Position = UDim2.new(p.X.Scale, cx - p.X.Scale * v.X, p.Y.Scale, cy - p.Y.Scale * v.Y)
	end
	local camConn
	local function bindCamera()
		if camConn then camConn:Disconnect() camConn = nil end
		local c = workspace.CurrentCamera
		if c then
			camConn = c:GetPropertyChangedSignal("ViewportSize"):Connect(function()
				relayout()
				fitToViewport()
			end)
		end
	end
	bindCamera()
	local camSwitch = workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindCamera)
	gui.Destroying:Connect(function()
		S.Store.Flush()
		offRelayout()
		if camConn then camConn:Disconnect() end
		camSwitch:Disconnect()
		if keyConn then keyConn:Disconnect() end
		if S.Windows then
			for i, w in ipairs(S.Windows) do
				if w == lib then table.remove(S.Windows, i) break end
			end
		end
	end)
	relayout()


	lib._bg = Window.Bg
	S.Windows = S.Windows or {}
	table.insert(S.Windows, lib)
	return lib
end

function Window.SetBackground(mode)
	local bg = Window.Bg
	if not bg then return end
	if mode == "オフ" then
		bg.Img.Visible = false
	elseif mode == "薄く" then
		bg.Img.Visible = true
		bg.Img.ImageTransparency = 0.75
		bg.Veil.BackgroundTransparency = 0.92
	else
		bg.Img.Visible = true
		bg.Img.ImageTransparency = 0.5
		bg.Veil.BackgroundTransparency = 0.85
	end
end

local S = select(1, ...) or _G.__OSAGE

S.Store.LoadRemembered()

local Lib = {}
Lib.Version = "1.4"

function Lib.CreateWindow(a, b)
	local opts = (a == Lib) and b or a
	return S.Window.Create(opts)
end

function Lib.Notify() end

function Lib.SetTheme(a, b)
	local name = (a == Lib) and b or a
	local from = S.Theme.Current
	local ok = false
	for _, w in ipairs(S.Windows or {}) do
		if w.SetTheme and w.SetTheme(name, from) then ok = true end
	end
	if ok then S.Theme.Current = name end
	return ok
end

function Lib.RegisterElement(a, b, c)
	local name, fn = (a == Lib) and b or a, (a == Lib) and c or b
	if type(name) == "string" and type(fn) == "function" then
		S.CustomElements = S.CustomElements or {}
		S.CustomElements[name] = fn
	end
end

function Lib.SetProfile(a, b)
	local name = (a == Lib) and b or a
	S.Store.SetProfile(name)
end

function Lib.Unload()
	S.Store.Flush()
	local wins = {}
	for _, w in ipairs(S.Windows or {}) do table.insert(wins, w) end
	for _, w in ipairs(wins) do
		pcall(function() w.Gui:Destroy() end)
	end
	S.Windows = {}
	if getgenv then pcall(function() getgenv()["OSAGE UI"] = nil end) end
	pcall(function() _G["OSAGE UI"] = nil end)
end

S.Lib = Lib

if getgenv then pcall(function() getgenv()["OSAGE UI"] = Lib end) end
pcall(function() _G["OSAGE UI"] = Lib end)
return Lib

end)({})
return Lib
