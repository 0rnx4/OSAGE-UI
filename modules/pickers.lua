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
		local f = card(text, 44 + extraH(opt))
		titleIn(f, text, 170)
		descIn(f, opt.Desc, 26)
		local btn = Core.mk("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0),
			Size = UDim2.new(0, 150, 0, 32), BackgroundColor3 = T.PanelDark, TextColor3 = T.TextOnDark,
			Font = Enum.Font.BuilderSansBold, TextSize = 13, ZIndex = 16,
		}, f)
		Core.corner(btn, 7)
		local function keyStr(k)
			if k == nil then return "None" end
			if type(k) == "string" then return k end
			return tostring(k.Name or k)
		end
		local keyName = keyStr(S.Store.Get(opt.Flag, keyStr(opt.Default)))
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
			S.Safe(opt.Callback, v)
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
				local kn = input.KeyCode.Name
				if kn == "Escape" then render() return true end
				keyName = (kn == "Backspace" or kn == "Delete") and "None" or kn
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
		if opt.Flag then
			regRef(f, function()
				local sv = S.Store.Get(opt.Flag, keyStr(opt.Default))
				if type(sv) == "string" then keyName = sv end
				render()
			end)
		end
		depend(f, opt)
		tooltip(f, opt)
		local obj = { Frame = f }
		function obj.GetState() return held end
		function obj.SetValue(key, m)
			if key then
				keyName = keyStr(key)
				S.Store.Set(opt.Flag, keyName)
			end
			if m then mode = m end
			render()
		end
		function obj.Get() return keyName end
		function obj.Set(key) obj.SetValue(key) end
		return Core.dualize(obj)
	end

	function P.ColorPicker(text, opt)
		opt = norm(opt or {})
		local saved = S.Store.Get(opt.Flag, nil)
		local col = opt.Default or Color3.fromRGB(20, 20, 20)
		if type(saved) == "table" and saved[1] then
			col = Color3.fromRGB(math.clamp(saved[1], 0, 255), math.clamp(saved[2] or 0, 0, 255), math.clamp(saved[3] or 0, 0, 255))
		end
		local baseH = 44 + extraH(opt)
		local f = card(text, baseH)
		descIn(f, opt.Desc, 26)
		f.ClipsDescendants = true
		titleIn(f, text, 70)
		local swatch = Core.mk("TextButton", {
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 9),
			Size = UDim2.new(0, 52, 0, 30), BackgroundColor3 = col, Text = "", ZIndex = 16,
		}, f)
		swatch:SetAttribute("NoTheme", true)
		Core.corner(swatch, 7)
		Core.stroke(swatch, 0.5)
		local panel = Core.mk("Frame", {
			Position = UDim2.new(0, 8, 0, baseH), Size = UDim2.new(1, -16, 0, 250),
			BackgroundTransparency = 1, Visible = false, ZIndex = 16,
		}, f)
		local alpha = 1
		if type(saved) == "table" and saved[4] then alpha = math.clamp(saved[4] / 255, 0, 1) end
		local channels = { { "色相", "H" }, { "赤", "R" }, { "緑", "G" }, { "青", "B" }, { "透明", "A" } }
		local markers = {}
		local hueState = 0
		local hexBox = nil
		local hexEditing = false
		local lastSent = nil
		local function commit(silent)
			local q = { math.floor(col.R * 255 + 0.5), math.floor(col.G * 255 + 0.5), math.floor(col.B * 255 + 0.5), math.floor(alpha * 255 + 0.5) }
			if lastSent and lastSent[1] == q[1] and lastSent[2] == q[2] and lastSent[3] == q[3] and lastSent[4] == q[4] then return end
			lastSent = q
			S.Store.Set(opt.Flag, q)
			if not silent then S.Safe(opt.Callback, col, alpha) end
		end
		local function paint()
			swatch.BackgroundColor3 = col
			swatch.BackgroundTransparency = 1 - alpha
			local hNow, sNow = col:ToHSV()
			if sNow > 0.001 then hueState = hNow end
			local vals = { hueState, col.R, col.G, col.B, alpha }
			for i, mk in ipairs(markers) do
				mk(vals[i])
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
				local colorTrack = i <= 4
				local track = Core.mk("Frame", {
					Position = UDim2.new(0, 32, 0, (i - 1) * 36 + 6), Size = UDim2.new(1, -34, 0, 12),
					BackgroundColor3 = colorTrack and Color3.new(1, 1, 1) or T.Track, Active = true, ZIndex = 16,
				}, panel)
				if colorTrack then track:SetAttribute("NoTheme", true) end
				Core.corner(track, 6)
				if i >= 2 and i <= 4 then
					local ends = { Color3.fromRGB(255, 0, 0), Color3.fromRGB(0, 255, 0), Color3.fromRGB(0, 0, 255) }
					Core.mk("UIGradient", {
						Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0, Color3.new(0, 0, 0)),
							ColorSequenceKeypoint.new(1, ends[i - 1]),
						}),
					}, track)
				end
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
				local fill
				if not colorTrack then
					fill = Core.mk("Frame", { BackgroundColor3 = T.PanelDark, ZIndex = 17 }, track)
					Core.corner(fill, 6)
				end
				local knob = Core.mk("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(0, 14, 0, 14),
					BackgroundColor3 = T.Panel, ZIndex = 18,
				}, track)
				Core.corner(knob, 7)
				Core.stroke(knob, 0.35)
				markers[i] = function(p)
					if fill then fill.Size = UDim2.new(p, 0, 1, 0) end
					knob.Position = UDim2.new(p, 0, 0.5, 0)
				end
				track.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
						scrollPage.ScrollingEnabled = false
						S.Input.Start(input, function(inp)
							local p = math.clamp((inp.Position.X - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)
							if i == 5 then
								alpha = p
							elseif i == 1 then
								local _, sv, vv = col:ToHSV()
								hueState = p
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
				pb:SetAttribute("NoTheme", true)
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
				do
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
			f:SetAttribute("Extra", open and 254 or 0)
			f.Size = UDim2.new(1, 0, 0, rowH(baseH) + (open and 254 or 0))
		end)
		paint()
		if opt.Flag then
			regRef(f, function()
				local sv = S.Store.Get(opt.Flag, nil)
				if type(sv) == "table" and sv[1] then
					col = Color3.fromRGB(math.clamp(sv[1], 0, 255), math.clamp(sv[2] or 0, 0, 255), math.clamp(sv[3] or 0, 0, 255))
					alpha = sv[4] and math.clamp(sv[4] / 255, 0, 1) or 1
				else
					col = opt.Default or Color3.fromRGB(20, 20, 20)
					alpha = 1
				end
				paint()
			end)
		end
		depend(f, opt)
		tooltip(f, opt)
		local obj = { Frame = f }
		function obj.Set(c, silent)
			if type(c) ~= "table" and type(c) ~= "userdata" then return end
			col = c
			paint()
			commit(silent)
		end
		function obj.Get() return col, alpha end
		lastSent = { math.floor(col.R * 255 + 0.5), math.floor(col.G * 255 + 0.5), math.floor(col.B * 255 + 0.5), math.floor(alpha * 255 + 0.5) }
		S.Safe(opt.Callback, col, alpha)
		return Core.dualize(obj)
	end

	return P
end
