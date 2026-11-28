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

function Elements.ResizeAll()
	for _, f in ipairs(Elements.All) do
		local base = f:GetAttribute("BaseH")
		if base then f.Size = UDim2.new(1, 0, 0, rowH(base) + (f:GetAttribute("Extra") or 0)) end
	end
end

function Elements.UpdateVisible(f)
	f.Visible = not (f:GetAttribute("DepHidden") or f:GetAttribute("SearchHidden"))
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
			BackgroundTransparency = 0.35, ZIndex = 15, LayoutOrder = Core.nextOrder(),
		}, container)
		Core.corner(f, 10)
		f:SetAttribute("SearchName", name)
		f:SetAttribute("BaseH", baseH)
		f.MouseEnter:Connect(function()
			if not (S.Input and S.Input.Touch) then S.Tween(f, { BackgroundTransparency = 0.28 }, 0.1) end
		end)
		f.MouseLeave:Connect(function() S.Tween(f, { BackgroundTransparency = 0.35 }, 0.1) end)
		trackAll(f)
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
			Size = UDim2.new(1, -(right or 20), 0, 16), Position = UDim2.new(0, 10, 0, y),
			BackgroundTransparency = 1, Text = text, TextColor3 = T.Sub,
			Font = Enum.Font.BuilderSans, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 16,
			TextTruncate = Enum.TextTruncate.AtEnd,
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
		return (opt and opt.Desc) and 16 or 0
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
				S.Delay(0.5, function()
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
							S.Delay(2, function() if tip then tip.Visible = false end end)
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
		text = tostring(text)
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
		l.TextYAlignment = Enum.TextYAlignment.Top
		depend(f, opt)
		tooltip(f, opt)
		return f
	end

	function api.Section(text, opt)
		opt = norm(opt or {})
		local f = Core.mk("Frame", {
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = T.Panel, BackgroundTransparency = 0.45, ZIndex = 15,
			LayoutOrder = Core.nextOrder(),
		}, container)
		Core.corner(f, 9)
		f:SetAttribute("SearchName", text)
		trackAll(f)
		local head = Core.mk("TextLabel", {
			Size = UDim2.new(1, -16, 0, 26), Position = UDim2.new(0, 8, 0, 2),
			BackgroundTransparency = 1, Text = text, TextColor3 = T.Text,
			Font = Enum.Font.BuilderSansBold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 16,
		}, f)
		Core.mk("UIPadding", { PaddingLeft = UDim.new(0, 10) }, head)
		local bar = Core.mk("Frame", {
			Position = UDim2.new(0, -10, 0, 6), Size = UDim2.new(0, 3, 0, 14),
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
		local hasDesc = opt and opt.Desc
		local f = card(text, 44 + (opt and extraH(opt) or 0))
		local b = Core.mk("TextButton", {
			Size = UDim2.new(1, 0, 1, hasDesc and -18 or 0), BackgroundTransparency = 1, Text = text,
			TextColor3 = T.Text, Font = Enum.Font.BuilderSansBold, TextSize = 14, ZIndex = 16,
		}, f)
		b.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				f.BackgroundTransparency = 0.22
			end
		end)
		b.InputEnded:Connect(function() f.BackgroundTransparency = 0.35 end)
		if opt then
			local dl = descIn(f, opt.Desc, 26)
			if dl then dl.Position = UDim2.new(0, 10, 1, -20) end
			depend(f, opt)
			tooltip(f, opt)
		end
		if opt and opt.DoubleClick then
			local armed = false
			b.Activated:Connect(function()
				if not armed then
					armed = true
					b.Text = "もう一度押すと実行"
					S.Delay(1.2, function()
						armed = false
						if b.Parent then b.Text = text end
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

	function api.Code(text, opt)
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
		Core.corner(b, 7)
		depend(f, opt)
		tooltip(f, opt)
		b.Activated:Connect(function()
			local setter = setclipboard or toclipboard or writeclipboard
			local ok = setter ~= nil and pcall(setter, text)
			b.Text = ok and "コピー済み" or "未対応"
			S.Delay(1.2, function() if b.Parent then b.Text = "コピー" end end)
		end)
		return f
	end

	function api.Toggle(text, opt)
		opt = norm(opt or {})
		local function read()
			local sv = S.Store.Get(opt.Flag, opt.Default and true or false)
			if type(sv) ~= "boolean" then sv = opt.Default and true or false end
			return sv
		end
		local state = read()
		local f = card(text, 44 + extraH(opt))
		local hit = Core.mk("TextButton", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", ZIndex = 16 }, f)
		titleIn(f, text, 70)
		descIn(f, opt.Desc, 24, 64)
		local sw = Core.mk("Frame", {
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 10),
			Size = UDim2.new(0, 44, 0, 24), ZIndex = 16,
		}, f)
		Core.corner(sw, 12)
		local knob = Core.mk("Frame", {
			AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.new(0, 20, 0, 20),
			BackgroundColor3 = T.Panel, ZIndex = 17,
		}, sw)
		Core.corner(knob, 10)
		local function render(instant)
			local col = state and T.PanelDark or T.Off
			local pos = state and UDim2.new(1, -22, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)
			if instant then
				sw.BackgroundColor3 = col
				knob.Position = pos
			else
				S.Tween(sw, { BackgroundColor3 = col }, 0.12)
				S.Tween(knob, { Position = pos }, 0.12)
			end
		end
		hit.Activated:Connect(function()
			state = not state
			render()
			S.Store.Set(opt.Flag, state)
			S.Store.Flush()
			S.Safe(opt.Callback, state)
		end)
		render(true)
		if opt.Flag then
			regRef(f, function()
				state = read()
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
			S.Store.Flush()
			if not silent then S.Safe(opt.Callback, state) end
		end
		function obj.Get() return state end
		S.Safe(opt.Callback, state)
		return Core.dualize(obj)
	end

	local function decimalsOf(step)
		local d = 0
		while d < 6 and math.abs(step * 10 ^ d - math.floor(step * 10 ^ d + 0.5)) > 1e-9 do d += 1 end
		return d
	end

	function api.Slider(text, opt)
		opt = norm(opt or {})
		local minV, maxV = opt.Min or 0, opt.Max or 100
		local step = opt.Step or (opt.Decimals and opt.Decimals > 0 and (10 ^ -opt.Decimals) or 1)
		if step <= 0 then step = 1 end
		local dec = opt.Decimals or decimalsOf(step)
		local function snap(v)
			v = minV + math.floor((v - minV) / step + 0.5) * step
			v = math.floor(v * 10 ^ dec + 0.5) / 10 ^ dec
			return math.clamp(v, minV, maxV)
		end
		local function sane(v)
			if type(v) ~= "number" or v ~= v then return minV end
			return math.clamp(v, minV, maxV)
		end
		local value = sane(S.Store.Get(opt.Flag, opt.Default or minV))
		local f = card(text, 56 + extraH(opt))
		titleIn(f, text, 112)
		descIn(f, opt.Desc, 24)
		local lab = Core.mk("TextLabel", {
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -60, 0, 3),
			Size = UDim2.new(0, 48, 0, 22), BackgroundTransparency = 1, TextColor3 = T.Text,
			Font = Enum.Font.BuilderSansBold, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 16,
		}, f)
		local hitbox = Core.mk("Frame", {
			AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 10, 1, -6),
			Size = UDim2.new(1, -20, 0, 26), BackgroundTransparency = 1, Active = true, ZIndex = 16,
		}, f)
		local track = Core.mk("Frame", {
			AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
			Size = UDim2.new(1, 0, 0, 10), BackgroundColor3 = T.Track, ZIndex = 16,
		}, hitbox)
		Core.corner(track, 5)
		local fill = Core.mk("Frame", { BackgroundColor3 = T.PanelDark, ZIndex = 17 }, track)
		Core.corner(fill, 5)
		local knob = Core.mk("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(0, 16, 0, 16),
			BackgroundColor3 = T.Panel, ZIndex = 18,
		}, track)
		Core.corner(knob, 8)
		Core.stroke(knob, 0.35)
		local function stepBtn(txt, off)
			return Core.mk("TextButton", {
				AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, off, 0, 4), Size = UDim2.new(0, 20, 0, 18),
				BackgroundColor3 = T.PanelDark, Text = txt, TextColor3 = T.TextOnDark,
				Font = Enum.Font.BuilderSansBold, TextSize = 13, ZIndex = 17,
			}, f)
		end
		local minus = stepBtn("-", -34)
		local plus = stepBtn("+", -10)
		Core.corner(minus, 5)
		Core.corner(plus, 5)
		local function render()
			local p = (value - minV) / math.max(0.000001, maxV - minV)
			fill.Size = UDim2.new(p, 0, 1, 0)
			knob.Position = UDim2.new(p, 0, 0.5, 0)
			if dec > 0 then
				lab.Text = string.format("%." .. dec .. "f", value) .. (opt.Suffix or "")
			else
				lab.Text = tostring(value) .. (opt.Suffix or "")
			end
		end
		local function commit(silent)
			S.Store.Set(opt.Flag, value)
			if not silent then S.Safe(opt.Callback, value) end
		end
		local function setFromX(x)
			local p = math.clamp((x - hitbox.AbsolutePosition.X) / math.max(1, hitbox.AbsoluteSize.X), 0, 1)
			local nv = (p >= 1) and maxV or snap(minV + (maxV - minV) * p)
			if nv ~= value then value = nv render() end
		end
		hitbox.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				scrollPage.ScrollingEnabled = false
				S.Input.Start(input, function(i) setFromX(i.Position.X) end, function()
					scrollPage.ScrollingEnabled = true
					commit()
				end)
			end
		end)
		minus.Activated:Connect(function() value = snap(value - step) render() commit() end)
		plus.Activated:Connect(function() value = snap(value + step) render() commit() end)
		render()
		if opt.Flag then
			regRef(f, function()
				value = sane(S.Store.Get(opt.Flag, opt.Default or minV))
				render()
			end)
		end
		depend(f, opt)
		tooltip(f, opt)
		local obj = { Frame = f }
		function obj.Set(v, silent)
			value = snap(sane(v))
			render()
			commit(silent)
		end
		function obj.Get() return value end
		S.Safe(opt.Callback, value)
		return Core.dualize(obj)
	end

	function api.Textbox(text, opt)
		opt = norm(opt or {})
		local f = card(text, 44 + extraH(opt))
		titleIn(f, text, 190)
		descIn(f, opt.Desc, 26)
		local function stored()
			return S.Store.Get(opt.Flag, opt.Default or (opt.Number and 0 or ""))
		end
		local box = Core.mk("TextBox", {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0),
			Size = UDim2.new(0, 170, 0, 32), BackgroundColor3 = T.Panel, BackgroundTransparency = 0.05,
			Text = tostring(stored()), PlaceholderText = opt.Placeholder or "", PlaceholderColor3 = T.Sub,
			TextColor3 = T.Text, Font = Enum.Font.BuilderSans, TextSize = 14, ClearTextOnFocus = false, ZIndex = 16,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, f)
		Core.corner(box, 7)
		Core.stroke(box, 0.8)
		local function commit(silent)
			local v = box.Text
			if opt.Number then
				v = tonumber(v)
				if v == nil then
					box.Text = tostring(stored())
					return
				end
				box.Text = tostring(v)
			end
			S.Store.Set(opt.Flag, v)
			if not silent then S.Safe(opt.Callback, v) end
		end
		box.FocusLost:Connect(function() commit() end)
		if opt.Flag then
			regRef(f, function() box.Text = tostring(stored()) end)
		end
		depend(f, opt)
		tooltip(f, opt)
		local obj = { Frame = f }
		function obj.Set(v, silent)
			box.Text = tostring(v)
			commit(silent)
		end
		function obj.Get()
			if opt.Number then return tonumber(box.Text) end
			return box.Text
		end
		return Core.dualize(obj)
	end

	function api.Progress(text, opt)
		opt = norm(opt or {})
		local value = math.clamp(opt.Default or 0, 0, 100)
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
			Size = UDim2.new(1, -20, 0, 12), BackgroundColor3 = T.Track, ZIndex = 16,
		}, f)
		Core.corner(track, 6)
		local fill = Core.mk("Frame", { BackgroundColor3 = T.PanelDark, ZIndex = 17 }, track)
		Core.corner(fill, 6)
		local obj = { Frame = f }
		function obj.Set(v)
			if type(v) ~= "number" or v ~= v then v = 0 end
			value = math.clamp(v, 0, 100)
			fill.Size = UDim2.new(value / 100, 0, 1, 0)
			lab.Text = tostring(math.floor(value + 0.5)) .. "%"
		end
		function obj.Get() return value end
		obj.Set(value)
		depend(f, opt)
		tooltip(f, opt)
		return Core.dualize(obj)
	end

	local ctx = { card = card, titleIn = titleIn, descIn = descIn, depend = depend, tooltip = tooltip, norm = norm, extraH = extraH, regRef = regRef, trackAll = trackAll, rowH = rowH, scrollPage = scrollPage, Store = S.Store, Theme = T, Core = Core }
	for _, part in pairs(S.ElementsParts or {}) do
		local t = part(ctx)
		for k, v in pairs(t) do api[k] = v end
	end

	for name, fn in pairs(S.CustomElements or {}) do
		if type(fn) == "function" and api[name] == nil then
			local raw = function(text, opt) return fn(ctx, text, opt) end
			api[name] = function(a, b, c)
				if a == api then return raw(b, c) end
				return raw(a, b, c)
			end
		end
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
