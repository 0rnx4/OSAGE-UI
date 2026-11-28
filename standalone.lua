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

local Theme = { Radius = 10, RowWide = 44, RowCompact = 52, Current = "モノクロ", Palettes = Palettes }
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

function Core.bgSourceFor(assetId, file)
	if assetId and assetId ~= "" then
		return "rbxassetid://" .. assetId
	end
	local target = file or S.Settings.BackgroundFile
	for _, getter in ipairs({ getcustomasset, getsynasset, getasset }) do
		if getter then
			local ok, res = pcall(getter, target)
			if ok and type(res) == "string" and res ~= "" then
				return res
			end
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
			BackgroundTransparency = 0.12, ZIndex = 15, LayoutOrder = #Elements.All + 1,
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
	local winW = compact and (vp.X - 16) or math.min(620, vp.X - 24)
	local winH = compact and (vp.Y - 120) or math.min(440, vp.Y - 90)
	winW = math.max(320, winW)
	winH = math.max(300, winH)

	local top = Core.mk("Frame", {
		AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8),
		Size = UDim2.new(0, math.min(430, winW), 0, 30), BackgroundColor3 = T.PanelDark,
		BackgroundTransparency = 0.1, ZIndex = 30,
	}, gui)
	Core.corner(top, 9)
	local topText = Core.mk("TextLabel", {
		Size = UDim2.new(1, -40, 1, 0), Position = UDim2.new(0, 10, 0, 0), BackgroundTransparency = 1,
		TextColor3 = T.TextOnDark, Font = Enum.Font.BuilderSans, TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 31, Text = "...",
	}, top)

	local win = Core.mk("Frame", {
		AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 48),
		Size = UDim2.new(0, winW, 0, winH), BackgroundColor3 = T.Bg, ClipsDescendants = true, ZIndex = 10,
	}, gui)
	Core.corner(win, 12)
	Core.stroke(win, 0.4)
	local winScale = Core.mk("UIScale", { Scale = 1 }, win)

	local bgImg = Core.mk("ImageLabel", {
		Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Image = Core.bgSourceFor(opts.BackgroundAssetId, opts.BackgroundFile),
		ScaleType = Enum.ScaleType.Crop, ImageTransparency = 0.08, ZIndex = 11,
	}, win)
	Core.corner(bgImg, 12)
	local veil = Core.mk("Frame", {
		Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(235, 235, 235),
		BackgroundTransparency = 0.6, ZIndex = 12,
	}, win)
	Core.corner(veil, 12)
	Window.Bg = { Img = bgImg, Veil = veil }

	local header = Core.mk("Frame", {
		Size = UDim2.new(1, 0, 0, 52), BackgroundColor3 = T.Panel, BackgroundTransparency = 0.12, ZIndex = 13,
	}, win)
	Core.mk("TextLabel", {
		Position = UDim2.new(0, 14, 0, 4), Size = UDim2.new(0, 180, 0, 24), BackgroundTransparency = 1,
		Text = cfg.Title, TextColor3 = T.Text, Font = Enum.Font.BuilderSansBold, TextSize = 16,
		TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 14,
	}, header)
	Core.mk("TextLabel", {
		Position = UDim2.new(0, 14, 0, 27), Size = UDim2.new(0, 180, 0, 18), BackgroundTransparency = 1,
		Text = cfg.Subtitle, TextColor3 = T.Sub, Font = Enum.Font.BuilderSans, TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 14,
	}, header)

	local search = Core.mk("TextBox", {
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -86, 0.5, 0),
		Size = UDim2.new(0, 160, 0, 32), BackgroundColor3 = T.Panel, BackgroundTransparency = 0.05,
		Text = "", PlaceholderText = "検索", PlaceholderColor3 = T.Sub, TextColor3 = T.Text,
		Font = Enum.Font.BuilderSans, TextSize = 13, ClearTextOnFocus = false, ZIndex = 14,
	}, header)
	Core.corner(search, 8)
	Core.stroke(search, 0.85)

	local function headBtn(txt, off, color)
		local b = Core.mk("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, off, 0.5, 0),
			Size = UDim2.new(0, 32, 0, 32), BackgroundColor3 = T.Panel, BackgroundTransparency = 0.05,
			Text = txt, TextColor3 = color, Font = Enum.Font.BuilderSansBold, TextSize = 15, ZIndex = 14,
		}, header)
		Core.corner(b, 8)
		return b
	end
	local minBtn = headBtn("-", -44, T.Text)
	local closeBtn = headBtn("X", -8, Color3.fromRGB(170, 30, 30))

	local strip = Core.mk("Frame", {
		Position = UDim2.new(0, 0, 0, 52), Size = UDim2.new(1, 0, 0, 46),
		BackgroundColor3 = T.PanelDark, BackgroundTransparency = 0.2, ZIndex = 13, Visible = false,
	}, win)
	local sidebar = Core.mk("Frame", {
		Position = UDim2.new(0, 0, 0, 52), Size = UDim2.new(0, 168, 1, -52),
		BackgroundColor3 = T.PanelDark, BackgroundTransparency = 0.18, ZIndex = 13,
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
	local tabLayout = Core.mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, tabHolder)

	local pageHolder = Core.mk("Frame", { BackgroundTransparency = 1, ZIndex = 13 }, win)

	local floatBtn = Core.mk("TextButton", {
		Position = UDim2.new(0, 12, 0, 52), Size = UDim2.new(0, 56, 0, 56),
		BackgroundColor3 = T.PanelDark, BackgroundTransparency = 0.05, Text = cfg.Title,
		TextColor3 = T.TextOnDark, Font = Enum.Font.BuilderSansBold, TextSize = 9, Visible = false, ZIndex = 40,
	}, gui)
	Core.corner(floatBtn, 28)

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
	floatBtn.Activated:Connect(function() setOpen(true) end)
	closeBtn.Activated:Connect(function() gui:Destroy() end)

	local function dragify(handle, target)
		handle.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				local startPos = target.Position
				local startIn = input.Position
				S.Input.Start(input, function(i)
					local d = i.Position - startIn
					target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
				end, nil)
			end
		end)
	end
	dragify(header, win)
	dragify(top, top)

	local tabs = {}
	local lib = { Tabs = tabs, Gui = gui, Scale = winScale }

	local function relayout()
		local isCompact = S.Input.Compact
		if isCompact then
			sidebar.Visible = false
			strip.Visible = true
			tabHolder.Parent = strip
			tabHolder.Position = UDim2.new(0, 8, 0, 6)
			tabHolder.Size = UDim2.new(1, -16, 1, -12)
			tabLayout.FillDirection = Enum.FillDirection.Horizontal
			tabHolder.AutomaticCanvasSize = Enum.AutomaticSize.X
			pageHolder.Position = UDim2.new(0, 0, 0, 98)
			pageHolder.Size = UDim2.new(1, 0, 1, -98)
		else
			sidebar.Visible = true
			strip.Visible = false
			tabHolder.Parent = sidebar
			tabHolder.Position = UDim2.new(0, 8, 0, 10)
			tabHolder.Size = UDim2.new(1, -16, 1, -48)
			tabLayout.FillDirection = Enum.FillDirection.Vertical
			tabHolder.AutomaticCanvasSize = Enum.AutomaticSize.Y
			pageHolder.Position = UDim2.new(0, 168, 0, 52)
			pageHolder.Size = UDim2.new(1, -168, 1, -52)
		end
		for _, t in ipairs(tabs) do
			if isCompact then
				t.Button.Size = UDim2.new(0, 104, 1, 0)
			else
				t.Button.Size = UDim2.new(1, 0, 0, 38)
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
			BackgroundColor3 = T.Panel, AutoButtonColor = true, Text = name,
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
		Core.mk("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, page)
		Core.mk("UIPadding", { PaddingTop = UDim.new(0, 2), PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 4) }, page)
		local tab = { Button = btn, Page = page, Name = name }
		tabs[idx] = tab
		tab.Select = nil
		local function select()
			for _, t in ipairs(tabs) do
				t.Page.Visible = false
				t.Button.BackgroundTransparency = 0.45
				t.Button.TextColor3 = T.TextOnDark
			end
			page.Visible = true
			btn.BackgroundTransparency = 0.05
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
			bg.Veil.BackgroundTransparency = 0.75
		else
			bg.Img.Visible = true
			bg.Img.ImageTransparency = 0.08
			bg.Veil.BackgroundTransparency = 0.6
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
		bg.Veil.BackgroundTransparency = 0.75
	else
		bg.Img.Visible = true
		bg.Img.ImageTransparency = 0.08
		bg.Veil.BackgroundTransparency = 0.6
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
