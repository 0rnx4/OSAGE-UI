local S = select(1, ...) or _G.__OSAGE
local Core = S.Core
local T = S.Theme

S.ElementsParts = S.ElementsParts or {}
local Input = S.Input

S.ElementsParts.ColorPicker = function(ctx)
	local card = ctx.card
	local titleIn = ctx.titleIn
	local descIn = ctx.descIn
	local depend = ctx.depend
	local tooltip = ctx.tooltip
	local norm = ctx.norm
	local extraH = ctx.extraH
	local regRef = ctx.regRef
	local syncFlag = ctx.syncFlag
	local attachVis = ctx.attachVis
	local trackAll = ctx.trackAll
	local rowH = ctx.rowH
	local scrollPage = ctx.scrollPage
	local P = {}
	local function asColor(c)
		if c == nil then return nil end
		local ok, r, g, b = pcall(function() return c.R, c.G, c.B end)
		if not ok or type(r) ~= "number" or type(g) ~= "number" or type(b) ~= "number" then return nil end
		local function cl(x) if x ~= x then return 0 end return math.clamp(x, 0, 1) end
		return Color3.new(cl(r), cl(g), cl(b))
	end
	local function num255(x)
		local n = tonumber(x)
		if n == nil or n ~= n then return 0 end
		return math.clamp(n, 0, 255)
	end
	local function savedColor(sv)
		if type(sv) == "table" and type(sv[1]) == "number" and sv[1] == sv[1] then
			return Color3.fromRGB(num255(sv[1]), num255(sv[2]), num255(sv[3]))
		end
		return nil
	end
	function P.ColorPicker(text, opt)
		opt = norm(opt or {})
		local fire = Core.firer()
		local saved = S.Store.Get(opt.Flag, nil)
		local col = savedColor(saved) or asColor(opt.Default) or Color3.fromRGB(20, 20, 20)
		local trackStops = {}
		local anyTrackDrag = false
		local baseH = 44 + extraH(opt)
		local f = card(text, baseH)
		descIn(f, opt.Desc, 26, 72)
		f.ClipsDescendants = true
		titleIn(f, text, 70)
		local swatch = Core.mk("TextButton", {
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 9),
			Size = UDim2.new(0, 52, 0, 30), BackgroundColor3 = col, Text = "", ZIndex = 16,
		}, f)
		swatch:SetAttribute("NoTheme", true)
		Core.corner(swatch, 8)
		Core.stroke(swatch, 0.45)
		local panel = Core.mk("Frame", {
			Position = UDim2.new(0, 8, 0, rowH(baseH)), Size = UDim2.new(1, -16, 0, 250),
			BackgroundColor3 = T.Pop, BackgroundTransparency = 0.04, Visible = false, ZIndex = 16,
		}, f)
		Core.corner(panel, 12)
		Core.strokeFx(panel, 0.8)
		local alpha = 1
		if type(saved) == "table" and type(saved[4]) == "number" and saved[4] == saved[4] then alpha = math.clamp(saved[4] / 255, 0, 1) end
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
			if not silent then fire(opt.Callback, col, alpha) end
		end
		local function lockScroll(d)
			local n = (scrollPage:GetAttribute("OsageSLock") or 0) + d
			if n < 0 then n = 0 end
			scrollPage:SetAttribute("OsageSLock", n)
			scrollPage.ScrollingEnabled = n <= 0
		end
		local lastPaintKey = nil
		local function paint()
			local pkey = ((math.floor(col.R * 255 + 0.5) * 256 + math.floor(col.G * 255 + 0.5)) * 256 + math.floor(col.B * 255 + 0.5)) * 256 + math.floor(alpha * 255 + 0.5)
			pkey = pkey * 256 + math.floor(hueState * 255 + 0.5)
			if pkey == lastPaintKey then return end
			lastPaintKey = pkey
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
				local track = Core.mk("TextButton", {
					Position = UDim2.new(0, 32, 0, (i - 1) * 36 + 6), Size = UDim2.new(1, -34, 0, 12),
					BackgroundColor3 = colorTrack and Color3.new(1, 1, 1) or T.Track, Active = true, ZIndex = 16,
					Text = "", AutoButtonColor = false,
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
					fill = Core.mk("Frame", { BackgroundColor3 = T.PanelDark, ZIndex = 17, Size = UDim2.new(0, 0, 1, 0) }, track)
					Core.corner(fill, 6)
					Core.grad(fill, 230)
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
				local trackDrag = false
				track.InputBegan:Connect(function(input)
					if trackDrag or anyTrackDrag then return end
					if Core.inGrip(track, input) then return end
					if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
						trackDrag = true
						anyTrackDrag = true
						local myStop = nil
						local okP, sp = pcall(S.Input.Poll, input, function(inp)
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
						end, function(preempted)
							trackDrag = false
							anyTrackDrag = false
							for ti = #trackStops, 1, -1 do if trackStops[ti] == myStop then table.remove(trackStops, ti) end end
							lockScroll(-1)
							if not preempted then commit() end
						end)
						if okP and sp then
							myStop = sp
							table.insert(trackStops, myStop)
							lockScroll(1)
						else
							trackDrag = false
							anyTrackDrag = false
						end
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
				Core.corner(pb, 8)
				Core.stroke(pb, 0.55)
				pb.Activated:Connect(function()
					if anyTrackDrag then return end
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
			Core.corner(hexBox, 8)
			Core.stroke(hexBox, 0.8)
			hexBox.Focused:Connect(function() hexEditing = true end)
			hexBox.FocusLost:Connect(function(enter)
				hexEditing = false
				if anyTrackDrag then return end
				do
					local h = string.gsub(hexBox.Text, "#", "")
					local r, g, b = string.match(h, "^(%x%x)(%x%x)(%x%x)$")
					if r then
						col = Color3.fromRGB(tonumber(r, 16), tonumber(g, 16), tonumber(b, 16))
						paint()
						commit()
					else
						lastPaintKey = nil
						paint()
					end
				end
			end)
			lastPaintKey = nil
		end

		local open = false
		local hideToken = 0
		swatch.Activated:Connect(function()
			if anyTrackDrag then return end
			open = not open
			hideToken += 1
			local target = UDim2.new(1, 0, 0, rowH(baseH) + (open and 254 or 0))
			f:SetAttribute("Extra", open and 254 or 0)
			if open then
				buildPanel() paint()
				panel.Visible = true
				S.Tween(f, { Size = target }, 0.25, Enum.EasingStyle.Quint)
			elseif panel.Visible then
				local tk = hideToken
				S.Tween(f, { Size = target }, 0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
				S.Delay(0.17, function()
					if hideToken == tk and not open then panel.Visible = false end
				end)
			else
				f.Size = target
			end
		end)
		paint()
		if opt.Flag then
			regRef(f, function()
				local sv = S.Store.Get(opt.Flag, nil)
				local sc = savedColor(sv)
				if sc then
					col = sc
					alpha = (type(sv[4]) == "number" and sv[4] == sv[4]) and math.clamp(sv[4] / 255, 0, 1) or 1
				else
					col = asColor(opt.Default) or Color3.fromRGB(20, 20, 20)
					alpha = 1
				end
				paint()
				lastSent = nil
				commit()
			end)
		end
		syncFlag(f, opt.Flag, function(v)
			local sc = savedColor(v)
			if sc then
				local na = (type(v[4]) == "number" and v[4] == v[4]) and math.clamp(v[4] / 255, 0, 1) or alpha
				if sc ~= col or na ~= alpha then col = sc alpha = na paint() lastSent = { math.floor(sc.R * 255 + 0.5), math.floor(sc.G * 255 + 0.5), math.floor(sc.B * 255 + 0.5), math.floor(na * 255 + 0.5) } end
			end
		end)
		depend(f, opt)
		tooltip(f, opt)
		local obj = { Frame = f }
		function obj.Set(c, silent, a)
			local nc = asColor(c)
			if not nc then return end
			col = nc
			if type(a) == "number" and a == a then alpha = math.clamp(a, 0, 1) end
			paint()
			commit(silent)
		end
		function obj.Get() return col, alpha end
		lastSent = { math.floor(col.R * 255 + 0.5), math.floor(col.G * 255 + 0.5), math.floor(col.B * 255 + 0.5), math.floor(alpha * 255 + 0.5) }
		fire(opt.Callback, col, alpha)
		f.Destroying:Connect(function()
			for _, st in ipairs(trackStops) do pcall(st, false) end
		end)
		attachVis(f, obj)
		return Core.dualize(obj)
	end

	return P
end
