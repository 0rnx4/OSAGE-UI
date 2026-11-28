local S = select(1, ...) or _G.__OSAGE
local Core = S.Core
local T = S.Theme
local UIS = game:GetService("UserInputService")

local Elements = { All = {} }
S.Elements = Elements

local function rowH(base)
	local compact = S.Input and S.Input.Compact
	if compact then return math.ceil(base * T.RowCompact / T.RowWide) end
	return base
end

function Elements.ResizeAll()
	for _, f in ipairs(Elements.All) do
		local base = f:GetAttribute("BaseH")
		if base then f.Size = UDim2.new(1, 0, 0, rowH(base)) end
	end
end

function Elements.New(page)
	local api = {}

	local function card(name, baseH)
		local f = Core.mk("Frame", {
			Size = UDim2.new(1, 0, 0, rowH(baseH)), BackgroundColor3 = T.Panel,
			BackgroundTransparency = 0.12, ZIndex = 15, LayoutOrder = #Elements.All + 1,
		}, page)
		Core.corner(f, 9)
		Core.stroke(f, 0.8)
		f:SetAttribute("SearchName", name)
		f:SetAttribute("BaseH", baseH)
		table.insert(Elements.All, f)
		return f
	end

	local function labelIn(f, text, size)
		return Core.mk("TextLabel", {
			Size = UDim2.new(1, -(size or 16), 1, 0), Position = UDim2.new(0, 8, 0, 0),
			BackgroundTransparency = 1, Text = text, TextColor3 = T.Text,
			Font = Enum.Font.BuilderSansBold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 16,
		}, f)
	end

	function api.Label(text)
		local f = card(text, 34)
		local l = labelIn(f, text)
		l.Font = Enum.Font.BuilderSans
		return f
	end

	function api.Button(text, cb)
		local f = card(text, 44)
		local b = Core.mk("TextButton", {
			Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = text,
			TextColor3 = T.Text, Font = Enum.Font.BuilderSansBold, TextSize = 14, ZIndex = 16,
		}, f)
		b.Activated:Connect(function() if cb then pcall(cb) end end)
		return f
	end

	function api.Toggle(text, opt)
		opt = opt or {}
		local state = S.Store.Get(opt.Flag, opt.Default and true or false)
		local f = card(text, 48)
		labelIn(f, text, 70)
		local sw = Core.mk("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0),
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
		if opt.Callback then pcall(opt.Callback, state) end
		return f
	end

	function api.Slider(text, opt)
		opt = opt or {}
		local minV, maxV = opt.Min or 0, opt.Max or 100
		local value = math.clamp(S.Store.Get(opt.Flag, opt.Default or minV), minV, maxV)
		local f = card(text, 60)
		local lab = Core.mk("TextLabel", {
			Size = UDim2.new(1, -16, 0, 20), Position = UDim2.new(0, 10, 0, 4),
			BackgroundTransparency = 1, TextColor3 = T.Text, Font = Enum.Font.BuilderSansBold,
			TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 16,
		}, f)
		local track = Core.mk("Frame", {
			AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 10, 1, -12),
			Size = UDim2.new(1, -20, 0, 12), BackgroundColor3 = T.Track, Active = true, ZIndex = 16,
		}, f)
		Core.corner(track, 6)
		local fill = Core.mk("Frame", {
			BackgroundColor3 = T.PanelDark, ZIndex = 17,
		}, track)
		Core.corner(fill, 6)
		local minus = Core.mk("TextButton", {
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -52, 0, 2), Size = UDim2.new(0, 24, 0, 20),
			BackgroundColor3 = T.PanelDark, Text = "-", TextColor3 = T.TextOnDark, Font = Enum.Font.BuilderSansBold,
			TextSize = 13, ZIndex = 17,
		}, f)
		Core.corner(minus, 6)
		local plus = Core.mk("TextButton", {
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -24, 0, 2), Size = UDim2.new(0, 24, 0, 20),
			BackgroundColor3 = T.PanelDark, Text = "+", TextColor3 = T.TextOnDark, Font = Enum.Font.BuilderSansBold,
			TextSize = 13, ZIndex = 17,
		}, f)
		Core.corner(plus, 6)
		local function render()
			local p = (value - minV) / math.max(1, maxV - minV)
			fill.Size = UDim2.new(p, 0, 1, 0)
			lab.Text = text .. "  " .. tostring(value)
		end
		local function commit()
			S.Store.Set(opt.Flag, value)
			if opt.Callback then pcall(opt.Callback, value) end
		end
		local function setFromX(x)
			local p = math.clamp((x - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)
			local nv = math.floor(minV + (maxV - minV) * p + 0.5)
			if nv ~= value then value = nv render() end
		end
		track.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				page.ScrollingEnabled = false
				S.Input.Start(input, function(i) setFromX(i.Position.X) end, function()
					page.ScrollingEnabled = true
					commit()
				end)
			end
		end)
		minus.Activated:Connect(function() value = math.clamp(value - (opt.Step or 1), minV, maxV) render() commit() end)
		plus.Activated:Connect(function() value = math.clamp(value + (opt.Step or 1), minV, maxV) render() commit() end)
		render()
		if opt.Callback then pcall(opt.Callback, value) end
		return f
	end

	function api.Dropdown(text, opt)
		opt = opt or {}
		local options = opt.Options or {}
		local value = S.Store.Get(opt.Flag, opt.Default or options[1] or "")
		local f = card(text, 48)
		f.ClipsDescendants = true
		labelIn(f, text, 170)
		local btn = Core.mk("TextButton", {
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 8),
			Size = UDim2.new(0, 150, 0, 32), BackgroundColor3 = T.PanelDark, TextColor3 = T.TextOnDark,
			Font = Enum.Font.BuilderSansBold, TextSize = 13, ZIndex = 16,
		}, f)
		Core.corner(btn, 7)
		local list = Core.mk("Frame", {
			Position = UDim2.new(0, 8, 0, 48), Size = UDim2.new(1, -16, 0, #options * 34),
			BackgroundTransparency = 1, Visible = false, ZIndex = 16,
		}, f)
		Core.mk("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, list)
		local open = false
		local function render() btn.Text = tostring(value) .. (open and "  ▲" or "  ▼") end
		for _, name in ipairs(options) do
			local ob = Core.mk("TextButton", {
				Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = T.Panel, BackgroundTransparency = 0.05,
				Text = name, TextColor3 = T.Text, Font = Enum.Font.BuilderSans, TextSize = 13, ZIndex = 17,
			}, list)
			Core.corner(ob, 6)
			ob.Activated:Connect(function()
				value = name
				open = false
				list.Visible = false
				f.Size = UDim2.new(1, 0, 0, rowH(48))
				render()
				S.Store.Set(opt.Flag, value)
				if opt.Callback then pcall(opt.Callback, value) end
			end)
		end
		btn.Activated:Connect(function()
			open = not open
			list.Visible = open
			f.Size = UDim2.new(1, 0, 0, rowH(48) + (open and (#options * 34 + 6) or 0))
			render()
		end)
		render()
		return f
	end

	function api.Textbox(text, opt)
		opt = opt or {}
		local f = card(text, 48)
		labelIn(f, text, 190)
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
				S.Store.Set(opt.Flag, box.Text)
				if opt.Callback then pcall(opt.Callback, box.Text) end
			end
		end)
		return f
	end

	function api.Keybind(text, opt)
		opt = opt or {}
		local f = card(text, 48)
		labelIn(f, text, 170)
		local btn = Core.mk("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0),
			Size = UDim2.new(0, 150, 0, 32), BackgroundColor3 = T.PanelDark, TextColor3 = T.TextOnDark,
			Font = Enum.Font.BuilderSansBold, TextSize = 13, ZIndex = 16,
		}, f)
		Core.corner(btn, 7)
		local keyName = S.Store.Get(opt.Flag, opt.Default or "None")
		local capturing = false
		local function render()
			local _, touch = S.Input.Get()
			if capturing then btn.Text = "入力待ち"
			elseif touch then btn.Text = "タップで実行"
			elseif keyName == "None" then btn.Text = "未設定"
			else btn.Text = keyName end
		end
		btn.Activated:Connect(function()
			local _, touch = S.Input.Get()
			if touch then
				if opt.Callback then pcall(opt.Callback) end
			else
				capturing = true
				render()
			end
		end)
		UIS.InputBegan:Connect(function(input, gpe)
			if capturing and input.UserInputType == Enum.UserInputType.Keyboard then
				capturing = false
				keyName = input.KeyCode.Name
				S.Store.Set(opt.Flag, keyName)
				render()
				return
			end
			if not gpe and input.UserInputType == Enum.UserInputType.Keyboard and keyName ~= "None" then
				if input.KeyCode.Name == keyName and opt.Callback then pcall(opt.Callback) end
			end
		end)
		S.Input.OnChange(render)
		render()
		return f
	end

	for _, k in ipairs({ "Label", "Button", "Toggle", "Slider", "Dropdown", "Textbox", "Keybind" }) do
		local fn = api[k]
		api[k] = function(a, b, c)
			if a == api then return fn(b, c) end
			return fn(a, b, c)
		end
	end

	return api
end
