local Lib = (function(...)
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
		TextOnDark = Color3.fromRGB(10, 14, 26), Sub = Color3.fromRGB(148, 160, 190),
		SubOnDark = Color3.fromRGB(8, 12, 26), Line = Color3.fromRGB(60, 74, 110),
		HeaderText = Color3.fromRGB(224, 230, 246), HeaderSub = Color3.fromRGB(146, 158, 188),
		Track = Color3.fromRGB(64, 78, 114), Off = Color3.fromRGB(90, 104, 140),
		Veil = Color3.fromRGB(6, 8, 16), Side = Color3.fromRGB(96, 128, 233), Pop = Color3.fromRGB(34, 42, 64),
	},
	["ガラス"] = {
		Bg = Color3.fromRGB(13, 13, 17), Panel = Color3.fromRGB(64, 64, 78),
		PanelDark = Color3.fromRGB(244, 244, 246), Header = Color3.fromRGB(0, 0, 0), Text = Color3.fromRGB(245, 245, 247),
		TextOnDark = Color3.fromRGB(12, 12, 16), Sub = Color3.fromRGB(176, 176, 188),
		SubOnDark = Color3.fromRGB(172, 172, 182), Line = Color3.fromRGB(255, 255, 255),
		HeaderText = Color3.fromRGB(243, 243, 245), HeaderSub = Color3.fromRGB(146, 146, 158),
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
	if type(name) ~= "string" or name == "" or type(pal) ~= "table" then return false end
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
	local va = pal.VeilA
	if type(va) == "number" and va == va and va ~= math.huge and va ~= -math.huge then
		Theme.VeilA[name] = math.clamp(va, 0, 1)
	end
	return true
end

function Theme.Swap(root, name, from)
	local old = (type(from) == "table") and from or Palettes[from or Theme.Current]
	local new = Palettes[name]
	if not old or not new or not root then return false end
	local map = {}
	for k, nc in pairs(new) do
		local oc = old[k]
		if oc then
			local key = math.floor(oc.R * 255 + 0.5) * 65536 + math.floor(oc.G * 255 + 0.5) * 256 + math.floor(oc.B * 255 + 0.5)
			if map[key] == nil then map[key] = nc end
		end
	end
	local function swapColor(cur)
		if not cur then return nil end
		return map[math.floor(cur.R * 255 + 0.5) * 65536 + math.floor(cur.G * 255 + 0.5) * 256 + math.floor(cur.B * 255 + 0.5)]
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
		local colourProps = { BackgroundColor3 = true, TextColor3 = true, ImageColor3 = true, BorderColor3 = true, Color = true, PlaceholderColor3 = true, ScrollBarImageColor3 = true }
		local objs = {}
		for obj in pairs(S._tweens) do
			local n, under = obj, false
			while n do if n == root then under = true break end n = n.Parent end
			if under then table.insert(objs, obj) end
		end
		for _, obj in ipairs(objs) do
			local reg = S._tweens[obj]
			if reg then
				local props = {}
				for prop in pairs(reg) do if colourProps[prop] then table.insert(props, prop) end end
				for _, prop in ipairs(props) do S.Cancel(obj, prop) end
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

local S = select(1, ...) or _G.__OSAGE

local Core = {}
S.Core = Core

function Core.mk(class, props, parent)
	local o = Instance.new(class)
	props = props or {}
	local ok = pcall(function()
		for k, v in pairs(props) do
			if k ~= "Parent" then o[k] = v end
		end
	end)
	if not ok then
		for k, v in pairs(props) do
			if k ~= "Parent" then pcall(function() o[k] = v end) end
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

function Core.strokeFx(parent, a)
	local st = Core.stroke(parent, a)
	Core.mk("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.45),
			NumberSequenceKeypoint.new(0.4, 0.9),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Rotation = 90,
	}, st)
	return st
end

function Core.grad(parent, bottom)
	return Core.mk("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
			ColorSequenceKeypoint.new(0.35, Color3.fromRGB(238, 238, 238)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(bottom, bottom, bottom)),
		}),
		Rotation = 90,
	}, parent)
end

function Core.sheen(parent, radius)
	local f = Core.mk("Frame", {
		Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderSizePixel = 0, ZIndex = 13,
	}, parent)
	if radius then Core.corner(f, radius) end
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

local Reg = S.Reg or { list = {} }
S.Reg = Reg

function Reg.add(kind, off)
	if type(off) ~= "function" then return nil end
	local item = { kind = kind, off = off }
	table.insert(Reg.list, item)
	return item
end

function Reg.drop(item)
	if not item then return end
	for i, v in ipairs(Reg.list) do
		if v == item then table.remove(Reg.list, i) break end
	end
end

function Reg.drain(kind)
	local keep, run = {}, {}
	for _, it in ipairs(Reg.list) do
		if kind == nil or it.kind == kind then table.insert(run, it) else table.insert(keep, it) end
	end
	Reg.list = keep
	for i = #run, 1, -1 do pcall(run[i].off) end
end

function Reg.count(kind)
	if not kind then return #Reg.list end
	local n = 0
	for _, it in ipairs(Reg.list) do if it.kind == kind then n += 1 end end
	return n
end

local Err = S.Err or { counts = {} }
S.Err = Err

function Err.note(name)
	Err.counts[name] = (Err.counts[name] or 0) + 1
end

function Err.total()
	local n = 0
	for _, v in pairs(Err.counts) do n += v end
	return n
end

function S.Safe(fn, ...)
	if type(fn) ~= "function" then return end
	local ok, err = pcall(fn, ...)
	if not ok then if S.Err then S.Err.note("callback") end warn("OSAGE UI: " .. tostring(err)) end
end

function Core.firer()
	local busy = false
	return function(fn, ...)
		if busy then return end
		busy = true
		S.Safe(fn, ...)
		busy = false
	end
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

local b64byte = {}
do
	local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
	for i = 1, #chars do b64byte[chars:byte(i)] = i - 1 end
end

local function b64decode(data)
	if string.find(data, "%s") then data = data:gsub("%s", "") end
	local len = #data
	while len > 0 and data:byte(len) == 61 do len -= 1 end
	local out = {}
	local o = 0
	local i = 1
	while i + 3 <= len do
		local a, b, c, d = data:byte(i, i + 3)
		local v = (b64byte[a] or 0) * 262144 + (b64byte[b] or 0) * 4096 + (b64byte[c] or 0) * 64 + (b64byte[d] or 0)
		o += 1
		out[o] = string.char(math.floor(v / 65536) % 256, math.floor(v / 256) % 256, v % 256)
		i += 4
	end
	local rem = len - i + 1
	if rem == 2 then
		local a, b = data:byte(i, i + 1)
		local v = (b64byte[a] or 0) * 262144 + (b64byte[b] or 0) * 4096
		out[o + 1] = string.char(math.floor(v / 65536) % 256)
	elseif rem == 3 then
		local a, b, c = data:byte(i, i + 2)
		local v = (b64byte[a] or 0) * 262144 + (b64byte[b] or 0) * 4096 + (b64byte[c] or 0) * 64
		out[o + 1] = string.char(math.floor(v / 65536) % 256, math.floor(v / 256) % 256)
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

local function embeddedSource(asset)
	local name = asset.Name or "ui_bg.jpg"
	if asset.Checksum then
		local stem, ext = string.match(name, "^(.-)(%.[^%.]*)$")
		if stem then name = stem .. "_" .. tostring(asset.Checksum) .. ext end
	end
	local function cksum(data)
		local sum = 0
		for i = 1, #data do sum = (sum + data:byte(i)) % 1000003 end
		return sum
	end
	local need = true
	if isfile and readfile then
		local okF, exists = pcall(isfile, name)
		if okF and exists then
			local okR, cur = pcall(readfile, name)
			if okR and type(cur) == "string" and #cur == (asset.Size or -1) then
				if not asset.Checksum or cksum(cur) == asset.Checksum then need = false end
			end
		end
	end
	if need then
		local data = b64decode(asset.B64)
		if asset.Checksum and cksum(data) ~= asset.Checksum then
			if S.Err then S.Err.note("store") end
			return nil, name
		end
		pcall(writefile, name, data)
	end
	return tryGetters(name), name
end

local bgCacheB64, bgCacheSrc, bgCacheFile = nil, nil, nil
local iconCacheB64, iconCacheSrc, iconCacheFile, iconFailB64 = nil, nil, nil, nil

function Core.bgSourceFor(assetId, file)
	if not assetId and not file and S.Asset and bgCacheB64 == S.Asset.B64 and bgCacheSrc ~= nil then
		return bgCacheSrc
	end
	if assetId and assetId ~= "" then
		if type(assetId) == "string" and string.find(assetId, "://", 1, true) then return assetId end
		return "rbxassetid://" .. tostring(assetId)
	end
	if file then
		local got = tryGetters(file)
		if got then return got, file end
	end
	if S.Asset and S.Asset.B64 and writefile then
		local embedded, eName = embeddedSource(S.Asset)
		if embedded then return embedded, eName end
	end
	local seen = {}
	for _, name in ipairs({ file or S.Settings.BackgroundFile, "ui_bg.jpg", "ui_bg.png", "ui_bg.jpeg" }) do
		if name and not seen[name] then
			seen[name] = true
			local got = tryGetters(name)
			if got then return got, name end
		end
	end
	return ""
end

local bgResolve = Core.bgSourceFor
function Core.bgSourceFor(assetId, file)
	if not assetId and not file and S.Asset and bgCacheB64 == S.Asset.B64 and bgCacheSrc ~= nil then
		if bgCacheFile and isfile then
			local okF, exists = pcall(isfile, bgCacheFile)
			if okF and not exists then
				bgCacheB64, bgCacheSrc, bgCacheFile = nil, nil, nil
			else
				return bgCacheSrc
			end
		else
			return bgCacheSrc
		end
	end
	local r, rName = bgResolve(assetId, file)
	if not assetId and not file and S.Asset and r ~= "" then
		bgCacheB64, bgCacheSrc, bgCacheFile = S.Asset.B64, r, rName
	end
	return r
end

function Core.bgSource()
	return Core.bgSourceFor(S.Settings.BackgroundAssetId, S.Settings.BackgroundFile)
end

function Core.iconSource()
	if S.AssetIcon and iconCacheB64 == S.AssetIcon.B64 and iconCacheSrc ~= nil then
		if iconCacheFile and isfile then
			local okF, exists = pcall(isfile, iconCacheFile)
			if okF and not exists then
				iconCacheB64, iconCacheSrc, iconCacheFile = nil, nil, nil
			else
				return iconCacheSrc
			end
		else
			return iconCacheSrc
		end
	end
	local r, rName
	if S.AssetIcon and S.AssetIcon.B64 and writefile and iconFailB64 ~= S.AssetIcon.B64 then
		r, rName = embeddedSource(S.AssetIcon)
		if not (r and r ~= "") then iconFailB64 = S.AssetIcon.B64 end
	end
	if r and r ~= "" then
		iconCacheB64, iconCacheSrc, iconCacheFile = S.AssetIcon.B64, r, rName
		return r
	end
	return Core.bgSource()
end

function Core.guiParents(lp)
	local list = {}
	if not lp then return list end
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
	local parents = Core.guiParents(lp)
	local main = parents[1]
	for _, parent in ipairs(parents) do
		if parent ~= main then
			local stale = parent:FindFirstChild(name)
			if stale then
				local live = false
				for _, w in ipairs(S.Windows or {}) do
					if w.Gui == stale then live = true break end
				end
				if not live then stale:Destroy() end
			end
		end
	end
end

function S.CancelAll()
	if not S._tweens then return end
	local seen = {}
	for _, props in pairs(S._tweens) do
		for _, e in pairs(props) do
			if e and e.tw and not seen[e.tw] then
				seen[e.tw] = true
				pcall(function() e.tw:Cancel() end)
			end
		end
	end
	S._tweens = setmetatable({}, { __mode = "k" })
end

function S.Delay(t, fn, ...)
	if task and task.delay then
		task.delay(t, fn, ...)
		return true
	end
	return false
end

function Core.inGrip(obj, input)
	if not (input and input.Position) then return false end
	local node = obj
	while node and node.Parent and not node.Parent:IsA("ScreenGui") do node = node.Parent end
	if not node or not node:IsA("GuiObject") then return false end
	local p, s = node.AbsolutePosition, node.AbsoluteSize
	local x, y = input.Position.X, input.Position.Y
	return x >= p.X + s.X - 44 and y >= p.Y + s.Y - 44 and x <= p.X + s.X and y <= p.Y + s.Y
end

function Core.dip(obj, down, up)
	local sc = nil
	local dipSrc = nil
	local uisConn = nil
	local uis = nil
	pcall(function() uis = game:GetService("UserInputService") end)
	local function dipRestore()
		if uisConn then pcall(function() uisConn:Disconnect() end) uisConn = nil end
		if not dipSrc then return end
		dipSrc = nil
		S.Tween(obj, { BackgroundTransparency = up }, 0.16)
		if sc then S.Tween(sc, { Scale = 1 }, 0.16, Enum.EasingStyle.Quint) end
	end
	obj.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dipSrc = input
			if uis and uis.InputEnded and not uisConn then
				uisConn = uis.InputEnded:Connect(function(inp)
					if inp == dipSrc then dipRestore() end
				end)
			end
			S.Tween(obj, { BackgroundTransparency = down }, 0.1)
			if not sc then sc = obj:FindFirstChildOfClass("UIScale") or Core.mk("UIScale", {}, obj) end
			S.Tween(sc, { Scale = 0.95 }, 0.1)
		end
	end)
	obj.InputEnded:Connect(function(input)
		if input ~= dipSrc then return end
		dipRestore()
	end)
	-- NOTE: no InputCanceled hookup — that event does not exist on the user's
	-- Delta client (probe2, 2026-12-05); InputEnded + the UIS safety net cover it.
	obj.Destroying:Connect(function()
		if uisConn then pcall(function() uisConn:Disconnect() end) uisConn = nil end
		dipSrc = nil
	end)
end

local function tweenInfo(dur, style, dir)
	dur = dur or 0.15
	style = style or Enum.EasingStyle.Quad
	dir = dir or Enum.EasingDirection.Out
	S._tweenInfos = S._tweenInfos or {}
	local byDur = S._tweenInfos[dur]
	if not byDur then byDur = {} S._tweenInfos[dur] = byDur end
	local byStyle = byDur[style]
	if not byStyle then byStyle = {} byDur[style] = byStyle end
	local info = byStyle[dir]
	if not info then
		info = TweenInfo.new(dur, style, dir)
		byStyle[dir] = info
	end
	return info
end

function S.Tween(obj, props, dur, style, dir)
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
			local tw = S._tweenSvc:Create(obj, tweenInfo(dur, style, dir), props)
			if tw and tw.Play then
				S._tweens = S._tweens or setmetatable({}, { __mode = "k" })
				local reg = S._tweens[obj]
				if not reg then reg = {} S._tweens[obj] = reg end
				local cancelled = nil
				for k in pairs(props) do
					local old = reg[k]
					if old and old.tw and old.tw ~= tw and not (cancelled and cancelled[old.tw]) then
						cancelled = cancelled or {}
						cancelled[old.tw] = true
						pcall(function() old.tw:Cancel() end)
						local playing = false
						pcall(function() playing = old.tw.PlaybackState == Enum.PlaybackState.Playing end)
						local left = {}
						if playing then
							for pk, pv in pairs(old.goals) do
								if props[pk] == nil then left[pk] = pv end
							end
						end
						if next(left) then
							local oi = old.info
								local ltw = S._tweenSvc:Create(obj, oi and tweenInfo(oi[1], oi[2], oi[3]) or tweenInfo(dur, style, dir), left)
							if ltw and ltw.Play then
								for pk in pairs(left) do reg[pk] = { tw = ltw, goals = left, info = oi or { dur, style, dir } } end
								ltw:Play()
							end
						end
					end
					local goalsCopy = {}
					for pk, pv in pairs(props) do goalsCopy[pk] = pv end
					reg[k] = { tw = tw, goals = goalsCopy, info = { dur, style, dir } }
				end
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

function S.Cancel(obj, prop)
	if not S._tweens then return end
	local reg = S._tweens[obj]
	if not reg then return end
	if prop then
		local e = reg[prop]
		if e and e.tw then
			local left = {}
			for pk, pv in pairs(e.goals) do if pk ~= prop then left[pk] = pv end end
			pcall(function() e.tw:Cancel() end)
			for pk in pairs(e.goals) do if reg[pk] and reg[pk].tw == e.tw then reg[pk] = nil end end
			if next(left) and S._tweenOk and S._tweenSvc then
				local oi = e.info
				local okL, ltw = pcall(function() return S._tweenSvc:Create(obj, oi and tweenInfo(oi[1], oi[2], oi[3]) or tweenInfo(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), left) end)
				if okL and ltw and ltw.Play then
					for pk in pairs(left) do reg[pk] = { tw = ltw, goals = left, info = oi } end
					pcall(function() ltw:Play() end)
				end
			end
		end
	else
		local seen = {}
		for _, e in pairs(reg) do
			if e.tw and not seen[e.tw] then
				seen[e.tw] = true
				pcall(function() e.tw:Cancel() end)
			end
		end
		S._tweens[obj] = nil
	end
end

local S = select(1, ...) or _G.__OSAGE

local Anim = {}
S.Anim = Anim

local homes = setmetatable({}, { __mode = "k" })
local nudging = setmetatable({}, { __mode = "k" })

function Anim.nudge(obj, dx, dy, dur, style)
	if not obj then return end
	local home
	if nudging[obj] and homes[obj] then
		home = homes[obj]
	else
		home = obj.Position
		homes[obj] = home
	end
	nudging[obj] = true
	obj.Position = UDim2.new(home.X.Scale, home.X.Offset + (dx or 0), home.Y.Scale, home.Y.Offset + (dy or 0))
	S.Tween(obj, { Position = home }, dur or 0.18, style)
	S.Delay((dur or 0.18) + 0.05, function() nudging[obj] = nil end)
end

function Anim.popScale(scaleObj, from, to, dur)
	if not scaleObj then return end
	scaleObj.Scale = from
	S.Tween(scaleObj, { Scale = to }, dur or 0.15)
end

local S = select(1, ...) or _G.__OSAGE

S.Asset = {
	Name = "ui_bg.jpg",
	Checksum = 810343,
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

S.AssetIcon = {
	Name = "ui_icon.jpg",
	Checksum = 314166,
	Size = 27848,
	B64 = table.concat({
		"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",
	}),
}

local S = select(1, ...) or _G.__OSAGE
local UIS = game:GetService("UserInputService")

if S.Input and S.Input.Destroy then pcall(S.Input.Destroy) end
local Input = { Callbacks = {}, Compact = false, Touch = false }
S.Input = Input
local conns = {}
local function track(c)
	if c then table.insert(conns, c) end
	return c
end

local alive = false
local dead = false
local deadLib = nil
local polls = {}
local camConn = nil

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
		local cbs = {}
		for i, cb in ipairs(Input.Callbacks) do cbs[i] = cb end
		for _, cb in ipairs(cbs) do
			if not alive then break end
			local ok = pcall(cb, compact, touch)
			if not ok and S.Err then S.Err.note("input") end
		end
	end
	return compact, touch
end

local function bindCamera()
	if camConn then pcall(function() camConn:Disconnect() end) camConn = nil end
	local cam = workspace.CurrentCamera
	if cam then
		pcall(function()
			camConn = cam:GetPropertyChangedSignal("ViewportSize"):Connect(evaluate)
		end)
	end
	evaluate()
end

local function registerAll()
	if alive then return end
	alive = true
	track(UIS.InputBegan:Connect(function(input, gpe)
		local handlers = {}
		for i, cb in ipairs(Input.KeyHandlers) do handlers[i] = cb end
		for _, cb in ipairs(handlers) do
			local ok, stop = pcall(cb, input, gpe, false)
			if ok and stop then break end
		end
	end))
	track(UIS.InputEnded:Connect(function(input, gpe)
		local handlers = {}
		for i, cb in ipairs(Input.KeyHandlers) do handlers[i] = cb end
		for _, cb in ipairs(handlers) do
			local ok, stop = pcall(cb, input, gpe, true)
			if ok and stop then break end
		end
	end))
	pcall(function()
		track(UIS:GetPropertyChangedSignal("PreferredInput"):Connect(evaluate))
	end)
	pcall(function()
		track(UIS:GetPropertyChangedSignal("TouchEnabled"):Connect(evaluate))
	end)
	pcall(function()
		track(UIS:GetPropertyChangedSignal("KeyboardEnabled"):Connect(evaluate))
	end)
	pcall(function()
		track(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindCamera))
	end)
	bindCamera()
	evaluate()
end

local function ensure()
	if dead then
		if S.Lib and S.Lib ~= deadLib then
			dead = false
			deadLib = nil
		else
			return
		end
	end
	if not alive then registerAll() end
end

local RunService = game:GetService("RunService")

function Input.Poll(input, move, done)
	ensure()
	local conn
	local stop
	local uisA, uisB
	local function baseStop(cancelled)
		if not conn then return end
		conn:Disconnect()
		conn = nil
		if uisA then pcall(function() uisA:Disconnect() end) uisA = nil end
		if uisB then pcall(function() uisB:Disconnect() end) uisB = nil end
		if stop then polls[stop] = nil end
		if done then pcall(done, cancelled) end
	end
	local function inputState()
		return pcall(function() return input.UserInputState end)
	end
	conn = RunService.Heartbeat:Connect(function()
		local okS, st = inputState()
		if not okS then stop(true) return end
		if st == Enum.UserInputState.End or st == Enum.UserInputState.Cancel then
			stop(st == Enum.UserInputState.Cancel)
			return
		end
		if not pcall(move, input) then stop(true) end
	end)
	stop = baseStop
	if S.Reg then
		local okR, item = pcall(S.Reg.add, "poll", function() baseStop(true) end)
		if okR and item then
			stop = function(cancelled)
				if item then S.Reg.drop(item) item = nil end
				baseStop(cancelled)
			end
		end
	end
	-- Device belt-and-braces: a ScrollingFrame ancestor can stop feeding the
	-- captured InputObject, but UserInputService keeps reporting the gesture.
	pcall(function()
		local uis = game:GetService("UserInputService")
		if uis and uis.InputChanged then
			uisA = uis.InputChanged:Connect(function(i2)
				if i2 == input then pcall(move, i2) end
			end)
		end
		if uis and uis.InputEnded then
			uisB = uis.InputEnded:Connect(function(i2)
				if i2 == input then stop(false) end
			end)
		end
	end)
	polls[stop] = true
	local ok0, st0 = inputState()
	if not (ok0 and (st0 == Enum.UserInputState.End or st0 == Enum.UserInputState.Cancel)) then
		pcall(move, input)
	end
	return stop
end

function Input.Start(input, move, done)
	return Input.Poll(input, move, done)
end

function Input.Get()
	return Input.Compact, Input.Touch
end

function Input.OnChange(cb)
	ensure()
	table.insert(Input.Callbacks, cb)
	return function()
		for i, v in ipairs(Input.Callbacks) do
			if v == cb then table.remove(Input.Callbacks, i) break end
		end
	end
end

Input.KeyHandlers = {}

function Input.OnKey(cb)
	ensure()
	table.insert(Input.KeyHandlers, cb)
	return function()
		for i, v in ipairs(Input.KeyHandlers) do
			if v == cb then table.remove(Input.KeyHandlers, i) break end
		end
	end
end

function Input.Destroy()
	dead = true
	deadLib = S.Lib
	local stops = {}
	for stop in pairs(polls) do table.insert(stops, stop) end
	for _, stop in ipairs(stops) do pcall(stop, false) end
	for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
	conns = {}
	if camConn then pcall(function() camConn:Disconnect() end) camConn = nil end
	alive = false
	Input.Compact = false
	Input.Touch = false
	Input.KeyHandlers = {}
	Input.Callbacks = {}
end

registerAll()

local S = select(1, ...) or _G.__OSAGE
local Http = game:GetService("HttpService")

if S.Store and S.Store.Flush then pcall(S.Store.Flush) end
local Store = { Data = {}, Defaults = {}, Loaded = false, Pending = false, Profile = nil, Listeners = {} }
S.Store = Store
S.Refreshers = S.Refreshers or {}

