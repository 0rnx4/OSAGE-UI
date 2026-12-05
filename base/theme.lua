local S = select(1, ...) or _G.__OSAGE
if not S then S = {} end
pcall(function() _G.__OSAGE = S end)
if getgenv then pcall(function() getgenv().__OSAGE = S end) end

local Palettes = {
	["モノクロ"] = {
		Bg = Color3.fromRGB(146, 146, 146), Panel = Color3.fromRGB(255, 255, 255),
		PanelDark = Color3.fromRGB(14, 14, 14), Header = Color3.fromRGB(0, 0, 0), Text = Color3.fromRGB(12, 12, 12),
		TextOnDark = Color3.fromRGB(242, 242, 242), Sub = Color3.fromRGB(76, 76, 76),
		SubOnDark = Color3.fromRGB(184, 184, 184), Line = Color3.fromRGB(30, 30, 30),
		HeaderText = Color3.fromRGB(240, 240, 240), HeaderSub = Color3.fromRGB(196, 196, 196),
		Track = Color3.fromRGB(120, 120, 120), Off = Color3.fromRGB(130, 130, 130),
		Veil = Color3.fromRGB(235, 235, 235), Side = Color3.fromRGB(16, 16, 16), Pop = Color3.fromRGB(250, 250, 250),
	},
	["ダーク"] = {
		Bg = Color3.fromRGB(16, 16, 16), Panel = Color3.fromRGB(33, 33, 33),
		PanelDark = Color3.fromRGB(240, 240, 240), Header = Color3.fromRGB(228, 228, 228), Text = Color3.fromRGB(242, 242, 242),
		TextOnDark = Color3.fromRGB(14, 14, 14), Sub = Color3.fromRGB(170, 170, 170),
		SubOnDark = Color3.fromRGB(40, 40, 40), Line = Color3.fromRGB(84, 84, 84),
		HeaderText = Color3.fromRGB(18, 18, 18), HeaderSub = Color3.fromRGB(28, 28, 28),
		Track = Color3.fromRGB(62, 62, 62), Off = Color3.fromRGB(70, 70, 70),
		Veil = Color3.fromRGB(10, 10, 10), Side = Color3.fromRGB(238, 238, 238), Pop = Color3.fromRGB(46, 46, 46),
	},
	["ミッドナイト"] = {
		Bg = Color3.fromRGB(10, 12, 20), Panel = Color3.fromRGB(22, 27, 43),
		PanelDark = Color3.fromRGB(98, 130, 235), Header = Color3.fromRGB(8, 10, 18), Text = Color3.fromRGB(226, 232, 248),
		TextOnDark = Color3.fromRGB(10, 14, 26), Sub = Color3.fromRGB(162, 174, 202),
		SubOnDark = Color3.fromRGB(8, 12, 26), Line = Color3.fromRGB(60, 74, 110),
		HeaderText = Color3.fromRGB(224, 230, 246), HeaderSub = Color3.fromRGB(158, 170, 200),
		Track = Color3.fromRGB(64, 78, 114), Off = Color3.fromRGB(90, 104, 140),
		Veil = Color3.fromRGB(6, 8, 16), Side = Color3.fromRGB(96, 128, 233), Pop = Color3.fromRGB(34, 42, 64),
	},
	["ガラス"] = {
		Bg = Color3.fromRGB(13, 13, 17), Panel = Color3.fromRGB(64, 64, 78),
		PanelDark = Color3.fromRGB(244, 244, 246), Header = Color3.fromRGB(0, 0, 0), Text = Color3.fromRGB(245, 245, 247),
		TextOnDark = Color3.fromRGB(12, 12, 16), Sub = Color3.fromRGB(190, 190, 202),
		SubOnDark = Color3.fromRGB(172, 172, 182), Line = Color3.fromRGB(255, 255, 255),
		HeaderText = Color3.fromRGB(243, 243, 245), HeaderSub = Color3.fromRGB(160, 160, 172),
		Track = Color3.fromRGB(62, 62, 74), Off = Color3.fromRGB(44, 44, 54),
		Veil = Color3.fromRGB(7, 7, 10), Side = Color3.fromRGB(34, 34, 44), Pop = Color3.fromRGB(52, 54, 68),
	},
	["ライト"] = {
		Bg = Color3.fromRGB(229, 229, 229), Panel = Color3.fromRGB(255, 255, 255),
		PanelDark = Color3.fromRGB(30, 30, 30), Header = Color3.fromRGB(0, 0, 0), Text = Color3.fromRGB(20, 20, 20),
		TextOnDark = Color3.fromRGB(250, 250, 250), Sub = Color3.fromRGB(100, 100, 100),
		SubOnDark = Color3.fromRGB(200, 200, 200), Line = Color3.fromRGB(170, 170, 170),
		HeaderText = Color3.fromRGB(248, 248, 248), HeaderSub = Color3.fromRGB(233, 233, 233),
		Track = Color3.fromRGB(198, 198, 198), Off = Color3.fromRGB(188, 188, 188),
		Veil = Color3.fromRGB(254, 254, 254), Side = Color3.fromRGB(32, 32, 32), Pop = Color3.fromRGB(252, 252, 252),
	},
}

