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

	local function isColor(v)
		return (typeof(v) == "Color3") or (type(v) == "table" and type(v.R) == "number")
	end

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
			if type(v) ~= "number" or v ~= v then return end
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
				for _, v in ipairs(arr) do if type(v) == "number" and v == v then table.insert(values, v) end end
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
