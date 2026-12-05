local S = select(1, ...) or _G.__OSAGE
local Core = S.Core
local T = S.Theme

S.ElementsParts = S.ElementsParts or {}

S.ElementsParts.Basics = function(ctx)
	local card = ctx.card
	local announce = ctx.announce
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

	local function asColorB(c, fallback)
	if typeof(c) == "Color3" then
		if c.R == c.R and c.G == c.G and c.B == c.B and math.abs(c.R) ~= math.huge and math.abs(c.G) ~= math.huge and math.abs(c.B) ~= math.huge then return c end
		return fallback
	end
	if type(c) == "table" and type(c.R) == "number" and type(c.G) == "number" and type(c.B) == "number"
		and c.R == c.R and c.G == c.G and c.B == c.B
		and math.abs(c.R) ~= math.huge and math.abs(c.G) ~= math.huge and math.abs(c.B) ~= math.huge then
		return Color3.new(math.clamp(c.R, 0, 1), math.clamp(c.G, 0, 1), math.clamp(c.B, 0, 1))
	end
	return fallback
end

local function fmtPlainB(v)
	if v == math.floor(v) then return string.format("%.0f", v) end
	if v ~= 0 and v < 1 and v > -1 then
		local t = string.format("%.10f", v)
		t = string.gsub(t, "0+$", "")
		t = string.gsub(t, "%.$", "")
		if t ~= "" and t ~= "-0" and t ~= "0" then return t end
	end
	return tostring(v)
end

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
		announce(f)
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
		content:SetAttribute("OsageSectionContent", true)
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
		content:SetAttribute("OsageCollapsed", collapsed)
		if collapsed then
			content.Visible = false
			chev.Rotation = -90
		end
		hbtn.Activated:Connect(function()
			collapsed = not collapsed
			content:SetAttribute("OsageCollapsed", collapsed)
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
		local restoreBtnBg
		local pressSetB = {}
		local liveNets = {}
		b.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				pressSetB[input] = true
				f.BackgroundTransparency = pressT
				local uisB = nil
				pcall(function() uisB = game:GetService("UserInputService") end)
				if uisB and uisB.InputEnded then
					local cB = nil
					cB = uisB.InputEnded:Connect(function(i2)
						if i2 == input then
							liveNets[cB] = nil
							if cB then cB:Disconnect() end
							pressSetB[i2] = nil
							if restoreBtnBg then restoreBtnBg() end
						end
					end)
					if cB then liveNets[cB] = true end
				end
			end
		end)
		f.Destroying:Connect(function()
			for cB in pairs(liveNets) do pcall(function() cB:Disconnect() end) end
			liveNets = {}
		end)
		restoreBtnBg = function()
			if btnHovered and not (S.Input and S.Input.Touch) then
				f.BackgroundTransparency = f:GetAttribute("OsageGroup") and 0.88 or 0.22
			else
				f.BackgroundTransparency = restT
			end
		end
		b.InputEnded:Connect(function(input)
			if pressSetB[input] then pressSetB[input] = nil if restoreBtnBg then restoreBtnBg() end end
		end)
		-- (no InputCanceled: absent on Delta; InputEnded covers the restore)
		if opt then
			local dl = descIn(f, opt.Desc, 37)
			if dl then dl.Position = UDim2.new(0, 10, 1, -36) dl.Size = UDim2.new(1, -20, 0, 30) end
			depend(f, opt)
			tooltip(f, opt)
		end
		local armed = false
		local armGen = 0
		local function activate()
			if opt and opt.DoubleClick then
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
			else
				S.Safe(cb)
			end
		end
		b.Activated:Connect(activate)
		if opt and opt.Bind then ctx.bindChip(f, opt, activate) end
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
				Size = UDim2.new(1 / N, -2, 0, 0), BackgroundColor3 = asColorB(opt.Color, T.PanelDark), ZIndex = 17,
			}, plot)
			if opt.Color ~= nil then b:SetAttribute("NoTheme", true) end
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
			if lo ~= lo or hi ~= hi or lo == math.huge or lo == -math.huge or hi == math.huge or hi == -math.huge then lo, hi = 0, 1 end
			if hi <= lo then hi = lo + 1 end
			for i = 1, N do
				local v = vals[#vals - N + i]
				local frac = 0
				if v then frac = math.clamp((v - lo) / (hi - lo), 0, 1) if frac ~= frac then frac = 0 end end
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
				s = (cur == nil) and "" or ((type(cur) == "number") and fmtPlainB(cur) or tostring(cur))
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
		img:SetAttribute("NoThemeImg", true)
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
		local holding = false
		local stopHold = nil
		b.InputBegan:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
			if Core.inGrip(b, input) then return end
			if stopHold then local sh = stopHold stopHold = nil sh(true) end
			holding = true
			gen += 1
			local g = gen
			S.Tween(fill, { Size = UDim2.new(1, 0, 1, 0) }, holdT, Enum.EasingStyle.Linear)
			stopHold = S.Input.Poll(input, function(i)
				if gen ~= g then return end
				local ap, as = b.AbsolutePosition, b.AbsoluteSize
				if i.Position.X < ap.X - 12 or i.Position.X > ap.X + as.X + 12 or i.Position.Y < ap.Y - 12 or i.Position.Y > ap.Y + as.Y + 12 then
					gen += 1
					S.Cancel(fill, "Size")
					S.Tween(fill, { Size = UDim2.new(0, 0, 1, 0) }, 0.15)
				end
			end, function()
				holding = false
				stopHold = nil
				if gen == g then gen += 1 end
				S.Cancel(fill, "Size")
				S.Tween(fill, { Size = UDim2.new(0, 0, 1, 0) }, 0.15)
			end)
			S.Delay(holdT, function()
				if gen == g and f.Parent then
					holding = false
					gen += 1
					S.Cancel(fill, "Size")
					fill.Size = UDim2.new(0, 0, 1, 0)
					S.Safe(opt.Callback)
				end
			end)
		end)
		f.Destroying:Connect(function() if stopHold then stopHold(false) stopHold = nil end end)
		depend(f, opt)
		tooltip(f, opt)
		return f
	end

	return P
end