local Theme = { Radius = 12, RowWide = 44, RowCompact = 52, Current = "ガラス", Palettes = Palettes }
Theme.VeilA = { ["ガラス"] = 0.74 }
S.Theme = Theme

local function applyPalette(name)
	local pal = Palettes[name]
	if not pal then return false end
	for k, v in pairs(pal) do Theme[k] = v end
	Theme.Current = name
	return true
end
applyPalette("ガラス")
function Theme.Apply(name) return applyPalette(name) end

local function validColor(v)
	if typeof(v) == "Color3" then
		local r, g, b = v.R, v.G, v.B
		local function fin(x) return type(x) == "number" and x == x and x ~= math.huge and x ~= -math.huge end
		if fin(r) and fin(g) and fin(b) and r >= 0 and r <= 1 and g >= 0 and g <= 1 and b >= 0 and b <= 1 then return v end
		local function cl(x) if not fin(x) then return 0 end return math.clamp(x, 0, 1) end
		return Color3.new(cl(r), cl(g), cl(b))
	end
	if type(v) == "table" and type(v.R) == "number" and type(v.G) == "number" and type(v.B) == "number" then
		local r, g, b = v.R, v.G, v.B
		if r == r and g == g and b == b and r >= 0 and r <= 1 and g >= 0 and g <= 1 and b >= 0 and b <= 1 then
			return Color3.new(r, g, b)
		end
	end
	return nil
end

local BASE = {}
for k, v in pairs(Palettes["ガラス"]) do BASE[k] = v end
local BUILTIN = {}
for n in pairs(Palettes) do BUILTIN[n] = true end

function Theme.Register(name, pal)
	if type(name) ~= "string" or name == "" or type(pal) ~= "table" then return false, "invalid" end
	if BUILTIN[name] then
		if S.Err then S.Err.note("element") end
		return false, "builtin"
	end
	local base = BASE
	local filled = {}
	for k, v in pairs(base) do filled[k] = v end
	for k, v in pairs(pal) do
		if base[k] ~= nil then
			local c = validColor(v)
			if c then filled[k] = c end
		end
	end
	local seenCols = {}
	for _, v in pairs(filled) do
		local key = math.floor(v.R * 255 + 0.5) * 65536 + math.floor(v.G * 255 + 0.5) * 256 + math.floor(v.B * 255 + 0.5)
		if seenCols[key] then
			if S.Err then S.Err.note("element") end
			return false, "duplicate"
		end
		seenCols[key] = true
	end
	Palettes[name] = filled
	if Theme.Current == name then applyPalette(name) end
	local va = pal.VeilA
	if type(va) == "number" and va == va and va ~= math.huge and va ~= -math.huge then
		Theme.VeilA[name] = math.clamp(va, 0, 1)
	else
		Theme.VeilA[name] = nil
	end
	return true
end

local skipClass = {
	UICorner = true, UIListLayout = true, UIPadding = true, UIScale = true,
	UIGradient = true, UISizeConstraint = true, UITextSizeConstraint = true,
	UIAspectRatioConstraint = true, UIStroke = false,
}
local bgClass = {
	Frame = true, TextLabel = true, TextButton = true, TextBox = true,
	ImageLabel = true, ImageButton = true, ScrollingFrame = true,
}
local colourProps = { BackgroundColor3 = true, TextColor3 = true, ImageColor3 = true, BorderColor3 = true, Color = true, PlaceholderColor3 = true, ScrollBarImageColor3 = true }

