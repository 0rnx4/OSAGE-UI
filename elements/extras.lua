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
			f.Size = UDim2.new(1, 0, 0, bh + extraH(opt))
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
