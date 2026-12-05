local S = select(1, ...) or _G.__OSAGE
local Core = S.Core
local T = S.Theme

S.ElementsParts = S.ElementsParts or {}

S.ElementsParts.Extras = function(ctx)
	local card = ctx.card
	local announce = ctx.announce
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

	local function fmtOptE(v)
		if type(v) ~= "number" then return tostring(v) end
		if v == math.floor(v) then return string.format("%.0f", v) end
		if v ~= 0 and v < 1 and v > -1 then
			local t = string.format("%.10f", v)
			t = string.gsub(t, "0+$", "")
			t = string.gsub(t, "%.$", "")
			if t ~= "" and t ~= "-0" and t ~= "0" then return t end
		end
		return tostring(v)
	end

	local function cleanOptions(opt)
		local out = {}
		local seen = {}
		if type(opt.Options) == "table" then
			for _, v in ipairs(opt.Options) do
				if type(v) == "string" or (type(v) == "number" and v == v and v ~= math.huge and v ~= -math.huge) then
					local t = fmtOptE(v)
					if not seen[t] then seen[t] = true table.insert(out, t) end
				end
			end
		end
		return out
	end

	local function pickVal(options, v)
		if type(v) == "number" then v = fmtOptE(v) end
		if type(v) ~= "string" then return nil end
		for _, name in ipairs(options) do if name == v then return v end end
		return nil
	end

	function P.Divider(text, opt)
		opt = norm(opt or {})
		local f = Core.mk("Frame", {
			Size = UDim2.new(1, 0, 0, 12), BackgroundTransparency = 1, ZIndex = 15,
			LayoutOrder = Core.nextOrder(),
		}, container)
		f:SetAttribute("SearchName", text or "")
		trackAll(f)
		announce(f)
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
		announce(f)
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
		announce(f)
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
		if #options == 0 then options = { "A", "B" } end
		local function read()
			local sv = S.Store.Get(opt.Flag, opt.Default)
			return pickVal(options, sv) or pickVal(options, opt.Default) or options[1]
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
			local nv = pickVal(options, v)
			if nv and nv ~= value then value = nv render() end
		end)
		depend(f, opt)
		tooltip(f, opt)
		local obj = { Frame = f }
		function obj.Set(v, silent)
			v = pickVal(options, v)
			if not v or v == value then return end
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
					local pv = pickVal(options, v)
					if pv and not seen[pv] then seen[pv] = true table.insert(out, pv) end
				end
			end
			return out
		end
		local value = read()
		local function snapshot()
			local c = {}
			for j, x in ipairs(value) do c[j] = x end
			return c
		end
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
				fire(opt.Callback, snapshot())
			end)
		end
		render()
		if opt.Flag then
			regRef(f, function()
				value = read()
				render()
				fire(opt.Callback, snapshot())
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
			local nv = {}
			local seen = {}
			for _, x in ipairs(v) do
				local pv = pickVal(options, x)
				if pv and not seen[pv] then seen[pv] = true table.insert(nv, pv) end
			end
			local same = #nv == #value
			if same then
				local cur = {}
				for _, x in ipairs(value) do cur[x] = true end
				for _, x in ipairs(nv) do if not cur[x] then same = false break end end
			end
			if same then return end
			value = nv
			render()
			S.Store.Set(opt.Flag, value)
			if not silent then fire(opt.Callback, snapshot()) end
		end
		function obj.Get()
			local c = {}
			for i, x in ipairs(value) do c[i] = x end
			return c
		end
		fire(opt.Callback, snapshot())
		return Core.dualize(obj)
	end

	function P.Segmented(text, opt)
		opt = norm(opt or {})
		local fire = Core.firer()
		local options = cleanOptions(opt)
		if #options == 0 then options = { "A", "B" } end
		local function read()
			local sv = S.Store.Get(opt.Flag, opt.Default)
			return pickVal(options, sv) or pickVal(options, opt.Default) or options[1]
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
			local nv = pickVal(options, v)
			if nv and nv ~= value then value = nv render() end
		end)
		depend(f, opt)
		tooltip(f, opt)
		local obj = { Frame = f }
		function obj.Set(v, silent)
			v = pickVal(options, v)
			if not v or v == value then return end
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
