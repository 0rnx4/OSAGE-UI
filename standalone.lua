local Lib = (function(...)
local S = select(1, ...) or _G.__OSAGE
if not S then S = {} end
pcall(function() _G.__OSAGE = S end)
if getgenv then pcall(function() getgenv().__OSAGE = S end) end

local Palettes = {
	["モノクロ"] = {
		Bg = Color3.fromRGB(154, 154, 154), Panel = Color3.fromRGB(255, 255, 255),
		PanelDark = Color3.fromRGB(14, 14, 14), Text = Color3.fromRGB(14, 14, 14),
		TextOnDark = Color3.fromRGB(242, 242, 242), Sub = Color3.fromRGB(70, 70, 70),
		SubOnDark = Color3.fromRGB(184, 184, 184), Line = Color3.fromRGB(30, 30, 30),
		Track = Color3.fromRGB(110, 110, 110), Off = Color3.fromRGB(120, 120, 120),
		Veil = Color3.fromRGB(235, 235, 235),
	},
	["ダーク"] = {
		Bg = Color3.fromRGB(18, 18, 18), Panel = Color3.fromRGB(30, 30, 30),
		PanelDark = Color3.fromRGB(240, 240, 240), Text = Color3.fromRGB(242, 242, 242),
		TextOnDark = Color3.fromRGB(14, 14, 14), Sub = Color3.fromRGB(170, 170, 170),
		SubOnDark = Color3.fromRGB(40, 40, 40), Line = Color3.fromRGB(70, 70, 70),
		Track = Color3.fromRGB(70, 70, 70), Off = Color3.fromRGB(80, 80, 80),
		Veil = Color3.fromRGB(10, 10, 10),
	},
	["ライト"] = {
		Bg = Color3.fromRGB(225, 225, 225), Panel = Color3.fromRGB(255, 255, 255),
		PanelDark = Color3.fromRGB(30, 30, 30), Text = Color3.fromRGB(20, 20, 20),
		TextOnDark = Color3.fromRGB(250, 250, 250), Sub = Color3.fromRGB(100, 100, 100),
		SubOnDark = Color3.fromRGB(200, 200, 200), Line = Color3.fromRGB(160, 160, 160),
		Track = Color3.fromRGB(190, 190, 190), Off = Color3.fromRGB(180, 180, 180),
		Veil = Color3.fromRGB(255, 255, 255),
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

function Theme.Swap(root, name)
	local old = Palettes[Theme.Current]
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
	return Core.mk("UIStroke", { Color = S.Theme.Line, Transparency = a or 0.6, Thickness = 1 }, parent)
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
Core.B64Decode = b64decode

local function tryGetters(name)
	for _, getter in ipairs({ getcustomasset, getsynasset, getasset }) do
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
		return "rbxassetid://" .. assetId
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

local S = select(1, ...) or _G.__OSAGE

S.Asset = {
	Name = "ui_bg.jpg",
	Size = 14313,
	B64 = table.concat({
		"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",
	}),
}

local S = select(1, ...) or _G.__OSAGE
local UIS = game:GetService("UserInputService")

local Input = { Callbacks = {}, Compact = false, Touch = false }
S.Input = Input

local active = nil

function Input.Start(input, move, done)
	active = { input = input, move = move, done = done }
	move(input)
end

UIS.InputChanged:Connect(function(input)
	if active and input == active.input then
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

local Store = { Data = {}, Loaded = false, Pending = false, Profile = nil, Listeners = {} }
S.Store = Store
S.Refreshers = S.Refreshers or {}

local function fileFor(name)
	if name and name ~= "" then
		local safe = string.gsub(tostring(name), "[^%w%-_]", "")
		if safe ~= "" then return "osage_" .. safe .. ".json" end
		return "osage_" .. tostring(name) .. ".json"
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

function Store.Save()
	if Store.Pending then return end
	Store.Pending = true
	task.delay(0.4, function()
		Store.Pending = false
		if writefile then
			pcall(function()
				writefile(fileFor(Store.Profile), Http:JSONEncode(Store.Data))
			end)
		end
	end)
end

function Store.Get(flag, default)
	Store.Load()
	local v = Store.Data[flag]
	if v == nil then return default end
	return v
end

function Store.Set(flag, value)
	if flag == nil then return end
	Store.Data[flag] = value
	Store.Save()
	for _, cb in ipairs(Store.Listeners) do
		pcall(cb, flag, value)
	end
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
			if okR and type(raw) == "string" and raw ~= "" then
				Store.Profile = raw
				Store.Loaded = false
			end
		end
	end
end

function Store.SetProfile(name)
	Store.Profile = name
	Store.RememberProfile()
	Store.Data = {}
	Store.Loaded = false
	Store.Load()
	for _, fn in ipairs(S.Refreshers) do
		pcall(fn)
	end
end

local S = select(1, ...) or _G.__OSAGE
local Core = S.Core
local T = S.Theme

local Notify = { Holder = nil, Count = 0 }
S.Notify = Notify

function Notify.Init(gui)
	Notify.Count = 0
	local holder = Core.mk("Frame", {
		Name = "Notify", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 48),
		Size = UDim2.new(0, 250, 0, 300), BackgroundTransparency = 1, ZIndex = 60,
	}, gui)
	Core.mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Right }, holder)
	Notify.Holder = holder
	return holder
end

function Notify.Push(text, dur)
	if not Notify.Holder or not Notify.Holder.Parent then return end
	if Notify.Count >= 4 then return end
	Notify.Count += 1
	local b = Core.mk("TextButton", {
		Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = T.PanelDark, BackgroundTransparency = 0.08,
		Text = tostring(text), TextColor3 = T.TextOnDark, Font = Enum.Font.BuilderSans, TextSize = 13,
		AutoButtonColor = true, ZIndex = 61, LayoutOrder = math.floor(os.clock() * 1000),
	}, Notify.Holder)
	Core.corner(b, 8)
	local gone = false
	local function dismiss()
		if gone then return end
		gone = true
		Notify.Count = math.max(0, Notify.Count - 1)
		b:Destroy()
	end
	b.Activated:Connect(dismiss)
	task.delay(dur or 4, dismiss)
end

local S = select(1, ...) or _G.__OSAGE
local Core = S.Core
local T = S.Theme
local UIS = game:GetService("UserInputService")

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
		if base then f.Size = UDim2.new(1, 0, 0, rowH(base)) end
	end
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
			BackgroundTransparency = 0.28, ZIndex = 15, LayoutOrder = #Elements.All + 1,
		}, container)
		Core.corner(f, 9)
		Core.stroke(f, 0.8)
		f:SetAttribute("SearchName", name)
		f:SetAttribute("BaseH", baseH)
		trackAll(f)
		return f
	end

	local function titleIn(f, text, right)
		return Core.mk("TextLabel", {
			Size = UDim2.new(1, -(right or 16), 0, 22), Position = UDim2.new(0, 10, 0, 3),
			BackgroundTransparency = 1, Text = text, TextColor3 = T.Text,
			Font = Enum.Font.BuilderSansBold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 16,
		}, f)
	end

	local function descIn(f, text, y)
		if not text then return end
		Core.mk("TextLabel", {
			Size = UDim2.new(1, -20, 0, 16), Position = UDim2.new(0, 10, 0, y),
			BackgroundTransparency = 1, Text = text, TextColor3 = T.Sub,
			Font = Enum.Font.BuilderSans, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 16,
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
		return (opt and opt.Desc) and 18 or 0
	end

	local function depend(f, opt)
		if not (opt and opt.Depend and opt.Depend.Flag) then return end
		local flag, want = opt.Depend.Flag, opt.Depend.Value
		local function check()
			f.Visible = (S.Store.Get(flag, nil) == want)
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
				task.delay(0.5, function()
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
							task.delay(2, function() if tip then tip.Visible = false end end)
						end
					end
				end)
			end
		end)
		f.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.Touch then pressing = false end
		end)
	end

	function api.Label(text, opt)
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

	function api.Paragraph(text, opt)
		opt = norm(opt or {})
		if type(text) == "table" then
			text = tostring(text.Title or "") .. (text.Content and ("\n" .. tostring(text.Content)) or "")
		end
		local lines = math.max(1, math.ceil(#tostring(text) / 34))
		local f = card(text, 16 + lines * 16)
		local l = titleIn(f, text)
		l.Font = Enum.Font.BuilderSans
		l.TextSize = 12
		l.TextColor3 = T.Sub
		l.Size = UDim2.new(1, -16, 1, -6)
		l.Position = UDim2.new(0, 8, 0, 3)
		l.TextWrapped = true
		l.TextYAlignment = Enum.TextYAlignment.Top
		depend(f, opt)
		tooltip(f, opt)
		return f
	end

	function api.Section(text, opt)
		opt = norm(opt or {})
		local f = Core.mk("Frame", {
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = T.Panel, BackgroundTransparency = 0.3, ZIndex = 15,
			LayoutOrder = #Elements.All + 1,
		}, container)
		Core.corner(f, 9)
		Core.stroke(f, 0.7)
		f:SetAttribute("SearchName", text)
		trackAll(f)
		local head = Core.mk("TextLabel", {
			Size = UDim2.new(1, -16, 0, 26), Position = UDim2.new(0, 8, 0, 2),
			BackgroundTransparency = 1, Text = text, TextColor3 = T.Text,
			Font = Enum.Font.BuilderSansBold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 16,
		}, f)
		local bar = Core.mk("Frame", {
			Position = UDim2.new(0, 0, 0, 6), Size = UDim2.new(0, 3, 0, 14),
			BackgroundColor3 = T.PanelDark, ZIndex = 16,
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

	function api.Button(text, cb)
		local opt = nil
		if type(cb) == "table" then
			opt = cb
			cb = opt.Callback
		end
		local f = card(text, 44 + (opt and extraH(opt) or 0))
		local b = Core.mk("TextButton", {
			Size = UDim2.new(1, 0, 0, 44), BackgroundTransparency = 1, Text = text,
			TextColor3 = T.Text, Font = Enum.Font.BuilderSansBold, TextSize = 14, ZIndex = 16,
		}, f)
		if opt then
			descIn(f, opt.Desc, 26)
			depend(f, opt)
			tooltip(f, opt)
		end
		if opt and opt.DoubleClick then
			local armed = false
			b.Activated:Connect(function()
				if not armed then
					armed = true
					b.Text = "もう一度押すと実行"
					task.delay(1.2, function()
						armed = false
						if b.Parent then b.Text = text end
					end)
				else
					armed = false
					b.Text = text
					if cb then pcall(cb) end
				end
			end)
		else
			b.Activated:Connect(function() if cb then pcall(cb) end end)
		end
		return f
	end

	function api.Code(text, opt)
		opt = norm(opt or {})
		local f = card(text, 44 + extraH(opt))
		descIn(f, opt.Desc, 26)
		local l = titleIn(f, text, 90)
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
			if setter then
				pcall(setter, text)
				S.Notify.Push("コピーした")
			else
				S.Notify.Push("この環境ではコピー不可")
			end
		end)
		return f
	end

	function api.Toggle(text, opt)
		opt = norm(opt or {})
		local state = S.Store.Get(opt.Flag, opt.Default and true or false)
		local f = card(text, 48 + extraH(opt))
		titleIn(f, text, 70)
		descIn(f, opt.Desc, 26)
		local sw = Core.mk("TextButton", {
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 11),
			Size = UDim2.new(0, 48, 0, 26), Text = "", AutoButtonColor = false, ZIndex = 16,
		}, f)
		Core.corner(sw, 13)
		local knob = Core.mk("Frame", {
			AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.new(0, 22, 0, 22),
			BackgroundColor3 = T.Panel, ZIndex = 17,
		}, sw)
		Core.corner(knob, 11)
		local mark = Core.mk("TextLabel", {
			Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "",
			TextColor3 = T.Text, Font = Enum.Font.BuilderSansBold, TextSize = 13, ZIndex = 18,
		}, knob)
		local function render()
			sw.BackgroundColor3 = state and T.PanelDark or T.Off
			knob.Position = state and UDim2.new(1, -24, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)
			mark.Text = state and "✓" or ""
		end
		sw.Activated:Connect(function()
			state = not state
			render()
			S.Store.Set(opt.Flag, state)
			if opt.Callback then pcall(opt.Callback, state) end
		end)
		render()
		if opt.Flag then
			regRef(f, function()
				state = S.Store.Get(opt.Flag, state)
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
			if opt.Callback and not silent then pcall(opt.Callback, state) end
		end
		function obj.Get() return state end
		return obj
	end

	function api.Slider(text, opt)
		opt = norm(opt or {})
		local minV, maxV = opt.Min or 0, opt.Max or 100
		local step = opt.Step or (opt.Decimals and opt.Decimals > 0 and (10 ^ -opt.Decimals) or 1)
		local value = math.clamp(S.Store.Get(opt.Flag, opt.Default or minV), minV, maxV)
		local f = card(text, 60 + extraH(opt))
		titleIn(f, text, 90)
		descIn(f, opt.Desc, 24)
		local lab = Core.mk("TextLabel", {
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -86, 0, 3),
			Size = UDim2.new(0, 40, 0, 22), BackgroundTransparency = 1, TextColor3 = T.Text,
			Font = Enum.Font.BuilderSansBold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 16,
		}, f)
		local track = Core.mk("Frame", {
			AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 10, 1, -12),
			Size = UDim2.new(1, -20, 0, 12), BackgroundColor3 = T.Track, Active = true, ZIndex = 16,
		}, f)
		Core.corner(track, 6)
		local fill = Core.mk("Frame", { BackgroundColor3 = T.PanelDark, ZIndex = 17 }, track)
		Core.corner(fill, 6)
		local function stepBtn(txt, off)
			local b = Core.mk("TextButton", {
				AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, off, 0, 3), Size = UDim2.new(0, 24, 0, 20),
				BackgroundColor3 = T.PanelDark, Text = txt, TextColor3 = T.TextOnDark,
				Font = Enum.Font.BuilderSansBold, TextSize = 13, ZIndex = 17,
			}, f)
			Core.corner(b, 6)
			return b
		end
		local minus = stepBtn("-", -52)
		local plus = stepBtn("+", -24)
		local dec = opt.Decimals or 0
		local function render()
			local p = (value - minV) / math.max(0.000001, maxV - minV)
			fill.Size = UDim2.new(p, 0, 1, 0)
			if dec > 0 then
				lab.Text = string.format("%." .. dec .. "f", value) .. (opt.Suffix or "")
			else
				lab.Text = tostring(value) .. (opt.Suffix or "")
			end
		end
		local function commit(silent)
			S.Store.Set(opt.Flag, value)
			if opt.Callback and not silent then pcall(opt.Callback, value) end
		end
		local function setFromX(x)
			local p = math.clamp((x - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)
			local nv = math.floor((minV + (maxV - minV) * p) / step + 0.5) * step
			if dec > 0 then nv = math.floor(nv * (10 ^ dec) + 0.5) / (10 ^ dec) end
			nv = math.clamp(nv, minV, maxV)
			if nv ~= value then value = nv render() end
		end
		track.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				scrollPage.ScrollingEnabled = false
				S.Input.Start(input, function(i) setFromX(i.Position.X) end, function()
					scrollPage.ScrollingEnabled = true
					commit()
				end)
			end
		end)
		minus.Activated:Connect(function() value = math.clamp(value - step, minV, maxV) render() commit() end)
		plus.Activated:Connect(function() value = math.clamp(value + step, minV, maxV) render() commit() end)
		render()
		if opt.Flag then
			regRef(f, function()
				value = math.clamp(S.Store.Get(opt.Flag, value), minV, maxV)
				render()
			end)
		end
		depend(f, opt)
		tooltip(f, opt)
		local obj = { Frame = f }
		function obj.Set(v, silent)
			value = math.clamp(v, minV, maxV)
			if step and step > 0 then
				value = math.floor(value / step + 0.5) * step
			end
			local m = 10 ^ (opt.Decimals or 0)
			value = math.floor(value * m + 0.5) / m
			value = math.clamp(value, minV, maxV)
			render()
			commit(silent)
		end
		function obj.Get() return value end
		return obj
	end

	function api.Textbox(text, opt)
		opt = norm(opt or {})
		local f = card(text, 48 + extraH(opt))
		titleIn(f, text, 190)
		descIn(f, opt.Desc, 26)
		local box = Core.mk("TextBox", {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0),
			Size = UDim2.new(0, 170, 0, 32), BackgroundColor3 = T.Panel, BackgroundTransparency = 0.05,
			Text = tostring(S.Store.Get(opt.Flag, opt.Default or "")), PlaceholderText = opt.Placeholder or "",
			TextColor3 = T.Text, Font = Enum.Font.BuilderSans, TextSize = 13, ClearTextOnFocus = false, ZIndex = 16,
		}, f)
		Core.corner(box, 7)
		Core.stroke(box, 0.8)
		box.FocusLost:Connect(function(enter)
			if enter then
				if opt.Number then
					local n = tonumber(box.Text)
					if n == nil then
						box.Text = tostring(S.Store.Get(opt.Flag, opt.Default or 0))
						return
					end
					box.Text = tostring(n)
				end
				S.Store.Set(opt.Flag, box.Text)
				if opt.Callback then pcall(opt.Callback, box.Text) end
			end
		end)
		if opt.Flag then
			regRef(f, function()
				box.Text = tostring(S.Store.Get(opt.Flag, box.Text))
			end)
		end
		depend(f, opt)
		tooltip(f, opt)
		return f
	end

	function api.Progress(text, opt)
		opt = norm(opt or {})
		local value = math.clamp(opt.Default or 0, 0, 100)
		local f = card(text, 52 + extraH(opt))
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
			value = math.clamp(v, 0, 100)
			fill.Size = UDim2.new(value / 100, 0, 1, 0)
			lab.Text = tostring(math.floor(value + 0.5)) .. "%"
		end
		function obj.Get() return value end
		obj.Set(value)
		depend(f, opt)
		tooltip(f, opt)
		return obj
	end

	for _, part in pairs(S.ElementsParts or {}) do
		local t = part({ card = card, titleIn = titleIn, descIn = descIn, depend = depend, tooltip = tooltip, norm = norm, extraH = extraH, regRef = regRef, trackAll = trackAll, rowH = rowH, scrollPage = scrollPage })
		for k, v in pairs(t) do api[k] = v end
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

