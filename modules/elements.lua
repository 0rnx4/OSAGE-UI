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

	function api.Paragraph(text)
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
		return f
	end

	function api.Section(text)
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
		return makeApi(content, scrollPage)
	end

	function api.Button(text, cb)
		local opt = nil
		if type(cb) == "table" then
			opt = cb
			cb = opt.Callback
		end
		local f = card(text, 44)
		local b = Core.mk("TextButton", {
			Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = text,
			TextColor3 = T.Text, Font = Enum.Font.BuilderSansBold, TextSize = 14, ZIndex = 16,
		}, f)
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

	function api.Code(text)
		local f = card(text, 44)
		local l = titleIn(f, text, 90)
		l.Font = Enum.Font.Code
		l.TextSize = 12
		local b = Core.mk("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0),
			Size = UDim2.new(0, 74, 0, 30), BackgroundColor3 = T.PanelDark, Text = "コピー",
			TextColor3 = T.TextOnDark, Font = Enum.Font.BuilderSansBold, TextSize = 12, ZIndex = 16,
		}, f)
		Core.corner(b, 7)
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
		function obj.Set(v)
			state = v and true or false
			render()
			S.Store.Set(opt.Flag, state)
			if opt.Callback then pcall(opt.Callback, state) end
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
			local p = (value - minV) / math.max(1, maxV - minV)
			fill.Size = UDim2.new(p, 0, 1, 0)
			if dec > 0 then
				lab.Text = string.format("%." .. dec .. "f", value) .. (opt.Suffix or "")
			else
				lab.Text = tostring(value) .. (opt.Suffix or "")
			end
		end
		local function commit()
			S.Store.Set(opt.Flag, value)
			if opt.Callback then pcall(opt.Callback, value) end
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
		if opt.Callback then pcall(opt.Callback, value) end
		if opt.Flag then
			regRef(f, function()
				value = math.clamp(S.Store.Get(opt.Flag, value), minV, maxV)
				render()
			end)
		end
		depend(f, opt)
		tooltip(f, opt)
		local obj = { Frame = f }
		function obj.Set(v)
			value = math.clamp(v, minV, maxV)
			if step and step > 0 then
				value = math.floor(value / step + 0.5) * step
			end
			local m = 10 ^ (opt.Decimals or 0)
			value = math.floor(value * m + 0.5) / m
			value = math.clamp(value, minV, maxV)
			render()
			commit()
		end
		function obj.Get() return value end
		return obj
	end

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

	local function dropToggle(f, btn, list, count, baseH, render)
		local open = false
		btn.Activated:Connect(function()
			open = not open
			list.Visible = open
			list.Size = UDim2.new(1, -16, 0, count * 34)
			f.Size = UDim2.new(1, 0, 0, rowH(baseH) + (open and (count * 34 + 6) or 0))
			render(open)
		end)
		return function()
			open = false
			list.Visible = false
			f.Size = UDim2.new(1, 0, 0, rowH(baseH))
			render(false)
		end
	end

	function api.Dropdown(text, opt)
		opt = norm(opt or {})
		if opt.Multi then return api.MultiDropdown(text, opt) end
		local options = opt.Options or {}
		local value = S.Store.Get(opt.Flag, opt.Default or options[1] or "")
		local baseH = 48 + extraH(opt)
		local f, btn, list = dropShell(text, opt, baseH)
		descIn(f, opt.Desc, 26)
		local withSearch = #options > 6
		local rows = #options + (withSearch and 1 or 0)
		local render
		local buildOpts = nil
		local close = dropToggle(f, btn, list, rows, baseH, function(open)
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
		return obj
	end

	function api.MultiDropdown(text, opt)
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
		local close = dropToggle(f, btn, list, #options, baseH, function(open)
			if open and buildMRef then buildMRef() end
			render(open)
		end)
		render = function(open)
			local n = #selectedList()
			btn.Text = (n == 0 and "未選択" or (n .. "個選択")) .. (open and "  ▲" or "  ▼")
		end
		local painters = {}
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

	function api.Keybind(text, opt)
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

	function api.Progress(text, opt)
		opt = norm(opt or {})
		local value = math.clamp(opt.Default or 0, 0, 100)
		local f = card(text, 52)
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
		return obj
	end

	function api.ColorPicker(text, opt)
		opt = norm(opt or {})
		local saved = S.Store.Get(opt.Flag, nil)
		local col = opt.Default or Color3.fromRGB(20, 20, 20)
		if type(saved) == "table" and saved[1] then
			col = Color3.fromRGB(math.clamp(saved[1], 0, 255), math.clamp(saved[2] or 0, 0, 255), math.clamp(saved[3] or 0, 0, 255))
		end
		local baseH = 48
		local f = card(text, baseH)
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
		local function commit()
			S.Store.Set(opt.Flag, { math.floor(col.R * 255 + 0.5), math.floor(col.G * 255 + 0.5), math.floor(col.B * 255 + 0.5), math.floor(alpha * 255 + 0.5) })
			if opt.Callback then pcall(opt.Callback, col, alpha) end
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
		function obj.Set(c)
			col = c
			paint()
			commit()
		end
		function obj.Get() return col end
		return obj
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
