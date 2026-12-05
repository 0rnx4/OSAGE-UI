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
		if typeof(v) == "Color3" then return true end
		return type(v) == "table" and type(v.R) == "number" and type(v.G) == "number" and type(v.B) == "number"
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
		descIn(f, opt.Desc, 114)
		local holder = Core.mk("Frame", {
			Position = UDim2.new(0, 10, 0, 30), Size = UDim2.new(1, -20, 0, 84),
			BackgroundTransparency = 1, ZIndex = 16,
		}, f)
		local function current() return string.format("%04d-%02d-%02d", yy, mm, dd) end
		local setD
		local lastSent = current()
		local function changed()
			dd = math.clamp(dd, 1, dim(yy, mm))
			if setD then setD(dd) end
			if current() == lastSent then return end
			lastSent = current()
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
			local ny, nm, nd = math.clamp(tonumber(a), 1970, 2100), math.clamp(tonumber(b), 1, 12), tonumber(c)
			nd = math.clamp(nd, 1, dim(ny, nm))
			if string.format("%04d-%02d-%02d", ny, nm, nd) == current() then return end
			yy, mm, dd = ny, nm, nd
			setY(yy)
			setM(mm)
			if setD then setD(dd) end
			lastSent = current()
			S.Store.Set(opt.Flag, current())
			S.Store.Flush()
			if not silent then fire(opt.Callback, current()) end
		end
		function obj.Get() return current() end
		local homeVal = current()
		if opt.Flag then
			regRef(f, function()
				local sv = S.Store.Get(opt.Flag, nil)
				local target = (type(sv) == "string") and sv or homeVal
				if target ~= current() then obj.Set(target, true) fire(opt.Callback, current()) end
			end)
		end
		syncFlag(f, opt.Flag, function(v)
			if type(v) == "string" and v ~= current() then obj.Set(v, true) end
		end)
		depend(f, opt)
		tooltip(f, opt)
		fire(opt.Callback, current())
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
		descIn(f, opt.Desc, 86)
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
			local nh, nmi = math.clamp(tonumber(a), 0, 23), math.clamp(tonumber(b), 0, 59)
			if string.format("%02d:%02d", nh, nmi) == current() then return end
			hh, mi = nh, nmi
			setH(hh) setM(mi)
			S.Store.Set(opt.Flag, current())
			S.Store.Flush()
			if not silent then fire(opt.Callback, current()) end
		end
		function obj.Get() return current() end
		local homeVal = current()
		if opt.Flag then
			regRef(f, function()
				local sv = S.Store.Get(opt.Flag, nil)
				local target = (type(sv) == "string") and sv or homeVal
				if target ~= current() then obj.Set(target, true) fire(opt.Callback, current()) end
			end)
		end
		syncFlag(f, opt.Flag, function(v)
			if type(v) == "string" and v ~= current() then obj.Set(v, true) end
		end)
		depend(f, opt)
		tooltip(f, opt)
		fire(opt.Callback, current())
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
			for _, v in ipairs(opt.Items) do if type(v) == "string" and #items < 1000 then table.insert(items, v) end end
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
				for _, x in ipairs(v) do if type(x) == "string" and #items < 1000 then table.insert(items, x) end end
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
		if type(cap) ~= "number" or cap ~= cap or cap == math.huge or cap < 1 then cap = 12 end
		cap = math.floor(cap)
		if cap > 600 then cap = 600 end
		local hist = {}
		local function restoreHist()
			hist = {}
			local sv = S.Store.Get(opt.Flag, nil)
			if type(sv) == "table" then
				for _, e in ipairs(sv) do
					if #hist >= cap then break end
					if type(e) == "table" and type(e[1]) == "number" and e[1] == e[1] then
						local function comp(x) if type(x) == "number" and x == x then return math.clamp(x, 0, 1) end return 0 end
						table.insert(hist, Color3.new(comp(e[1]), comp(e[2]), comp(e[3])))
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
		syncFlag(f, opt.Flag, function(v)
			if type(v) == "table" then restoreHist() rebuild() end
		end)
		local obj = { Frame = f }
		function obj.Push(c)
			if not isColor(c) then return end
			local function comp(x) if type(x) == "number" and x == x and x ~= math.huge and x ~= -math.huge then return math.clamp(x, 0, 1) end return 0 end
			c = Color3.new(comp(c.R), comp(c.G), comp(c.B))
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
			local seenN = {}
			for _, v in ipairs(opt.Options) do if type(v) == "string" and not seenN[v] then seenN[v] = true table.insert(names, v) end end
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
				if states[name] then return end
				for _, n in ipairs(names) do states[n] = (n == name) end
				for _, n in ipairs(names) do tgSet(n, states[n]) end
				if base then S.Store.Flush() end
				render()
				fire(opt.Callback, name)
			end)
		end
		local function dedupePersist()
			local seen = false
			for _, name in ipairs(names) do
				if states[name] then
					if seen then states[name] = false tgSet(name, false)
					else seen = true end
				end
			end
		end
		dedupePersist()
		render()
		if base then
			regRef(f, function()
				for _, name in ipairs(names) do states[name] = tgGet(name) end
				dedupePersist()
				render()
				fire(opt.Callback, snapshot())
			end)
			for _, name in ipairs(names) do
				syncFlag(f, base .. "_" .. name, function(v)
					local on = (v == true)
					if states[name] == on then return end
					states[name] = on
					if on then for _, n in ipairs(names) do if n ~= name and states[n] then states[n] = false tgSet(n, false) end end end
					render()
				end)
			end
		end
		local obj = { Frame = f }
		function obj.Set(name, silent)
			if type(name) ~= "string" or states[name] == nil then return end
			if snapshot() == name then return end
			for _, n in ipairs(names) do states[n] = (n == name) end
			for _, n in ipairs(names) do tgSet(n, states[n]) end
			if base then S.Store.Flush() end
			render()
			if not silent then fire(opt.Callback, name) end
		end
		function obj.Get() return snapshot() end
		depend(f, opt)
		tooltip(f, opt)
		fire(opt.Callback, snapshot())
		return Core.dualize(obj)
	end

	function P.NumberPad(text, opt)
		opt = norm(opt or {})
		local fire = Core.firer()
		local maxLen = opt.Length or 12
		if type(maxLen) ~= "number" or maxLen ~= maxLen or maxLen == math.huge or maxLen < 1 then maxLen = 12 end
		maxLen = math.floor(maxLen)
		if maxLen < 1 then maxLen = 12 end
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
