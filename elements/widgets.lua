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
	local function asColorW(c, fallback)
		local function cn(x) if type(x) == "number" and x == x and x ~= math.huge and x ~= -math.huge then return math.clamp(x, 0, 1) end return 0 end
		if typeof(c) == "Color3" then
			if c.R == c.R and c.G == c.G and c.B == c.B and math.abs(c.R) ~= math.huge and math.abs(c.G) ~= math.huge and math.abs(c.B) ~= math.huge then return c end
			return Color3.new(cn(c.R), cn(c.G), cn(c.B))
		end
		if type(c) == "table" and type(c.R) == "number" then
			return Color3.new(cn(c.R), cn(c.G), cn(c.B))
		end
		return fallback
	end

	local function fmtPlainW(v)
		if v == math.floor(v) then return string.format("%.0f", v) end
		if v ~= 0 and v < 1 and v > -1 then
			local t = string.format("%.10f", v)
			t = string.gsub(t, "0+$", "")
			t = string.gsub(t, "%.$", "")
			if t ~= "" and t ~= "-0" and t ~= "0" then return t end
		end
		return tostring(v)
	end

	local function cellTextW(v)
		if type(v) == "string" then return v end
		if type(v) == "number" then return fmtPlainW(v) end
		if type(v) == "boolean" then return tostring(v) end
		return ""
	end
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
					BackgroundTransparency = 1, Text = cellTextW(row[ci]), TextColor3 = ci == 1 and T.Text or T.Sub,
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
					if #data >= 1000 then break end
					if type(r) == "table" then
						local row = {}
						for ci = 1, #cols do row[ci] = r[ci] end
						table.insert(data, row)
					end
				end
			end
			rebuild()
			fire(opt.Callback, obj.Get())
		end
		function obj.AddRow(row)
			if type(row) ~= "table" then return end
			if #data >= 1000 then return end
			local r = {}
			for ci = 1, #cols do r[ci] = row[ci] end
			table.insert(data, r)
			addRowFrame(r, #data)
			fire(opt.Callback, obj.Get())
		end
		function obj.Clear()
			data = {}
			rebuild()
			fire(opt.Callback, obj.Get())
		end
		function obj.Get()
			local out = {}
			for i, r in ipairs(data) do
				local row = {}
				for ci = 1, #cols do row[ci] = r[ci] end
				out[i] = row
			end
			return out
		end
		if type(opt.Rows) == "table" then obj.SetRows(opt.Rows) end
		depend(f, opt)
		tooltip(f, opt)
		return Core.dualize(obj)
	end

	function P.Tree(text, opt)
		opt = norm(opt or {})
		local fire = Core.firer()
		local function deepCopy(v, depth)
			if type(v) ~= "table" or depth <= 0 then return v end
			local out = {}
			for k, x in pairs(v) do out[k] = deepCopy(x, depth - 1) end
			return out
		end
		local items = (type(opt.Items) == "table") and deepCopy(opt.Items, 8) or {}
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
			if type(v) == "table" then items = deepCopy(v, 8) open = {} rebuild() end
		end
		function obj.Get() return deepCopy(items, 8) end
		depend(f, opt)
		tooltip(f, opt)
		return Core.dualize(obj)
	end

	function P.ProgressRing(text, opt)
		opt = norm(opt or {})
		local fire = Core.firer()
		local value = 0
		local f = card(text, 64 + extraH(opt))
		local ttl = titleIn(f, text, 170)
		ttl.Position = UDim2.new(0, 68, 0, 3)
		local dl = descIn(f, opt.Desc, 54, 20)
		if dl then dl.Position = UDim2.new(0, 68, 0, 54) dl.Size = UDim2.new(1, -88, 0, 30) end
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
			local nv = math.clamp(v, 0, 1)
			local changed = nv ~= value
			value = nv
			render()
			if changed and not silent then fire(opt.Callback, value) end
		end
		function obj.Get() return value end
		if type(opt.Value) == "number" and opt.Value == opt.Value then value = math.clamp(opt.Value, 0, 1) end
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
		local dotColor = asColorW(opt.Color, T.PanelDark)
		local dots = {}
		local NDOTS = 40
		for i = 1, NDOTS do
			local d = Core.mk("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(0, 5, 0, 5),
				BackgroundColor3 = dotColor, Visible = false, ZIndex = 17,
			}, plot)
			if opt.Color ~= nil then d:SetAttribute("NoTheme", true) end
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
			if type(opt.Min) == "number" and opt.Min == opt.Min and opt.Min ~= math.huge and opt.Min ~= -math.huge then lo = opt.Min end
			if type(opt.Max) == "number" and opt.Max == opt.Max and opt.Max ~= math.huge and opt.Max ~= -math.huge then hi = opt.Max end
			if hi <= lo then hi = lo + 1 end
			local shown = math.min(n, NDOTS)
			local start = n - shown
			for i = 1, NDOTS do
				local d = dots[i]
				if i <= shown then
					local v = values[start + i]
					local frac = math.clamp((v - lo) / (hi - lo), 0, 1)
					if frac ~= frac then frac = 0 end
					d.Position = UDim2.new(shown == 1 and 0.5 or (i - 1) / (shown - 1), 0, 1 - frac, 0)
					d.Visible = true
				else
					d.Visible = false
				end
			end
		end
		local obj = { Frame = f }
		function obj.Add(v)
			if type(v) ~= "number" or v ~= v or v == math.huge or v == -math.huge then return end
			table.insert(values, v)
			local cap = (type(opt.Points) == "number" and opt.Points >= 1 and opt.Points ~= math.huge) and math.min(math.floor(opt.Points), 1000) or NDOTS
			while #values > cap do table.remove(values, 1) end
			render()
			fire(opt.Callback, v)
		end
		function obj.Set(arr)
			values = {}
			if type(arr) == "table" then
				for _, v in ipairs(arr) do if type(v) == "number" and v == v and v ~= math.huge and v ~= -math.huge then table.insert(values, v) end end
			end
			local cap = (type(opt.Points) == "number" and opt.Points >= 1 and opt.Points ~= math.huge) and math.min(math.floor(opt.Points), 1000) or NDOTS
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
			Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = asColorW(opt.Color, T.PanelDark), ZIndex = 17,
		}, track)
		if opt.Color ~= nil then fill:SetAttribute("NoTheme", true) end
		Core.corner(fill, 7)
		Core.grad(fill, 230)
		local suffixG = (type(opt.Suffix) == "string" or type(opt.Suffix) == "number") and tostring(opt.Suffix) or ""
		local function render()
			local frac = math.clamp((value - min) / (max - min), 0, 1)
			fill.Size = UDim2.new(frac, 0, 1, 0)
			local scaled = value * 100
			if scaled == math.huge or scaled == -math.huge then
				val.Text = fmtPlainW(value) .. suffixG
			else
				val.Text = fmtPlainW(math.floor(scaled + 0.5) / 100) .. suffixG
			end
		end
		local obj = { Frame = f }
		function obj.Set(v, silent)
			if type(v) ~= "number" or v ~= v then return end
			local nv = math.clamp(v, min, max)
			local changed = nv ~= value
			value = nv
			render()
			if changed and not silent then fire(opt.Callback, value) end
		end
		function obj.Get() return value end
		if type(opt.Value) == "number" and opt.Value == opt.Value then value = math.clamp(opt.Value, min, max) end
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
		img:SetAttribute("NoThemeImg", true)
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
				local nidx = ((idx - 1 + delta) % #images) + 1
				if nidx == idx then return end
				idx = nidx
				render()
				fire(opt.Callback, idx)
			end)
		end
		mkBtn(-8, "›", 1)
		mkBtn(-42, "‹", -1)
		render()
		local obj = { Frame = f }
		function obj.Set(i, silent)
			if type(i) ~= "number" or i ~= i or #images == 0 then return end
			local nidx = math.clamp(math.floor(i), 1, #images)
			local changed = nidx ~= idx
			idx = nidx
			render()
			if changed and not silent then fire(opt.Callback, idx) end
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
		if type(duration) ~= "number" or duration ~= duration or duration <= 0 or duration == math.huge or duration > 1e15 then duration = 100 end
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
		local stopSeek = nil
		local function setFromX(x)
			local frac = math.clamp((x - hitbox.AbsolutePosition.X) / math.max(1, hitbox.AbsoluteSize.X), 0, 1)
			value = frac * duration
			render()
		end
		hitbox.InputBegan:Connect(function(input)
			if dragging then return end
			if Core.inGrip(hitbox, input) then return end
			if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
			if ctx.scrollPage then
				local sp = ctx.scrollPage
				local n = (sp:GetAttribute("OsageSLock") or 0) + 1
				sp:SetAttribute("OsageSLock", n)
				sp.ScrollingEnabled = false
			end
			dragging = true
			setFromX(input.Position.X)
			local okP, sp = pcall(S.Input.Poll, input, function(i) setFromX(i.Position.X) end, function(preempted)
				dragging = false
				stopSeek = nil
				if ctx.scrollPage then
					local sp = ctx.scrollPage
					local n = (sp:GetAttribute("OsageSLock") or 0) - 1
					if n < 0 then n = 0 end
					sp:SetAttribute("OsageSLock", n)
					sp.ScrollingEnabled = n <= 0
				end
				if not preempted then fire(opt.Callback, value) end
			end)
			if okP and sp then
				stopSeek = sp
			else
				dragging = false
				if ctx.scrollPage then
					local sp2 = ctx.scrollPage
					local n = (sp2:GetAttribute("OsageSLock") or 0) - 1
					if n < 0 then n = 0 end
					sp2:SetAttribute("OsageSLock", n)
					sp2.ScrollingEnabled = n <= 0
				end
			end
		end)
		local obj = { Frame = f }
		function obj.Set(v, silent)
			if type(v) ~= "number" or v ~= v then return end
			local nv = math.clamp(v, 0, duration)
			local changed = nv ~= value
			value = nv
			render()
			if changed and not silent then fire(opt.Callback, value) end
		end
		function obj.Get() return value end
		if type(opt.Value) == "number" and opt.Value == opt.Value then value = math.clamp(opt.Value, 0, duration) end
		render()
		f.Destroying:Connect(function() if stopSeek then stopSeek(false) stopSeek = nil end end)
		depend(f, opt)
		tooltip(f, opt)
		return Core.dualize(obj)
	end

	return P
end