function Theme.Swap(root, name, from)
	local old = (type(from) == "table") and from or Palettes[from or Theme.Current]
	local new = Palettes[name]
	if not old or not new or not root then return false end
	if type(from) == "table" then
		local oldS = {}
		local seenK = {}
		for k in pairs(new) do
			local oc = validColor(old[k])
			if not oc then return false end
			local key = math.floor(oc.R * 255 + 0.5) * 65536 + math.floor(oc.G * 255 + 0.5) * 256 + math.floor(oc.B * 255 + 0.5)
			if seenK[key] then return false end -- duplicate colours would map arbitrarily
			seenK[key] = true
			oldS[k] = oc
		end
		old = oldS
	end
	local map = {}
	for k, nc in pairs(new) do
		local oc = old[k]
		if oc then
			local key = math.floor(oc.R * 255 + 0.5) * 65536 + math.floor(oc.G * 255 + 0.5) * 256 + math.floor(oc.B * 255 + 0.5)
			if map[key] == nil then map[key] = nc end
		end
	end
	-- Memoised per Swap: palette-driven GUIs reuse the same few Color3
	-- values across hundreds of instances, so the key math runs once per
	-- distinct colour instead of once per property per instance.
	local memo = {}
	local function swapColor(cur)
		if not cur then return nil end
		local m = memo[cur]
		if m ~= nil then return m or nil end
		local r = map[math.floor(cur.R * 255 + 0.5) * 65536 + math.floor(cur.G * 255 + 0.5) * 256 + math.floor(cur.B * 255 + 0.5)]
		memo[cur] = r or false
		return r
	end
	local function visit(o)
		if o:GetAttribute("NoTheme") then return end
		local cn = o.ClassName
		local sk = skipClass[cn]
		if sk then return end
		if sk == false then
			local sc = swapColor(o.Color)
			if sc then o.Color = sc end
			return
		end
		if not bgClass[cn] then return end
		local bg = swapColor(o.BackgroundColor3)
		if bg then o.BackgroundColor3 = bg end
		local bc = swapColor(o.BorderColor3)
		if bc then o.BorderColor3 = bc end
		if cn == "TextLabel" or cn == "TextButton" or cn == "TextBox" then
			local tc = swapColor(o.TextColor3)
			if tc then o.TextColor3 = tc end
			if cn == "TextBox" then
				local pc = swapColor(o.PlaceholderColor3)
				if pc then o.PlaceholderColor3 = pc end
			end
		elseif cn == "ImageLabel" or cn == "ImageButton" then
			if not o:GetAttribute("NoThemeImg") then
				local ic = swapColor(o.ImageColor3)
				if ic then o.ImageColor3 = ic end
			end
		elseif cn == "ScrollingFrame" then
			local sc = swapColor(o.ScrollBarImageColor3)
			if sc then o.ScrollBarImageColor3 = sc end
		end
		local bgRole = o:GetAttribute("OsageBgRole")
		if bgRole and new[bgRole] then o.BackgroundColor3 = new[bgRole] end
	end
	if S.Cancel and S._tweens then
		-- Snapshot first (Cancel mutates the registry). Cheap gate before
		-- the ancestor walk: most tweened objects animate Size/Position
		-- only — those never need the snap/cancel pass at all.
		local objs = {}
		for obj, reg in pairs(S._tweens) do
			local hasColour = false
			for prop in pairs(reg) do if colourProps[prop] then hasColour = true break end end
			if hasColour then
				local n, under = obj, false
				while n do if n == root then under = true break end n = n.Parent end
				if under then table.insert(objs, obj) end
			end
		end
		for _, obj in ipairs(objs) do
			local reg = S._tweens[obj]
			if reg then
				local props = {}
				for prop in pairs(reg) do if colourProps[prop] then table.insert(props, prop) end end
				for _, prop in ipairs(props) do
					local e = reg[prop]
					if e and e.goals and e.goals[prop] ~= nil then
						-- Snap ONLY a genuinely in-flight tween to its goal. A completed
						-- tween's stale goal must not overwrite a later direct set.
						local playing = false
						if e.tw then pcall(function() playing = e.tw.PlaybackState == Enum.PlaybackState.Playing end) end
						if playing then pcall(function() obj[prop] = e.goals[prop] end) end
					end
					S.Cancel(obj, prop)
				end
			end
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
	BackgroundAssetId = "",
	BackgroundFile = "ui_bg.jpg",
	ConfigFile = "osage_config.json",
}