S.ElementsParts.Selects = function(ctx)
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
	local function dropShell(text, opt, baseH)
		local f = card(text, baseH)
		f.ClipsDescendants = true
		titleIn(f, text, 170)
		local btn = Core.mk("TextButton", {
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 8),
			Size = UDim2.new(0, 150, 0, 32), BackgroundColor3 = T.PanelDark, TextColor3 = T.TextOnDark,
			Font = Enum.Font.BuilderSansBold, TextSize = 12, ZIndex = 16,
		}, f)
		Core.corner(btn, 7)
		local list = Core.mk("Frame", {
			Position = UDim2.new(0, 8, 0, baseH - 2), Size = UDim2.new(1, -16, 0, 0),
			BackgroundTransparency = 1, Visible = false, ZIndex = 16,
		}, f)
		Core.mk("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, list)
		return f, btn, list
	end

	local function dropToggle(f, btn, list, rowsCell, baseH, render)
		local open = false
		btn.Activated:Connect(function()
			open = not open
			list.Visible = open
			list.Size = UDim2.new(1, -16, 0, rowsCell.n * 34)
			f.Size = UDim2.new(1, 0, 0, rowH(baseH) + (open and (rowsCell.n * 34 + 6) or 0))
			render(open)
		end)
		return function()
			open = false
			list.Visible = false
			f.Size = UDim2.new(1, 0, 0, rowH(baseH))
			render(false)
		end
	end

	function P.Dropdown(text, opt)
		opt = norm(opt or {})
		if opt.Multi then return P.MultiDropdown(text, opt) end
		local options = opt.Options or {}
		local value = S.Store.Get(opt.Flag, opt.Default or options[1] or "")
		local baseH = 48 + extraH(opt)
		local f, btn, list = dropShell(text, opt, baseH)
		descIn(f, opt.Desc, 26)
		local withSearch = #options > 6
		local rowsCell = { n = #options + (withSearch and 1 or 0) }
		local render
		local buildOpts = nil
		local close = dropToggle(f, btn, list, rowsCell, baseH, function(open)
			if open and buildOpts then buildOpts() end
			render(open)
		end)
		render = function(open) btn.Text = tostring(value) .. (open and "  ▲" or "  ▼") end
		local btns = {}
		local builtOpts = false
		buildOpts = function()
			if builtOpts then return end
			builtOpts = true
		for i, name in ipairs(options) do
			local ob = Core.mk("TextButton", {
				Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = T.Panel, BackgroundTransparency = 0.05,
				Text = name, TextColor3 = T.Text, Font = Enum.Font.BuilderSans, TextSize = 13, ZIndex = 17, LayoutOrder = i + 1,
			}, list)
			Core.corner(ob, 6)
			btns[i] = ob
			ob.Activated:Connect(function()
				value = name
				close()
				S.Store.Set(opt.Flag, value)
				if opt.Callback then pcall(opt.Callback, value) end
			end)
		end
		end
		if withSearch then
			local sb = Core.mk("TextBox", {
				Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = T.Panel, BackgroundTransparency = 0.05,
				Text = "", PlaceholderText = "検索", PlaceholderColor3 = T.Sub, TextColor3 = T.Text,
				Font = Enum.Font.BuilderSans, TextSize = 13, ClearTextOnFocus = false, ZIndex = 17, LayoutOrder = 0,
			}, list)
			Core.corner(sb, 6)
			sb:GetPropertyChangedSignal("Text"):Connect(function()
				local q = string.lower(sb.Text or "")
				for i, ob in ipairs(btns) do
					ob.Visible = (q == "") or (string.find(string.lower(options[i]), q, 1, true) ~= nil)
				end
			end)
		end
		render(false)
		if opt.Flag then
			regRef(f, function()
				value = S.Store.Get(opt.Flag, value)
				render(false)
			end)
		end
		depend(f, opt)
		tooltip(f, opt)
		local obj = { Frame = f }
		function obj.Get() return value end
		function obj.Set(v, silent)
			value = v
			render(false)
			S.Store.Set(opt.Flag, value)
			if opt.Callback and not silent then pcall(opt.Callback, value) end
		end
		function obj.SetOptions(newOpts)
			options = newOpts or {}
			rowsCell.n = #options + (withSearch and 1 or 0)
			for _, ob in ipairs(btns) do ob:Destroy() end
			btns = {}
			builtOpts = false
			local found = false
			for _, n in ipairs(options) do
				if n == value then found = true break end
			end
			if not found then
				value = options[1] or ""
				S.Store.Set(opt.Flag, value)
			end
			render(false)
		end
		return obj
	end

	function P.MultiDropdown(text, opt)
		opt = norm(opt or {})
		local options = opt.Options or {}
		local saved = S.Store.Get(opt.Flag, opt.Default or {})
		local chosen = {}
		for _, v in ipairs(saved) do chosen[v] = true end
		local baseH = 48 + extraH(opt)
		local f, btn, list = dropShell(text, opt, baseH)
		descIn(f, opt.Desc, 26)
		local function selectedList()
			local out = {}
			for _, name in ipairs(options) do
				if chosen[name] then table.insert(out, name) end
			end
			return out
		end
		local render
		local buildMRef = nil
		local rowsCell = { n = #options }
		local close = dropToggle(f, btn, list, rowsCell, baseH, function(open)
			if open and buildMRef then buildMRef() end
			render(open)
		end)
		render = function(open)
			local n = #selectedList()
			btn.Text = (n == 0 and "未選択" or (n .. "個選択")) .. (open and "  ▲" or "  ▼")
		end
		local painters = {}
		local obs = {}
		local builtM = false
		local buildM
		buildM = function()
			if builtM then return end
			builtM = true
		for _, name in ipairs(options) do
			local ob = Core.mk("TextButton", {
				Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = T.Panel, BackgroundTransparency = 0.05,
				TextColor3 = T.Text, Font = Enum.Font.BuilderSans, TextSize = 13, ZIndex = 17,
			}, list)
			Core.corner(ob, 6)
			local function paint() ob.Text = (chosen[name] and "✓ " or "　") .. name end
			painters[name] = paint
			obs[name] = ob
			paint()
			ob.Activated:Connect(function()
				chosen[name] = not chosen[name] or nil
				paint()
				render(true)
				local out = selectedList()
				S.Store.Set(opt.Flag, out)
				if opt.Callback then pcall(opt.Callback, out) end
			end)
		end
		end
		buildMRef = buildM
		render(false)
		if opt.Flag then
			regRef(f, function()
				local sv = S.Store.Get(opt.Flag, {})
				for k in pairs(chosen) do chosen[k] = nil end
				for _, v in ipairs(sv) do chosen[v] = true end
				for _, paint in pairs(painters) do paint() end
				render(false)
			end)
		end
		depend(f, opt)
		tooltip(f, opt)
		local obj = { Frame = f }
		function obj.Get() return selectedList() end
		function obj.Set(list, silent)
			for k in pairs(chosen) do chosen[k] = nil end
			for _, v in ipairs(list or {}) do chosen[v] = true end
			for _, paint in pairs(painters) do paint() end
			render(false)
			local out = selectedList()
			S.Store.Set(opt.Flag, out)
			if opt.Callback and not silent then pcall(opt.Callback, out) end
		end
		function obj.SetOptions(newOpts)
			options = newOpts or {}
			rowsCell.n = #options
			for _, ob in pairs(obs) do ob:Destroy() end
			obs = {}
			painters = {}
			builtM = false
			local valid = {}
			for _, n in ipairs(options) do valid[n] = true end
			for k in pairs(chosen) do
				if not valid[k] then chosen[k] = nil end
			end
			S.Store.Set(opt.Flag, selectedList())
			render(false)
		end
		return obj
	end

	return P
end

local S = select(1, ...) or _G.__OSAGE
local Core = S.Core
local T = S.Theme

S.ElementsParts = S.ElementsParts or {}
local Input = S.Input

S.ElementsParts.Pickers = function(ctx)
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
		local f = card(text, 48 + extraH(opt))
		titleIn(f, text, 170)
		descIn(f, opt.Desc, 26)
		local btn = Core.mk("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0),
			Size = UDim2.new(0, 150, 0, 32), BackgroundColor3 = T.PanelDark, TextColor3 = T.TextOnDark,
			Font = Enum.Font.BuilderSansBold, TextSize = 13, ZIndex = 16,
		}, f)
		Core.corner(btn, 7)
		local keyName = S.Store.Get(opt.Flag, opt.Default or "None")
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
			if opt.Callback then pcall(opt.Callback, v) end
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
				keyName = input.KeyCode.Name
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
		depend(f, opt)
		tooltip(f, opt)
		local obj = { Frame = f }
		function obj.GetState() return held end
		function obj.SetValue(key, m)
			if key then
				keyName = key.Name or tostring(key)
				S.Store.Set(opt.Flag, keyName)
			end
			if m then mode = m end
			render()
		end
		return obj
	end

	function P.ColorPicker(text, opt)
		opt = norm(opt or {})
		local saved = S.Store.Get(opt.Flag, nil)
		local col = opt.Default or Color3.fromRGB(20, 20, 20)
		if type(saved) == "table" and saved[1] then
			col = Color3.fromRGB(math.clamp(saved[1], 0, 255), math.clamp(saved[2] or 0, 0, 255), math.clamp(saved[3] or 0, 0, 255))
		end
		local baseH = 48 + extraH(opt)
		local f = card(text, baseH)
		descIn(f, opt.Desc, 26)
		f.ClipsDescendants = true
		titleIn(f, text, 70)
		local swatch = Core.mk("TextButton", {
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 9),
			Size = UDim2.new(0, 52, 0, 30), BackgroundColor3 = col, Text = "", ZIndex = 16,
		}, f)
		Core.corner(swatch, 7)
		Core.stroke(swatch, 0.5)
		local panel = Core.mk("Frame", {
			Position = UDim2.new(0, 8, 0, baseH), Size = UDim2.new(1, -16, 0, 250),
			BackgroundTransparency = 1, Visible = false, ZIndex = 16,
		}, f)
		local alpha = 1
		if type(saved) == "table" and saved[4] then alpha = math.clamp(saved[4] / 255, 0, 1) end
		local channels = { { "色相", "H" }, { "赤", "R" }, { "緑", "G" }, { "青", "B" }, { "透明", "A" } }
		local fills = {}
		local hexBox = nil
		local hexEditing = false
		local function commit(silent)
			S.Store.Set(opt.Flag, { math.floor(col.R * 255 + 0.5), math.floor(col.G * 255 + 0.5), math.floor(col.B * 255 + 0.5), math.floor(alpha * 255 + 0.5) })
			if opt.Callback and not silent then pcall(opt.Callback, col, alpha) end
		end
		local function paint()
			swatch.BackgroundColor3 = col
			swatch.BackgroundTransparency = 1 - alpha
			local hueNow = col:ToHSV()
			local vals = { hueNow, col.R, col.G, col.B, alpha }
			for i, fl in ipairs(fills) do
				fl.Size = UDim2.new(vals[i], 0, 1, 0)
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
				local track = Core.mk("Frame", {
					Position = UDim2.new(0, 32, 0, (i - 1) * 36 + 6), Size = UDim2.new(1, -34, 0, 12),
					BackgroundColor3 = T.Track, Active = true, ZIndex = 16,
				}, panel)
				Core.corner(track, 6)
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
				local fill = Core.mk("Frame", { BackgroundColor3 = T.PanelDark, ZIndex = 17 }, track)
				Core.corner(fill, 6)
				fills[i] = fill
				track.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
						scrollPage.ScrollingEnabled = false
						S.Input.Start(input, function(inp)
							local p = math.clamp((inp.Position.X - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)
							if i == 5 then
								alpha = p
							elseif i == 1 then
								local _, sv, vv = col:ToHSV()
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
				if enter then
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
			f.Size = UDim2.new(1, 0, 0, rowH(baseH) + (open and 254 or 0))
		end)
		paint()
		if opt.Flag then
			regRef(f, function()
				local sv = S.Store.Get(opt.Flag, nil)
				if type(sv) == "table" and sv[1] then
					col = Color3.fromRGB(sv[1], sv[2] or 0, sv[3] or 0)
					if sv[4] then alpha = math.clamp(sv[4] / 255, 0, 1) end
					paint()
				end
			end)
		end
		depend(f, opt)
		tooltip(f, opt)
		local obj = { Frame = f }
		function obj.Set(c, silent)
			col = c
			paint()
			commit(silent)
		end
		function obj.Get() return col end
		return obj
	end

	return P
end

local S = select(1, ...) or _G.__OSAGE
local Core = S.Core
local T = S.Theme
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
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
	local old = parent:FindFirstChild("OSAGE UI")
	if old then old:Destroy() end

	local gui = Core.mk("ScreenGui", { Name = "OSAGE UI", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 50 }, parent)
	local cam = workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(1024, 768)
	local compact, _ = S.Input.Get()
	local winW = compact and (vp.X - 16) or math.min(480, vp.X - 24)
	local winH = compact and (vp.Y - 200) or math.min(350, vp.Y - 90)
	winW = math.max(320, winW)
	winH = math.max(300, winH)

	local top = Core.mk("Frame", {
		AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8),
		Size = UDim2.new(0, math.min(400, winW), 0, 30), BackgroundColor3 = T.PanelDark,
		BackgroundTransparency = 0.3, ZIndex = 30,
	}, gui)
	Core.corner(top, 14)
	local topText = Core.mk("TextLabel", {
		Size = UDim2.new(1, -40, 1, 0), Position = UDim2.new(0, 10, 0, 0), BackgroundTransparency = 1,
		TextColor3 = T.TextOnDark, Font = Enum.Font.BuilderSans, TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 31, Text = "...",
	}, top)

	local win = Core.mk("Frame", {
		AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 48),
		Size = UDim2.new(0, winW, 0, winH), BackgroundColor3 = T.Bg, ClipsDescendants = true, ZIndex = 10,
	}, gui)
	Core.corner(win, 18)
	Core.stroke(win, 0.4)
	local winScale = Core.mk("UIScale", { Scale = 1 }, win)

	local bgImg = Core.mk("ImageLabel", {
		Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Image = Core.bgSourceFor(opts.BackgroundAssetId, opts.BackgroundFile),
		ScaleType = Enum.ScaleType.Crop, ImageTransparency = 0.08, ZIndex = 11,
	}, win)
	Core.corner(bgImg, 18)
	local veil = Core.mk("Frame", {
		Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(235, 235, 235),
		BackgroundTransparency = 0.85, ZIndex = 12,
	}, win)
	Core.corner(veil, 18)
	Window.Bg = { Img = bgImg, Veil = veil }

	local header = Core.mk("Frame", {
		Size = UDim2.new(1, 0, 0, 46), BackgroundColor3 = T.Panel, BackgroundTransparency = 0.3, ZIndex = 13,
	}, win)
	local titleLbl = Core.mk("TextLabel", {
		Position = UDim2.new(0, 14, 0, 2), Size = UDim2.new(0, 180, 0, 22), BackgroundTransparency = 1,
		Text = cfg.Title, TextColor3 = T.Text, Font = Enum.Font.BuilderSansBold, TextSize = 16,
		TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 14,
	}, header)
	local subLbl = Core.mk("TextLabel", {
		Position = UDim2.new(0, 14, 0, 24), Size = UDim2.new(0, 180, 0, 16), BackgroundTransparency = 1,
		Text = cfg.Subtitle, TextColor3 = T.Sub, Font = Enum.Font.BuilderSans, TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 14,
	}, header)

	local search = Core.mk("TextBox", {
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -86, 0.5, 0),
		Size = UDim2.new(0, 150, 0, 28), BackgroundColor3 = T.Panel, BackgroundTransparency = 0.25,
		Text = "", PlaceholderText = "検索", PlaceholderColor3 = T.Sub, TextColor3 = T.Text,
		Font = Enum.Font.BuilderSans, TextSize = 13, ClearTextOnFocus = false, ZIndex = 14,
	}, header)
	Core.corner(search, 8)
	Core.stroke(search, 0.85)

	local function headBtn(txt, off, color)
		local b = Core.mk("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, off, 0.5, 0),
			Size = UDim2.new(0, 28, 0, 28), BackgroundColor3 = T.Panel, BackgroundTransparency = 0.25,
			Text = txt, TextColor3 = color, Font = Enum.Font.BuilderSansBold, TextSize = 15, ZIndex = 14,
		}, header)
		Core.corner(b, 8)
		return b
	end
	local minBtn = headBtn("-", -42, T.Text)
	local closeBtn = headBtn("X", -8, Color3.fromRGB(170, 30, 30))

	local strip = Core.mk("Frame", {
		Position = UDim2.new(0, 0, 0, 46), Size = UDim2.new(1, 0, 0, 38),
		BackgroundColor3 = T.PanelDark, BackgroundTransparency = 0.35, ZIndex = 13, Visible = false,
	}, win)
	local sidebar = Core.mk("Frame", {
		Position = UDim2.new(0, 0, 0, 46), Size = UDim2.new(0, 128, 1, -46),
		BackgroundColor3 = T.PanelDark, BackgroundTransparency = 0.35, ZIndex = 13,
	}, win)
	Core.mk("TextLabel", {
		AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 10, 1, -8),
		Size = UDim2.new(1, -20, 0, 20), BackgroundTransparency = 1, Text = cfg.Footer,
		TextColor3 = T.SubOnDark, Font = Enum.Font.BuilderSans, TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 14,
	}, sidebar)

	local tabHolder = Core.mk("ScrollingFrame", {
		BackgroundTransparency = 1, ZIndex = 14, BorderSizePixel = 0, ScrollBarThickness = 0,
		CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, sidebar)
	local tabLayout = Core.mk("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, tabHolder)

	local pageHolder = Core.mk("Frame", { BackgroundTransparency = 1, ZIndex = 13 }, win)

	local floatBtn = Core.mk("ImageButton", {
		Position = UDim2.new(0, 12, 0, 46), Size = UDim2.new(0, 48, 0, 48),
		BackgroundColor3 = T.PanelDark, BackgroundTransparency = 0.1,
		Image = Core.bgSource(), ScaleType = Enum.ScaleType.Crop, Visible = false, ZIndex = 40,
	}, gui)
	Core.corner(floatBtn, 24)
	Core.stroke(floatBtn, 0.35)

	local alive = true
	gui.Destroying:Connect(function() alive = false end)

	local isOpen = true
	local function setOpen(open)
		if isOpen == open then return end
		isOpen = open
		win.Visible = open
		top.Visible = open
		floatBtn.Visible = not open
		if open then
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
				floatBtn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
			end, function()
				if not moved then setOpen(true) end
			end)
		end
	end)
	closeBtn.Activated:Connect(function() gui:Destroy() end)

	local function dragify(handle)
		handle.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				local targets = { win, top }
				local starts = {}
				for i, t in ipairs(targets) do starts[i] = t.Position end
				local startIn = input.Position
				S.Input.Start(input, function(i)
					local d = i.Position - startIn
					for j, t in ipairs(targets) do
						local sp = starts[j]
						t.Position = UDim2.new(sp.X.Scale, sp.X.Offset + d.X, sp.Y.Scale, sp.Y.Offset + d.Y)
					end
				end, nil)
			end
		end)
	end
	dragify(header)
	dragify(titleLbl)
	dragify(subLbl)
	dragify(top)

	local tabs = {}
	local lib = { Tabs = tabs, Gui = gui, Scale = winScale }

	local function relayout()
		local isCompact = S.Input.Compact
		if isCompact then
			sidebar.Visible = false
			strip.Visible = true
			tabHolder.Parent = strip
			tabHolder.Position = UDim2.new(0, 6, 0, 4)
			tabHolder.Size = UDim2.new(1, -12, 1, -8)
			tabLayout.FillDirection = Enum.FillDirection.Horizontal
			tabHolder.AutomaticCanvasSize = Enum.AutomaticSize.X
			pageHolder.Position = UDim2.new(0, 0, 0, 84)
			pageHolder.Size = UDim2.new(1, 0, 1, -84)
		else
			sidebar.Visible = true
			strip.Visible = false
			tabHolder.Parent = sidebar
			tabHolder.Position = UDim2.new(0, 8, 0, 10)
			tabHolder.Size = UDim2.new(1, -16, 1, -44)
			tabLayout.FillDirection = Enum.FillDirection.Vertical
			tabHolder.AutomaticCanvasSize = Enum.AutomaticSize.Y
			pageHolder.Position = UDim2.new(0, 128, 0, 46)
			pageHolder.Size = UDim2.new(1, -128, 1, -46)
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

	function lib.Tab(a, b, c)
		local name, icon
		if type(a) == "table" then
			name, icon = b, c
		else
			name, icon = a, b
		end
		local idx = #tabs + 1
		local btn = Core.mk("TextButton", {
			BackgroundColor3 = T.Panel, BackgroundTransparency = 0.25, AutoButtonColor = true, Text = name,
			Font = Enum.Font.BuilderSansBold, TextSize = 13, LayoutOrder = idx, ZIndex = 15,
		}, tabHolder)
		Core.corner(btn, 8)
		if icon then
			Core.mk("ImageLabel", {
				Size = UDim2.new(0, 18, 0, 18), Position = UDim2.new(0, 8, 0.5, -9),
				BackgroundTransparency = 1, Image = tostring(icon), ZIndex = 16,
			}, btn)
		end
		local page = Core.mk("ScrollingFrame", {
			Size = UDim2.new(1, -14, 1, -14), Position = UDim2.new(0, 7, 0, 7),
			BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
			ScrollBarImageColor3 = T.Line, CanvasSize = UDim2.new(0, 0, 0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = idx == 1, ZIndex = 14,
		}, pageHolder)
		Core.mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, page)
		Core.mk("UIPadding", { PaddingTop = UDim.new(0, 2), PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 4) }, page)
		local tab = { Button = btn, Page = page, Name = name }
		tabs[idx] = tab
		tab.Select = nil
		local function select()
			for _, t in ipairs(tabs) do
				t.Page.Visible = false
				t.Button.BackgroundTransparency = 0.55
				t.Button.TextColor3 = T.TextOnDark
			end
			page.Visible = true
			btn.BackgroundTransparency = 0.25
			btn.TextColor3 = T.Text
		end
		tab.Select = select
		btn.Activated:Connect(select)
		if idx == 1 then select() end
		relayout()
		return S.Elements.New(page)
	end

	local applySearch
	local searchToken = 0
	search:GetPropertyChangedSignal("Text"):Connect(function()
		searchToken += 1
		local my = searchToken
		task.delay(0.15, function()
			if my ~= searchToken or not search.Parent then return end
			if applySearch then applySearch() end
		end)
	end)

	applySearch = function()
		local q = string.lower(search.Text or "")
		for _, e in ipairs(S.Elements.All) do
			if q == "" then
				e.Visible = true
			else
				e.Visible = string.find(string.lower(e:GetAttribute("SearchName") or ""), q, 1, true) ~= nil
			end
		end
		if q ~= "" then
			for _, e in ipairs(S.Elements.All) do
				if e.Visible then
					local par = e.Parent
					while par and par ~= pageHolder do
						if par:IsA("Frame") and par:GetAttribute("SearchName") then
							par.Visible = true
						end
						par = par.Parent
					end
				end
			end
		end
	end

	function lib.Prompt(a, b)
		local opts = (a == lib) and b or a
		opts = opts or {}
		local overlay = Core.mk("Frame", {
			Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 0.45, ZIndex = 80,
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
		for i, b in ipairs(opts.Buttons or { { Text = "閉じる" } }) do
			local btn = Core.mk("TextButton", {
				Size = UDim2.new(0, 96, 0, 36), BackgroundColor3 = T.PanelDark, Text = b.Text,
				TextColor3 = T.TextOnDark, Font = Enum.Font.BuilderSansBold, TextSize = 13,
				LayoutOrder = i, ZIndex = 83,
			}, holder)
			Core.corner(btn, 8)
			btn.Activated:Connect(function()
				close()
				if b.Callback then pcall(b.Callback) end
			end)
		end
		return close
	end

	local grip = Core.mk("Frame", {
		AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -4, 1, -4),
		Size = UDim2.new(0, 22, 0, 22), BackgroundColor3 = T.PanelDark, BackgroundTransparency = 0.35,
		Active = true, ZIndex = 20,
	}, win)
	Core.corner(grip, 6)
	grip.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			local startSize = win.Size
			local startIn = input.Position
			S.Input.Start(input, function(i)
				local d = i.Position - startIn
				local nw = math.clamp(startSize.X.Offset + d.X, 340, 980)
				local nh = math.clamp(startSize.Y.Offset + d.Y, 300, 760)
				win.Size = UDim2.new(0, nw, 0, nh)
			end, nil)
		end
	end)

	function lib.SetTheme(a, b)
		local name = (a == lib) and b or a
		if S.Theme.Swap(gui, name) then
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
			bg.Img.ImageTransparency = 0.08
			bg.Veil.BackgroundTransparency = 0.85
		end
	end

	function lib.Toggle()
		setOpen(not isOpen)
	end

	function lib.Destroy()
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

	if opts.ToggleKey then
		local UIS = game:GetService("UserInputService")
		UIS.InputBegan:Connect(function(input, gpe)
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
	end
	local savedScale = S.Store.Get("__osage_scale", nil)
	if savedScale then winScale.Scale = math.clamp(savedScale, 0.5, 2) end
	if opts.Scale then winScale.Scale = math.clamp(opts.Scale, 0.5, 2) end

	local offRelayout = S.Input.OnChange(function() relayout() end)
	gui.Destroying:Connect(function()
		offRelayout()
		if S.Windows then
			for i, w in ipairs(S.Windows) do
				if w == lib then table.remove(S.Windows, i) break end
			end
		end
	end)
	relayout()

	S.Notify.Init(gui)

	task.spawn(function()
		local frames, acc, fps = 0, 0, 0
		local conn = RunService.RenderStepped:Connect(function(dt)
			frames += 1
			acc += dt
			if acc >= 0.5 then fps = math.floor(frames / acc + 0.5) frames, acc = 0, 0 end
		end)
		while alive and gui.Parent do
			local ping = 0
			pcall(function()
				local item = Stats.Network.ServerStatsItem:FindFirstChild("Data Ping")
				if item then ping = math.floor(item:GetValue()) end
			end)
			if ping == 0 then pcall(function() ping = math.floor(LP:GetNetworkPing() * 1000) end) end
			topText.Text = string.format("%s  |  %d fps  |  %d ms  |  %s  |  %s", cfg.Title, fps, ping, os.date("%H:%M"), LP.Name)
			task.wait(0.5)
		end
		conn:Disconnect()
	end)

	lib._bg = Window.Bg
	Window.Current = lib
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
		bg.Img.ImageTransparency = 0.5
		bg.Veil.BackgroundTransparency = 0.92
	else
		bg.Img.Visible = true
		bg.Img.ImageTransparency = 0.08
		bg.Veil.BackgroundTransparency = 0.85
	end
end

local S = select(1, ...) or _G.__OSAGE

S.Store.LoadRemembered()

local Lib = {}
Lib.Version = "1.0"
S.Lib = Lib

function Lib.CreateWindow(a, b)
	local opts = (a == Lib) and b or a
	return S.Window.Create(opts)
end

function Lib.Notify(a, b, c)
	if a == Lib then
		S.Notify.Push(b, c)
	else
		S.Notify.Push(a, b)
	end
end

function Lib.SetTheme(a, b)
	local name = (a == Lib) and b or a
	local ok = false
	for _, w in ipairs(S.Windows or {}) do
		if w.SetTheme and w.SetTheme(name) then ok = true end
	end
	return ok
end

function Lib.SetProfile(a, b)
	local name = (a == Lib) and b or a
	S.Store.SetProfile(name)
end

function Lib.Unload()
	for _, w in ipairs(S.Windows or {}) do
		pcall(function() w.Gui:Destroy() end)
	end
	S.Windows = {}
	if getgenv then pcall(function() getgenv()["OSAGE UI"] = nil end) end
	pcall(function() _G["OSAGE UI"] = nil end)
end

if getgenv then pcall(function() getgenv()["OSAGE UI"] = Lib end) end
pcall(function() _G["OSAGE UI"] = Lib end)
return Lib

end)({})
return Lib