local function fileFor(name)
	if name and name ~= "" then
		local safe = string.gsub(tostring(name), "[^%w%-%.]", function(ch)
			if ch == "_" then return "__" end
			return "_" .. string.format("%02x", string.byte(ch))
		end)
		safe = string.gsub(safe, "^%.+", function(m) return string.rep("_2e", #m) end)
		if safe ~= "" then
			local fn = "osage_" .. safe .. ".json"
			if fn == S.Settings.ConfigFile then fn = "osage_" .. safe .. "_p.json" end
			return fn
		end
		return S.Settings.ConfigFile
	end
	return S.Settings.ConfigFile
end

function Store.Load()
	if Store.Loaded then return end
	Store.Loaded = true
	Store.Gen = (Store.Gen or 0) + 1
	if readfile and isfile then
		local file = fileFor(Store.Profile)
		local ok, isf = pcall(isfile, file)
		if not (ok and isf) and Store.Profile then
			local legacy = "osage_" .. tostring(Store.Profile) .. ".json"
			if legacy ~= file then
				local okL, isfL = pcall(isfile, legacy)
				if okL and isfL then file = legacy ok, isf = true, true end
			end
		end
		local decoded = false
		if ok and isf then
			local okR, raw = pcall(readfile, file)
			if okR and type(raw) == "string" then
				local okJ, data = pcall(function() return Http:JSONDecode(raw) end)
				if okJ and type(data) == "table" then
					decoded = true
					if data[1] ~= nil then local clean = {} for k, v in pairs(data) do if type(k) == "string" then clean[k] = v end end data = clean end
					Store.Data = data
				end
			end
		end
		if not decoded and Store.Profile then
			if S.Err then S.Err.note("store") end
			local legacy = "osage_" .. tostring(Store.Profile) .. ".json"
			if legacy ~= file then
				local okL, isfL = pcall(isfile, legacy)
				if okL and isfL then
					local okR2, raw2 = pcall(readfile, legacy)
					if okR2 and type(raw2) == "string" then
						local okJ2, data2 = pcall(function() return Http:JSONDecode(raw2) end)
						if okJ2 and type(data2) == "table" then
							if data2[1] ~= nil then local clean = {} for k, v in pairs(data2) do if type(k) == "string" then clean[k] = v end end data2 = clean end
							Store.Data = data2
						end
					end
				end
			end
		end
	end
end

local SAN_DROP = {}
local function sanitize(v, depth, seen)
	if type(v) == "number" then
		if v ~= v or v == math.huge or v == -math.huge then return 0 end
		return v
	end
	if type(v) == "string" or type(v) == "boolean" or v == nil then return v end
	if type(v) ~= "table" then return SAN_DROP end
	if depth <= 0 or seen[v] then return {} end
	seen[v] = true
	local hasArr, hasHash = false, false
	for k in pairs(v) do
		if type(k) == "number" and k >= 1 and k == math.floor(k) then hasArr = true else hasHash = true end
	end
	local out = {}
	if hasArr and not hasHash then
		for i = 1, #v do
			local sv = sanitize(v[i], depth - 1, seen)
			if sv ~= SAN_DROP then out[i] = sv end
		end
	else
		for k, val in pairs(v) do
			if type(k) == "string" then
				local sv = sanitize(val, depth - 1, seen)
				if sv ~= SAN_DROP then out[k] = sv end
			end
		end
	end
	seen[v] = nil
	return out
end

local function writeNow()
	if writefile then
		local ok = pcall(function()
			writefile(fileFor(Store.Profile), Http:JSONEncode(Store.Data))
		end)
		if not ok then
			Store.Data = sanitize(Store.Data, 8, {})
			ok = pcall(function()
				writefile(fileFor(Store.Profile), Http:JSONEncode(Store.Data))
			end)
		end
		return ok
	end
	return true
end

function Store.Save()
	Store.Dirty = true
	if Store.Pending then return end
	Store.Pending = true
	local ok = S.Delay(0.4, function()
		Store.Pending = false
		if Store.Dirty then
			if writeNow() then
				Store.Dirty = false
				Store._saveRetries = 0
			else
				if S.Err then S.Err.note("store") end
				Store._saveRetries = (Store._saveRetries or 0) + 1
				if Store._saveRetries <= 2 then
					S.Delay(2, function()
						if Store.Dirty and writeNow() then Store.Dirty = false Store._saveRetries = 0 end
					end)
				end
			end
		end
	end)
	if not ok then
		Store.Pending = false
		if writeNow() then Store.Dirty = false end
	end
end

function Store.Flush()
	if Store.Dirty then
		if writeNow() then Store.Dirty = false
		elseif S.Err then S.Err.note("store") end
	end
end

local function notify(flag, value)
	local copy = {}
	for i, cb in ipairs(Store.Listeners) do copy[i] = cb end
	for _, cb in ipairs(copy) do
		local ok = pcall(cb, flag, value)
		if not ok and S.Err then S.Err.note("store") end
	end
end

function Store.Get(flag, default)
	Store.Load()
	local v = Store.Data[flag]
	if v == nil then
		if flag ~= nil and Store.Defaults[flag] ~= nil then return Store.Defaults[flag] end
		if flag ~= nil and default ~= nil then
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
	local copy = {}
	for i, cb in ipairs(Store.Listeners) do copy[i] = cb end
	for k in pairs(seen) do
		local v = Store.Peek(k)
		for _, cb in ipairs(copy) do
			local ok = pcall(cb, k, v)
			if not ok and S.Err then S.Err.note("store") end
		end
	end
end

local function deepEq(a, b, depth)
	if a == b then return true end
	if type(a) ~= "table" or type(b) ~= "table" then return false end
	if (depth or 0) <= 0 then return false end
	for k, v in pairs(a) do
		if not deepEq(v, b[k], (depth or 8) - 1) then return false end
	end
	for k in pairs(b) do
		if a[k] == nil then return false end
	end
	return true
end

function Store.Set(flag, value)
	if flag == nil then return end
	local tv = type(value)
	if tv == "function" or tv == "userdata" or tv == "thread" then return end
	if tv == "number" and (value ~= value or value == math.huge or value == -math.huge) then return end
	if tv == "table" then
		value = sanitize(value, 8, {})
		if deepEq(Store.Data[flag], value, 8) then return end
	elseif Store.Data[flag] == value then return end
	Store.Data[flag] = value
	Store.Gen = (Store.Gen or 0) + 1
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
			if okR and type(raw) == "string" then raw = string.match(raw, "^%s*(.-)%s*$") end
			if okR and type(raw) == "string" and raw ~= "" and raw ~= "default" then
				Store.Profile = raw
				Store.Data = {}
				Store.Loaded = false
			end
		end
	end
end

function Store.SetProfile(name, noRemember)
	Store.Flush()
	if type(name) == "string" then name = string.match(name, "^%s*(.-)%s*$") end
	if name == "" or name == "default" then name = nil end
	Store.Profile = name
	if not noRemember then Store.RememberProfile() end
	Store.Data = {}
	Store.Loaded = false
	Store.Load()
	local refs = {}
	for i, fn in ipairs(S.Refreshers) do refs[i] = fn end
	for _, fn in ipairs(refs) do
		local ok = pcall(fn)
		if not ok and S.Err then S.Err.note("refresh") end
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

local lastResizeCompact = nil
function Elements.ResizeAll()
	local cNow = (S.Input and S.Input.Compact) and true or false
	if lastResizeCompact == cNow then return end
	lastResizeCompact = cNow
	for _, f in ipairs(Elements.All) do
		local base = f:GetAttribute("BaseH")
		if base then f.Size = UDim2.new(1, 0, 0, rowH(base) + (f:GetAttribute("Extra") or 0)) end
	end
end

function Elements.UpdateVisible(f)
	f.Visible = not (f:GetAttribute("DepHidden") or f:GetAttribute("SearchHidden") or f:GetAttribute("HostHidden") or f:GetAttribute("OsageDismissed"))
end

local function makeApi(container, scrollPage)
	local api = {}

	local refIndex = setmetatable({}, { __mode = "k" })
	local function regRef(f, fn)
		table.insert(S.Refreshers, fn)
		refIndex[fn] = #S.Refreshers
		local function dropRef()
			local i = refIndex[fn]
			if i and S.Refreshers[i] == fn then
				local last = S.Refreshers[#S.Refreshers]
				S.Refreshers[i] = last
				if last ~= fn then refIndex[last] = i end
				S.Refreshers[#S.Refreshers] = nil
				refIndex[fn] = nil
			else
				for j, v in ipairs(S.Refreshers) do
					if v == fn then table.remove(S.Refreshers, j) break end
				end
				refIndex[fn] = nil
			end
		end
		local regItem = S.Reg and S.Reg.add("ref", dropRef)
		f.Destroying:Connect(function()
			dropRef()
			if regItem then S.Reg.drop(regItem) regItem = nil end
		end)
	end

	local function syncFlag(f, flag, apply)
		if not flag then return end
		local off = S.Store.OnChange(function(fl, v)
			if fl == flag then apply(v) end
		end)
		f.Destroying:Connect(off)
	end

	local allIndex = setmetatable({}, { __mode = "k" })
	local function trackAll(f)
		table.insert(Elements.All, f)
		allIndex[f] = #Elements.All
		f.Destroying:Connect(function()
			local i = allIndex[f]
			if i and Elements.All[i] == f then
				local last = Elements.All[#Elements.All]
				Elements.All[i] = last
				if last ~= f then allIndex[last] = i end
				Elements.All[#Elements.All] = nil
				allIndex[f] = nil
			else
				for j, v in ipairs(Elements.All) do
					if v == f then table.remove(Elements.All, j) break end
				end
				allIndex[f] = nil
			end
		end)
	end

	local function card(name, baseH)
		local grouped = container and container:GetAttribute("OsageGroup")
		local f = Core.mk("Frame", {
			Size = UDim2.new(1, 0, 0, rowH(baseH)), BackgroundColor3 = T.Panel,
			BackgroundTransparency = grouped and 1 or 0.3, ZIndex = 15, LayoutOrder = Core.nextOrder(),
		}, container)
		Core.corner(f, 14)
		if grouped then
			local gc = Elements._groupCounts
			if not gc then gc = setmetatable({}, { __mode = "k" }) Elements._groupCounts = gc end
			local sib = gc[container] or 0
			gc[container] = sib + 1
			f.Destroying:Connect(function() gc[container] = (gc[container] or 1) - 1 end)
			if sib > 0 then
				Core.mk("Frame", {
					Position = UDim2.new(0, 10, 0, 0), Size = UDim2.new(1, -20, 0, 1),
					BackgroundColor3 = T.Line, BackgroundTransparency = 0.78, BorderSizePixel = 0, ZIndex = 16,
				}, f)
			end
		else
			Core.grad(f, 196)
			Core.strokeFx(f, 0.8)
		end
		f:SetAttribute("SearchName", name)
		f:SetAttribute("BaseH", baseH)
		f.MouseEnter:Connect(function()
			if not (S.Input and S.Input.Touch) then S.Tween(f, { BackgroundTransparency = grouped and 0.88 or 0.22 }, 0.1) end
		end)
		f.MouseLeave:Connect(function() S.Tween(f, { BackgroundTransparency = grouped and 1 or 0.3 }, 0.1) end)
		trackAll(f)
		if S._searchHooks then
			for _, h in ipairs(S._searchHooks) do pcall(h, f) end
		end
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
			TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, LineHeight = 1.4, ZIndex = 16,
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
	local tipGen = 0
	local function tooltip(f, opt)
		if not (opt and opt.Tooltip) then return end
		f.Active = true
		local function watchTip(gen)
			S.Delay(0.25, function()
				if (tipGen or 0) ~= gen or not tip or not tip.Parent or not tip.Visible then return end
				local node, vis = f, true
				while node and node:IsA("GuiObject") do
					if not node.Visible then vis = false break end
					node = node.Parent
				end
				if not vis then tip.Visible = false return end
				watchTip(gen)
			end)
		end
		f.MouseEnter:Connect(function()
			local root = f:FindFirstAncestorOfClass("ScreenGui")
			if not root then return end
			if not tip or not tip.Parent then
				tip = Core.mk("TextLabel", {
					BackgroundColor3 = T.Pop, TextColor3 = T.Text,
					Font = Enum.Font.BuilderSans, TextSize = 12, ZIndex = 90,
				}, root)
				Core.corner(tip, 6)
			end
			tip.Text = opt.Tooltip
			local tw = math.max(90, (utf8.len(opt.Tooltip) or 6) * 13 + 22)
			local rs = root.AbsoluteSize
			if rs.X > 0 then tw = math.min(tw, math.max(90, rs.X - 8)) end
			tip.Size = UDim2.new(0, tw, 0, 26)
			local tx = f.AbsolutePosition.X
			if rs.X > 0 then tx = math.clamp(tx, 4, math.max(4, rs.X - tw - 4)) end
			local ty = f.AbsolutePosition.Y - 28
			if ty < 4 then ty = f.AbsolutePosition.Y + f.AbsoluteSize.Y + 4 end
			if rs.Y > 0 then ty = math.clamp(ty, 4, math.max(4, rs.Y - 30)) end
			tip.Position = UDim2.new(0, tx, 0, ty)
			tip.Visible = true
			tipGen = (tipGen or 0) + 1
			watchTip(tipGen)
		end)
		f.MouseLeave:Connect(function()
			if tip then tip.Visible = false end
		end)
		f.Destroying:Connect(function()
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
									BackgroundColor3 = T.Pop, TextColor3 = T.Text,
									Font = Enum.Font.BuilderSans, TextSize = 12, ZIndex = 90,
								}, root)
								Core.corner(tip, 6)
							end
							tip.Text = opt.Tooltip
							tip.Size = UDim2.new(0, math.max(90, (utf8.len(opt.Tooltip) or 6) * 13 + 22), 0, 26)
							tip.Position = UDim2.new(0, f.AbsolutePosition.X, 0, math.max(0, f.AbsolutePosition.Y - 28))
							tip.Visible = true
							local gen = (tipGen or 0) + 1
						tipGen = gen
						S.Delay(2, function() if tip and tipGen == gen then tip.Visible = false end end)
						end
					end
				end)
			end
		end)
		f.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.Touch then pressing = false end
		end)
		-- (no InputCanceled: absent on Delta; InputEnded above covers the reset)
	end

	local function attachVis(f, obj)
		function obj.Hide()
			f:SetAttribute("HostHidden", true)
			Elements.UpdateVisible(f)
		end
		function obj.Show()
			f:SetAttribute("HostHidden", false)
			Elements.UpdateVisible(f)
		end
		function obj.IsHidden()
			return f:GetAttribute("HostHidden") == true
		end
	end


	local function bindChip(f, opt, action)
		if not opt.Bind then return nil end
		local flag = opt.Flag and (opt.Flag .. "_bind") or nil
		local keyName = "None"
		if flag then
			local sv = S.Store.Get(flag, nil)
			if type(sv) == "string" then keyName = sv end
		end
		if keyName == "None" and type(opt.Bind) == "string" then keyName = opt.Bind end
		local chip = Core.mk("TextButton", {
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -68, 0, 9), Size = UDim2.new(0, 54, 0, 26),
			BackgroundColor3 = T.PanelDark, TextColor3 = T.TextOnDark, Font = Enum.Font.BuilderSansBold,
			TextSize = 11, ZIndex = 17, TextTruncate = Enum.TextTruncate.AtEnd,
		}, f)
		Core.corner(chip, 8)
		Core.dip(chip, 0.25, 0)
		local capturing = false
		local dead = false
		local capCancel = nil
		local function render()
			chip.Text = capturing and "..." or (keyName == "None" and "キー" or keyName)
			chip.BackgroundColor3 = capturing and T.Off or T.PanelDark
		end
		local function stopCapture()
			capturing = false
			if capCancel and S.__kbCapCancel == capCancel then S.__kbCapCancel = nil end
			capCancel = nil
			render()
		end
		chip.Activated:Connect(function()
			if dead then return end
			if capturing then stopCapture() return end
			if S.__kbCapCancel then pcall(S.__kbCapCancel) end
			capturing = true
			capCancel = function() if not dead then stopCapture() end end
			S.__kbCapCancel = capCancel
			render()
		end)
		local offKey = S.Input.OnKey(function(input, gpe, ended)
			if dead or input.UserInputType ~= Enum.UserInputType.Keyboard then return end
			if not ended and capturing and not gpe then
				capturing = false
				S.__kbCapInput = input
				if S.__kbCapCancel == capCancel then S.__kbCapCancel = nil end
				capCancel = nil
				local kn = input.KeyCode.Name
				if kn == "Escape" then render() return true end
				keyName = (kn == "Backspace" or kn == "Delete") and "None" or kn
				if flag then S.Store.Set(flag, keyName) end
				render()
				return true
			end
			if S.__kbCapInput == input then S.__kbCapInput = nil return end
			if ended or gpe or S.__kbCapCancel then return end
			if keyName ~= "None" and input.KeyCode.Name == keyName then
				action()
				return true
			end
		end)
		if flag then
			regRef(f, function()
				local sv = S.Store.Get(flag, nil)
				keyName = (type(sv) == "string") and sv or "None"
				render()
			end)
		end
		f.Destroying:Connect(function()
			dead = true
			if capCancel and S.__kbCapCancel == capCancel then S.__kbCapCancel = nil end
			if offKey then offKey() end
		end)
		render()
		return chip
	end

	local ctx = { makeApi = makeApi, container = container, card = card, titleIn = titleIn, descIn = descIn, depend = depend, tooltip = tooltip, norm = norm, extraH = extraH, regRef = regRef, syncFlag = syncFlag, trackAll = trackAll, rowH = rowH, scrollPage = scrollPage, Store = S.Store, Theme = T, Core = Core, attachVis = attachVis, bindChip = bindChip }
	for _, part in pairs(S.ElementsParts or {}) do
		local t = part(ctx)
		for k, v in pairs(t) do api[k] = v end
	end

	for name, fn in pairs(S.CustomElements or {}) do
		if type(fn) == "function" and api[name] == nil then
			local raw = function(text, opt)
				local ok, r = pcall(fn, ctx, text, opt)
				if not ok then if S.Err then S.Err.note("element") end return nil end
				return r
			end
			api[name] = function(a, b, c)
				if a == api then return raw(b, c) end
				return raw(a, b, c)
			end
		end
	end

	local function isOpts(t) return type(t) == "table" and t[1] == nil end
	for _, k in ipairs({ "Label", "Paragraph", "Section", "Button", "Toggle", "Slider", "Dropdown", "MultiDropdown", "Textbox", "Keybind", "Progress", "ColorPicker", "Code", "Graph", "Stat", "Image", "HoldButton", "Divider", "Spacer", "Banner", "Radio", "Chips", "Segmented", "Stepper", "Password", "TextArea", "List", "Log", "Palette", "Rating", "Avatar", "Clock", "Timer", "SubTabs", "Table", "Tree", "ProgressRing", "Plot", "Gauge", "Carousel", "Seek", "DateInput", "TimeInput", "SearchList", "ColorHistory", "ToggleGroup", "NumberPad" }) do
		local fn = api[k]
		api[k] = function(a, b, c)
			if a == api then
				if isOpts(b) then return fn(b.Text or b.Name or b.Title or "", b) end
				if b == nil then b = "" end
				if type(c) ~= "table" and not (k == "Button" and type(c) == "function") then c = {} end
				return fn(b, c)
			end
			if isOpts(a) then return fn(a.Text or a.Name or a.Title or "", a) end
			if a == nil then a = "" end
			if type(b) ~= "table" and not (k == "Button" and type(b) == "function") then b = {} end
			return fn(a, b)
		end
	end

	if api.AddToggle == nil then api.AddToggle = api.Toggle end
	if api.AddSlider == nil then api.AddSlider = api.Slider end
	if api.AddButton == nil then api.AddButton = api.Button end
	if api.AddDropdown == nil then api.AddDropdown = api.Dropdown end
	if api.AddInput == nil then api.AddInput = api.Textbox end
	if api.AddParagraph == nil then api.AddParagraph = api.Paragraph end
	if api.AddSection == nil then api.AddSection = api.Section end
	if api.AddKeybind == nil then api.AddKeybind = api.Keybind end
	if api.AddColorPicker == nil then api.AddColorPicker = api.ColorPicker end
	if api.AddLabel == nil then api.AddLabel = api.Label end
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
	local attachVis = ctx.attachVis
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
		if type(opt.Content) == "string" and opt.Content ~= "" and not string.find(text, opt.Content, 1, true) then
			text = (text ~= "" and (text .. "\n") or "") .. opt.Content
		end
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
		l.LineHeight = 1.4
		l.TextYAlignment = Enum.TextYAlignment.Top
		depend(f, opt)
		tooltip(f, opt)
		return f
	end

	function P.Section(text, opt)
		opt = norm(opt or {})
		local f = Core.mk("Frame", {
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = T.Panel, BackgroundTransparency = 1, ZIndex = 15,
			LayoutOrder = Core.nextOrder(),
		}, container)
		Core.corner(f, 12)
		f:SetAttribute("SearchName", text)
		trackAll(f)
		local head = Core.mk("TextLabel", {
			Size = UDim2.new(1, -16, 0, 26), Position = UDim2.new(0, 8, 0, 2),
			BackgroundTransparency = 1, Text = text, TextColor3 = T.Sub,
			Font = Enum.Font.BuilderSansBold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 16,
		}, f)
		Core.mk("UIPadding", { PaddingLeft = UDim.new(0, 10) }, head)
		local bar = Core.mk("Frame", {
			Position = UDim2.new(0, -10, 0, 6), Size = UDim2.new(0, 3, 0, 14),
			BackgroundColor3 = T.PanelDark, ZIndex = 16,
		}, head)
		local content = Core.mk("Frame", {
			Position = UDim2.new(0, 6, 0, 30), Size = UDim2.new(1, -12, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = T.Panel, BackgroundTransparency = 0.3, ZIndex = 15,
		}, f)
		Core.corner(content, 14)
		Core.grad(content, 196)
		Core.strokeFx(content, 0.8)
		content:SetAttribute("OsageGroup", true)
		Core.mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, content)
		Core.mk("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4) }, content)
		local chev = Core.mk("TextLabel", {
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 2), Size = UDim2.new(0, 26, 0, 26),
			BackgroundTransparency = 1, Text = "▼", TextColor3 = T.Sub,
			Font = Enum.Font.BuilderSansBold, TextSize = 12, ZIndex = 16,
		}, f)
		local hbtn = Core.mk("TextButton", {
			Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, Text = "", ZIndex = 17,
		}, f)
		local collapsed = opt.Collapsed and true or false
		if collapsed then
			content.Visible = false
			chev.Rotation = -90
		end
		hbtn.Activated:Connect(function()
			collapsed = not collapsed
			content.Visible = not collapsed
			S.Tween(chev, { Rotation = collapsed and -90 or 0 }, 0.15)
		end)
		depend(f, opt)
		tooltip(f, opt)
		local secApi = makeApi(content, scrollPage)
		secApi.Frame = f
		if attachVis then attachVis(f, secApi) end
		return secApi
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
			Size = UDim2.new(1, 0, 1, hasDesc and -34 or 0), BackgroundTransparency = 1, Text = text,
			TextColor3 = T.Text, Font = Enum.Font.BuilderSansBold, TextSize = 15, ZIndex = 16,
		}, f)
		local restT = f.BackgroundTransparency
		local pressT = (restT >= 1) and 0.88 or 0.18
		local btnHovered = false
		f.MouseEnter:Connect(function() btnHovered = true end)
		f.MouseLeave:Connect(function() btnHovered = false end)
		b.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				f.BackgroundTransparency = pressT
			end
		end)
		local function restoreBtnBg()
			if btnHovered and not (S.Input and S.Input.Touch) then
				f.BackgroundTransparency = f:GetAttribute("OsageGroup") and 0.88 or 0.22
			else
				f.BackgroundTransparency = restT
			end
		end
		b.InputEnded:Connect(restoreBtnBg)
		-- (no InputCanceled: absent on Delta; InputEnded covers the restore)
		if opt then
			local dl = descIn(f, opt.Desc, 37)
			if dl then dl.Position = UDim2.new(0, 10, 1, -36) dl.Size = UDim2.new(1, -20, 0, 30) end
			depend(f, opt)
			tooltip(f, opt)
		end
		if opt and opt.Bind then ctx.bindChip(f, opt, function() S.Safe(cb) end) end
		if opt and opt.DoubleClick then
			local armed = false
			local armGen = 0
			b.Activated:Connect(function()
				if not armed then
					armed = true
					armGen += 1
					local gen = armGen
					b.Text = "もう一度押すと実行"
					S.Delay(1.2, function()
						if armGen == gen then
							armed = false
							if b.Parent then b.Text = text end
						end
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
		Core.corner(b, 8)
		Core.dip(b, 0.25, 0)
		depend(f, opt)
		tooltip(f, opt)
		local copyGen = 0
		b.Activated:Connect(function()
			local setter = setclipboard or toclipboard or writeclipboard
			local ok = setter ~= nil and pcall(setter, text)
			b.Text = ok and "コピー済み" or "未対応"
			copyGen += 1
			local g = copyGen
			S.Delay(1.2, function() if b.Parent and copyGen == g then b.Text = "コピー" end end)
		end)
		return f
	end

	function P.Graph(text, opt)
		opt = norm(opt or {})
		local f = card(text, 76 + extraH(opt))
		titleIn(f, text)
		descIn(f, opt.Desc, 60)
		local plot = Core.mk("Frame", {
			Position = UDim2.new(0, 10, 0, 30), Size = UDim2.new(1, -20, 0, 38),
			BackgroundColor3 = T.Panel, BackgroundTransparency = 0.55, ZIndex = 16,
		}, f)
		Core.corner(plot, 8)
		local N = 28
		local bars = {}
		for i = 1, N do
			local b = Core.mk("Frame", {
				AnchorPoint = Vector2.new(0, 1), Position = UDim2.new((i - 1) / N, 1, 1, -2),
				Size = UDim2.new(1 / N, -2, 0, 0), BackgroundColor3 = opt.Color or T.PanelDark, ZIndex = 17,
			}, plot)
			Core.corner(b, 2)
			bars[i] = b
		end
		local vals = {}
		local function repaint()
			local lo, hi = opt.Min, opt.Max
			if type(lo) ~= "number" or type(hi) ~= "number" then
				lo, hi = math.huge, -math.huge
				for _, v in ipairs(vals) do
					if v < lo then lo = v end
					if v > hi then hi = v end
				end
				if lo == math.huge then lo, hi = 0, 1 end
			end
			if lo ~= lo or hi ~= hi then lo, hi = 0, 1 end
			if hi <= lo then hi = lo + 1 end
			for i = 1, N do
				local v = vals[#vals - N + i]
				local frac = 0
				if v then frac = math.clamp((v - lo) / (hi - lo), 0, 1) end
				bars[i].Size = UDim2.new(1 / N, -2, frac * 0.89, 0)
			end
		end
		local obj = { Frame = f }
		function obj.Add(v)
			if type(v) ~= "number" or v ~= v or v == math.huge or v == -math.huge then return end
			table.insert(vals, v)
			if #vals > N * 4 then
				local kept = {}
				for i = #vals - N * 4 + 1, #vals do kept[#kept + 1] = vals[i] end
				vals = kept
			end
			repaint()
		end
		function obj.Set(arr)
			vals = {}
			if type(arr) == "table" then
				for _, v in ipairs(arr) do
					if type(v) == "number" and v == v and v ~= math.huge and v ~= -math.huge then table.insert(vals, v) end
				end
				if #vals > N * 4 then
					local kept = {}
					for i = #vals - N * 4 + 1, #vals do kept[#kept + 1] = vals[i] end
					vals = kept
				end
			end
			repaint()
		end
		function obj.Clear()
			vals = {}
			repaint()
		end
		function obj.Get()
			local c = {}
			for i, v in ipairs(vals) do c[i] = v end
			return c
		end
		if type(opt.Points) == "table" then obj.Set(opt.Points) end
		depend(f, opt)
		tooltip(f, opt)
		if attachVis then attachVis(f, obj) end
		return Core.dualize(obj)
	end

	function P.Stat(text, opt)
		opt = norm(opt or {})
		local f = card(text, 44 + extraH(opt))
		titleIn(f, text, 150)
		descIn(f, opt.Desc, 37, 20)
		local val = Core.mk("TextLabel", {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.new(0, 140, 0, 24),
			BackgroundTransparency = 1, Text = "", TextColor3 = T.Text, Font = Enum.Font.BuilderSansBold,
			TextSize = 15, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 16, TextTruncate = Enum.TextTruncate.AtEnd,
		}, f)
		local cur = opt.Value
		local function render()
			local s
			if type(opt.Format) == "function" then
				local ok, r = pcall(opt.Format, cur)
				s = ok and tostring(r) or tostring(cur)
			else
				s = (cur == nil) and "" or tostring(cur)
			end
			val.Text = s .. ((type(opt.Suffix) == "string" or type(opt.Suffix) == "number") and tostring(opt.Suffix) or "")
		end
		local obj = { Frame = f }
		function obj.Set(v)
			cur = v
			render()
		end
		function obj.Get() return cur end
		render()
		depend(f, opt)
		tooltip(f, opt)
		if attachVis then attachVis(f, obj) end
		return Core.dualize(obj)
	end

	function P.Image(text, opt)
		opt = norm(opt or {})
		local h = opt.Height
		if type(h) ~= "number" or h ~= h or h < 24 then h = 96 end
		if h > 400 then h = 400 end
		local f = card(text, h + extraH(opt))
		local img = Core.mk("ImageLabel", {
			Position = UDim2.new(0, 6, 0, 6), Size = UDim2.new(1, -12, 1, -12 - extraH(opt)),
			BackgroundTransparency = 1, Image = tostring(opt.Image or ""), ScaleType = Enum.ScaleType.Crop, ZIndex = 16,
		}, f)
		Core.corner(img, 10)
		if text and text ~= "" then
			local cap = Core.mk("TextLabel", {
				AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 10, 1, -10), Size = UDim2.new(1, -20, 0, 22),
				BackgroundColor3 = T.Panel, BackgroundTransparency = 0.35, Text = text, TextColor3 = T.Text,
				Font = Enum.Font.BuilderSansBold, TextSize = 12, ZIndex = 17,
			}, f)
			Core.corner(cap, 10)
		end
		descIn(f, opt.Desc, 26)
		depend(f, opt)
		tooltip(f, opt)
		return f
	end

	function P.HoldButton(text, opt)
		opt = norm(opt or {})
		local f = card(text, 44 + extraH(opt))
		local fill = Core.mk("Frame", {
			Position = UDim2.new(0, 0, 0, 0), Size = UDim2.new(0, 0, 1, 0),
			BackgroundColor3 = T.PanelDark, BackgroundTransparency = 0.25, ZIndex = 15,
		}, f)
		Core.corner(fill, 14)
		local b = Core.mk("TextButton", {
			Size = UDim2.new(1, 0, 1, opt.Desc and -34 or 0), BackgroundTransparency = 1, Text = text,
			TextColor3 = T.Text, Font = Enum.Font.BuilderSansBold, TextSize = 15, ZIndex = 16,
		}, f)
		if opt.Desc then
			local dl = descIn(f, opt.Desc, 37)
			if dl then dl.Position = UDim2.new(0, 10, 1, -36) dl.Size = UDim2.new(1, -20, 0, 30) end
		end
		local holdT = opt.HoldTime
		if type(holdT) ~= "number" or holdT ~= holdT or holdT < 0.1 then holdT = 0.6 end
		if holdT > 5 then holdT = 5 end
		local gen = 0
		b.InputBegan:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
			if Core.inGrip(b, input) then return end
			gen += 1
			local g = gen
			S.Tween(fill, { Size = UDim2.new(1, 0, 1, 0) }, holdT, Enum.EasingStyle.Linear)
			S.Input.Poll(input, function() end, function()
				if gen == g then gen += 1 end
				S.Cancel(fill, "Size")
				S.Tween(fill, { Size = UDim2.new(0, 0, 1, 0) }, 0.15)
			end)
			S.Delay(holdT, function()
				if gen == g and f.Parent then
					gen += 1
					S.Cancel(fill, "Size")
					fill.Size = UDim2.new(0, 0, 1, 0)
					S.Safe(opt.Callback)
				end
			end)
		end)
		depend(f, opt)
		tooltip(f, opt)
		return f
	end

	return P
end

local S = select(1, ...) or _G.__OSAGE
local Core = S.Core
local T = S.Theme

S.ElementsParts = S.ElementsParts or {}

S.ElementsParts.Extras = function(ctx)
	local card = ctx.card
	local titleIn = ctx.titleIn
	local descIn = ctx.descIn
	local depend = ctx.depend
	local tooltip = ctx.tooltip
	local norm = ctx.norm
	local extraH = ctx.extraH
	local regRef = ctx.regRef
	local syncFlag = ctx.syncFlag
	local trackAll = ctx.trackAll
	local makeApi = ctx.makeApi
	local container = ctx.container
	local scrollPage = ctx.scrollPage
	local rowH = ctx.rowH
	local P = {}

	local function cleanOptions(opt)
		local out = {}
		if type(opt.Options) == "table" then
			for _, v in ipairs(opt.Options) do
				if type(v) == "string" or type(v) == "number" then table.insert(out, tostring(v)) end
			end
		end
		return out
	end

	function P.Divider(text, opt)
		opt = norm(opt or {})
		local f = Core.mk("Frame", {
			Size = UDim2.new(1, 0, 0, 12), BackgroundTransparency = 1, ZIndex = 15,
			LayoutOrder = Core.nextOrder(),
		}, container)
		f:SetAttribute("SearchName", text or "")
		trackAll(f)
		Core.mk("Frame", {
			Position = UDim2.new(0, 10, 0.5, 0), Size = UDim2.new(1, -20, 0, 1),
			BackgroundColor3 = T.Line, BackgroundTransparency = 0.5, ZIndex = 15,
		}, f)
		depend(f, opt)
		return f
	end

	function P.Spacer(text, opt)
		if type(text) == "table" then opt = text text = nil end
		opt = norm(opt or {})
		local h = opt.Height
		if type(h) ~= "number" or h ~= h or h < 0 then h = 12 end
		if h > 200 then h = 200 end
		local f = Core.mk("Frame", {
			Size = UDim2.new(1, 0, 0, h), BackgroundTransparency = 1, ZIndex = 15,
			LayoutOrder = Core.nextOrder(),
		}, container)
		f:SetAttribute("SearchName", text or "")
		trackAll(f)
		depend(f, opt)
		return f
	end

	function P.Banner(text, opt)
		opt = norm(opt or {})
		local f = Core.mk("Frame", {
			Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = T.Panel, BackgroundTransparency = 0.3,
			ZIndex = 15, LayoutOrder = Core.nextOrder(),
		}, container)
		Core.corner(f, 14)
		Core.strokeFx(f, 0.8)
		f:SetAttribute("SearchName", text or "")
		trackAll(f)
		Core.mk("Frame", {
			Position = UDim2.new(0, 0, 0, 6), Size = UDim2.new(0, 3, 1, -12),
			BackgroundColor3 = T.PanelDark, ZIndex = 16,
		}, f)
		local l = Core.mk("TextLabel", {
			Position = UDim2.new(0, 12, 0, 0), Size = UDim2.new(1, opt.Dismiss and -44 or -20, 1, 0),
			BackgroundTransparency = 1, Text = text or "", TextColor3 = T.Text,
			Font = Enum.Font.BuilderSans, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true, LineHeight = 1.4, ZIndex = 16,
		}, f)
		if opt.Dismiss then
			local x = Core.mk("TextButton", {
				AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), Size = UDim2.new(0, 26, 0, 26),
				BackgroundTransparency = 1, Text = "×", TextColor3 = T.Sub,
				Font = Enum.Font.BuilderSansBold, TextSize = 14, ZIndex = 17,
			}, f)
			x.Activated:Connect(function()
				f:SetAttribute("OsageDismissed", true)
				if S.Elements and S.Elements.UpdateVisible then S.Elements.UpdateVisible(f) else f.Visible = false end
			end)
		end
		depend(f, opt)
		tooltip(f, opt)
		return f
	end

	function P.Radio(text, opt)
		opt = norm(opt or {})
		local fire = Core.firer()
		local options = cleanOptions(opt)
		local function read()
			local sv = S.Store.Get(opt.Flag, opt.Default)
			if type(sv) ~= "string" then sv = opt.Default end
			return sv
		end
		local value = read()
		local f = card(text, 32 + 26 * math.max(1, #options) + extraH(opt))
		titleIn(f, text)
		descIn(f, opt.Desc, 30 + 26 * math.max(1, #options))
		local rows = {}
		local function render()
			for _, name in ipairs(options) do
				local r = rows[name]
				if r then
					local on = (value == name)
					r.dot.BackgroundColor3 = on and T.PanelDark or T.Off
					r.lbl.TextColor3 = on and T.Text or T.Sub
				end
			end
		end
		for i, name in ipairs(options) do
			local row = Core.mk("TextButton", {
				Position = UDim2.new(0, 8, 0, 28 + (i - 1) * 26), Size = UDim2.new(1, -16, 0, 26),
				BackgroundTransparency = 1, Text = "", ZIndex = 16,
			}, f)
			local dot = Core.mk("Frame", {
				AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 2, 0.5, 0), Size = UDim2.new(0, 11, 0, 11),
				BackgroundColor3 = T.Off, ZIndex = 17,
			}, row)
			Core.corner(dot, 6)
			local lbl = Core.mk("TextLabel", {
				Position = UDim2.new(0, 20, 0, 0), Size = UDim2.new(1, -22, 1, 0),
				BackgroundTransparency = 1, Text = name, Font = Enum.Font.BuilderSans, TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 17,
			}, row)
			rows[name] = { dot = dot, lbl = lbl }
			row.Activated:Connect(function()
				if value == name then return end
				value = name
				render()
				S.Store.Set(opt.Flag, value)
				fire(opt.Callback, value)
			end)
		end
		render()
		if opt.Flag then
			regRef(f, function()
				value = read()
				render()
				fire(opt.Callback, value)
			end)
		end
		syncFlag(f, opt.Flag, function(v)
			if type(v) == "string" and v ~= value then value = v render() end
		end)
		depend(f, opt)
		tooltip(f, opt)
		local obj = { Frame = f }
		function obj.Set(v, silent)
			if type(v) ~= "string" or v == value then return end
			value = v
			render()
			S.Store.Set(opt.Flag, value)
			if not silent then fire(opt.Callback, value) end
		end
		function obj.Get() return value end
		fire(opt.Callback, value)
		return Core.dualize(obj)
	end

	function P.Chips(text, opt)
		opt = norm(opt or {})
		local fire = Core.firer()
		local options = cleanOptions(opt)
		local function read()
			local sv = S.Store.Get(opt.Flag, opt.Default)
			local out = {}
			if type(sv) == "table" then
				local seen = {}
				for _, v in ipairs(sv) do
					if type(v) == "string" and not seen[v] then seen[v] = true table.insert(out, v) end
				end
			end
			return out
		end
		local value = read()
		local f = card(text, 76 + extraH(opt))
		titleIn(f, text)
		local dl = descIn(f, opt.Desc, 66)
		local holder = Core.mk("Frame", {
			Position = UDim2.new(0, 10, 0, 34), Size = UDim2.new(1, -20, 0, 30),
			AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, ZIndex = 16,
		}, f)
		local hLayout = Core.mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, FillDirection = Enum.FillDirection.Horizontal, Wraps = true }, holder)
		local function fitChips()
			local hh = math.max(30, hLayout.AbsoluteContentSize.Y)
			local bh = 46 + hh
			f:SetAttribute("BaseH", bh + extraH(opt))
			if dl then dl.Position = UDim2.new(0, 10, 0, 36 + hh) end
			f.Size = UDim2.new(1, 0, 0, rowH(bh + extraH(opt)))
		end
		hLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(fitChips)
		local pills = {}
		local function has(v)
			for _, x in ipairs(value) do if x == v then return true end end
			return false
		end
		local function render()
			for _, name in ipairs(options) do
				local p = pills[name]
				if p then
					local on = has(name)
					p.BackgroundColor3 = on and T.PanelDark or T.Panel
					p.TextColor3 = on and T.TextOnDark or T.Sub
				end
			end
		end
		for i, name in ipairs(options) do
			local w = math.max(42, (utf8.len(name) or #name) * 9 + 20)
			local p = Core.mk("TextButton", {
				Size = UDim2.new(0, w, 0, 28), BackgroundColor3 = T.Panel, Text = name,
				Font = Enum.Font.BuilderSansBold, TextSize = 12, LayoutOrder = i, ZIndex = 17,
			}, holder)
			Core.corner(p, 8)
			Core.dip(p, 0.25, 0)
			pills[name] = p
			p.Activated:Connect(function()
				if has(name) then
					for j, x in ipairs(value) do if x == name then table.remove(value, j) break end end
				else
					table.insert(value, name)
				end
				render()
				S.Store.Set(opt.Flag, value)
				fire(opt.Callback, value)
			end)
		end
		render()
		if opt.Flag then
			regRef(f, function()
				value = read()
				render()
				fire(opt.Callback, value)
			end)
		end
		syncFlag(f, opt.Flag, function(v)
			if type(v) == "table" then value = read() render() end
		end)
		depend(f, opt)
		tooltip(f, opt)
		local obj = { Frame = f }
		function obj.Set(v, silent)
			if type(v) ~= "table" then return end
			value = {}
			local seen = {}
			for _, x in ipairs(v) do
				if type(x) == "string" and not seen[x] then seen[x] = true table.insert(value, x) end
			end
			render()
			S.Store.Set(opt.Flag, value)
			if not silent then fire(opt.Callback, value) end
		end
		function obj.Get()
			local c = {}
			for i, x in ipairs(value) do c[i] = x end
			return c
		end
		fire(opt.Callback, value)
		return Core.dualize(obj)
	end

	function P.Segmented(text, opt)
		opt = norm(opt or {})
		local fire = Core.firer()
		local options = cleanOptions(opt)
		if #options == 0 then options = { "A", "B" } end
		local function read()
			local sv = S.Store.Get(opt.Flag, opt.Default)
			if type(sv) ~= "string" then sv = opt.Default end
			return sv
		end
		local value = read()
		local f = card(text, 76 + extraH(opt))
		titleIn(f, text)
		descIn(f, opt.Desc, 66)
		local bar = Core.mk("Frame", {
			Position = UDim2.new(0, 10, 0, 34), Size = UDim2.new(1, -20, 0, 30),
			BackgroundColor3 = T.Panel, BackgroundTransparency = 0.3, ZIndex = 16,
		}, f)
		Core.corner(bar, 8)
		local segs = {}
		local function render()
			for _, name in ipairs(options) do
				local sg = segs[name]
				if sg then
					local on = (value == name)
					sg.BackgroundColor3 = on and T.PanelDark or T.Panel
					sg.BackgroundTransparency = on and 0 or 1
					sg.TextColor3 = on and T.TextOnDark or T.Sub
				end
			end
		end
		for i, name in ipairs(options) do
			local sg = Core.mk("TextButton", {
				AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new((i - 1) / #options, 2, 0.5, 0),
				Size = UDim2.new(1 / #options, -4, 0, 24), BackgroundTransparency = 1, Text = name,
				Font = Enum.Font.BuilderSansBold, TextSize = 12, ZIndex = 17,
			}, bar)
			Core.corner(sg, 6)
			segs[name] = sg
			sg.Activated:Connect(function()
				if value == name then return end
				value = name
				render()
				S.Store.Set(opt.Flag, value)
				fire(opt.Callback, value)
			end)
		end
		render()
		if opt.Flag then
			regRef(f, function()
				value = read()
				render()
				fire(opt.Callback, value)
			end)
		end
		syncFlag(f, opt.Flag, function(v)
			if type(v) == "string" and v ~= value then value = v render() end
		end)
		depend(f, opt)
		tooltip(f, opt)
		local obj = { Frame = f }
		function obj.Set(v, silent)
			if type(v) ~= "string" or v == value then return end
			value = v
			render()
			S.Store.Set(opt.Flag, value)
			if not silent then fire(opt.Callback, value) end
		end
		function obj.Get() return value end
		fire(opt.Callback, value)
		return Core.dualize(obj)
	end

	return P
end

local S = select(1, ...) or _G.__OSAGE
local Core = S.Core
local T = S.Theme

S.ElementsParts = S.ElementsParts or {}

S.ElementsParts.Forms = function(ctx)
	local card = ctx.card
	local titleIn = ctx.titleIn
	local descIn = ctx.descIn
	local depend = ctx.depend
	local tooltip = ctx.tooltip
	local norm = ctx.norm
	local extraH = ctx.extraH
	local regRef = ctx.regRef
	local syncFlag = ctx.syncFlag
	local trackAll = ctx.trackAll
	local makeApi = ctx.makeApi
	local container = ctx.container
	local scrollPage = ctx.scrollPage
	local rowH = ctx.rowH
	local P = {}

	function P.Stepper(text, opt)
		opt = norm(opt or {})
		local fire = Core.firer()
		local min = tonumber(opt.Min) or 0
		local max = tonumber(opt.Max) or 100
		if min ~= min or min == math.huge or min == -math.huge then min = 0 end
		if max ~= max or max == math.huge or max == -math.huge then max = 100 end
		if min > max then min, max = max, min end
		local step = opt.Step or 1
		if type(step) ~= "number" or step ~= step or step <= 0 then step = 1 end
		local stepDec = 0
		while stepDec < 6 and math.abs(step * 10 ^ stepDec - math.floor(step * 10 ^ stepDec + 0.5)) > 1e-9 do stepDec += 1 end
		local function roundStep(v)
			if stepDec > 0 then
				local m = 10 ^ stepDec
				v = math.floor(v * m + 0.5) / m
			else
				v = math.floor(v + 0.5)
			end
			if v == 0 then v = 0 end
			return v
		end
		local function clampV(v)
			if type(v) ~= "number" or v ~= v then v = tonumber(opt.Default) or min end
			return math.clamp(roundStep(v), min, max)
		end
		local function read() return clampV(S.Store.Get(opt.Flag, opt.Default)) end
		local value = read()
		local f = card(text, 44 + extraH(opt))
		titleIn(f, text, 158)
		descIn(f, opt.Desc, 37, 20)
		local val = Core.mk("TextLabel", {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -144, 0.5, 0), Size = UDim2.new(0, 58, 0, 24),
			BackgroundTransparency = 1, Text = "", TextColor3 = T.Text, Font = Enum.Font.BuilderSansBold,
			TextSize = 14, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 16,
		}, f)
		local suffix = (type(opt.Suffix) == "string" or type(opt.Suffix) == "number") and tostring(opt.Suffix) or ""
		local function render() val.Text = tostring(value) .. suffix end
		local function mkBtn(x, glyph, delta)
			local b = Core.mk("TextButton", {
				AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, x, 0, 7), Size = UDim2.new(0, 30, 0, 30),
				BackgroundColor3 = T.PanelDark, Text = glyph, TextColor3 = T.TextOnDark,
				Font = Enum.Font.BuilderSansBold, TextSize = 15, ZIndex = 17,
			}, f)
			Core.corner(b, 8)
			Core.dip(b, 0.25, 0)
			b.Activated:Connect(function()
				local nv = clampV(value + delta)
				if nv == value then return end
				value = nv
				render()
				S.Store.Set(opt.Flag, value)
				S.Store.Flush()
				fire(opt.Callback, value)
			end)
			return b
		end
		mkBtn(-40, "+", step)
		mkBtn(-108, "−", -step)
		render()
		if opt.Flag then
			regRef(f, function()
				value = read()
				render()
				fire(opt.Callback, value)
			end)
		end
		syncFlag(f, opt.Flag, function(v)
			if type(v) == "number" then local nv = clampV(v) if nv ~= value then value = nv render() end end
		end)
		depend(f, opt)
		tooltip(f, opt)
		local obj = { Frame = f }
		function obj.Set(v, silent)
			local nv = clampV(v)
			if nv == value then return end
			value = nv
			render()
			S.Store.Set(opt.Flag, value)
			S.Store.Flush()
			if not silent then fire(opt.Callback, value) end
		end
		function obj.Get() return value end
		fire(opt.Callback, value)
		return Core.dualize(obj)
	end

	function P.Password(text, opt)
		opt = norm(opt or {})
		if opt.Flag then
			S.PasswordFlags = S.PasswordFlags or {}
			S.PasswordFlags[opt.Flag] = true
		end
		local fire = Core.firer()
		local real = S.Store.Get(opt.Flag, opt.Default or "")
		if type(real) ~= "string" then real = tostring(opt.Default or "") end
		local f = card(text, 44 + extraH(opt))
		titleIn(f, text, 170)
		descIn(f, opt.Desc, 37, 20)
		local box = Core.mk("TextBox", {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.new(0, 150, 0, 30),
			BackgroundColor3 = T.Panel, BackgroundTransparency = 0.3, Text = "", PlaceholderText = opt.Placeholder or "パスワード",
			PlaceholderColor3 = T.Sub, TextColor3 = T.Text, Font = Enum.Font.BuilderSans, TextSize = 13,
			ClearTextOnFocus = false, ZIndex = 16, TextXAlignment = Enum.TextXAlignment.Left,
		}, f)
		Core.corner(box, 8)
		Core.mk("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, box)
		local focused = false
		local function mask()
			local n = utf8.len(real) or #real
			return string.rep("•", n)
		end
		box.Text = mask()
		box.Focused:Connect(function()
			focused = true
			box.Text = real
		end)
		box.FocusLost:Connect(function(enter)
			focused = false
			local nextVal = box.Text
			if nextVal == real then
				box.Text = mask()
				return
			end
			real = nextVal
			box.Text = mask()
			S.Store.Set(opt.Flag, real)
			S.Store.Flush()
			fire(opt.Callback, real)
		end)
		if opt.Flag then
			regRef(f, function()
				local sv = S.Store.Get(opt.Flag, "")
				if type(sv) == "string" and sv ~= real then
					real = sv
					if not focused then box.Text = mask() end
					fire(opt.Callback, real)
				end
			end)
		end
		syncFlag(f, opt.Flag, function(v)
			if type(v) == "string" and v ~= real then
				real = v
				if not focused then box.Text = mask() end
			end
		end)
		depend(f, opt)
		tooltip(f, opt)
		local obj = { Frame = f }
		function obj.Set(v, silent)
			if type(v) ~= "string" then return end
			real = v
			if not focused then box.Text = mask() end
			S.Store.Set(opt.Flag, real)
			S.Store.Flush()
			if not silent then fire(opt.Callback, real) end
		end
		function obj.Get() return real end
		return Core.dualize(obj)
	end

	function P.TextArea(text, opt)
		opt = norm(opt or {})
		local fire = Core.firer()
		local value = S.Store.Get(opt.Flag, opt.Default or "")
		if type(value) ~= "string" then value = tostring(opt.Default or "") end
		local f = card(text, 116 + extraH(opt))
		titleIn(f, text)
		descIn(f, opt.Desc, 104)
		local box = Core.mk("TextBox", {
			Position = UDim2.new(0, 10, 0, 32), Size = UDim2.new(1, -20, 0, 74),
			BackgroundColor3 = T.Panel, BackgroundTransparency = 0.3, Text = value, PlaceholderText = opt.Placeholder or "",
			PlaceholderColor3 = T.Sub, TextColor3 = T.Text, Font = Enum.Font.BuilderSans, TextSize = 13,
			ClearTextOnFocus = false, MultiLine = true, ZIndex = 16,
			TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
		}, f)
		Core.corner(box, 8)
		Core.mk("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingTop = UDim.new(0, 6) }, box)
		box.FocusLost:Connect(function()
			if box.Text == value then return end
			value = box.Text
			S.Store.Set(opt.Flag, value)
			S.Store.Flush()
			fire(opt.Callback, value)
		end)
		if opt.Flag then
			regRef(f, function()
				local sv = S.Store.Get(opt.Flag, "")
				if type(sv) == "string" and sv ~= value then
					value = sv
					box.Text = sv
					fire(opt.Callback, value)
				end
			end)
		end
		syncFlag(f, opt.Flag, function(v)
			if type(v) == "string" and v ~= value then value = v box.Text = v end
		end)
		depend(f, opt)
		tooltip(f, opt)
		local obj = { Frame = f }
		function obj.Set(v, silent)
			if type(v) ~= "string" then return end
			value = v
			box.Text = v
			S.Store.Set(opt.Flag, value)
			S.Store.Flush()
			if not silent then fire(opt.Callback, value) end
		end
		function obj.Get() return value end
		return Core.dualize(obj)
	end

	return P
end

local S = select(1, ...) or _G.__OSAGE
local Core = S.Core
local T = S.Theme

S.ElementsParts = S.ElementsParts or {}

S.ElementsParts.Panels = function(ctx)
	local card = ctx.card
	local titleIn = ctx.titleIn
	local descIn = ctx.descIn
	local depend = ctx.depend
	local tooltip = ctx.tooltip
	local norm = ctx.norm
	local extraH = ctx.extraH
	local regRef = ctx.regRef
	local syncFlag = ctx.syncFlag
	local trackAll = ctx.trackAll
	local makeApi = ctx.makeApi
	local container = ctx.container
	local scrollPage = ctx.scrollPage
	local rowH = ctx.rowH
	local P = {}

	function P.List(text, opt)
		opt = norm(opt or {})
		local fire = Core.firer()
		local listH = opt.Height or 110
		if type(listH) ~= "number" or listH ~= listH or listH < 40 then listH = 110 end
		if listH > 400 then listH = 400 end
		local items = {}
		do
			local sv = S.Store.Get(opt.Flag, opt.Default)
			if type(sv) == "table" then
				for _, v in ipairs(sv) do if type(v) == "string" then table.insert(items, v) end end
			end
		end
		local f = card(text, 48 + listH + extraH(opt))
		titleIn(f, text, 170)
		descIn(f, opt.Desc, 40 + listH)
		local input = Core.mk("TextBox", {
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -44, 0, 8), Size = UDim2.new(0, 104, 0, 26),
			BackgroundColor3 = T.Panel, BackgroundTransparency = 0.3, Text = "", PlaceholderText = opt.Placeholder or "項目",
			PlaceholderColor3 = T.Sub, TextColor3 = T.Text, Font = Enum.Font.BuilderSans, TextSize = 12,
			ClearTextOnFocus = false, ZIndex = 16, TextXAlignment = Enum.TextXAlignment.Left,
		}, f)
		Core.corner(input, 8)
		Core.mk("UIPadding", { PaddingLeft = UDim.new(0, 6) }, input)
		local addBtn = Core.mk("TextButton", {
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 8), Size = UDim2.new(0, 30, 0, 26),
			BackgroundColor3 = T.PanelDark, Text = "＋", TextColor3 = T.TextOnDark,
			Font = Enum.Font.BuilderSansBold, TextSize = 13, ZIndex = 17,
		}, f)
		Core.corner(addBtn, 8)
		Core.dip(addBtn, 0.25, 0)
		local scroll = Core.mk("ScrollingFrame", {
			Position = UDim2.new(0, 6, 0, 42), Size = UDim2.new(1, -12, 0, listH),
			BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
			ScrollBarImageColor3 = T.Line, CanvasSize = UDim2.new(0, 0, 0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 16,
		}, f)
		Core.mk("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, scroll)
		local function snapshot()
			local c = {}
			for i, v in ipairs(items) do c[i] = v end
			return c
		end
		local function commit()
			S.Store.Set(opt.Flag, snapshot())
			fire(opt.Callback, snapshot())
		end
		local function rebuild()
			for _, c in ipairs(scroll:GetChildren()) do
				if c:IsA("Frame") then c:Destroy() end
			end
			for i, item in ipairs(items) do
				local row = Core.mk("Frame", {
					Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = T.Panel, BackgroundTransparency = 0.45,
					LayoutOrder = i, ZIndex = 16,
				}, scroll)
				Core.corner(row, 6)
				Core.mk("TextLabel", {
					Position = UDim2.new(0, 8, 0, 0), Size = UDim2.new(1, -40, 1, 0), BackgroundTransparency = 1,
					Text = item, TextColor3 = T.Text, Font = Enum.Font.BuilderSans, TextSize = 12,
					TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 17,
				}, row)
				local del = Core.mk("TextButton", {
					AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -4, 0.5, 0), Size = UDim2.new(0, 22, 0, 22),
					BackgroundTransparency = 1, Text = "×", TextColor3 = T.Sub,
					Font = Enum.Font.BuilderSansBold, TextSize = 13, ZIndex = 17,
				}, row)
				del.Activated:Connect(function()
					for j, v in ipairs(items) do if j == i and v == item then table.remove(items, j) break end end
					rebuild()
					commit()
				end)
			end
		end
		local obj = { Frame = f }
		function obj.Add(v)
			if type(v) ~= "string" or v == "" then return end
			table.insert(items, v)
			rebuild()
			commit()
		end
		function obj.Remove(i)
			if type(i) == "number" and items[i] then
				table.remove(items, i)
				rebuild()
				commit()
			end
		end
		function obj.Clear()
			items = {}
			rebuild()
			commit()
		end
		function obj.Get() return snapshot() end
		addBtn.Activated:Connect(function()
			if input.Text ~= "" then
				obj.Add(input.Text)
				input.Text = ""
			end
		end)
		rebuild()
		if opt.Flag then
			regRef(f, function()
				local sv = S.Store.Get(opt.Flag, nil)
				if type(sv) == "table" then
					items = {}
					for _, v in ipairs(sv) do if type(v) == "string" then table.insert(items, v) end end
					rebuild()
					fire(opt.Callback, snapshot())
				end
			end)
		end
		depend(f, opt)
		tooltip(f, opt)
		return Core.dualize(obj)
	end

	function P.Log(text, opt)
		opt = norm(opt or {})
		local logH = opt.Height or 110
		if type(logH) ~= "number" or logH ~= logH or logH < 40 then logH = 110 end
		if logH > 400 then logH = 400 end
		local maxLines = tonumber(opt.MaxLines) or 80
		if maxLines ~= maxLines or maxLines == math.huge or maxLines < 5 then maxLines = 80 end
		if maxLines > 2000 then maxLines = 2000 end
		maxLines = math.floor(maxLines)
		local f = card(text, 40 + logH + extraH(opt))
		titleIn(f, text)
		descIn(f, opt.Desc, 34 + logH)
		local scroll = Core.mk("ScrollingFrame", {
			Position = UDim2.new(0, 6, 0, 34), Size = UDim2.new(1, -12, 0, logH),
			BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
			ScrollBarImageColor3 = T.Line, CanvasSize = UDim2.new(0, 0, 0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 16,
		}, f)
		local label = Core.mk("TextLabel", {
			Size = UDim2.new(1, -4, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
			Text = "", TextColor3 = T.Sub, Font = Enum.Font.BuilderSans, TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
			TextWrapped = true, LineHeight = 1.4, ZIndex = 16,
		}, scroll)
		local lines = {}
		local function render()
			label.Text = table.concat(lines, "\n")
			scroll.CanvasPosition = Vector2.new(0, 99999)
			if task and task.defer then
				task.defer(function()
					if scroll.Parent then scroll.CanvasPosition = Vector2.new(0, 99999) end
				end)
			end
		end
		local obj = { Frame = f }
		function obj.Add(line)
			if line == nil then return end
			table.insert(lines, tostring(line))
			if #lines > maxLines then
				local drop = #lines - maxLines + 16
				local kept = {}
				for i = drop + 1, #lines do kept[#kept + 1] = lines[i] end
				lines = kept
			end
			render()
		end
		function obj.Clear()
			lines = {}
			render()
		end
		function obj.Get()
			local c = {}
			for i, v in ipairs(lines) do c[i] = v end
			return c
		end
		depend(f, opt)
		tooltip(f, opt)
		return Core.dualize(obj)
	end

	function P.Palette(text, opt)
		opt = norm(opt or {})
		local fire = Core.firer()
		local colors = {}
		if type(opt.Colors) == "table" then
			for _, c in ipairs(opt.Colors) do
				if (typeof(c) == "Color3") or (type(c) == "table" and type(c.R) == "number") then table.insert(colors, c) end
			end
		end
		if #colors == 0 then
			colors = { Color3.fromRGB(255, 90, 90), Color3.fromRGB(255, 170, 60), Color3.fromRGB(255, 235, 120), Color3.fromRGB(110, 220, 120), Color3.fromRGB(90, 160, 255), Color3.fromRGB(180, 120, 255), Color3.fromRGB(244, 244, 246), Color3.fromRGB(30, 30, 30) }
		end
		local function read()
			local sv = S.Store.Get(opt.Flag, nil)
			if type(sv) == "table" and type(sv[1]) == "number" then
				return Color3.new(math.clamp(sv[1], 0, 1), math.clamp(sv[2] or 0, 0, 1), math.clamp(sv[3] or 0, 0, 1))
			end
			return opt.Default or colors[1]
		end
		local value = read()
		local rows = math.ceil(#colors / 6)
		local f = card(text, 42 + rows * 30 + extraH(opt))
		titleIn(f, text)
		descIn(f, opt.Desc, 36 + rows * 30)
		local grid = Core.mk("Frame", {
			Position = UDim2.new(0, 10, 0, 36), Size = UDim2.new(1, -20, 0, rows * 30),
			BackgroundTransparency = 1, ZIndex = 16,
		}, f)
		Core.mk("UIGridLayout", { CellSize = UDim2.new(0, 26, 0, 26), CellPadding = UDim2.new(0, 4, 0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, grid)
		local strokes = {}
		local function render()
			for i, c in ipairs(colors) do
				local st = strokes[i]
				if st then st.Transparency = (c == value) and 0 or 1 end
			end
		end
		for i, c in ipairs(colors) do
			local sw = Core.mk("TextButton", {
				BackgroundColor3 = c, Text = "", LayoutOrder = i, ZIndex = 17,
			}, grid)
			sw:SetAttribute("NoTheme", true)
			Core.corner(sw, 6)
			strokes[i] = Core.stroke(sw, 1)
			strokes[i].Color = T.PanelDark
			strokes[i].Thickness = 2
			sw.Activated:Connect(function()
				if value == c then return end
				value = c
				render()
				S.Store.Set(opt.Flag, { c.R, c.G, c.B })
				fire(opt.Callback, value)
			end)
		end
		render()
		if opt.Flag then
			regRef(f, function()
				value = read()
				render()
				fire(opt.Callback, value)
			end)
		end
		syncFlag(f, opt.Flag, function(v)
			if type(v) == "table" then
				local nv = read()
				if nv ~= value then value = nv render() end
			end
		end)
		depend(f, opt)
		tooltip(f, opt)
		local obj = { Frame = f }
		function obj.Set(v, silent)
			if not ((typeof(v) == "Color3") or (type(v) == "table" and type(v.R) == "number")) or v == value then return end
			value = v
			render()
			S.Store.Set(opt.Flag, { v.R, v.G, v.B })
			if not silent then fire(opt.Callback, value) end
		end
		function obj.Get() return value end
		fire(opt.Callback, value)
		return Core.dualize(obj)
	end

	function P.Rating(text, opt)
		opt = norm(opt or {})
		local fire = Core.firer()
		local max = opt.Max or 5
		if type(max) ~= "number" or max ~= max or max < 1 then max = 5 end
		if max > 10 then max = 10 end
		local function read()
			local sv = S.Store.Get(opt.Flag, opt.Default or 0)
			if type(sv) ~= "number" or sv ~= sv then sv = tonumber(opt.Default) or 0 end
			if type(sv) ~= "number" or sv ~= sv or sv == math.huge or sv == -math.huge then sv = 0 end
			return math.clamp(math.floor(sv), 0, max)
		end
		local value = read()
		local f = card(text, 44 + extraH(opt))
		titleIn(f, text, max * 28 + 20)
		descIn(f, opt.Desc, 37, 20)
		local stars = {}
		local function render()
			for i = 1, max do
				local st = stars[i]
				if st then
					local on = i <= value
					st.TextColor3 = on and T.PanelDark or T.Sub
					st.TextTransparency = on and 0 or 0.55
				end
			end
		end
		for i = 1, max do
			local st = Core.mk("TextButton", {
				AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10 - (max - i) * 28, 0, 7),
				Size = UDim2.new(0, 26, 0, 30), BackgroundTransparency = 1, Text = "★",
				Font = Enum.Font.BuilderSansBold, TextSize = 19, ZIndex = 17,
			}, f)
			stars[i] = st
			st.Activated:Connect(function()
				if value == i then return end
				value = i
				render()
				S.Store.Set(opt.Flag, value)
				S.Store.Flush()
				fire(opt.Callback, value)
			end)
		end
		render()
		if opt.Flag then
			regRef(f, function()
				value = read()
				render()
				fire(opt.Callback, value)
			end)
		end
		syncFlag(f, opt.Flag, function(v)
			if type(v) == "number" then local nv = read() if nv ~= value then value = nv render() end end
		end)
		depend(f, opt)
		tooltip(f, opt)
		local obj = { Frame = f }
		function obj.Set(v, silent)
			if type(v) ~= "number" or v ~= v then return end
			local nv = math.clamp(math.floor(v), 0, max)
			if nv == value then return end
			value = nv
			render()
			S.Store.Set(opt.Flag, value)
			S.Store.Flush()
			if not silent then fire(opt.Callback, value) end
		end
		function obj.Get() return value end
		fire(opt.Callback, value)
		return Core.dualize(obj)
	end

	function P.Avatar(text, opt)
		opt = norm(opt or {})
		local f = card(text, 64 + extraH(opt))
		local url = opt.Image
		if not url and type(opt.UserId) == "number" then
			url = "rbxthumb://type=AvatarHeadShot&id=" .. math.floor(opt.UserId) .. "&w=150&h=150"
		end
		local img = Core.mk("ImageLabel", {
			Position = UDim2.new(0, 8, 0, 8), Size = UDim2.new(0, 48, 0, 48),
			BackgroundColor3 = T.Panel, BackgroundTransparency = 0.3, Image = tostring(url or ""), ZIndex = 16,
		}, f)
		Core.corner(img, 24)
		local name = Core.mk("TextLabel", {
			Position = UDim2.new(0, 66, 0, 12), Size = UDim2.new(1, -74, 0, 20), BackgroundTransparency = 1,
			Text = text or "", TextColor3 = T.Text, Font = Enum.Font.BuilderSansBold, TextSize = 14,
			TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 16,
		}, f)
		if opt.Desc then
			Core.mk("TextLabel", {
				Position = UDim2.new(0, 66, 0, 33), Size = UDim2.new(1, -74, 0, 16), BackgroundTransparency = 1,
				Text = tostring(opt.Desc), TextColor3 = T.Sub, Font = Enum.Font.BuilderSans, TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 16,
			}, f)
		end
		depend(f, opt)
		tooltip(f, opt)
		return f
	end

	function P.Clock(text, opt)
		opt = norm(opt or {})
		local f = card(text, 44 + extraH(opt))
		titleIn(f, text, 150)
		descIn(f, opt.Desc, 37, 20)
		local val = Core.mk("TextLabel", {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.new(0, 140, 0, 24),
			BackgroundTransparency = 1, Text = "", TextColor3 = T.Text, Font = Enum.Font.BuilderSansBold,
			TextSize = 15, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 16,
		}, f)
		local alive = true
		f.Destroying:Connect(function() alive = false end)
		local fmt = opt.Format or "%H:%M:%S"
		local function tick()
			if not alive or not f.Parent then return end
			local okD, ds = pcall(os.date, fmt)
			val.Text = okD and tostring(ds) or ""
			S.Delay(1, tick)
		end
		tick()
		depend(f, opt)
		tooltip(f, opt)
		return f
	end

	function P.Timer(text, opt)
		opt = norm(opt or {})
		local fire = Core.firer()
		local f = card(text, 44 + extraH(opt))
		titleIn(f, text, 150)
		descIn(f, opt.Desc, 37, 20)
		local val = Core.mk("TextLabel", {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.new(0, 140, 0, 24),
			BackgroundTransparency = 1, Text = "00:00", TextColor3 = T.Text, Font = Enum.Font.BuilderSansBold,
			TextSize = 15, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 16,
		}, f)
		local remain = 0
		local gen = 0
		local function render()
			local s = math.max(0, math.ceil(remain))
			val.Text = string.format("%02d:%02d", math.floor(s / 60), s % 60)
		end
		local obj = { Frame = f }
		function obj.Start(sec)
			if type(sec) ~= "number" or sec ~= sec or sec <= 0 then return end
			gen += 1
			local g = gen
			local deadline = os.clock() + sec
			local function step()
				if gen ~= g or not f.Parent then return end
				remain = deadline - os.clock()
				if remain <= 0 then
					remain = 0
					render()
					fire(opt.Callback)
					return
				end
				render()
				S.Delay(0.25, step)
			end
			step()
		end
		function obj.Stop()
			gen += 1
			remain = 0
			render()
		end
		function obj.Get() return math.max(0, math.ceil(remain)) end
		render()
		depend(f, opt)
		tooltip(f, opt)
		return Core.dualize(obj)
	end

	function P.SubTabs(text, opt)
		opt = norm(opt or {})
		local names = {}
		if type(opt.Tabs) == "table" then
			for _, n in ipairs(opt.Tabs) do
				if type(n) == "string" then table.insert(names, n) end
			end
		end
		if #names == 0 then names = { "A", "B" } end
		local H = opt.Height or 220
		if type(H) ~= "number" or H ~= H or H < 80 then H = 220 end
		if H > 600 then H = 600 end
		local f = card(text, 44 + H + extraH(opt))
		titleIn(f, text)
		local strip = Core.mk("Frame", {
			Position = UDim2.new(0, 10, 0, 32), Size = UDim2.new(1, -20, 0, 28),
			BackgroundTransparency = 1, ZIndex = 16,
		}, f)
		Core.mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, FillDirection = Enum.FillDirection.Horizontal }, strip)
		local body = Core.mk("Frame", {
			Position = UDim2.new(0, 6, 0, 66), Size = UDim2.new(1, -12, 0, H - 8),
			BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 16,
		}, f)
		local btns = {}
		local pages = {}
		local current = 1
		local function paint()
			for i, b in ipairs(btns) do
				local on = (i == current)
				b.BackgroundColor3 = on and T.PanelDark or T.Panel
				b.TextColor3 = on and T.TextOnDark or T.Sub
			end
			for i, pg in ipairs(pages) do pg.Visible = (i == current) end
		end
		local ret = {}
		for i, n in ipairs(names) do
			local b = Core.mk("TextButton", {
				Size = UDim2.new(0, math.max(52, (utf8.len(n) or #n) * 9 + 22), 0, 28),
				BackgroundColor3 = T.Panel, Text = n, Font = Enum.Font.BuilderSansBold, TextSize = 12,
				LayoutOrder = i, ZIndex = 17,
			}, strip)
			Core.corner(b, 8)
			Core.dip(b, 0.25, 0)
			btns[i] = b
			local pg = Core.mk("Frame", {
				Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Visible = i == 1, ZIndex = 16,
			}, body)
			Core.mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, pg)
			Core.mk("UIPadding", { PaddingTop = UDim.new(0, 2), PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 2) }, pg)
			pages[i] = pg
			local api = makeApi(pg, scrollPage)
			ret[n] = api
			ret[i] = api
			b.Activated:Connect(function()
				if current == i then return end
				current = i
				paint()
			end)
		end
		paint()
		depend(f, opt)
		tooltip(f, opt)
		return ret
	end

	return P
end

local S = select(1, ...) or _G.__OSAGE
local Core = S.Core
local T = S.Theme

S.ElementsParts = S.ElementsParts or {}

S.ElementsParts.Widgets = function(ctx)
	local card = ctx.card
	local titleIn = ctx.titleIn
	local descIn = ctx.descIn
	local depend = ctx.depend
	local tooltip = ctx.tooltip
	local norm = ctx.norm
	local extraH = ctx.extraH
	local regRef = ctx.regRef
	local syncFlag = ctx.syncFlag
	local P = {}

	function P.Table(text, opt)
		opt = norm(opt or {})
		local fire = Core.firer()
		local cols = {}
		if type(opt.Columns) == "table" then
			for _, c in ipairs(opt.Columns) do
				if type(c) == "string" then table.insert(cols, c) end
			end
		end
		if #cols == 0 then cols = { "項目", "値" } end
		local rowsH = opt.Height or 110
		if type(rowsH) ~= "number" or rowsH ~= rowsH or rowsH < 40 then rowsH = 110 end
		if rowsH > 400 then rowsH = 400 end
		local hasHead = opt.Header ~= false
		local headH = hasHead and 24 or 0
		local f = card(text, 40 + headH + rowsH + extraH(opt))
		titleIn(f, text)
		descIn(f, opt.Desc, 34 + headH + rowsH)
		if hasHead then
			for i, cname in ipairs(cols) do
				Core.mk("TextLabel", {
					Position = UDim2.new((i - 1) / #cols, 10, 0, 34), Size = UDim2.new(1 / #cols, -12, 0, 20),
					BackgroundTransparency = 1, Text = cname, TextColor3 = T.Sub, Font = Enum.Font.BuilderSansBold,
					TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 16,
				}, f)
			end
		end
		local scroll = Core.mk("ScrollingFrame", {
			Position = UDim2.new(0, 6, 0, 36 + headH), Size = UDim2.new(1, -12, 0, rowsH),
			BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
			ScrollBarImageColor3 = T.Line, CanvasSize = UDim2.new(0, 0, 0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 16,
		}, f)
		Core.mk("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, scroll)
		local data = {}
		local function addRowFrame(row, ri)
			local rf = Core.mk("Frame", {
				Size = UDim2.new(1, 0, 0, 24), BackgroundColor3 = T.Panel, BackgroundTransparency = 0.45,
				LayoutOrder = ri, ZIndex = 16,
			}, scroll)
			Core.corner(rf, 6)
			for ci = 1, #cols do
				Core.mk("TextLabel", {
					Position = UDim2.new((ci - 1) / #cols, 8, 0, 0), Size = UDim2.new(1 / #cols, -10, 1, 0),
					BackgroundTransparency = 1, Text = tostring(row[ci] or ""), TextColor3 = ci == 1 and T.Text or T.Sub,
					Font = Enum.Font.BuilderSans, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 17,
				}, rf)
			end
			return rf
		end
		local function rebuild()
			for _, c in ipairs(scroll:GetChildren()) do
				if c:IsA("Frame") then c:Destroy() end
			end
			for ri, row in ipairs(data) do addRowFrame(row, ri) end
		end
		local obj = { Frame = f }
		function obj.SetRows(rows)
			data = {}
			if type(rows) == "table" then
				for _, r in ipairs(rows) do
					if type(r) == "table" then
						local row = {}
						for ci = 1, #cols do row[ci] = r[ci] end
						table.insert(data, row)
					end
				end
			end
			rebuild()
			fire(opt.Callback, data)
		end
		function obj.AddRow(row)
			if type(row) ~= "table" then return end
			local r = {}
			for ci = 1, #cols do r[ci] = row[ci] end
			table.insert(data, r)
			addRowFrame(r, #data)
			fire(opt.Callback, data)
		end
		function obj.Clear()
			data = {}
			rebuild()
		end
		function obj.Get() return data end
		if type(opt.Rows) == "table" then obj.SetRows(opt.Rows) end
		depend(f, opt)
		tooltip(f, opt)
		return Core.dualize(obj)
	end

	function P.Tree(text, opt)
		opt = norm(opt or {})
		local fire = Core.firer()
		local items = (type(opt.Items) == "table") and opt.Items or {}
		local treeH = opt.Height or 130
		if type(treeH) ~= "number" or treeH ~= treeH or treeH < 40 then treeH = 130 end
		if treeH > 400 then treeH = 400 end
		local f = card(text, 40 + treeH + extraH(opt))
		titleIn(f, text)
		descIn(f, opt.Desc, 34 + treeH)
		local scroll = Core.mk("ScrollingFrame", {
			Position = UDim2.new(0, 6, 0, 34), Size = UDim2.new(1, -12, 0, treeH),
			BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
			ScrollBarImageColor3 = T.Line, CanvasSize = UDim2.new(0, 0, 0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 16,
		}, f)
		Core.mk("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, scroll)
		local open = {}
		local function rebuild()
			for _, c in ipairs(scroll:GetChildren()) do
				if c:IsA("TextButton") then c:Destroy() end
			end
			local order = 0
			local function walk(nodes, depth, path)
				for i, node in ipairs(nodes) do
					if type(node) == "table" and type(node.Text) == "string" then
						order += 1
						local key = path .. "/" .. i
						local kids = (type(node.Children) == "table" and #node.Children > 0) and node.Children or nil
						local isOpen = open[key] and true or false
						local row = Core.mk("TextButton", {
							Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, LayoutOrder = order,
							Text = "", ZIndex = 16,
						}, scroll)
						Core.mk("TextLabel", {
							Position = UDim2.new(0, 8 + depth * 16, 0, 0), Size = UDim2.new(1, -16 - depth * 16, 1, 0),
							BackgroundTransparency = 1, Text = (kids and (isOpen and "▾ " or "▸ ") or "・ ") .. node.Text,
							TextColor3 = T.Text, Font = Enum.Font.BuilderSans, TextSize = 12,
							TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 17,
						}, row)
						row.Activated:Connect(function()
							if kids then
								open[key] = not isOpen
								rebuild()
							end
							fire(opt.Callback, node.Text)
						end)
						if kids and isOpen then walk(kids, depth + 1, key) end
					end
				end
			end
			walk(items, 0, "")
		end
		rebuild()
		local obj = { Frame = f }
		function obj.SetItems(v)
			if type(v) == "table" then items = v open = {} rebuild() end
		end
		function obj.Get() return items end
		depend(f, opt)
		tooltip(f, opt)
		return Core.dualize(obj)
	end

	function P.ProgressRing(text, opt)
		opt = norm(opt or {})
		local fire = Core.firer()
		local value = 0
		local f = card(text, 64 + extraH(opt))
		titleIn(f, text, 70)
		descIn(f, opt.Desc, 54, 20)
		local holder = Core.mk("Frame", {
			Position = UDim2.new(0, 8, 0, 6), Size = UDim2.new(0, 52, 0, 52),
			BackgroundTransparency = 1, ZIndex = 16,
		}, f)
		local segs = {}
		for i = 1, 12 do
			local ang = math.rad((i - 1) * 30)
			local seg = Core.mk("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, math.sin(ang) * 20, 0.5, -math.cos(ang) * 20),
				Size = UDim2.new(0, 5, 0, 11), BackgroundColor3 = T.Off, Rotation = (i - 1) * 30, ZIndex = 17,
			}, holder)
			Core.corner(seg, 2)
			segs[i] = seg
		end
		local pct = Core.mk("TextLabel", {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.new(0, 90, 0, 26),
			BackgroundTransparency = 1, Text = "0%", TextColor3 = T.Text, Font = Enum.Font.BuilderSansBold,
			TextSize = 16, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 16,
		}, f)
		local function render()
			local lit = math.floor(value * 12 + 0.5)
			for i = 1, 12 do segs[i].BackgroundColor3 = (i <= lit) and T.PanelDark or T.Off end
			pct.Text = math.floor(value * 100 + 0.5) .. "%"
		end
		local obj = { Frame = f }
		function obj.Set(v, silent)
			if type(v) ~= "number" or v ~= v or v == math.huge or v == -math.huge then return end
			value = math.clamp(v, 0, 1)
			render()
			if not silent then fire(opt.Callback, value) end
		end
		function obj.Get() return value end
		if type(opt.Value) == "number" then value = math.clamp(opt.Value, 0, 1) end
		render()
		depend(f, opt)
		tooltip(f, opt)
		return Core.dualize(obj)
	end

	function P.Plot(text, opt)
		opt = norm(opt or {})
		local fire = Core.firer()
		local f = card(text, 96 + extraH(opt))
		titleIn(f, text)
		descIn(f, opt.Desc, 86)
		local plot = Core.mk("Frame", {
			Position = UDim2.new(0, 10, 0, 30), Size = UDim2.new(1, -20, 0, 58),
			BackgroundColor3 = T.Panel, BackgroundTransparency = 0.55, ZIndex = 16, ClipsDescendants = true,
		}, f)
		Core.corner(plot, 8)
		local dots = {}
		local NDOTS = 40
		for i = 1, NDOTS do
			local d = Core.mk("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(0, 5, 0, 5),
				BackgroundColor3 = opt.Color or T.PanelDark, Visible = false, ZIndex = 17,
			}, plot)
			Core.corner(d, 3)
			dots[i] = d
		end
		local values = {}
		local function render()
			local n = #values
			local lo, hi = math.huge, -math.huge
			for _, v in ipairs(values) do if v < lo then lo = v end if v > hi then hi = v end end
			if n == 0 then lo, hi = 0, 1 end
			if hi <= lo then hi = lo + 1 end
			if type(opt.Min) == "number" and opt.Min == opt.Min then lo = opt.Min end
			if type(opt.Max) == "number" and opt.Max == opt.Max then hi = opt.Max end
			local shown = math.min(n, NDOTS)
			local start = n - shown
			for i = 1, NDOTS do
				local d = dots[i]
				if i <= shown then
					local v = values[start + i]
					local frac = math.clamp((v - lo) / (hi - lo), 0, 1)
					d.Position = UDim2.new(shown == 1 and 0.5 or (i - 1) / (shown - 1), 0, 1 - frac, 0)
					d.Visible = true
				else
					d.Visible = false
				end
			end
		end
		local obj = { Frame = f }
		function obj.Add(v)
			if type(v) ~= "number" or v ~= v then return end
			table.insert(values, v)
			local cap = (type(opt.Points) == "number" and opt.Points >= 1) and math.floor(opt.Points) or NDOTS
			while #values > cap do table.remove(values, 1) end
			render()
			fire(opt.Callback, v)
		end
		function obj.Set(arr)
			values = {}
			if type(arr) == "table" then
				for _, v in ipairs(arr) do if type(v) == "number" and v == v and v ~= math.huge and v ~= -math.huge then table.insert(values, v) end end
			end
			local cap = (type(opt.Points) == "number" and opt.Points >= 1) and math.floor(opt.Points) or NDOTS
			while #values > cap do table.remove(values, 1) end
			render()
		end
		function obj.Clear() values = {} render() end
		function obj.Get()
			local c = {}
			for i, v in ipairs(values) do c[i] = v end
			return c
		end
		depend(f, opt)
		tooltip(f, opt)
		return Core.dualize(obj)
	end

	function P.Gauge(text, opt)
		opt = norm(opt or {})
		local fire = Core.firer()
		local min = tonumber(opt.Min) or 0
		local max = tonumber(opt.Max) or 100
		if min ~= min or min == math.huge or min == -math.huge then min = 0 end
		if max ~= max or max == math.huge or max == -math.huge then max = 100 end
		if max <= min then max = min + 1 end
		local value = min
		local f = card(text, 62 + extraH(opt))
		titleIn(f, text, 120)
		descIn(f, opt.Desc, 52, 20)
		local val = Core.mk("TextLabel", {
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 6), Size = UDim2.new(0, 110, 0, 20),
			BackgroundTransparency = 1, Text = "", TextColor3 = T.Text, Font = Enum.Font.BuilderSansBold,
			TextSize = 14, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 16,
		}, f)
		local track = Core.mk("Frame", {
			Position = UDim2.new(0, 10, 0, 36), Size = UDim2.new(1, -20, 0, 14),
			BackgroundColor3 = T.Track, BackgroundTransparency = 0.3, ZIndex = 16,
		}, f)
		Core.corner(track, 7)
		local fill = Core.mk("Frame", {
			Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = opt.Color or T.PanelDark, ZIndex = 17,
		}, track)
		Core.corner(fill, 7)
		Core.grad(fill, 230)
		local function render()
			local frac = math.clamp((value - min) / (max - min), 0, 1)
			fill.Size = UDim2.new(frac, 0, 1, 0)
			val.Text = tostring(math.floor(value * 100 + 0.5) / 100) .. ((type(opt.Suffix) == "string" or type(opt.Suffix) == "number") and tostring(opt.Suffix) or "")
		end
		local obj = { Frame = f }
		function obj.Set(v, silent)
			if type(v) ~= "number" or v ~= v then return end
			value = math.clamp(v, min, max)
			render()
			if not silent then fire(opt.Callback, value) end
		end
		function obj.Get() return value end
		if type(opt.Value) == "number" then value = math.clamp(opt.Value, min, max) end
		render()
		depend(f, opt)
		tooltip(f, opt)
		return Core.dualize(obj)
	end

	function P.Carousel(text, opt)
		opt = norm(opt or {})
		local fire = Core.firer()
		local images = {}
		if type(opt.Images) == "table" then
			for _, v in ipairs(opt.Images) do if type(v) == "string" then table.insert(images, v) end end
		end
		local H = opt.Height or 120
		if type(H) ~= "number" or H ~= H or H < 40 then H = 120 end
		if H > 400 then H = 400 end
		local idx = 1
		local f = card(text, 36 + H + extraH(opt))
		titleIn(f, text, 130)
		descIn(f, opt.Desc, 30 + H)
		local img = Core.mk("ImageLabel", {
			Position = UDim2.new(0, 10, 0, 30), Size = UDim2.new(1, -20, 0, H),
			BackgroundColor3 = T.Panel, BackgroundTransparency = 0.3, ScaleType = Enum.ScaleType.Crop, ZIndex = 16,
		}, f)
		Core.corner(img, 10)
		local function render()
			img.Image = images[idx] or ""
		end
		local function mkBtn(x, glyph, delta)
			local b = Core.mk("TextButton", {
				AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, x, 0, 5), Size = UDim2.new(0, 28, 0, 24),
				BackgroundColor3 = T.PanelDark, Text = glyph, TextColor3 = T.TextOnDark,
				Font = Enum.Font.BuilderSansBold, TextSize = 13, ZIndex = 17,
			}, f)
			Core.corner(b, 8)
			Core.dip(b, 0.25, 0)
			b.Activated:Connect(function()
				if #images == 0 then return end
				idx = ((idx - 1 + delta) % #images) + 1
				render()
				fire(opt.Callback, idx)
			end)
		end
		mkBtn(-8, "›", 1)
		mkBtn(-42, "‹", -1)
		render()
		local obj = { Frame = f }
		function obj.Set(i, silent)
			if type(i) ~= "number" or #images == 0 then return end
			idx = math.clamp(math.floor(i), 1, #images)
			render()
			if not silent then fire(opt.Callback, idx) end
		end
		function obj.Get() return idx end
		depend(f, opt)
		tooltip(f, opt)
		return Core.dualize(obj)
	end

	function P.Seek(text, opt)
		opt = norm(opt or {})
		local fire = Core.firer()
		local duration = opt.Duration or 100
		if type(duration) ~= "number" or duration ~= duration or duration <= 0 then duration = 100 end
		local value = 0
		local f = card(text, 62 + extraH(opt))
		titleIn(f, text, 130)
		descIn(f, opt.Desc, 52, 20)
		local function fmt(sec)
			sec = math.max(0, math.floor(sec))
			return string.format("%d:%02d", math.floor(sec / 60), sec % 60)
		end
		local timeLbl = Core.mk("TextLabel", {
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 6), Size = UDim2.new(0, 120, 0, 18),
			BackgroundTransparency = 1, Text = "", TextColor3 = T.Sub, Font = Enum.Font.BuilderSans,
			TextSize = 12, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 16,
		}, f)
		local track = Core.mk("Frame", {
			Position = UDim2.new(0, 10, 0, 38), Size = UDim2.new(1, -20, 0, 8),
			BackgroundColor3 = T.Track, BackgroundTransparency = 0.3, ZIndex = 16,
		}, f)
		Core.corner(track, 4)
		local fill = Core.mk("Frame", {
			Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = T.PanelDark, ZIndex = 17,
		}, track)
		Core.corner(fill, 4)
		local hitbox = Core.mk("TextButton", {
			Position = UDim2.new(0, 6, 0, 30), Size = UDim2.new(1, -12, 0, 24),
			BackgroundTransparency = 1, Text = "", ZIndex = 18,
		}, f)
		local function render()
			fill.Size = UDim2.new(math.clamp(value / duration, 0, 1), 0, 1, 0)
			timeLbl.Text = fmt(value) .. " / " .. fmt(duration)
		end
		local dragging = false
		local function setFromX(x)
			local frac = math.clamp((x - hitbox.AbsolutePosition.X) / math.max(1, hitbox.AbsoluteSize.X), 0, 1)
			value = frac * duration
			render()
		end
		hitbox.InputBegan:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
			if ctx.scrollPage then
				local sp = ctx.scrollPage
				local n = (sp:GetAttribute("OsageSLock") or 0) + 1
				sp:SetAttribute("OsageSLock", n)
				sp.ScrollingEnabled = false
			end
			dragging = true
			setFromX(input.Position.X)
			S.Input.Poll(input, function(i) setFromX(i.Position.X) end, function()
				dragging = false
				if ctx.scrollPage then
					local sp = ctx.scrollPage
					local n = (sp:GetAttribute("OsageSLock") or 0) - 1
					if n < 0 then n = 0 end
					sp:SetAttribute("OsageSLock", n)
					sp.ScrollingEnabled = n <= 0
				end
				fire(opt.Callback, value)
			end)
		end)
		local obj = { Frame = f }
		function obj.Set(v, silent)
			if type(v) ~= "number" or v ~= v then return end
			value = math.clamp(v, 0, duration)
			render()
			if not silent then fire(opt.Callback, value) end
		end
		function obj.Get() return value end
		if type(opt.Value) == "number" then value = math.clamp(opt.Value, 0, duration) end
		render()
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

S.ElementsParts.Pickers = function(ctx)
	local card = ctx.card
	local titleIn = ctx.titleIn
	local descIn = ctx.descIn
	local depend = ctx.depend
	local tooltip = ctx.tooltip
	local norm = ctx.norm
	local extraH = ctx.extraH
	local regRef = ctx.regRef
	local syncFlag = ctx.syncFlag
	local P = {}

	local function isColor(v)
		return (typeof(v) == "Color3") or (type(v) == "table" and type(v.R) == "number")
	end

	local function stepperRow(parent, y, label, val, min, max, onChange)
		Core.mk("TextLabel", {
			Position = UDim2.new(0, 0, 0, y), Size = UDim2.new(0, 30, 0, 26), BackgroundTransparency = 1,
			Text = label, TextColor3 = T.Sub, Font = Enum.Font.BuilderSans, TextSize = 12, ZIndex = 16,
		}, parent)
		local valLbl = Core.mk("TextLabel", {
			Position = UDim2.new(0, 62, 0, y), Size = UDim2.new(0, 44, 0, 26), BackgroundTransparency = 1,
			Text = tostring(val), TextColor3 = T.Text, Font = Enum.Font.BuilderSansBold, TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 16,
		}, parent)
		local cur = val
		local function mkBtn(x, glyph, delta)
			local b = Core.mk("TextButton", {
				Position = UDim2.new(0, x, 0, y), Size = UDim2.new(0, 26, 0, 26),
				BackgroundColor3 = T.PanelDark, Text = glyph, TextColor3 = T.TextOnDark,
				Font = Enum.Font.BuilderSansBold, TextSize = 13, ZIndex = 17,
			}, parent)
			Core.corner(b, 8)
			Core.dip(b, 0.25, 0)
			b.Activated:Connect(function()
				local nv = math.clamp(cur + delta, min, max)
				if nv == cur then return end
				cur = nv
				valLbl.Text = tostring(cur)
				onChange(cur)
			end)
		end
		mkBtn(30, "−", -1)
		mkBtn(108, "+", 1)
		return function(v)
			cur = math.clamp(v, min, max)
			valLbl.Text = tostring(cur)
		end, function() return cur end
	end

	function P.DateInput(text, opt)
		opt = norm(opt or {})
		local fire = Core.firer()
		local function dim(y, m)
			local days = { 31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31 }
			if m == 2 and ((y % 4 == 0 and y % 100 ~= 0) or y % 400 == 0) then return 29 end
			return days[m] or 30
		end
		local yy, mm, dd = 2026, 1, 1
		do
			local sv = S.Store.Get(opt.Flag, opt.Default)
			if type(sv) == "string" then
				local a, b, c = string.match(sv, "^(%d+)-(%d+)-(%d+)$")
				if a then yy, mm, dd = tonumber(a), tonumber(b), tonumber(c) end
			end
		end
		yy = math.clamp(yy, 1970, 2100)
		mm = math.clamp(mm, 1, 12)
		dd = math.clamp(dd, 1, dim(yy, mm))
		local f = card(text, 116 + extraH(opt))
		titleIn(f, text)
		descIn(f, opt.Desc, 106)
		local holder = Core.mk("Frame", {
			Position = UDim2.new(0, 10, 0, 30), Size = UDim2.new(1, -20, 0, 84),
			BackgroundTransparency = 1, ZIndex = 16,
		}, f)
		local function current() return string.format("%04d-%02d-%02d", yy, mm, dd) end
		local setD
		local function changed()
			dd = math.clamp(dd, 1, dim(yy, mm))
			if setD then setD(dd) end
			S.Store.Set(opt.Flag, current())
			S.Store.Flush()
			fire(opt.Callback, current())
		end
		local setY = stepperRow(holder, 0, "年", yy, 1970, 2100, function(v) yy = v changed() end)
		local setM = stepperRow(holder, 29, "月", mm, 1, 12, function(v) mm = v changed() end)
		local sd, getD = stepperRow(holder, 58, "日", dd, 1, 31, function(v) dd = v changed() end)
		setD = sd
		local obj = { Frame = f }
		function obj.Set(v, silent)
			if type(v) ~= "string" then return end
			local a, b, c = string.match(v, "^(%d+)-(%d+)-(%d+)$")
			if not a then return end
			yy, mm, dd = math.clamp(tonumber(a), 1970, 2100), math.clamp(tonumber(b), 1, 12), tonumber(c)
			dd = math.clamp(dd, 1, dim(yy, mm))
			setY(yy)
			setM(mm)
			if setD then setD(dd) end
			S.Store.Set(opt.Flag, current())
			S.Store.Flush()
			if not silent then fire(opt.Callback, current()) end
		end
		function obj.Get() return current() end
		if opt.Flag then
			regRef(f, function()
				local sv = S.Store.Get(opt.Flag, nil)
				if type(sv) == "string" and sv ~= current() then obj.Set(sv, true) fire(opt.Callback, current()) end
			end)
		end
		syncFlag(f, opt.Flag, function(v)
			if type(v) == "string" and v ~= current() then obj.Set(v, true) end
		end)
		depend(f, opt)
		tooltip(f, opt)
		return Core.dualize(obj)
	end

	function P.TimeInput(text, opt)
		opt = norm(opt or {})
		local fire = Core.firer()
		local hh, mi = 0, 0
		do
			local sv = S.Store.Get(opt.Flag, opt.Default)
			if type(sv) == "string" then
				local a, b = string.match(sv, "^(%d+):(%d+)$")
				if a then hh, mi = tonumber(a), tonumber(b) end
			end
		end
		hh = math.clamp(hh, 0, 23)
		mi = math.clamp(mi, 0, 59)
		local f = card(text, 88 + extraH(opt))
		titleIn(f, text)
		descIn(f, opt.Desc, 78)
		local holder = Core.mk("Frame", {
			Position = UDim2.new(0, 10, 0, 30), Size = UDim2.new(1, -20, 0, 56),
			BackgroundTransparency = 1, ZIndex = 16,
		}, f)
		local function current() return string.format("%02d:%02d", hh, mi) end
		local function changed()
			S.Store.Set(opt.Flag, current())
			S.Store.Flush()
			fire(opt.Callback, current())
		end
		local setH = stepperRow(holder, 0, "時", hh, 0, 23, function(v) hh = v changed() end)
		local setM = stepperRow(holder, 29, "分", mi, 0, 59, function(v) mi = v changed() end)
		local obj = { Frame = f }
		function obj.Set(v, silent)
			if type(v) ~= "string" then return end
			local a, b = string.match(v, "^(%d+):(%d+)$")
			if not a then return end
			hh, mi = math.clamp(tonumber(a), 0, 23), math.clamp(tonumber(b), 0, 59)
			setH(hh) setM(mi)
			S.Store.Set(opt.Flag, current())
			S.Store.Flush()
			if not silent then fire(opt.Callback, current()) end
		end
		function obj.Get() return current() end
		if opt.Flag then
			regRef(f, function()
				local sv = S.Store.Get(opt.Flag, nil)
				if type(sv) == "string" and sv ~= current() then obj.Set(sv, true) fire(opt.Callback, current()) end
			end)
		end
		syncFlag(f, opt.Flag, function(v)
			if type(v) == "string" and v ~= current() then obj.Set(v, true) end
		end)
		depend(f, opt)
		tooltip(f, opt)
		return Core.dualize(obj)
	end

	function P.SearchList(text, opt)
		opt = norm(opt or {})
		local fire = Core.firer()
		local listH = opt.Height or 110
		if type(listH) ~= "number" or listH ~= listH or listH < 40 then listH = 110 end
		if listH > 400 then listH = 400 end
		local items = {}
		if type(opt.Items) == "table" then
			for _, v in ipairs(opt.Items) do if type(v) == "string" then table.insert(items, v) end end
		end
		local query = ""
		local f = card(text, 76 + listH + extraH(opt))
		titleIn(f, text)
		descIn(f, opt.Desc, 68 + listH)
		local box = Core.mk("TextBox", {
			Position = UDim2.new(0, 10, 0, 32), Size = UDim2.new(1, -20, 0, 28),
			BackgroundColor3 = T.Panel, BackgroundTransparency = 0.3, Text = "", PlaceholderText = opt.Placeholder or "検索",
			PlaceholderColor3 = T.Sub, TextColor3 = T.Text, Font = Enum.Font.BuilderSans, TextSize = 12,
			ClearTextOnFocus = false, ZIndex = 16, TextXAlignment = Enum.TextXAlignment.Left,
		}, f)
		Core.corner(box, 8)
		Core.mk("UIPadding", { PaddingLeft = UDim.new(0, 8) }, box)
		local scroll = Core.mk("ScrollingFrame", {
			Position = UDim2.new(0, 6, 0, 66), Size = UDim2.new(1, -12, 0, listH),
			BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
			ScrollBarImageColor3 = T.Line, CanvasSize = UDim2.new(0, 0, 0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 16,
		}, f)
		Core.mk("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, scroll)
		local rowPool = {}
		local function buildRows()
			for _, r in ipairs(rowPool) do r.btn:Destroy() end
			rowPool = {}
			for _, item in ipairs(items) do
				local row = Core.mk("TextButton", {
					Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = T.Panel, BackgroundTransparency = 0.45,
					LayoutOrder = 0, Text = "", ZIndex = 16,
				}, scroll)
				Core.corner(row, 6)
				Core.mk("TextLabel", {
					Position = UDim2.new(0, 8, 0, 0), Size = UDim2.new(1, -16, 1, 0), BackgroundTransparency = 1,
					Text = item, TextColor3 = T.Text, Font = Enum.Font.BuilderSans, TextSize = 12,
					TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 17,
				}, row)
				row.Activated:Connect(function() fire(opt.Callback, item) end)
				table.insert(rowPool, { btn = row, lower = string.lower(item) })
			end
		end
		local function rebuild()
			local q = string.lower(query)
			local order = 0
			for _, r in ipairs(rowPool) do
				local vis = (q == "") or (string.find(r.lower, q, 1, true) ~= nil)
				r.btn.Visible = vis
				if vis then order += 1 r.btn.LayoutOrder = order end
			end
		end
		box:GetPropertyChangedSignal("Text"):Connect(function()
			query = box.Text
			rebuild()
		end)
		buildRows()
		rebuild()
		local obj = { Frame = f }
		function obj.SetItems(v)
			items = {}
			if type(v) == "table" then
				for _, x in ipairs(v) do if type(x) == "string" then table.insert(items, x) end end
			end
			buildRows()
			rebuild()
		end
		function obj.Get()
			local c = {}
			for i, v in ipairs(items) do c[i] = v end
			return c
		end
		function obj.SetQuery(v)
			if type(v) == "string" then query = v box.Text = v rebuild() end
		end
		depend(f, opt)
		tooltip(f, opt)
		return Core.dualize(obj)
	end

	function P.ColorHistory(text, opt)
		opt = norm(opt or {})
		local fire = Core.firer()
		local cap = opt.Max or 12
		if type(cap) ~= "number" or cap ~= cap or cap < 1 then cap = 12 end
		local hist = {}
		local function restoreHist()
			hist = {}
			local sv = S.Store.Get(opt.Flag, nil)
			if type(sv) == "table" then
				for _, e in ipairs(sv) do
					if type(e) == "table" and type(e[1]) == "number" then
						table.insert(hist, Color3.new(math.clamp(e[1], 0, 1), math.clamp(e[2] or 0, 0, 1), math.clamp(e[3] or 0, 0, 1)))
					end
				end
			end
		end
		restoreHist()
		local rows = math.max(1, math.ceil(cap / 6))
		local f = card(text, 42 + rows * 30 + extraH(opt))
		titleIn(f, text)
		descIn(f, opt.Desc, 36 + rows * 30)
		local grid = Core.mk("Frame", {
			Position = UDim2.new(0, 10, 0, 36), Size = UDim2.new(1, -20, 0, rows * 30),
			BackgroundTransparency = 1, ZIndex = 16,
		}, f)
		Core.mk("UIGridLayout", { CellSize = UDim2.new(0, 26, 0, 26), CellPadding = UDim2.new(0, 4, 0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, grid)
		local function persist()
			local out = {}
			for i, c in ipairs(hist) do out[i] = { c.R, c.G, c.B } end
			S.Store.Set(opt.Flag, out)
		end
		local function rebuild()
			for _, c in ipairs(grid:GetChildren()) do
				if c:IsA("TextButton") then c:Destroy() end
			end
			for i, col in ipairs(hist) do
				local sw = Core.mk("TextButton", {
					BackgroundColor3 = col, Text = "", LayoutOrder = i, ZIndex = 17,
				}, grid)
				Core.corner(sw, 6)
				sw:SetAttribute("NoTheme", true)
				Core.stroke(sw, 0.8)
				sw.Activated:Connect(function() fire(opt.Callback, col) end)
			end
		end
		rebuild()
		if opt.Flag then
			regRef(f, function()
				restoreHist()
				rebuild()
			end)
		end
		local obj = { Frame = f }
		function obj.Push(c)
			if not isColor(c) then return end
			for i, x in ipairs(hist) do if x == c then table.remove(hist, i) break end end
			table.insert(hist, 1, c)
			while #hist > cap do table.remove(hist) end
			persist()
			rebuild()
		end
		function obj.Get()
			local out = {}
			for i, c in ipairs(hist) do out[i] = c end
			return out
		end
		function obj.Clear()
			hist = {}
			persist()
			rebuild()
		end
		depend(f, opt)
		tooltip(f, opt)
		return Core.dualize(obj)
	end

	function P.ToggleGroup(text, opt)
		opt = norm(opt or {})
		local fire = Core.firer()
		local names = {}
		if type(opt.Options) == "table" then
			for _, v in ipairs(opt.Options) do if type(v) == "string" then table.insert(names, v) end end
		end
		local base = opt.Flag
		local function tgGet(name)
			if not base then return false end
			return S.Store.Get(base .. "_" .. name, false) == true
		end
		local function tgSet(name, v)
			if not base then return end
			S.Store.Set(base .. "_" .. name, v)
		end
		local states = {}
		local f = card(text, 32 + 30 * math.max(1, #names) + extraH(opt))
		titleIn(f, text)
		descIn(f, opt.Desc, 30 + 30 * math.max(1, #names))
		local knobs = {}
		local function render()
			for _, name in ipairs(names) do
				local k = knobs[name]
				if k then
					local on = states[name]
					k.track.BackgroundColor3 = on and T.PanelDark or T.Track
					k.knob.Position = on and UDim2.new(1, -27, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
				end
			end
		end
		local function snapshot()
			for _, name in ipairs(names) do if states[name] then return name end end
			return nil
		end
		for i, name in ipairs(names) do
			states[name] = tgGet(name)
			local row = Core.mk("TextButton", {
				Position = UDim2.new(0, 8, 0, 28 + (i - 1) * 30), Size = UDim2.new(1, -16, 0, 30),
				BackgroundTransparency = 1, Text = "", ZIndex = 16,
			}, f)
			Core.mk("TextLabel", {
				Position = UDim2.new(0, 2, 0, 0), Size = UDim2.new(1, -60, 1, 0), BackgroundTransparency = 1,
				Text = name, TextColor3 = T.Text, Font = Enum.Font.BuilderSans, TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 17,
			}, row)
			local track = Core.mk("Frame", {
				AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -2, 0.5, 0), Size = UDim2.new(0, 50, 0, 30),
				BackgroundColor3 = T.Track, ZIndex = 17,
			}, row)
			Core.corner(track, 15)
			local knob = Core.mk("Frame", {
				AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 0), Size = UDim2.new(0, 26, 0, 26),
				BackgroundColor3 = T.Panel, ZIndex = 18,
			}, track)
			Core.corner(knob, 13)
			knobs[name] = { track = track, knob = knob }
			row.Activated:Connect(function()
				for _, n in ipairs(names) do states[n] = (n == name) end
				for _, n in ipairs(names) do tgSet(n, states[n]) end
				if base then S.Store.Flush() end
				render()
				fire(opt.Callback, name)
			end)
		end
		render()
		local obj = { Frame = f }
		function obj.Set(name, silent)
			if type(name) ~= "string" or states[name] == nil then return end
			for _, n in ipairs(names) do states[n] = (n == name) end
			for _, n in ipairs(names) do tgSet(n, states[n]) end
			if base then S.Store.Flush() end
			render()
			if not silent then fire(opt.Callback, name) end
		end
		function obj.Get() return snapshot() end
		depend(f, opt)
		tooltip(f, opt)
		return Core.dualize(obj)
	end

	function P.NumberPad(text, opt)
		opt = norm(opt or {})
		local fire = Core.firer()
		local maxLen = opt.Length or 12
		if type(maxLen) ~= "number" or maxLen ~= maxLen or maxLen < 1 then maxLen = 12 end
		local buf = ""
		local f = card(text, 228 + extraH(opt))
		titleIn(f, text, 130)
		descIn(f, opt.Desc, 218)
		local disp = Core.mk("TextLabel", {
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 6), Size = UDim2.new(0, 120, 0, 22),
			BackgroundTransparency = 1, Text = "", TextColor3 = T.Text, Font = Enum.Font.BuilderSansBold,
			TextSize = 15, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 16,
		}, f)
		local grid = Core.mk("Frame", {
			Position = UDim2.new(0, 10, 0, 34), Size = UDim2.new(1, -20, 0, 148),
			BackgroundTransparency = 1, ZIndex = 16,
		}, f)
		Core.mk("UIGridLayout", { CellSize = UDim2.new(0.333, -5, 0, 34), CellPadding = UDim2.new(0, 5, 0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, grid)
		local function render() disp.Text = buf == "" and "—" or buf end
		local keys = { "1", "2", "3", "4", "5", "6", "7", "8", "9", "C", "0", "⌫" }
		for i, k in ipairs(keys) do
			local b = Core.mk("TextButton", {
				BackgroundColor3 = T.Panel, Text = k, TextColor3 = T.Text, Font = Enum.Font.BuilderSansBold,
				TextSize = 14, LayoutOrder = i, ZIndex = 17,
			}, grid)
			Core.corner(b, 8)
			Core.dip(b, 0.25, 0)
			b.Activated:Connect(function()
				if k == "C" then
					buf = ""
				elseif k == "⌫" then
					buf = string.sub(buf, 1, -2)
				else
					if #buf < maxLen then buf = buf .. k end
				end
				render()
			end)
		end
		local enter = Core.mk("TextButton", {
			Position = UDim2.new(0, 10, 0, 188), Size = UDim2.new(1, -20, 0, 32),
			BackgroundColor3 = T.PanelDark, Text = "決定", TextColor3 = T.TextOnDark,
			Font = Enum.Font.BuilderSansBold, TextSize = 13, ZIndex = 17,
		}, f)
		Core.corner(enter, 8)
		Core.dip(enter, 0.25, 0)
		enter.Activated:Connect(function() fire(opt.Callback, buf) end)
		local obj = { Frame = f }
		function obj.Get() return buf end
		function obj.Clear() buf = "" render() end
		function obj.Submit()
			fire(opt.Callback, buf)
		end
		render()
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

S.ElementsParts.Toggle = function(ctx)
	local card = ctx.card
	local titleIn = ctx.titleIn
	local descIn = ctx.descIn
	local depend = ctx.depend
	local tooltip = ctx.tooltip
	local norm = ctx.norm
	local extraH = ctx.extraH
	local regRef = ctx.regRef
	local syncFlag = ctx.syncFlag
	local attachVis = ctx.attachVis
	local bindChip = ctx.bindChip
	local trackAll = ctx.trackAll
	local rowH = ctx.rowH
	local scrollPage = ctx.scrollPage
	local makeApi = ctx.makeApi
	local P = {}

	function P.Toggle(text, opt)
		opt = norm(opt or {})
		local fire = Core.firer()
		local function read()
			local sv = S.Store.Get(opt.Flag, opt.Default and true or false)
			if type(sv) ~= "boolean" then sv = opt.Default and true or false end
			return sv
		end
		local state = read()
		local f = card(text, 44 + extraH(opt))
		local hit = Core.mk("TextButton", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", ZIndex = 16 }, f)
		titleIn(f, text, opt.Bind and 132 or 72)
		descIn(f, opt.Desc, 37, 20)
		local sw = Core.mk("Frame", {
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 7),
			Size = UDim2.new(0, 50, 0, 30), ZIndex = 16,
		}, f)
		Core.corner(sw, 15)
		Core.grad(sw, 232)
		local swStroke = Core.stroke(sw, 0.9)
		local knob = Core.mk("Frame", {
			AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.new(0, 26, 0, 26),
			BackgroundColor3 = T.Panel, ZIndex = 17,
		}, sw)
		Core.corner(knob, 13)
		Core.grad(knob, 215)
		Core.stroke(knob, 0.65)
		local function render(instant)
			sw:SetAttribute("OsageBgRole", state and "PanelDark" or "Off")
			swStroke.Transparency = state and 0.35 or 0.9
			local col = state and T.PanelDark or T.Off
			local pos = state and UDim2.new(1, -28, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)
			if instant then
				sw.BackgroundColor3 = col
				knob.Position = pos
			else
				S.Tween(sw, { BackgroundColor3 = col }, 0.15)
				S.Tween(knob, { Position = pos }, 0.18, Enum.EasingStyle.Back)
			end
		end
		hit.Activated:Connect(function()
			state = not state
			render()
			S.Store.Set(opt.Flag, state)
			S.Store.Flush()
			fire(opt.Callback, state)
		end)
		render(true)
		if opt.Flag then
			regRef(f, function()
				state = read()
				render()
				fire(opt.Callback, state)
			end)
		end
		syncFlag(f, opt.Flag, function(v)
			if type(v) == "boolean" and v ~= state then state = v render() end
		end)
		depend(f, opt)
		tooltip(f, opt)
		local obj = { Frame = f }
		function obj.Set(v, silent)
			local nv = v and true or false
			if nv == state then return end
			state = nv
			render()
			S.Store.Set(opt.Flag, state)
			S.Store.Flush()
			if not silent then fire(opt.Callback, state) end
		end
		function obj.Get() return state end
		fire(opt.Callback, state)
		bindChip(f, opt, function() obj.Set(not state) end)
		attachVis(f, obj)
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
	local syncFlag = ctx.syncFlag
	local attachVis = ctx.attachVis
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
		local fire = Core.firer()
		local minV, maxV = tonumber(opt.Min) or 0, tonumber(opt.Max) or 100
		if minV ~= minV then minV = 0 end
		if maxV ~= maxV then maxV = 100 end
		if minV == math.huge or minV == -math.huge then minV = 0 end
		if maxV == math.huge or maxV == -math.huge then maxV = 100 end
		if minV > maxV then minV, maxV = maxV, minV end
		local decN = tonumber(opt.Decimals)
		if decN and decN ~= decN then decN = nil end
		if decN then decN = math.clamp(math.floor(decN), 0, 6) end
		local step = tonumber(opt.Step) or (decN and decN > 0 and (10 ^ -decN) or 1)
		if step ~= step or step <= 0 or step == math.huge then step = 1 end
		local dec = decN or decimalsOf(step)
		local function snap(v)
			v = minV + math.floor((v - minV) / step + 0.5) * step
			v = math.floor(v * 10 ^ dec + 0.5) / 10 ^ dec
			v = math.clamp(v, minV, maxV)
			if v == 0 then v = 0 end
			return v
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
		local value = snap(storedOrDefault())
		local f = card(text, 56 + extraH(opt))
		titleIn(f, text, 118)
		descIn(f, opt.Desc, 24)
		local lab = Core.mk("TextLabel", {
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -64, 0, 3),
			Size = UDim2.new(0, 48, 0, 22), BackgroundTransparency = 1, TextColor3 = T.Text,
			Font = Enum.Font.BuilderSansBold, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 16,
		}, f)
		local hitbox = Core.mk("TextButton", {
			AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 10, 1, -6),
			Size = UDim2.new(1, -20, 0, 26), BackgroundTransparency = 1, Active = true, ZIndex = 16,
			Text = "", AutoButtonColor = false,
		}, f)
		local track = Core.mk("Frame", {
			AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
			Size = UDim2.new(1, 0, 0, 8), BackgroundColor3 = T.Track, ZIndex = 16, ClipsDescendants = true,
		}, hitbox)
		Core.corner(track, 4)
		local fill = Core.mk("Frame", { BackgroundColor3 = T.PanelDark, ZIndex = 17, Size = UDim2.new(0, 0, 1, 0) }, track)
		Core.grad(fill, 230)
		local knob = Core.mk("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(0, 18, 0, 18),
			BackgroundColor3 = T.Panel, ZIndex = 18,
		}, hitbox)
		Core.corner(knob, 9)
		Core.grad(knob, 215)
		Core.stroke(knob, 0.5)
		local function stepBtn(txt, off)
			return Core.mk("TextButton", {
				AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, off, 0, 3), Size = UDim2.new(0, 22, 0, 20),
				BackgroundColor3 = T.PanelDark, Text = txt, TextColor3 = T.TextOnDark,
				Font = Enum.Font.BuilderSansBold, TextSize = 14, ZIndex = 17,
			}, f)
		end
		local minus = stepBtn("-", -36)
		local plus = stepBtn("+", -10)
		Core.corner(minus, 6)
		Core.corner(plus, 6)
		Core.dip(minus, 0.25, 0)
		Core.dip(plus, 0.25, 0)
		local knobScale = nil
		local dragging = false
		hitbox.MouseEnter:Connect(function()
			if dragging then return end
			if not knobScale then knobScale = knob:FindFirstChildOfClass("UIScale") or Core.mk("UIScale", {}, knob) end
			S.Tween(knobScale, { Scale = 1.12 }, 0.12)
		end)
		hitbox.MouseLeave:Connect(function()
			if dragging then return end
			if knobScale then S.Tween(knobScale, { Scale = 1 }, 0.12) end
		end)
		local suffix = (type(opt.Suffix) == "string" or type(opt.Suffix) == "number") and tostring(opt.Suffix) or ""
		local fmtStr = "%." .. dec .. "f"
		local function lockScroll(d)
			local n = (scrollPage:GetAttribute("OsageSLock") or 0) + d
			if n < 0 then n = 0 end
			scrollPage:SetAttribute("OsageSLock", n)
			scrollPage.ScrollingEnabled = n <= 0
		end
		local function render()
			local p = (value - minV) / math.max(0.000001, maxV - minV)
			fill.Size = UDim2.new(p, 0, 1, 0)
			knob.Position = UDim2.new(p, 0, 0.5, 0)
			if dec > 0 then
				lab.Text = string.format(fmtStr, value) .. suffix
			else
				lab.Text = tostring(value) .. suffix
			end
		end
		local lastFired = nil
		local function commit(silent)
			S.Store.Set(opt.Flag, value)
			if not silent and value ~= lastFired then
				lastFired = value
				fire(opt.Callback, value)
			end
		end
		local function setFromX(x)
			local p = math.clamp((x - hitbox.AbsolutePosition.X) / math.max(1, hitbox.AbsoluteSize.X), 0, 1)
			local nv = (p >= 1) and maxV or snap(minV + (maxV - minV) * p)
			if nv ~= value then value = nv render() end
		end
		hitbox.InputBegan:Connect(function(input)
			if Core.inGrip(hitbox, input) then return end
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				if not knobScale then knobScale = knob:FindFirstChildOfClass("UIScale") or Core.mk("UIScale", {}, knob) end
				S.Tween(knobScale, { Scale = 1.18 }, 0.1)
				S.Input.Poll(input, function(i) setFromX(i.Position.X) end, function(preempted)
					dragging = false
					lockScroll(-1)
					if knobScale then S.Tween(knobScale, { Scale = 1 }, 0.1) end
					if not preempted then commit() end
				end)
				lockScroll(1)
			end
		end)
		minus.Activated:Connect(function() value = snap(value - step) render() commit() end)
		plus.Activated:Connect(function() value = snap(value + step) render() commit() end)
		render()
		if opt.Flag then
			regRef(f, function()
				value = snap(storedOrDefault())
				render()
				lastFired = value
				fire(opt.Callback, value)
			end)
		end
		syncFlag(f, opt.Flag, function(v)
			if type(v) == "number" and v == v then
				local nv = snap(sane(v))
				if nv ~= value then value = nv lastFired = nv render() end
			end
		end)
		depend(f, opt)
		tooltip(f, opt)
		local obj = { Frame = f }
		function obj.Set(v, silent)
			if type(v) ~= "number" or v ~= v then return end
			value = snap(sane(v))
			render()
			commit(silent)
		end
		function obj.Get() return value end
		lastFired = value
		fire(opt.Callback, value)
		attachVis(f, obj)
		return Core.dualize(obj)
	end

	function P.Progress(text, opt)
		opt = norm(opt or {})
		local fire = Core.firer()
		local value = math.clamp(tonumber(opt.Default) or 0, 0, 100)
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
			Size = UDim2.new(1, -20, 0, 12), BackgroundColor3 = T.Track, ZIndex = 16, ClipsDescendants = true,
		}, f)
		Core.corner(track, 6)
		local fill = Core.mk("Frame", { BackgroundColor3 = T.PanelDark, ZIndex = 17, Size = UDim2.new(0, 0, 1, 0) }, track)
		Core.grad(fill, 230)
		local obj = { Frame = f }
		local rendered = false
		function obj.Set(v)
			if type(v) ~= "number" or v ~= v then v = 0 end
			local nv = math.clamp(v, 0, 100)
			if rendered and nv == value then return end
			rendered = true
			value = nv
			S.Tween(fill, { Size = UDim2.new(value / 100, 0, 1, 0) }, 0.25)
			lab.Text = tostring(math.floor(value + 0.5)) .. "%"
		end
		function obj.Get() return value end
		obj.Set(value)
		depend(f, opt)
		tooltip(f, opt)
		attachVis(f, obj)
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
	local syncFlag = ctx.syncFlag
	local attachVis = ctx.attachVis
	local trackAll = ctx.trackAll
	local rowH = ctx.rowH
	local scrollPage = ctx.scrollPage
	local makeApi = ctx.makeApi
	local P = {}

	function P.Textbox(text, opt)
		opt = norm(opt or {})
		local fire = Core.firer()
		local f = card(text, 44 + extraH(opt))
		titleIn(f, text, 190)
		descIn(f, opt.Desc, 26, 190)
		local function stored()
			local v = S.Store.Get(opt.Flag, opt.Default or (opt.Number and 0 or ""))
			if type(v) ~= "string" and type(v) ~= "number" then
				v = opt.Default or (opt.Number and 0 or "")
			end
			if opt.Number then
				local n = tonumber(v)
				if n == nil or n ~= n or n == math.huge or n == -math.huge then
					v = opt.Default or 0
					local dn = tonumber(v)
					if dn == nil or dn ~= dn or dn == math.huge or dn == -math.huge then v = 0 end
				end
			end
			return v
		end
		local box = Core.mk("TextBox", {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0),
			Size = UDim2.new(0, 170, 0, 32), BackgroundColor3 = T.Panel, BackgroundTransparency = 0.05,
			Text = tostring(stored()), PlaceholderText = opt.Placeholder or "", PlaceholderColor3 = T.Sub,
			TextColor3 = T.Text, Font = Enum.Font.BuilderSans, TextSize = 14, ClearTextOnFocus = false, ZIndex = 16,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, f)
		Core.corner(box, 8)
		local boxStroke = Core.stroke(box, 0.8)
		box.Focused:Connect(function() S.Tween(boxStroke, { Transparency = 0.25 }, 0.12) end)
		box.FocusLost:Connect(function() S.Tween(boxStroke, { Transparency = 0.8 }, 0.12) end)
		local lastText = box.Text
		local lastCommitted = opt.Number and tonumber(box.Text) or box.Text
		local focused = false
		local deferredApply = nil
		box.Focused:Connect(function() focused = true end)
		local function commit(silent)
			local v = box.Text
			if opt.Number then
				v = tonumber(v)
				if v == nil or v ~= v or v == math.huge or v == -math.huge then
					box.Text = opt.Flag and tostring(stored()) or lastText
					return
				end
				box.Text = tostring(v)
			end
			lastText = box.Text
			if v == lastCommitted then return end
			lastCommitted = v
			S.Store.Set(opt.Flag, v)
			if not silent then fire(opt.Callback, v) end
		end
		box.FocusLost:Connect(function()
			focused = false
			if deferredApply then
				local apply = deferredApply
				deferredApply = nil
				if box.Text == lastText then apply() end
			end
			commit()
		end)
		if opt.Flag then
			regRef(f, function()
				local function apply()
					box.Text = tostring(stored())
					lastText = box.Text
					lastCommitted = opt.Number and tonumber(box.Text) or box.Text
				end
				if focused then deferredApply = apply else apply() end
			end)
		end
		syncFlag(f, opt.Flag, function(v)
			if type(v) == "string" or type(v) == "number" then
				local function apply()
				if opt.Number then
					local n = tonumber(v)
					if n == nil or n ~= n or n == math.huge or n == -math.huge then return end
					box.Text = tostring(n)
					lastText = box.Text
					lastCommitted = n
				else
					box.Text = tostring(v)
					lastText = box.Text
					lastCommitted = box.Text
				end
				end
				if focused then deferredApply = apply else apply() end
			end
		end)
		depend(f, opt)
		tooltip(f, opt)
		local obj = { Frame = f }
		function obj.Set(v, silent)
			if v == nil then v = "" elseif type(v) == "number" then v = tostring(v) elseif type(v) ~= "string" then return end
			local function apply()
				box.Text = v
				commit(silent)
			end
			if focused then deferredApply = apply else apply() end
		end
		function obj.Get()
			if opt.Number then
				local n = tonumber(box.Text)
				if n == nil or n ~= n or n == math.huge or n == -math.huge then return lastCommitted end
				return n
			end
			return box.Text
		end
		attachVis(f, obj)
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
	local syncFlag = ctx.syncFlag
	local attachVis = ctx.attachVis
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
		Core.corner(btn, 8)
		local list = Core.mk("ScrollingFrame", {
			Position = UDim2.new(0, 8, 0, rowH(baseH) - 2), Size = UDim2.new(1, -16, 0, 0),
			BackgroundColor3 = T.Pop, BackgroundTransparency = 0.04, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = T.Line,
			CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
			Visible = false, ZIndex = 16,
		}, f)
		Core.corner(list, 10)
		Core.strokeFx(list, 0.8)
		Core.mk("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, list)
		list.Position = UDim2.new(0, 8, 0, rowH(baseH) - 2)
		local ctl = { open = false }
		function ctl.Layout(rows)
			local h = math.min(rows * ROW, MAXLIST)
			if rows > 0 then list.Size = UDim2.new(1, -16, 0, h) end
			local extra = ctl.open and (h + 6) or 0
			f:SetAttribute("Extra", extra)
			local target = UDim2.new(1, 0, 0, rowH(baseH) + extra)
			ctl.hideToken = (ctl.hideToken or 0) + 1
			if ctl.open then
				list.Visible = true
				S.Tween(f, { Size = target }, 0.25, Enum.EasingStyle.Quint)
			elseif list.Visible then
				local tk = ctl.hideToken
				S.Tween(f, { Size = target }, 0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
				S.Delay(0.17, function()
					if ctl.hideToken == tk and not ctl.open then list.Visible = false end
				end)
			else
				f.Size = target
			end
		end
		return f, btn, list, ctl
	end

	local function build(text, opt, multi)
		local fire = Core.firer()
		local options = {}
		if type(opt.Options) == "table" then
			local seen = {}
			for _, o in ipairs(opt.Options) do
				if (type(o) == "string" or type(o) == "number") and o == o and not seen[o] then seen[o] = true table.insert(options, o) end
			end
		end
		local value, chosen
		local function inOptions(v)
			for _, o in ipairs(options) do if o == v then return true end end
			return false
		end
		local function fallback()
			if (type(opt.Default) == "string" or type(opt.Default) == "number") and inOptions(opt.Default) then return opt.Default end
			return options[1] or ""
		end
		if multi then
			local saved = S.Store.Get(opt.Flag, opt.Default or {})
			if type(saved) == "string" or type(saved) == "number" then saved = { saved } end
			if type(saved) ~= "table" then saved = {} end
			chosen = {}
			for _, v in ipairs(saved) do if inOptions(v) then chosen[v] = true end end
		else
			value = S.Store.Get(opt.Flag, opt.Default or options[1] or "")
			if (type(value) ~= "string" and type(value) ~= "number") or not inOptions(value) then value = fallback() end
		end
		local baseH = 44 + extraH(opt)
		local f, btn, list, ctl = dropShell(text, baseH)
		descIn(f, opt.Desc, 38, 20)

		local btns = {}
		local btnLowers = {}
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
					ob.Visible = (q == "") or (string.find(btnLowers[name] or string.lower(tostring(name)), q, 1, true) ~= nil)
				end
			end
			if ctl.open then relayout() end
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
				Core.corner(ob, 8)
				ob.MouseEnter:Connect(function() ob.BackgroundTransparency = 0.08 end)
				ob.MouseLeave:Connect(function() ob.BackgroundTransparency = 0.22 end)
				btns[name] = ob
				btnLowers[name] = string.lower(tostring(name))
				paint(name)
				ob.Activated:Connect(function()
					if multi then
						chosen[name] = (not chosen[name]) or nil
						paint(name)
						renderBtn()
						local out = selectedList()
						S.Store.Set(opt.Flag, out)
						fire(opt.Callback, out)
					else
						local changed = name ~= value
						value = name
						paintAll()
						ctl.open = false
						ctl.Layout(0)
						renderBtn()
						if changed then
							S.Store.Set(opt.Flag, value)
							fire(opt.Callback, value)
						end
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
				Core.corner(sb, 8)
				Core.stroke(sb, 0.8)
				sb:GetPropertyChangedSignal("Text"):Connect(applyFilter)
			elseif not want and sb then
				sb:Destroy()
				sb = nil
			end
		end

		btn.Activated:Connect(function()
			btn.BackgroundTransparency = 0.3
			S.Tween(btn, { BackgroundTransparency = 0 }, 0.2)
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
				if type(sv) == "string" then sv = { sv } end
				if type(sv) ~= "table" then sv = {} end
				for k in pairs(chosen) do chosen[k] = nil end
				for _, v in ipairs(sv) do if inOptions(v) then chosen[v] = true end end
			else
				local sv = S.Store.Get(opt.Flag, opt.Default or options[1] or "")
				if (type(sv) ~= "string" and type(sv) ~= "number") or not inOptions(sv) then
					sv = fallback()
				end
				value = sv
			end
			paintAll()
			ctl.open = false
			ctl.Layout(0)
			renderBtn()
			if multi then fire(opt.Callback, selectedList()) else fire(opt.Callback, value) end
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
				if type(v) == "string" then v = { v } elseif type(v) ~= "table" then v = {} end
				local before = table.concat(selectedList(), "\n")
				for k in pairs(chosen) do chosen[k] = nil end
				for _, x in ipairs(v) do if inOptions(x) then chosen[x] = true end end
				paintAll()
				renderBtn()
				local out = selectedList()
				if table.concat(out, "\n") ~= before then
					S.Store.Set(opt.Flag, out)
					if not silent then fire(opt.Callback, out) end
				end
			else
				if not inOptions(v) or v == value then return end
				value = v
				paintAll()
				renderBtn()
				S.Store.Set(opt.Flag, value)
				if not silent then fire(opt.Callback, value) end
			end
		end
		function obj.SetOptions(newOpts)
			options = {}
			if type(newOpts) == "table" then
				local seen = {}
				for _, o in ipairs(newOpts) do
					if (type(o) == "string" or type(o) == "number") and o == o and not seen[o] then seen[o] = true table.insert(options, o) end
				end
			end
			local before = multi and table.concat(selectedList(), "\n") or value
			for _, ob in pairs(btns) do ob:Destroy() end
			btns = {}
		btnLowers = {}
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
			local after = multi and table.concat(selectedList(), "\n") or value
			if after ~= before then
				if multi then fire(opt.Callback, selectedList()) else fire(opt.Callback, value) end
			end
		end
		syncFlag(f, opt.Flag, function(v)
			if multi then
				if type(v) ~= "table" then v = { v } end
				if type(v) == "table" then
					local changed = false
					local want = {}
					for _, x in ipairs(v) do if inOptions(x) then want[x] = true end end
					for k in pairs(chosen) do if not want[k] then changed = true end end
					for k in pairs(want) do if not chosen[k] then changed = true end end
					if changed then
						for k in pairs(chosen) do chosen[k] = nil end
						for k in pairs(want) do chosen[k] = true end
						paintAll()
						renderBtn()
					end
				end
			else
				if inOptions(v) and v ~= value then
					value = v
					paintAll()
					renderBtn()
				end
			end
		end)
		if multi then
			fire(opt.Callback, selectedList())
		else
			fire(opt.Callback, value)
		end
		attachVis(f, obj)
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
	local syncFlag = ctx.syncFlag
	local attachVis = ctx.attachVis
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
		Core.corner(btn, 8)
		Core.dip(btn, 0.25, 0)
		local function keyStr(k)
			if k == nil then return "None" end
			if type(k) == "string" then return k end
			if type(k) == "userdata" or type(k) == "table" then
				local n = k.Name
				if type(n) == "string" then return n end
			end
			return "None"
		end
		local capCancel = nil
		local dead = false
		local storedKb = S.Store.Get(opt.Flag, keyStr(opt.Default))
		local keyName = (type(storedKb) == "string") and storedKb or keyStr(opt.Default)
		local capturing = false
		local capGen = 0
		local held = false
		local function render()
			local _, touch = S.Input.Get()
			if not capturing then
				if S.Cancel then S.Cancel(btn, "BackgroundTransparency") end
				btn.BackgroundTransparency = 0
			end
			btn.BackgroundColor3 = capturing and T.Off or T.PanelDark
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
				if capturing then
					if capCancel then capCancel() end
					return
				end
				release()
				if S.__kbCapCancel then pcall(S.__kbCapCancel) end
				capturing = true
				capCancel = function()
					S.__kbCapInput = nil
					if capturing then capturing = false render() end
					if S.__kbCapCancel == capCancel then S.__kbCapCancel = nil end
				end
				S.__kbCapCancel = capCancel
				render()
				capGen += 1
				local gen = capGen
				local pulseN = 0
				local function pulse()
					if not capturing or dead or gen ~= capGen then return end
					pulseN += 1
					if pulseN > 22 then if capCancel then capCancel() end return end
					S.Tween(btn, { BackgroundTransparency = 0.55 }, 0.45)
					S.Delay(0.45, function()
						if not capturing or dead or gen ~= capGen then return end
						S.Tween(btn, { BackgroundTransparency = 0.3 }, 0.45)
						S.Delay(0.45, pulse)
					end)
				end
				pulse()
			end
		end)
		local pressSrc = nil
		btn.InputBegan:Connect(function(input)
			local _, touch = S.Input.Get()
			if touch and mode == "長押し" and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then
				if not held then pressSrc = input end
				press()
			end
		end)
		btn.InputEnded:Connect(function(input)
			local _, touch = S.Input.Get()
			if touch and mode == "長押し" and input == pressSrc then pressSrc = nil release() end
		end)
		local offKey = S.Input.OnKey(function(input, gpe, ended)
			if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
			if not ended and capturing and not gpe then
				capGen += 1
				capturing = false
				S.__kbCapInput = input
				if S.__kbCapCancel == capCancel then S.__kbCapCancel = nil end
				local kn = input.KeyCode.Name
				if kn == "Escape" then render() return true end
				keyName = (kn == "Backspace" or kn == "Delete") and "None" or kn
				S.Store.Set(opt.Flag, keyName)
				render()
				return true
			end
			if S.__kbCapInput == input then S.__kbCapInput = nil return end
			if keyName == "None" or input.KeyCode.Name ~= keyName then return end
			if ended then
				release()
			elseif not gpe and not S.__kbCapCancel then
				press()
			end
		end)
		syncFlag(f, opt.Flag, function(v)
			if type(v) == "string" and v ~= keyName then keyName = v render() end
		end)
		local offChange = S.Input.OnChange(render)
		f.Destroying:Connect(function()
			dead = true
			if capCancel and S.__kbCapCancel == capCancel then S.__kbCapCancel = nil end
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
			release()
			if key then
				local kn = nil
				if type(key) == "string" then kn = key
				elseif (type(key) == "table" or type(key) == "userdata") and type(key.Name) == "string" then kn = key.Name end
				if kn then
					keyName = kn
					S.Store.Set(opt.Flag, keyName)
				end
			end
			if m then mode = m end
			render()
		end
		function obj.Get() return keyName end
		function obj.Set(key) obj.SetValue(key) end
		attachVis(f, obj)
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
	local syncFlag = ctx.syncFlag
	local attachVis = ctx.attachVis
	local trackAll = ctx.trackAll
	local rowH = ctx.rowH
	local scrollPage = ctx.scrollPage
	local P = {}
	local function asColor(c)
		if c == nil then return nil end
		local ok, r, g, b = pcall(function() return c.R, c.G, c.B end)
		if not ok or type(r) ~= "number" or type(g) ~= "number" or type(b) ~= "number" then return nil end
		local function cl(x) if x ~= x then return 0 end return math.clamp(x, 0, 1) end
		return Color3.new(cl(r), cl(g), cl(b))
	end
	local function num255(x)
		local n = tonumber(x)
		if n == nil or n ~= n then return 0 end
		return math.clamp(n, 0, 255)
	end
	local function savedColor(sv)
		if type(sv) == "table" and type(sv[1]) == "number" and sv[1] == sv[1] then
			return Color3.fromRGB(num255(sv[1]), num255(sv[2]), num255(sv[3]))
		end
		return nil
	end
	function P.ColorPicker(text, opt)
		opt = norm(opt or {})
		local fire = Core.firer()
		local saved = S.Store.Get(opt.Flag, nil)
		local col = savedColor(saved) or asColor(opt.Default) or Color3.fromRGB(20, 20, 20)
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
		Core.corner(swatch, 8)
		Core.stroke(swatch, 0.45)
		local panel = Core.mk("Frame", {
			Position = UDim2.new(0, 8, 0, rowH(baseH)), Size = UDim2.new(1, -16, 0, 250),
			BackgroundColor3 = T.Pop, BackgroundTransparency = 0.04, Visible = false, ZIndex = 16,
		}, f)
		Core.corner(panel, 12)
		Core.strokeFx(panel, 0.8)
		local alpha = 1
		if type(saved) == "table" and type(saved[4]) == "number" and saved[4] == saved[4] then alpha = math.clamp(saved[4] / 255, 0, 1) end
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
			if not silent then fire(opt.Callback, col, alpha) end
		end
		local function lockScroll(d)
			local n = (scrollPage:GetAttribute("OsageSLock") or 0) + d
			if n < 0 then n = 0 end
			scrollPage:SetAttribute("OsageSLock", n)
			scrollPage.ScrollingEnabled = n <= 0
		end
		local lastPaintKey = nil
		local function paint()
			local pkey = ((math.floor(col.R * 255 + 0.5) * 256 + math.floor(col.G * 255 + 0.5)) * 256 + math.floor(col.B * 255 + 0.5)) * 256 + math.floor(alpha * 255 + 0.5)
			pkey = pkey * 256 + math.floor(hueState * 255 + 0.5)
			if pkey == lastPaintKey then return end
			lastPaintKey = pkey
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
				local track = Core.mk("TextButton", {
					Position = UDim2.new(0, 32, 0, (i - 1) * 36 + 6), Size = UDim2.new(1, -34, 0, 12),
					BackgroundColor3 = colorTrack and Color3.new(1, 1, 1) or T.Track, Active = true, ZIndex = 16,
					Text = "", AutoButtonColor = false,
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
					fill = Core.mk("Frame", { BackgroundColor3 = T.PanelDark, ZIndex = 17, Size = UDim2.new(0, 0, 1, 0) }, track)
					Core.corner(fill, 6)
					Core.grad(fill, 230)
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
					if Core.inGrip(track, input) then return end
					if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
						S.Input.Poll(input, function(inp)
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
						end, function(preempted)
							lockScroll(-1)
							commit()
						end)
						lockScroll(1)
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
				Core.corner(pb, 8)
				Core.stroke(pb, 0.55)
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
			Core.corner(hexBox, 8)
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
						lastPaintKey = nil
						paint()
					end
				end
			end)
		end

		local open = false
		local hideToken = 0
		swatch.Activated:Connect(function()
			open = not open
			hideToken += 1
			local target = UDim2.new(1, 0, 0, rowH(baseH) + (open and 254 or 0))
			f:SetAttribute("Extra", open and 254 or 0)
			if open then
				buildPanel() paint()
				panel.Visible = true
				S.Tween(f, { Size = target }, 0.25, Enum.EasingStyle.Quint)
			elseif panel.Visible then
				local tk = hideToken
				S.Tween(f, { Size = target }, 0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
				S.Delay(0.17, function()
					if hideToken == tk and not open then panel.Visible = false end
				end)
			else
				f.Size = target
			end
		end)
		paint()
		if opt.Flag then
			regRef(f, function()
				local sv = S.Store.Get(opt.Flag, nil)
				local sc = savedColor(sv)
				if sc then
					col = sc
					alpha = (type(sv[4]) == "number" and sv[4] == sv[4]) and math.clamp(sv[4] / 255, 0, 1) or 1
				else
					col = asColor(opt.Default) or Color3.fromRGB(20, 20, 20)
					alpha = 1
				end
				paint()
				lastSent = nil
				commit()
			end)
		end
		syncFlag(f, opt.Flag, function(v)
			local sc = savedColor(v)
			if sc then
				local na = (type(v[4]) == "number" and v[4] == v[4]) and math.clamp(v[4] / 255, 0, 1) or alpha
				if sc ~= col or na ~= alpha then col = sc alpha = na paint() lastSent = { math.floor(sc.R * 255 + 0.5), math.floor(sc.G * 255 + 0.5), math.floor(sc.B * 255 + 0.5), math.floor(na * 255 + 0.5) } end
			end
		end)
		depend(f, opt)
		tooltip(f, opt)
		local obj = { Frame = f }
		function obj.Set(c, silent, a)
			local nc = asColor(c)
			if not nc then return end
			col = nc
			if type(a) == "number" and a == a then alpha = math.clamp(a, 0, 1) end
			paint()
			commit(silent)
		end
		function obj.Get() return col, alpha end
		lastSent = { math.floor(col.R * 255 + 0.5), math.floor(col.G * 255 + 0.5), math.floor(col.B * 255 + 0.5), math.floor(alpha * 255 + 0.5) }
		fire(opt.Callback, col, alpha)
		attachVis(f, obj)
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
	if S.Windows then
		for i = #S.Windows, 1, -1 do
			local ow = S.Windows[i]
			if not ow.Gui or not ow.Gui.Parent then table.remove(S.Windows, i) end
		end
	end
	if opts.Config and not (S.Windows and #S.Windows > 0) then S.Store.SetProfile(opts.Config, true) end
	local cfg = {
		Title = opts.Title or S.Settings.Title,
		Subtitle = opts.Subtitle or S.Settings.Subtitle,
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
	local desiredW, desiredH = winW, winH

	local win = Core.mk("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(0, winW, 0, winH), BackgroundColor3 = T.Bg, ClipsDescendants = true, ZIndex = 10,
	}, gui)
	Core.corner(win, 20)
	Core.strokeFx(win, 0.45)
	local winScale = Core.mk("UIScale", { Scale = 1 }, win)

	local bgSrc = Core.bgSourceFor(opts.BackgroundAssetId, opts.BackgroundFile)
	local iconSrc = Core.iconSource()
	local bgImg = Core.mk("ImageLabel", {
		Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Image = bgSrc,
		ScaleType = Enum.ScaleType.Crop, ImageTransparency = 0.5, ZIndex = 11,
	}, win)
	bgImg:SetAttribute("NoThemeImg", true)
	Core.corner(bgImg, 20)
	Core.grad(bgImg, 168)
	local veil = Core.mk("Frame", {
		Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = T.Veil,
		BackgroundTransparency = (S.Theme.VeilA and S.Theme.VeilA[S.Theme.Current]) or 0.85, ZIndex = 12,
	}, win)
	Core.corner(veil, 20)
	Core.mk("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.45),
			NumberSequenceKeypoint.new(0.45, 0.8),
			NumberSequenceKeypoint.new(1, 0.95),
		}),
	}, veil)
	local bgRef = { Img = bgImg, Veil = veil }

	local header = Core.mk("Frame", {
		Size = UDim2.new(1, 0, 0, 42), BackgroundTransparency = 1, BorderSizePixel = 0,
		ClipsDescendants = true, ZIndex = 13, Active = true,
	}, win)
	local headerBg = Core.mk("Frame", {
		Size = UDim2.new(1, 0, 0, 42 + 18), BackgroundColor3 = T.Header, BackgroundTransparency = 0.5,
		BorderSizePixel = 0, ZIndex = 13,
	}, header)
	Core.corner(headerBg, 20)
	Core.sheen(header, 20)
	Core.mk("Frame", {
		AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = T.Line, BackgroundTransparency = 0.55, BorderSizePixel = 0, ZIndex = 14,
	}, header)
	local titleX = 14
	if iconSrc ~= "" then
		local chip = Core.mk("ImageLabel", {
			Position = UDim2.new(0, 8, 0, 5), Size = UDim2.new(0, 32, 0, 32), BackgroundColor3 = T.PanelDark,
			BackgroundTransparency = 0.3, Image = iconSrc, ScaleType = Enum.ScaleType.Crop, ZIndex = 14,
		}, header)
		chip:SetAttribute("NoThemeImg", true)
		Core.corner(chip, 8)
		titleX = 48
	end
	local titleLbl = Core.mk("TextLabel", {
		Position = UDim2.new(0, titleX, 0, 0), Size = UDim2.new(0, 180 - (titleX - 14), 0, 27), BackgroundTransparency = 1,
		Text = cfg.Title, TextColor3 = T.HeaderText, Font = Enum.Font.BuilderSansBold, TextSize = 24, Active = true,
		TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 14,
	}, header)
	local verText = "v" .. tostring((S.Lib and S.Lib.Version) or "2.9")
	local subText = (cfg.Subtitle ~= "" and (cfg.Subtitle .. "   ") or "") .. verText
	local subLbl = Core.mk("TextLabel", {
		Position = UDim2.new(0, titleX, 0, 25), Size = UDim2.new(0, 180 - (titleX - 14), 0, 17), BackgroundTransparency = 1,
		Text = subText, TextColor3 = T.HeaderSub, Font = Enum.Font.BuilderSans, TextSize = 17, Active = true,
		TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 14,
	}, header)

	local search = Core.mk("TextBox", {
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, (opts.DesignButton == false) and -76 or -110, 0.5, 0),
		Size = UDim2.new(0, 110, 0, 24), BackgroundColor3 = T.Panel, BackgroundTransparency = 0.4,
		Text = "", PlaceholderText = "検索", PlaceholderColor3 = T.Sub, TextColor3 = T.Text,
		Font = Enum.Font.BuilderSans, TextSize = 12, ClearTextOnFocus = false, ZIndex = 14,
	}, header)
	Core.corner(search, 8)
	Core.stroke(search, 0.8)
	search.Focused:Connect(function() S.Tween(search, { BackgroundTransparency = 0.22 }, 0.12) end)
	search.FocusLost:Connect(function() S.Tween(search, { BackgroundTransparency = 0.4 }, 0.12) end)
	Core.grad(search, 215)

	local function headBtn(txt, off, color)
		local b = Core.mk("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, off, 0.5, 0),
			Size = UDim2.new(0, 28, 0, 28), BackgroundColor3 = T.Panel, BackgroundTransparency = 0.4,
			Text = txt, TextColor3 = color, Font = Enum.Font.BuilderSansBold, TextSize = 15, ZIndex = 14,
		}, header)
		Core.corner(b, 8)
		b.MouseEnter:Connect(function() S.Tween(b, { BackgroundTransparency = 0.22 }, 0.1) end)
		b.MouseLeave:Connect(function() S.Tween(b, { BackgroundTransparency = 0.4 }, 0.1) end)
		return b
	end
	local minBtn = headBtn("-", -42, T.Text)
	local closeBtn = headBtn("X", -8, Color3.fromRGB(170, 30, 30))
	local tabsRef, designTab, designPrev, designBtn, buildDesignFn, closeDesignFn, syncDesignFn
	local designCtl = {}
	if opts.DesignButton ~= false then
		designBtn = headBtn("●", -76, T.PanelDark)
		designBtn.TextSize = 12
		designBtn.Activated:Connect(function()
			if not designTab then return end
			if designTab.Page.Visible then
				if closeDesignFn then closeDesignFn() end
			else
				if buildDesignFn then buildDesignFn() end
				if tabsRef then for _, t in ipairs(tabsRef) do if t.Page.Visible then designPrev = t end end end
				designTab.Select()
			end
		end)
	end

	local function layoutHeader(w)
		local sw = math.clamp(math.floor(w * 0.28), 64, 110)
		local tw = math.max(40, w - titleX - ((opts.DesignButton == false) and 86 or 114) - sw - 8)
		search.Size = UDim2.new(0, sw, 0, 24)
		titleLbl.Size = UDim2.new(0, tw, 0, 27)
		subLbl.Size = UDim2.new(0, tw, 0, 15)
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
		BackgroundColor3 = T.Side, BackgroundTransparency = 0.5, BorderSizePixel = 0, ZIndex = 13,
	}, sidebar)
	Core.corner(sidebarBg, 20)
	Core.grad(sidebarBg, 228)
	Core.mk("Frame", {
		AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.new(0, 1, 1, 0),
		BackgroundColor3 = T.Line, BackgroundTransparency = 0.55, BorderSizePixel = 0, ZIndex = 14,
	}, sidebar)
	local tabHolder = Core.mk("ScrollingFrame", {
		BackgroundTransparency = 1, ZIndex = 14, BorderSizePixel = 0, ScrollBarThickness = 0,
		CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, sidebar)
	local tabLayout = Core.mk("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, tabHolder)

	local pageHolder = Core.mk("Frame", { BackgroundTransparency = 1, ZIndex = 13 }, win)

	local floatBtn = Core.mk("ImageButton", {
		AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 12), Size = UDim2.new(0, 48, 0, 48),
		BackgroundColor3 = T.PanelDark, BackgroundTransparency = 0.05,
		Image = iconSrc, ScaleType = Enum.ScaleType.Crop, Visible = false, ZIndex = 40,
	}, gui)
	floatBtn:SetAttribute("NoThemeImg", true)
	Core.corner(floatBtn, 13)
	Core.stroke(floatBtn, 0.45)
	local floatScale = Core.mk("UIScale", { Scale = 1 }, floatBtn)
	if iconSrc == "" then
		Core.mk("TextLabel", {
			Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "OS", TextColor3 = T.TextOnDark,
			Font = Enum.Font.BuilderSansBold, TextSize = 16, ZIndex = 41,
		}, floatBtn)
	end

	local function clampPos(pos, h, margin)
		local camNow = workspace.CurrentCamera
		local v = camNow and camNow.ViewportSize or Vector2.new(1024, 768)
		if v.X <= 120 or v.Y <= 120 then return pos end
		local sc = math.max(0.05, winScale.Scale)
		local cx = pos.X.Scale * v.X + pos.X.Offset * sc
		local cy = pos.Y.Scale * v.Y + pos.Y.Offset * sc
		if win.Size.X.Offset * sc >= v.X then cx = v.X / 2 else cx = math.clamp(cx, margin, v.X - margin) end
		if win.Size.Y.Offset * sc >= v.Y then cy = v.Y / 2 else cy = math.clamp(cy, h, v.Y - margin) end
		return UDim2.new(pos.X.Scale, (cx - pos.X.Scale * v.X) / sc, pos.Y.Scale, (cy - pos.Y.Scale * v.Y) / sc)
	end


	local dragStops = {}
	local function trackDrag(input, onMove, onEnd)
		local stop
		stop = S.Input.Poll(input, onMove, function(cancelled)
			dragStops[stop] = nil
			if onEnd then onEnd(cancelled) end
		end)
		dragStops[stop] = true
	end
	local function stopAllDrags()
		local stops = {}
		for stop in pairs(dragStops) do table.insert(stops, stop) end
		for _, stop in ipairs(stops) do pcall(stop, true) end
	end
	gui.Destroying:Connect(stopAllDrags)

	local lib
	local promptClose = nil
	local promptOverlay = nil
	local isOpen = true
	local baseScale = 1
	local lastGen = -1
	local function setOpen(open)
		if isOpen == open then return end
		isOpen = open
		win.Visible = open
		floatBtn.Visible = not open
		if not open then stopAllDrags() end
		if promptOverlay then promptOverlay.Visible = open end
		if not open and S.Anim then S.Anim.popScale(floatScale, 0.5, 1, 0.15) end
		if open then
			winScale.Scale = baseScale * 0.95
			S.Tween(winScale, { Scale = baseScale }, 0.3, Enum.EasingStyle.Quint)
			local gen = S.Store.Gen or 0
			if gen ~= lastGen then
				lastGen = gen
				local refs = {}
				for i, fn in ipairs(S.Refreshers) do refs[i] = fn end
				for _, fn in ipairs(refs) do
					local ok = pcall(fn)
					if not ok and S.Err then S.Err.note("refresh") end
				end
			end
			if opts.OnOpen then pcall(opts.OnOpen) end
		else
			if opts.OnClose then pcall(opts.OnClose) end
		end
	end
	minBtn.Activated:Connect(function() setOpen(false) end)
	floatBtn.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			S.Tween(floatScale, { Scale = 0.9 }, 0.08)
			local startPos = floatBtn.Position
			local startIn = input.Position
			local moved = false
			trackDrag(input, function(i)
				local d = i.Position - startIn
				if math.abs(d.X) + math.abs(d.Y) > 8 then moved = true end
				local np = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
				local cam2 = workspace.CurrentCamera
				local v2 = cam2 and cam2.ViewportSize or Vector2.new(1024, 768)
				if v2.X > 120 and v2.Y > 120 then
					np = UDim2.new(np.X.Scale, math.clamp(np.X.Offset + np.X.Scale * v2.X, 24, v2.X - 24) - np.X.Scale * v2.X, np.Y.Scale, math.clamp(np.Y.Offset + np.Y.Scale * v2.Y, 0, v2.Y - 48) - np.Y.Scale * v2.Y)
				end
				floatBtn.Position = np
			end, function(cancelled)
				S.Tween(floatScale, { Scale = 1 }, 0.12)
				if not cancelled and not moved then setOpen(true) end
			end)
		end
	end)
	closeBtn.Activated:Connect(function()
		lib.Prompt({
			Text = "本当に消しますか？",
			Buttons = {
				{ Text = "やめる" },
				{ Text = "消す", Callback = function() gui:Destroy() end },
			},
		})
	end)

	local dragEnabled = true
	local function dragify(handle)
		handle.InputBegan:Connect(function(input)
			if not dragEnabled then return end
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				local startPos = win.Position
				local startIn = input.Position
				trackDrag(input, function(i)
					local d = (i.Position - startIn) / math.max(0.05, winScale.Scale)
					local np2 = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
					win.Position = clampPos(np2, win.Size.Y.Offset * winScale.Scale / 2, 60)
				end, nil)
			end
		end)
	end
	dragify(header)
	dragify(titleLbl)
	dragify(subLbl)

	local tabs = {}
	tabsRef = tabs
	local tabGroupLabels = {}
	local lastTabGroup = nil
	lib = { Tabs = tabs, Gui = gui, Scale = winScale }
	local winTheme = T.Current

	local function relayout()
		local camNow = workspace.CurrentCamera
		if camNow then vp = camNow.ViewportSize end
		local cs = win.Size
		local sc = math.max(0.5, winScale.Scale)
		local targetW = desiredW or cs.X.Offset
		local targetH = desiredH or cs.Y.Offset
		local nw = (vp.X > 120) and math.min(targetW, math.max(220, (vp.X - 8) / sc)) or targetW
		local nh = (vp.Y > 120) and math.min(targetH, math.max(180, (vp.Y - 8) / sc)) or targetH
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
			for _, gl in ipairs(tabGroupLabels) do gl.Visible = false end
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
			for _, gl in ipairs(tabGroupLabels) do gl.Visible = true end
			tabHolder.AutomaticCanvasSize = Enum.AutomaticSize.Y
			pageHolder.Position = UDim2.new(0, 120, 0, 42)
			pageHolder.Size = UDim2.new(1, -120, 1, -42)
		end
		for _, t in ipairs(tabs) do
			if isCompact then
				t.Button.Size = UDim2.new(0, 88, 1, 0)
			else
				t.Button.Size = UDim2.new(1, 0, 0, 34)
			end
		end
		S.Elements.ResizeAll()
	end

	local tabPill, currentTab = nil, nil
	local function ensurePill(btn)
		if tabPill then return end
		tabPill = Core.mk("Frame", {
			Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = T.Panel, BackgroundTransparency = 1,
			BorderSizePixel = 0, ZIndex = 15, Visible = false,
		}, btn)
		Core.corner(tabPill, 12)
		Core.grad(tabPill, 212)
	end
	local function showPill(tab, dir)
		ensurePill(tab.Button)
		tabPill.Parent = tab.Button
		tabPill.Visible = true
		tabPill.Position = UDim2.new(0, dir * 18, 0, 0)
		S.Tween(tabPill, { Position = UDim2.new(0, 0, 0, 0), BackgroundTransparency = 0.02 }, 0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
	end
	local function ghostPill(tab)
		ensurePill(tab.Button)
		if tabPill.Parent ~= tab.Button then
			tabPill.Parent = tab.Button
			tabPill.Position = UDim2.new(0, 0, 0, 0)
		end
		tabPill.Visible = true
		S.Tween(tabPill, { BackgroundTransparency = 0.85 }, 0.1)
	end
	local function hidePill()
		if tabPill then tabPill.Visible = false end
	end

	local function makeTab(name, icon, order)
		local btn = Core.mk("TextButton", {
			BackgroundColor3 = T.Panel, BackgroundTransparency = 1, AutoButtonColor = false, Text = "",
			LayoutOrder = order * 10, ZIndex = 15,
		}, tabHolder)
		Core.corner(btn, 12)
		local btnStroke = Core.stroke(btn, 0.6)
		btnStroke.Transparency = 1
		local mark = nil
		if icon then
			mark = Core.mk("ImageLabel", {
				AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0), Size = UDim2.new(0, 18, 0, 18),
				BackgroundTransparency = 1, Image = tostring(icon), ImageColor3 = T.SubOnDark, ZIndex = 16,
			}, btn)
		else
			mark = Core.mk("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 15, 0.5, 0), Size = UDim2.new(0, 7, 0, 7),
				BackgroundColor3 = T.SubOnDark, BackgroundTransparency = 0.45, BorderSizePixel = 0, ZIndex = 16,
			}, btn)
			Core.corner(mark, 4)
		end
		local label = Core.mk("TextLabel", {
			Position = UDim2.new(0, 27, 0, 0), Size = UDim2.new(1, -33, 1, 0), BackgroundTransparency = 1,
			Text = name, TextColor3 = T.SubOnDark, Font = Enum.Font.BuilderSansBold, TextSize = 14,
			TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 16,
		}, btn)
		if S.Anim then
			S.Delay((math.min(order, 8) - 1) * 0.04, function()
				S.Anim.nudge(mark, -6, 0, 0.16)
				S.Anim.nudge(label, -6, 0, 0.16)
			end)
		end

		local badge = Core.mk("TextLabel", {
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -6, 0, 4), Size = UDim2.new(0, 20, 0, 14),
			BackgroundColor3 = T.PanelDark, TextColor3 = T.TextOnDark, Font = Enum.Font.BuilderSansBold,
			TextSize = 10, ZIndex = 17, Visible = false, Text = "",
		}, btn)
		Core.corner(badge, 7)
		local page = Core.mk("ScrollingFrame", {
			Size = UDim2.new(1, -8, 1, -8), Position = UDim2.new(0, 4, 0, 4),
			BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4,
			ScrollBarImageColor3 = T.Line, CanvasSize = UDim2.new(0, 0, 0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false, ZIndex = 14,
		}, pageHolder)
		page.ScrollBarImageTransparency = 0.45
		local sbToken = 0
		page:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
			page.ScrollBarImageTransparency = 0
			sbToken += 1
			local tk = sbToken
			S.Delay(0.9, function()
				if sbToken == tk and page.Parent then page.ScrollBarImageTransparency = 0.45 end
			end)
		end)
		Core.mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, page)
		Core.mk("UIPadding", { PaddingTop = UDim.new(0, 1), PaddingLeft = UDim.new(0, 1), PaddingRight = UDim.new(0, 2), PaddingBottom = UDim.new(0, 26) }, page)
		local tab = { Button = btn, Page = page, Name = name, Stroke = btnStroke, Mark = mark, Label = label, Order = order }
		local function deselect(t)
			t.Page.Visible = false
			t.Button.BackgroundTransparency = 1
			if tabPill and tabPill.Parent == t.Button and t ~= currentTab then hidePill() end
			if t.Stroke then t.Stroke.Transparency = 1 end
			if t.Label then t.Label.TextColor3 = T.SubOnDark end
			if t.Mark then
				if t.Mark:IsA("ImageLabel") then
					t.Mark.ImageColor3 = T.SubOnDark
				else
					t.Mark.BackgroundColor3 = T.SubOnDark
					t.Mark.BackgroundTransparency = 0.45
					S.Tween(t.Mark, { Size = UDim2.new(0, 7, 0, 7) }, 0.12)
				end
			end
		end
		local function select()
			local dir = 0
			if currentTab then dir = (order > currentTab.Order) and 1 or -1 end
			for _, t in ipairs(tabs) do deselect(t) end
			currentTab = tab
			page.Visible = true
			if S.Anim then S.Anim.nudge(page, 10, 6, 0.25, Enum.EasingStyle.Quint) end
			showPill(tab, dir)
			btnStroke.Transparency = 0.5
			label.TextColor3 = T.Text
			if mark:IsA("ImageLabel") then
				mark.ImageColor3 = T.Text
			else
				mark.BackgroundColor3 = T.Text
				mark.BackgroundTransparency = 0
				S.Tween(mark, { Size = UDim2.new(0, 9, 0, 9) }, 0.12)
			end
		end
		function tab.SetBadge(v)
			if v == nil or v == false or v == 0 or v == "" then badge.Visible = false return end
			badge.Text = tostring(v)
			badge.Visible = true
		end
		tab.Select = select
		btn.Activated:Connect(select)
		btn.MouseEnter:Connect(function() if not page.Visible then ghostPill(tab) end end)
		btn.MouseLeave:Connect(function()
			if not page.Visible and tabPill and tabPill.Parent == btn then
				if currentTab and currentTab ~= tab then
					showPill(currentTab, 0)
				else
					hidePill()
				end
			end
		end)
		return tab
	end

	local firstUserTab = true
	local userTabCount = 0
	function lib.Tab(a, b, c, d)
		local name, icon, group
		if type(a) == "table" then
			name, icon, group = b, c, d
		else
			name, icon, group = a, b, c
		end
		if type(group) == "string" and group ~= "" and group ~= lastTabGroup then
			lastTabGroup = group
			local gl = Core.mk("TextLabel", {
				Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, Text = group,
				TextColor3 = T.SubOnDark, Font = Enum.Font.BuilderSansBold, TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = (userTabCount + 1) * 10 - 5, ZIndex = 15,
			}, tabHolder)
			Core.mk("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingTop = UDim.new(0, 7) }, gl)
			table.insert(tabGroupLabels, gl)
		end
		userTabCount += 1
		local tab = makeTab(name, icon, userTabCount)
		table.insert(tabs, tab)
		if firstUserTab then firstUserTab = false tab.Select() end
		relayout()
		local api = S.Elements.New(tab.Page)
		api.Select = function() tab.Select() end
		api.SetVisible = function(a, b)
			local v
			if a == api then v = b else v = a end
			local show = v and true or false
			tab.Button.Visible = show
			if show and currentTab == nil then tab.Select() end
			if not show and designPrev == tab then designPrev = nil end
			if not show and tab.Page.Visible then
				local fell = false
				for _, t in ipairs(tabs) do
					if t ~= tab and t.Button.Visible then t.Select() fell = true break end
				end
				if not fell then
					tab.Page.Visible = false
					if currentTab == tab then currentTab = nil end
					if tabPill then tabPill.Visible = false end
				end
			end
		end
		api.SetBadge = function(a, b)
			local v = a
			if a == api then v = b end
			tab.SetBadge(v)
		end
		return api
	end

	if designBtn then
		local dtab = makeTab("デザイン", nil, 999)
		table.insert(tabs, dtab)
		dtab.Button.Visible = false
		designTab = dtab
		closeDesignFn = function()
			local target = nil
			if designPrev and designPrev ~= designTab and designPrev.Button.Visible then target = designPrev end
			if not target then
				for _, t in ipairs(tabs) do
					if t ~= designTab and t.Button.Visible then target = t break end
				end
			end
			if target then target.Select() else designTab.Page.Visible = false end
		end
		local designHomeTheme = winTheme
		local designBuilt = false
		local designBuildBody
		buildDesignFn = function()
			if designBuilt then return end
			local before = {}
			before[dtab.Page] = true
			for _, d in ipairs(dtab.Page:GetDescendants()) do before[d] = true end
			local okB, errB = pcall(function() designBuildBody() end)
			if okB then
				designBuilt = true
			else
				pcall(function() warn("OSAGE UI design:", tostring(errB)) end)
				if S.Err then S.Err.note("element") end
				for _, d in ipairs(dtab.Page:GetDescendants()) do
					if not before[d] and d.Parent and before[d.Parent] then d:Destroy() end
				end
			end
		end
		designBuildBody = function()
			local dapi = S.Elements.New(dtab.Page)
			local building = true
			local function mk(fn)
				local ok, r = pcall(fn)
				if ok then return r end
				if S.Err then S.Err.note("element") end
				return nil
			end
			mk(function() dapi.Button({ Text = "← 戻る", Callback = function()
				if closeDesignFn then closeDesignFn() end
			end }) end)
			mk(function() dapi.Label({ Text = "背景と大きさ" }) end)
			designCtl.scale = mk(function() return dapi.Slider({ Text = "大きさ", Min = 0.7, Max = 1.4, Step = 0.05, Decimals = 2, Default = baseScale, Callback = function(v)
				if not building then lib.SetScale(v) end
			end }) end)
			designCtl.bg = mk(function() return dapi.Dropdown({ Text = "背景の見せ方", Options = { "通常", "薄く", "オフ" }, Default = "通常", Callback = function(v)
				if not building then lib.SetBackground(v) end
			end }) end)
			designCtl.veil = mk(function() return dapi.Slider({ Text = "ベールの濃さ", Min = 0, Max = 1, Step = 0.02, Decimals = 2, Default = (lib._bg and lib._bg.Veil and lib._bg.Veil.BackgroundTransparency) or 0.85, Callback = function(v)
				if not building then lib.SetVeil(v) end
			end }) end)
			mk(function() dapi.Label({ Text = "テーマ" }) end)
			local themeNames = { "ガラス", "モノクロ", "ダーク", "ライト", "ミッドナイト" }
			local seenT = {}
			for _, n in ipairs(themeNames) do seenT[n] = true end
			for n in pairs(T.Palettes or {}) do
				if not seenT[n] then table.insert(themeNames, n) seenT[n] = true end
			end
			local ddTheme = mk(function() return dapi.Dropdown({ Text = "テーマ", Options = themeNames, Default = winTheme, Callback = function(v)
				if not building then lib.SetTheme(v) end
			end }) end)
			designCtl.theme = ddTheme
			mk(function() dapi.Label({ Text = "自分の色（変えると「カスタム」になる）" }) end)
			local pal0 = T.Palettes[winTheme] or T.Palettes["ガラス"]
			local cpPanel, cpAccent, cpText, cpBg
			local function applyCustom()
				if building then return end
				if not (cpPanel and cpAccent and cpText and cpBg) then return end
				local cols = { Panel = cpPanel:Get(), PanelDark = cpAccent:Get(), Text = cpText:Get(), Bg = cpBg:Get() }
				local prevPal = T.Palettes["カスタム"]
				local okR = S.Lib.RegisterTheme("カスタム", cols)
				if not okR then return end
				if not seenT["カスタム"] then
					seenT["カスタム"] = true
					table.insert(themeNames, "カスタム")
					if ddTheme then ddTheme:SetOptions(themeNames) end
				end
				if prevPal then lib.SetTheme("カスタム", prevPal) else lib.SetTheme("カスタム") end
				cpPanel:Set(cols.Panel, true)
				cpAccent:Set(cols.PanelDark, true)
				cpText:Set(cols.Text, true)
				cpBg:Set(cols.Bg, true)
				if ddTheme then ddTheme:Set("カスタム", true) end
			end
			cpPanel = mk(function() return dapi.ColorPicker({ Text = "カードの色", Default = pal0.Panel, Callback = applyCustom }) end)
			cpAccent = mk(function() return dapi.ColorPicker({ Text = "アクセント", Default = pal0.PanelDark, Callback = applyCustom }) end)
			cpText = mk(function() return dapi.ColorPicker({ Text = "文字の色", Default = pal0.Text, Callback = applyCustom }) end)
			cpBg = mk(function() return dapi.ColorPicker({ Text = "背景の色", Default = pal0.Bg, Callback = applyCustom }) end)
			designCtl.pickers = {}
			if cpPanel then designCtl.pickers.Panel = cpPanel end
			if cpAccent then designCtl.pickers.PanelDark = cpAccent end
			if cpText then designCtl.pickers.Text = cpText end
			if cpBg then designCtl.pickers.Bg = cpBg end
			mk(function() dapi.Button({ Text = "デザインをリセット", Callback = function()
				lib.ResetDesign()
			end }) end)
			building = false
		end
	end

	local applySearch
	local clearBtn = Core.mk("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -4, 0.5, 0),
		Size = UDim2.new(0, 16, 0, 16), BackgroundTransparency = 1, Text = "×",
		TextColor3 = T.Sub, Font = Enum.Font.BuilderSansBold, TextSize = 12,
		Visible = false, ZIndex = 15,
	}, search)
	clearBtn.Activated:Connect(function() search.Text = "" end)
	local searchToken = 0
	search:GetPropertyChangedSignal("Text"):Connect(function()
		clearBtn.Visible = search.Text ~= ""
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
		local lowerCache = setmetatable({}, { __mode = "k" })
		local function nameHit(e)
			local low = lowerCache[e]
			if not low then low = string.lower(e:GetAttribute("SearchName") or "") lowerCache[e] = low end
			return string.find(low, q, 1, true) ~= nil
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

	S._searchHooks = S._searchHooks or {}
	local searchHook = function(newEl)
		if search.Text == "" then return end
		if newEl then
			local node = newEl
			local inside = false
			while node do if node == gui then inside = true break end node = node.Parent end
			if not inside then return end
		end
		applySearch()
	end
	table.insert(S._searchHooks, searchHook)

	function lib.Prompt(a, b)
		local opts = (a == lib) and b or a
		opts = opts or {}
		if promptClose then promptClose() end
		local overlay = Core.mk("Frame", { Visible = isOpen,
			Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 1, Active = true, ZIndex = 80,
		}, gui)
		overlay:SetAttribute("NoTheme", true)
		promptOverlay = overlay
		promptClose = function()
			if promptOverlay == overlay then promptOverlay = nil end
			overlay:Destroy()
		end
		S.Tween(overlay, { BackgroundTransparency = 0.5 }, 0.25)
		local boxW = math.min(360, win.Size.X.Offset - 32)
		local card = Core.mk("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
			Size = UDim2.new(0, boxW, 0, opts.Input and 194 or 150), BackgroundColor3 = T.Pop, ZIndex = 81,
		}, overlay)
		Core.corner(card, 16)
		Core.strokeFx(card, 0.8)
		local cardScale = Core.mk("UIScale", { Scale = 0.95 }, card)
		S.Tween(cardScale, { Scale = 1 }, 0.25, Enum.EasingStyle.Quint)
		Core.mk("TextLabel", {
			Position = UDim2.new(0, 14, 0, 10), Size = UDim2.new(1, -28, 0, 24), BackgroundTransparency = 1,
			Text = opts.Title or "確認", TextColor3 = T.Text, Font = Enum.Font.BuilderSansBold,
			TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 82,
		}, card)
		Core.mk("TextLabel", {
			Position = UDim2.new(0, 14, 0, 38), Size = UDim2.new(1, -28, 0, 52), BackgroundTransparency = 1,
			Text = opts.Text or "", TextColor3 = T.Sub, Font = Enum.Font.BuilderSans,
			TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, LineHeight = 1.4,
			TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 82,
		}, card)

		local inputBox = nil
		if opts.Input then
			inputBox = Core.mk("TextBox", {
				Position = UDim2.new(0, 14, 0, 98), Size = UDim2.new(1, -28, 0, 34),
				BackgroundColor3 = T.Panel, BackgroundTransparency = 0.3, Text = tostring(opts.Default or ""),
				PlaceholderText = tostring(opts.Placeholder or ""), PlaceholderColor3 = T.Sub,
				TextColor3 = T.Text, Font = Enum.Font.BuilderSans, TextSize = 13, ZIndex = 82,
				ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left,
			}, card)
			Core.corner(inputBox, 8)
			Core.mk("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, inputBox)
		end
		local holder = Core.mk("Frame", {
			AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 14, 1, -12),
			Size = UDim2.new(1, -28, 0, 36), BackgroundTransparency = 1, ZIndex = 82,
		}, card)
		Core.mk("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right }, holder)
		local function close()
			if promptClose == close then promptClose = nil end
			if promptOverlay == overlay then promptOverlay = nil end
			overlay:Destroy()
		end
		promptClose = close
		local pbuttons = opts.Buttons
		if type(pbuttons) ~= "table" or #pbuttons == 0 then pbuttons = { { Text = "閉じる" } } end
		local btnW = math.min(96, math.floor((boxW - 28 - (#pbuttons - 1) * 8) / #pbuttons))
		if btnW < 48 then btnW = 48 end
		for i, b in ipairs(pbuttons) do
			local primary = i == #pbuttons
			local btn = Core.mk("TextButton", {
				Size = UDim2.new(0, btnW, 0, 36), BackgroundColor3 = primary and T.PanelDark or T.Panel,
				BackgroundTransparency = primary and 0 or 0.3,
				Text = tostring(b.Text or ""),
				TextColor3 = primary and T.TextOnDark or T.Text, Font = Enum.Font.BuilderSansBold, TextSize = 13,
				LayoutOrder = i, ZIndex = 83,
			}, holder)
			Core.corner(btn, 8)
			if primary then Core.grad(btn, 230) else Core.stroke(btn, 0.6) end
			Core.dip(btn, 0.25, primary and 0 or 0.3)
			btn.Activated:Connect(function()
				close()
				if inputBox then S.Safe(b.Callback, inputBox.Text) else S.Safe(b.Callback) end
			end)
		end
		return close
	end

	local grip = Core.mk("TextButton", {
		AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, 0, 1, 0),
		Size = UDim2.new(0, 30, 0, 30), BackgroundTransparency = 1, Text = "",
		AutoButtonColor = false, ZIndex = 20,
	}, win)
	for i = 0, 1 do
		Core.mk("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 21 - i * 6, 0, 21 - i * 6),
			Size = UDim2.new(0, 12 - i * 4, 0, 3), BackgroundColor3 = T.Sub, BackgroundTransparency = 0.4,
			BorderSizePixel = 0, Rotation = -45, ZIndex = 21,
		}, grip)
	end
	grip.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			local startSize = win.Size
			local startPos = win.Position
			local startIn = input.Position
			trackDrag(input, function(i)
				local sc = math.max(0.5, winScale.Scale)
				local d = (i.Position - startIn) / sc
				local camNow = workspace.CurrentCamera
				local v = camNow and camNow.ViewportSize or Vector2.new(1024, 768)
				local maxW = (v.X > 120) and math.min(980, (v.X - 8) / sc) or 980
				local maxH = (v.Y > 120) and math.min(760, (v.Y - 8) / sc) or 760
				local nw = math.clamp(startSize.X.Offset + d.X, math.min(340, maxW), maxW)
				local nh = math.clamp(startSize.Y.Offset + d.Y, math.min(300, maxH), maxH)
				win.Size = UDim2.new(0, nw, 0, nh)
				desiredW, desiredH = nw, nh
				layoutHeader(nw)
				local moved = UDim2.new(
					startPos.X.Scale, startPos.X.Offset + (nw - startSize.X.Offset) / 2,
					startPos.Y.Scale, startPos.Y.Offset + (nh - startSize.Y.Offset) / 2
				)
				win.Position = clampPos(moved, nh * sc / 2, 60)
			end, nil)
		end
	end)

	function lib.SetTheme(a, b, c)
		local name, from
		if a == lib then name, from = b, c else name, from = a, b end
		from = from or winTheme
		if S.Theme.Swap(gui, name, from) then
			winTheme = name
			if lib._bg then
				lib._bg.Veil.BackgroundColor3 = S.Theme.Veil
				if lib._bg.Mode ~= "オフ" and lib._bg.Mode ~= "薄く" then
					lib._bg.Veil.BackgroundTransparency = (S.Theme.VeilA and S.Theme.VeilA[name]) or 0.85
				end
			end
			titleLbl.TextColor3 = S.Theme.HeaderText
			subLbl.TextColor3 = S.Theme.HeaderSub
			sidebarBg.BackgroundColor3 = S.Theme.Side
			if syncDesignFn then syncDesignFn() end
			return true
		end
		return false
	end

	function lib.SetBackground(a, b)
		local mode = (a == lib) and b or a
		local bg = lib._bg
		if not bg then return end
		bg.Mode = (mode == "オフ" or mode == "薄く") and mode or "通常"
		if mode == "オフ" then
			bg.Img.Visible = false
		elseif mode == "薄く" then
			bg.Img.Visible = true
			bg.Img.ImageTransparency = 0.5
			bg.Veil.BackgroundTransparency = 0.92
		else
			bg.Img.Visible = true
			bg.Img.ImageTransparency = 0.5
			bg.Veil.BackgroundTransparency = (S.Theme.VeilA and S.Theme.VeilA[winTheme]) or 0.85
		end
		if designCtl.bg then designCtl.bg:Set(bg.Mode, true) end
		if designCtl.veil then designCtl.veil:Set(bg.Veil.BackgroundTransparency, true) end
	end

	function lib.Toggle()
		setOpen(not isOpen)
	end

	function lib.SetOpen(a, b)
		local v
		if a == lib then v = b else v = a end
		setOpen(v and true or false)
	end

	function lib.SetTitle(a, b)
		local v = (a == lib) and b or a
		if type(v) == "string" then titleLbl.Text = v end
	end

	function lib.SetSubtitle(a, b)
		local v = (a == lib) and b or a
		if type(v) == "string" then subLbl.Text = v end
	end

	function lib.SetDraggable(a, b)
		local v
		if a == lib then v = b else v = a end
		dragEnabled = v and true or false
	end

	function lib.SetSize(a, b, c)
		local w, h
		if a == lib then w, h = b, c else w, h = a, b end
		stopAllDrags()
		if type(w) == "number" and w == w then desiredW = math.clamp(math.floor(w), 340, 900) win.Size = UDim2.new(0, desiredW, 0, win.Size.Y.Offset) end
		if type(h) == "number" and h == h then desiredH = math.clamp(math.floor(h), 240, 700) win.Size = UDim2.new(0, win.Size.X.Offset, 0, desiredH) end
		relayout()
	end

	function lib.SetPosition(a, b, c)
		local x, y
		if a == lib then x, y = b, c else x, y = a, b end
		stopAllDrags()
		local px = (type(x) == "number" and x == x) and x or win.Position.X.Offset
		local py = (type(y) == "number" and y == y) and y or win.Position.Y.Offset
		local np = UDim2.new(win.Position.X.Scale, px, win.Position.Y.Scale, py)
		win.Position = clampPos(np, win.Size.Y.Offset * winScale.Scale / 2, 60)
	end

	function lib.SetVeil(a, b)
		local v
		if a == lib then v = b else v = a end
		if type(v) == "number" and v == v and lib._bg then
			local nv = math.clamp(v, 0, 1)
			lib._bg.Veil.BackgroundTransparency = nv
			if designCtl.veil then designCtl.veil:Set(nv, true) end
		end
	end

	function lib.JumpTo(a, b)
		local q = (a == lib) and b or a
		if type(q) ~= "string" then return false end
		for _, e in ipairs(S.Elements and S.Elements.All or {}) do
			if e and e.Parent and e:GetAttribute("SearchName") == q then
				local node = e
				while node and not (node:IsA("ScrollingFrame") and node.Parent == pageHolder) do node = node.Parent end
				if node then
					for _, t in ipairs(tabs) do if t.Page == node then t.Select() break end end
					if e.AbsolutePosition and node.AbsolutePosition then
						local dy = (e.AbsolutePosition.Y - node.AbsolutePosition.Y) + (node.CanvasPosition and node.CanvasPosition.Y or 0) - 8
						node.CanvasPosition = Vector2.new(0, math.max(0, dy))
					end
					return true
				end
			end
		end
		return false
	end

	function lib.Destroy()
		S.Store.Flush()
		gui:Destroy()
	end

	function lib.Select(a, b)
		local nameOrIndex = (a == lib) and b or a
		if type(nameOrIndex) == "number" then
			local n = 0
			for _, t in ipairs(tabs) do
				if t ~= designTab then
					n += 1
					if n == nameOrIndex then t.Select() return end
				end
			end
			return
		end
		for _, t in ipairs(tabs) do
			if t.Name == nameOrIndex then
				if t.Select then t.Select() end
				return
			end
		end
	end

	local keyConn
	local toggleKeyName = type(opts.ToggleKey) == "string" and opts.ToggleKey or ((typeof(opts.ToggleKey) == "EnumItem" or type(opts.ToggleKey) == "table" or type(opts.ToggleKey) == "userdata") and opts.ToggleKey.Name or nil)
	if type(toggleKeyName) == "string" and toggleKeyName ~= "" then
		local UIS = game:GetService("UserInputService")
		keyConn = UIS.InputBegan:Connect(function(input, gpe)
			if gpe then return end
			if S.__kbCapCancel or S.__kbCapInput == input then return end
			if UIS:GetFocusedTextBox() then return end
			if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode.Name == toggleKeyName then
				setOpen(not isOpen)
			end
		end)
	end

	local function saneScale(v)
		if type(v) == "number" and v == v then return math.clamp(v, 0.5, 2) end
		return nil
	end
	function lib.SetScale(a, b)
		local v = (a == lib) and b or a
		local sv = saneScale(v)
		if not sv then return end
		if S.Cancel then S.Cancel(winScale) end
		winScale.Scale = sv
		baseScale = winScale.Scale
		S.Store.Set("__osage_scale", winScale.Scale)
		relayout()
		if designCtl.scale then designCtl.scale:Set(baseScale, true) end
	end
	local savedScale = S.Store.Get("__osage_scale", nil)
	local svS = saneScale(savedScale)
	if svS then winScale.Scale = svS end
	local svO = saneScale(opts.Scale)
	if svO then winScale.Scale = svO end
	if not savedScale and not opts.Scale then winScale.Scale = 0.9 end
	baseScale = winScale.Scale
	local homeScale = baseScale
	local homeTheme = winTheme
	syncDesignFn = function()
		local ctl = designCtl
		if ctl.theme then
			if ctl.theme.SetOptions then
				local names = { "ガラス", "モノクロ", "ダーク", "ライト", "ミッドナイト" }
				local seen = {}
				for _, n in ipairs(names) do seen[n] = true end
				for n in pairs(T.Palettes or {}) do
					if not seen[n] then seen[n] = true table.insert(names, n) end
				end
				ctl.theme:SetOptions(names)
			end
			ctl.theme:Set(winTheme, true)
		end
		local pal = T.Palettes[winTheme] or T.Palettes["ガラス"]
		if ctl.pickers and pal then
			if ctl.pickers.Panel then ctl.pickers.Panel:Set(pal.Panel, true) end
			if ctl.pickers.PanelDark then ctl.pickers.PanelDark:Set(pal.PanelDark, true) end
			if ctl.pickers.Text then ctl.pickers.Text:Set(pal.Text, true) end
			if ctl.pickers.Bg then ctl.pickers.Bg:Set(pal.Bg, true) end
		end
		if ctl.bg and lib._bg then ctl.bg:Set(lib._bg.Mode or "通常", true) end
		if ctl.veil and lib._bg and lib._bg.Veil then ctl.veil:Set(lib._bg.Veil.BackgroundTransparency, true) end
		if ctl.scale then ctl.scale:Set(baseScale, true) end
	end
	function lib.ResetDesign(a)
		lib.SetBackground("通常")
		lib.SetTheme(homeTheme)
		lib.SetScale(homeScale)
		local pal = T.Palettes[homeTheme] or T.Palettes["ガラス"]
		local ctl = designCtl
		if ctl.theme then ctl.theme:Set(homeTheme, true) end
		if ctl.bg then ctl.bg:Set("通常", true) end
		if ctl.scale then ctl.scale:Set(homeScale, true) end
		if ctl.veil and lib._bg and lib._bg.Veil then ctl.veil:Set(lib._bg.Veil.BackgroundTransparency, true) end
		if ctl.pickers and pal then
			if ctl.pickers.Panel then ctl.pickers.Panel:Set(pal.Panel, true) end
			if ctl.pickers.PanelDark then ctl.pickers.PanelDark:Set(pal.PanelDark, true) end
			if ctl.pickers.Text then ctl.pickers.Text:Set(pal.Text, true) end
			if ctl.pickers.Bg then ctl.pickers.Bg:Set(pal.Bg, true) end
		end
		return true
	end

	local offRelayout = S.Input.OnChange(function() relayout() end)
	local function fitToViewport()
		local c = workspace.CurrentCamera
		local v = c and c.ViewportSize or Vector2.new(1024, 768)
		if v.X <= 120 or v.Y <= 120 then return end
		local sc = math.max(0.5, winScale.Scale)
		local hw, hh = win.Size.X.Offset * sc / 2, win.Size.Y.Offset * sc / 2
		local p = win.Position
		local cx = p.X.Scale * v.X + p.X.Offset * sc
		local cy = p.Y.Scale * v.Y + p.Y.Offset * sc
		cx = math.clamp(cx, math.min(hw, v.X / 2), math.max(v.X - hw, v.X / 2))
		cy = math.clamp(cy, math.min(hh, v.Y / 2), math.max(v.Y - hh, v.Y / 2))
		win.Position = UDim2.new(p.X.Scale, (cx - p.X.Scale * v.X) / sc, p.Y.Scale, (cy - p.Y.Scale * v.Y) / sc)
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
		if S._searchHooks then
			for i, h in ipairs(S._searchHooks) do
				if h == searchHook then table.remove(S._searchHooks, i) break end
			end
		end
		offRelayout()
		if camConn then camConn:Disconnect() end
		camSwitch:Disconnect()
		if keyConn then keyConn:Disconnect() end
		if S.Windows then
			for i, w in ipairs(S.Windows) do
				if w == lib then table.remove(S.Windows, i) break end
			end
			if #S.Windows == 0 and S.Reg then
				S.Reg.drain("conn")
				S.Reg.drain("timer")
			end
		end
	end)
	relayout()


	lib._bg = bgRef
	S.Windows = S.Windows or {}
	table.insert(S.Windows, lib)
	lastGen = S.Store.Gen or 0
	return lib
end


local S = select(1, ...) or _G.__OSAGE

S.Store.LoadRemembered()

if S.Lib and S.Lib.Unload then pcall(S.Lib.Unload) end
if S.Windows and next(S.Windows) then
	for _, w in pairs(S.Windows) do pcall(function() w:Destroy() end) end
end

local Lib = {}
Lib.Version = "2.9"

function Lib.CreateWindow(a, b)
	local opts
	if a == Lib then opts = b else opts = a end
	if type(opts) ~= "table" then opts = {} end
	return S.Window.Create(opts)
end

function Lib.Notify() end

function Lib.SetTheme(a, b)
	local name = (a == Lib) and b or a
	local ok = false
	for _, w in pairs(S.Windows or {}) do
		if w.SetTheme and w.SetTheme(name) then ok = true end
	end
	if ok then
		if S.Theme.Apply then S.Theme.Apply(name) else S.Theme.Current = name end
	elseif S.Theme.Apply and S.Theme.Apply(name) then
		ok = true
	end
	return ok
end

function Lib.RegisterElement(a, b, c)
	local name, fn = (a == Lib) and b or a, (a == Lib) and c or b
	if type(name) == "string" and type(fn) == "function" then
		S.CustomElements = S.CustomElements or {}
		S.CustomElements[name] = fn
		if S.Windows and next(S.Windows) and S.Err then S.Err.note("element") end
	end
end

function Lib.SetProfile(a, b)
	local name
	if a == Lib then name = b else name = a end
	S.Store.SetProfile(name)
end

function Lib.Config(a, b)
	local name
	if a == Lib then name = b else name = a end
	S.Store.SetProfile(name, true)
end

function Lib.FormatNumber(a, b)
	local n
	if a == Lib then n = b else n = a end
	if type(n) ~= "number" or n ~= n or n == math.huge or n == -math.huge then return "0" end
	local neg = n < 0
	local int = math.floor(math.abs(n))
	if int == 0 then neg = false end
	local str = string.format("%.0f", int)
	local out = ""
	while #str > 3 do
		out = "," .. string.sub(str, -3) .. out
		str = string.sub(str, 1, -4)
	end
	return (neg and "-" or "") .. str .. out
end

function Lib.FormatCompact(a, b)
	local n
	if a == Lib then n = b else n = a end
	if type(n) ~= "number" or n ~= n or n == math.huge or n == -math.huge then return "0" end
	local abs = math.abs(n)
	if abs >= 1e6 then return string.format("%.1fM", n / 1e6) end
	if abs >= 1e3 then
		local kv = n / 1e3
		if math.abs(kv) < 999.95 then return string.format("%.1fK", kv) end
		return string.format("%.1fM", n / 1e6)
	end
	return tostring(math.floor(n))
end

function Lib.FormatTime(a, b)
	local sec
	if a == Lib then sec = b else sec = a end
	if type(sec) ~= "number" or sec ~= sec or sec < 0 then sec = 0 end
	sec = math.floor(sec)
	local h = math.floor(sec / 3600)
	local m = math.floor((sec % 3600) / 60)
	local s2 = sec % 60
	if h > 0 then return string.format("%d:%02d:%02d", h, m, s2) end
	return string.format("%d:%02d", m, s2)
end

local function isColor(v)
	return (typeof(v) == "Color3") or (type(v) == "table" and type(v.R) == "number")
end

function Lib.LerpColor(a, b, c, d)
	local c1, c2, t
	if a == Lib then c1, c2, t = b, c, d else c1, c2, t = a, b, c end
	if not isColor(c1) or not isColor(c2) then return c1 end
	if type(t) ~= "number" or t ~= t then t = 0 end
	t = math.clamp(t, 0, 1)
	return Color3.new(c1.R + (c2.R - c1.R) * t, c1.G + (c2.G - c1.G) * t, c1.B + (c2.B - c1.B) * t)
end

function Lib.Darken(a, b, c)
	local col, amt
	if a == Lib then col, amt = b, c else col, amt = a, b end
	if not isColor(col) then return col end
	if type(amt) ~= "number" or amt ~= amt then amt = 0.2 end
	amt = math.clamp(amt, 0, 1)
	return Color3.new(col.R * (1 - amt), col.G * (1 - amt), col.B * (1 - amt))
end

function Lib.Lighten(a, b, c)
	local col, amt
	if a == Lib then col, amt = b, c else col, amt = a, b end
	if not isColor(col) then return col end
	if type(amt) ~= "number" or amt ~= amt then amt = 0.2 end
	amt = math.clamp(amt, 0, 1)
	return Color3.new(col.R + (1 - col.R) * amt, col.G + (1 - col.G) * amt, col.B + (1 - col.B) * amt)
end

function Lib.Debounce(a, b, c)
	local fn, wait
	if a == Lib then fn, wait = b, c else fn, wait = a, b end
	if type(fn) ~= "function" then return function() end end
	if type(wait) ~= "number" or wait ~= wait or wait < 0 then wait = 0.3 end
	local gen = 0
	local flag = { alive = true }
	Lib.__debFlags = Lib.__debFlags or setmetatable({}, { __mode = "k" })
	Lib.__debFlags[flag] = true
	return function(...)
		gen += 1
		local g = gen
		local args = { ... }
		local argc = select("#", ...)
		S.Delay(wait, function()
			if flag.alive and gen == g then S.Safe(fn, table.unpack(args, 1, argc)) end
		end)
	end
end

function Lib.Throttle(a, b, c)
	local fn, wait
	if a == Lib then fn, wait = b, c else fn, wait = a, b end
	if type(fn) ~= "function" then return function() end end
	if type(wait) ~= "number" or wait ~= wait or wait < 0 then wait = 0.3 end
	local last = -math.huge
	return function(...)
		local now = os.clock()
		if now - last >= wait then
			last = now
			S.Safe(fn, ...)
		end
	end
end

function Lib.Watch(a, b, c)
	local flag, fn
	if a == Lib then flag, fn = b, c else flag, fn = a, b end
	if type(flag) ~= "string" or type(fn) ~= "function" then return function() end end
	local rawOff = S.Store.OnChange(function(fl, v)
		if fl == flag then S.Safe(fn, v) end
	end)
	local regItem
	local function off()
		rawOff()
		if regItem then S.Reg.drop(regItem) regItem = nil end
	end
	if S.Reg then regItem = S.Reg.add("conn", off) end
	return off
end

function Lib.BindKey(a, b, c)
	local keyName, fn
	if a == Lib then keyName, fn = b, c else keyName, fn = a, b end
	if type(keyName) ~= "string" or type(fn) ~= "function" then return function() end end
	local okK, kc = pcall(function() return Enum.KeyCode[keyName] end)
	if not okK or not kc then return function() end end
	local UIS = game:GetService("UserInputService")
	local conn = UIS.InputBegan:Connect(function(input, gpe)
		if gpe then return end
		if S.__kbCapCancel or S.__kbCapInput == input then return end
		if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == kc then
			S.Safe(fn)
		end
	end)
	local regItem
	local function off()
		conn:Disconnect()
		if regItem then S.Reg.drop(regItem) regItem = nil end
	end
	if S.Reg then regItem = S.Reg.add("conn", off) end
	return off
end

function Lib.Every(a, b, c)
	local sec, fn
	if a == Lib then sec, fn = b, c else sec, fn = a, b end
	if type(fn) ~= "function" then return function() end end
	if type(sec) ~= "number" or sec ~= sec or sec <= 0 then sec = 1 end
	local alive = true
	local function step()
		if not alive then return end
		S.Safe(fn)
		if alive then S.Delay(sec, step) end
	end
	S.Delay(sec, step)
	local regItem
	local function stop()
		alive = false
		if regItem then S.Reg.drop(regItem) regItem = nil end
	end
	if S.Reg then regItem = S.Reg.add("timer", stop) end
	return stop
end

local function mnum(x, d)
	local n = tonumber(x)
	if n == nil or n ~= n or n == math.huge or n == -math.huge then return d end
	return n
end

Lib.Math = {
	Clamp = function(v, lo, hi)
		v, lo, hi = mnum(v, 0), mnum(lo, 0), mnum(hi, 0)
		if lo > hi then lo, hi = hi, lo end
		return math.clamp(v, lo, hi)
	end,
	Lerp = function(a2, b2, t) return mnum(a2, 0) + (mnum(b2, 0) - mnum(a2, 0)) * mnum(t, 0) end,
	Round = function(v, dec)
		local m = 10 ^ math.clamp(mnum(dec, 0), 0, 10)
		return math.floor(mnum(v, 0) * m + 0.5) / m
	end,
	Map = function(v, a2, b2, c2, d2)
		v, a2, b2, c2, d2 = mnum(v, 0), mnum(a2, 0), mnum(b2, 0), mnum(c2, 0), mnum(d2, 0)
		if b2 == a2 then return c2 end
		return c2 + (math.clamp((v - a2) / (b2 - a2), 0, 1)) * (d2 - c2)
	end,
}

local function refreshAll()
	local refs = {}
	for i, fn in ipairs(S.Refreshers or {}) do refs[i] = fn end
	for _, fn in ipairs(refs) do
		local okR = pcall(fn)
		if not okR and S.Err then S.Err.note("refresh") end
	end
end

function Lib.GetConfig(a, b)
	local name = (a == Lib) and b or a
	if type(name) ~= "string" then return nil end
	return S.Store.Get(name, nil)
end

function Lib.SetConfig(a, b, c)
	local name, value
	if a == Lib then name, value = b, c else name, value = a, b end
	if type(name) ~= "string" then return end
	local before = S.Store.Peek(name)
	S.Store.Set(name, value)
	if S.Store.Peek(name) ~= before then refreshAll() end
end

function Lib.GetTheme()
	return S.Theme and S.Theme.Current or nil
end

function Lib.RegisterTheme(a, b, c)
	local name, pal
	if a == Lib then name, pal = b, c else name, pal = a, b end
	if S.Theme and S.Theme.Register then return S.Theme.Register(name, pal) end
	return false
end

function Lib.OnUnload(a, b)
	local fn = (a == Lib) and b or a
	if type(fn) == "function" then
		S._unloadHooks = S._unloadHooks or {}
		table.insert(S._unloadHooks, fn)
	end
end

function Lib.ExportConfig()
	local ok, str = pcall(function()
		local data = S.Store.Data
		if S.PasswordFlags then
			local copy = {}
			for k, v in pairs(data) do if not S.PasswordFlags[k] then copy[k] = v end end
			data = copy
		end
		return game:GetService("HttpService"):JSONEncode(data)
	end)
	return ok and str or nil
end

function Lib.ImportConfig(a, b)
	local str = (a == Lib) and b or a
	if type(str) ~= "string" then return false end
	local ok, data = pcall(function()
		return game:GetService("HttpService"):JSONDecode(str)
	end)
	if not ok or type(data) ~= "table" then return false end
	local imported, changed = 0, false
	for k, v in pairs(data) do
		if type(k) == "string" then
			imported += 1
			if S.Store.Peek(k) ~= v then changed = true end
			S.Store.Set(k, v)
		end
	end
	if imported == 0 then return false end
	S.Store.Flush()
	if changed then refreshAll() end
	return true
end

function Lib.Unload()
	if Lib.__debFlags then
		for flag in pairs(Lib.__debFlags) do flag.alive = false end
	end
	if S._unloadHooks then
		for _, fn in ipairs(S._unloadHooks) do
			local okH = pcall(fn)
			if not okH and S.Err then S.Err.note("unload") end
		end
		S._unloadHooks = {}
	end
	S.Store.Flush()
	local wins = {}
	for _, w in pairs(S.Windows or {}) do table.insert(wins, w) end
	for _, w in ipairs(wins) do
		pcall(function() w.Gui:Destroy() end)
	end
	S.Windows = {}
	S.Refreshers = {}
	if S.Input and S.Input.Destroy then pcall(S.Input.Destroy) end
	if S.CancelAll then pcall(S.CancelAll) end
	S._tweenInfos = nil
	if S.Reg and S.Reg.drain then pcall(function() S.Reg.drain() end) end
	if getgenv then pcall(function() getgenv()["OSAGE UI"] = nil end) end
	pcall(function() _G["OSAGE UI"] = nil end)
end

function Lib.Health()
	local errs = {}
	if S.Err then for k, v in pairs(S.Err.counts) do errs[k] = v end end
	return {
		Version = Lib.Version,
		Windows = (function() local n = 0 if S.Windows then for _ in pairs(S.Windows) do n += 1 end end return n end)(),
		Registry = S.Reg and S.Reg.count() or 0,
		Errors = errs,
		Profile = S.Store and S.Store.Profile or nil,
		Theme = S.Theme and S.Theme.Current or nil,
	}
end

S.Lib = Lib

if getgenv then pcall(function() getgenv()["OSAGE UI"] = Lib end) end
pcall(function() _G["OSAGE UI"] = Lib end)
return Lib

end)({})
return Lib
