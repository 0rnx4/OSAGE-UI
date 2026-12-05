local S = select(1, ...) or _G.__OSAGE
local Core = S.Core
local T = S.Theme
local Players = game:GetService("Players")

local Window = {}
S.Window = Window

function Window.Create(opts)
	opts = opts or {}
	if S.Windows then
		for i = #S.Windows, 1, -1 do
			local ow = S.Windows[i]
			if not ow.Gui or not ow.Gui.Parent then
				if ow._teardown then pcall(ow._teardown) end
				if S.Windows[i] == ow then table.remove(S.Windows, i) end
			end
		end
	end
	if opts.Config and not (S.Windows and #S.Windows > 0) then S.Store.SetProfile(opts.Config, true) end
	local cfg = {
		Title = (type(opts.Title) == "string") and opts.Title or S.Settings.Title,
		Subtitle = (type(opts.Subtitle) == "string") and opts.Subtitle or S.Settings.Subtitle,
	}
	local parent = Core.clampGuiParent(Players.LocalPlayer)
	Core.destroyStale("OSAGE UI")
	for _, old in ipairs(parent and parent:GetChildren() or {}) do
		if old.Name == "OSAGE UI" and old:IsA("ScreenGui") then
			local live = false
			for _, w in ipairs(S.Windows or {}) do
				if w.Gui == old then live = true break end
			end
			if not live then old:Destroy() end
		end
	end

	local gui = Core.mk("ScreenGui", { Name = "OSAGE UI", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 50 }, parent)
	local cam = workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(1024, 768)
	local compact, _ = S.Input.Get()
	local winW = compact and (vp.X - 16) or math.min(440, vp.X - 24)
	local winH = compact and (vp.Y - 230) or math.min(320, vp.Y - 90)
	winW = math.max(320, winW)
	winH = math.max(300, winH)
	if vp.X > 120 then winW = math.min(winW, vp.X - 8) end
	if vp.Y > 120 then winH = math.min(winH, vp.Y - 8) end
	local desiredW, desiredH = winW, winH

	local win = Core.mk("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(0, winW, 0, winH), BackgroundColor3 = T.Bg, ClipsDescendants = true, ZIndex = 10,
	}, gui)
	Core.corner(win, 20)
	Core.strokeFx(win, 0.45)
	local winScale = Core.mk("UIScale", { Scale = 1 }, win)

	local bgSrc = Core.bgSourceFor(opts.BackgroundAssetId, opts.BackgroundFile)
	local iconSrc = Core.iconSource()
	local bgImg = Core.mk("ImageLabel", {
		Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Image = bgSrc,
		ScaleType = Enum.ScaleType.Crop, ImageTransparency = 0.5, ZIndex = 11,
	}, win)
	bgImg:SetAttribute("NoThemeImg", true)
	Core.corner(bgImg, 20)
	Core.grad(bgImg, 168)
	local veil = Core.mk("Frame", {
		Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = T.Veil,
		BackgroundTransparency = (S.Theme.VeilA and S.Theme.VeilA[S.Theme.Current]) or 0.85, ZIndex = 12,
	}, win)
	Core.corner(veil, 20)
	Core.mk("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.45),
			NumberSequenceKeypoint.new(0.45, 0.8),
			NumberSequenceKeypoint.new(1, 0.95),
		}),
	}, veil)
	local bgRef = { Img = bgImg, Veil = veil }

	local header = Core.mk("Frame", {
		Size = UDim2.new(1, 0, 0, 42), BackgroundTransparency = 1, BorderSizePixel = 0,
		ClipsDescendants = true, ZIndex = 13, Active = true,
	}, win)
	local headerBg = Core.mk("Frame", {
		Size = UDim2.new(1, 0, 0, 42 + 18), BackgroundColor3 = T.Header, BackgroundTransparency = 0.5,
		BorderSizePixel = 0, ZIndex = 13,
	}, header)
	Core.corner(headerBg, 20)
	Core.sheen(header, 20)
	Core.mk("Frame", {
		AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = T.Line, BackgroundTransparency = 0.55, BorderSizePixel = 0, ZIndex = 14,
	}, header)
	local titleX = 14
	if iconSrc ~= "" then
		local chip = Core.mk("ImageLabel", {
			Position = UDim2.new(0, 8, 0, 5), Size = UDim2.new(0, 32, 0, 32), BackgroundColor3 = T.PanelDark,
			BackgroundTransparency = 0.3, Image = iconSrc, ScaleType = Enum.ScaleType.Crop, ZIndex = 14,
		}, header)
		chip:SetAttribute("NoThemeImg", true)
		Core.corner(chip, 8)
		titleX = 48
	end
	local titleLbl = Core.mk("TextLabel", {
		Position = UDim2.new(0, titleX, 0, 0), Size = UDim2.new(0, 180 - (titleX - 14), 0, 27), BackgroundTransparency = 1,
		Text = cfg.Title, TextColor3 = T.HeaderText, Font = Enum.Font.BuilderSansBold, TextSize = 24, Active = true,
		TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 14,
	}, header)
	local verText = "v" .. tostring((S.Lib and S.Lib.Version) or "2.19")
	local function subFull(v) return (v ~= "" and (v .. "   ") or "") .. verText end
	local subText = subFull(cfg.Subtitle)
	local subLbl = Core.mk("TextLabel", {
		Position = UDim2.new(0, titleX, 0, 25), Size = UDim2.new(0, 180 - (titleX - 14), 0, 17), BackgroundTransparency = 1,
		Text = subText, TextColor3 = T.HeaderSub, Font = Enum.Font.BuilderSans, TextSize = 17, Active = true,
		TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 14,
	}, header)

	local search = Core.mk("TextBox", {
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, (opts.DesignButton == false) and -76 or -144, 0.5, 0),
		Size = UDim2.new(0, 110, 0, 24), BackgroundColor3 = T.Panel, BackgroundTransparency = 0.4,
		Text = "", PlaceholderText = "検索", PlaceholderColor3 = T.Sub, TextColor3 = T.Text,
		Font = Enum.Font.BuilderSans, TextSize = 12, ClearTextOnFocus = false, ZIndex = 14,
	}, header)
	Core.corner(search, 8)
	Core.stroke(search, 0.8)
	search.Focused:Connect(function() S.Tween(search, { BackgroundTransparency = 0.22 }, 0.12) end)
	search.FocusLost:Connect(function() S.Tween(search, { BackgroundTransparency = 0.4 }, 0.12) end)
	Core.grad(search, 215)

	local function headBtn(txt, off, color)
		local b = Core.mk("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, off, 0.5, 0),
			Size = UDim2.new(0, 28, 0, 28), BackgroundColor3 = T.Panel, BackgroundTransparency = 0.4,
			Text = txt, TextColor3 = color, Font = Enum.Font.BuilderSansBold, TextSize = 15, ZIndex = 14,
		}, header)
		Core.corner(b, 8)
		b.MouseEnter:Connect(function() S.Tween(b, { BackgroundTransparency = 0.22 }, 0.1) end)
		b.MouseLeave:Connect(function() S.Tween(b, { BackgroundTransparency = 0.4 }, 0.1) end)
		return b
	end
	local minBtn = headBtn("-", -42, T.Text)
	local closeBtn = headBtn("X", -8, Color3.fromRGB(170, 30, 30))
	local tabsRef, designTab, designPrev, designBtn, buildDesignFn, closeDesignFn, syncDesignFn
	local designCtl = {}
	if opts.DesignButton ~= false then
		designBtn = Core.mk("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -76, 0.5, 0),
			Size = UDim2.new(0, 62, 0, 26), BackgroundColor3 = T.Panel, BackgroundTransparency = 0.4,
			Text = "デザイン", TextColor3 = T.Text, Font = Enum.Font.BuilderSansBold, TextSize = 12, ZIndex = 14,
		}, header)
		Core.corner(designBtn, 13)
		designBtn.MouseEnter:Connect(function() S.Tween(designBtn, { BackgroundTransparency = 0.22 }, 0.1) end)
		designBtn.MouseLeave:Connect(function() S.Tween(designBtn, { BackgroundTransparency = 0.4 }, 0.1) end)
		designBtn.Activated:Connect(function()
			if not designTab then return end
			if designTab.Page.Visible then
				if closeDesignFn then closeDesignFn() end
			else
				if buildDesignFn then buildDesignFn() end
				if designCtl.refreshCfg then pcall(designCtl.refreshCfg) end
				if tabsRef then for _, t in ipairs(tabsRef) do if t.Page.Visible then designPrev = t end end end
				designTab.Select()
			end
		end)
	end

	local function layoutHeader(w)
		local sw = math.clamp(math.floor(w * 0.28), 64, 110)
		local tw = math.max(40, w - titleX - ((opts.DesignButton == false) and 86 or 148) - sw - 8)
		search.Size = UDim2.new(0, sw, 0, 24)
		titleLbl.Size = UDim2.new(0, tw, 0, 27)
		subLbl.Size = UDim2.new(0, tw, 0, 15)
	end

	local strip = Core.mk("Frame", {
		Position = UDim2.new(0, 0, 0, 42), Size = UDim2.new(1, 0, 0, 38),
		BackgroundColor3 = T.PanelDark, BackgroundTransparency = 0.5, ZIndex = 13, Visible = false,
	}, win)
	local sidebar = Core.mk("Frame", {
		Position = UDim2.new(0, 0, 0, 42), Size = UDim2.new(0, 136, 1, -42),
		BackgroundTransparency = 1, BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 13,
	}, win)
	local sidebarBg = Core.mk("Frame", {
		Position = UDim2.new(0, 0, 0, -18), Size = UDim2.new(1, 18, 1, 18),
		BackgroundColor3 = T.Side, BackgroundTransparency = 0.5, BorderSizePixel = 0, ZIndex = 13,
	}, sidebar)
	Core.corner(sidebarBg, 20)
	Core.grad(sidebarBg, 228)
	Core.mk("Frame", {
		AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.new(0, 1, 1, 0),
		BackgroundColor3 = T.Line, BackgroundTransparency = 0.55, BorderSizePixel = 0, ZIndex = 14,
	}, sidebar)
	local tabHolder = Core.mk("ScrollingFrame", {
		BackgroundTransparency = 1, ZIndex = 14, BorderSizePixel = 0, ScrollBarThickness = 0,
		CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, sidebar)
	local tabLayout = Core.mk("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, tabHolder)

	local pageHolder = Core.mk("Frame", { BackgroundTransparency = 1, ZIndex = 13 }, win)

	local floatBtn = Core.mk("ImageButton", {
		AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 12), Size = UDim2.new(0, 48, 0, 48),
		BackgroundColor3 = T.PanelDark, BackgroundTransparency = 0.05,
		Image = iconSrc, ScaleType = Enum.ScaleType.Crop, Visible = false, ZIndex = 40,
	}, gui)
	floatBtn:SetAttribute("NoThemeImg", true)
	Core.corner(floatBtn, 13)
	Core.stroke(floatBtn, 0.45)
	local floatScale = Core.mk("UIScale", { Scale = 1 }, floatBtn)
	if iconSrc == "" then
		Core.mk("TextLabel", {
			Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "OS", TextColor3 = T.TextOnDark,
			Font = Enum.Font.BuilderSansBold, TextSize = 16, ZIndex = 41,
		}, floatBtn)
	end

	local function clampPos(pos, h, margin)
		local camNow = workspace.CurrentCamera
		local v = camNow and camNow.ViewportSize or Vector2.new(1024, 768)
		if v.X <= 120 or v.Y <= 120 then return pos end
		local sc = math.max(0.05, winScale.Scale)
		local cx = pos.X.Scale * v.X + pos.X.Offset * sc
		local cy = pos.Y.Scale * v.Y + pos.Y.Offset * sc
		if win.Size.X.Offset * sc >= v.X then cx = v.X / 2 else cx = math.clamp(cx, margin, v.X - margin) end
		if win.Size.Y.Offset * sc >= v.Y then cy = v.Y / 2 else cy = math.clamp(cy, h, v.Y - margin) end
		return UDim2.new(pos.X.Scale, (cx - pos.X.Scale * v.X) / sc, pos.Y.Scale, (cy - pos.Y.Scale * v.Y) / sc)
	end


	local dragStops = {}
	local dragBusy = false
	local function trackDrag(input, onMove, onEnd)
		if dragBusy then return end
		dragBusy = true
		local stop
		stop = S.Input.Poll(input, onMove, function(cancelled)
			dragStops[stop] = nil
			dragBusy = false
			if onEnd then onEnd(cancelled) end
		end)
		dragStops[stop] = true
	end
	local function stopAllDrags()
		local stops = {}
		for stop in pairs(dragStops) do table.insert(stops, stop) end
		for _, stop in ipairs(stops) do pcall(stop, true) end
	end
	gui.Destroying:Connect(stopAllDrags)

	local lib
	local promptClose = nil
	local promptOverlay = nil
	local isOpen = true
	local dragEnabled = true
	local winRegistered = false
	local baseScale = 1
	local lastGen = -1
	local function setOpen(open)
		if isOpen == open then return end
		isOpen = open
		win.Visible = open
		floatBtn.Visible = not open
		if not open then stopAllDrags() end
		if promptOverlay then promptOverlay.Visible = open end
		if not open and S.Anim then S.Anim.popScale(floatScale, 0.5, 1, 0.15) end
		if open then
			winScale.Scale = baseScale * 0.95
			S.Tween(winScale, { Scale = baseScale }, 0.3, Enum.EasingStyle.Quint)
			local gen = S.Store.Gen or 0
			if gen ~= lastGen then
				lastGen = gen
				local refs = {}
				for i, fn in ipairs(S.Refreshers) do refs[i] = fn end
				for _, fn in ipairs(refs) do
					local ok = pcall(fn)
					if not ok and S.Err then S.Err.note("refresh") end
				end
			end
			if opts.OnOpen then pcall(opts.OnOpen) end
		else
			if opts.OnClose then pcall(opts.OnClose) end
		end
	end
	minBtn.Activated:Connect(function() setOpen(false) end)
	floatBtn.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			S.Tween(floatScale, { Scale = 0.9 }, 0.08)
			local startPos = floatBtn.Position
			local startIn = input.Position
			local moved = false
			trackDrag(input, function(i)
				local d = i.Position - startIn
				if dragEnabled and math.abs(d.X) + math.abs(d.Y) > 8 then moved = true end
				local np = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
				local cam2 = workspace.CurrentCamera
				local v2 = cam2 and cam2.ViewportSize or Vector2.new(1024, 768)
				if v2.X > 120 and v2.Y > 120 then
					np = UDim2.new(np.X.Scale, math.clamp(np.X.Offset + np.X.Scale * v2.X, 24, v2.X - 24) - np.X.Scale * v2.X, np.Y.Scale, math.clamp(np.Y.Offset + np.Y.Scale * v2.Y, 0, v2.Y - 48) - np.Y.Scale * v2.Y)
				end
				if dragEnabled then floatBtn.Position = np end
			end, function(cancelled)
				S.Tween(floatScale, { Scale = 1 }, 0.12)
				if not cancelled and not moved then setOpen(true) end
			end)
		end
	end)
	closeBtn.Activated:Connect(function()
		lib.Prompt({
			Text = "本当に消しますか？",
			Buttons = {
				{ Text = "やめる" },
				{ Text = "消す", Callback = function() gui:Destroy() end },
			},
		})
	end)

	local function dragify(handle)
		handle.InputBegan:Connect(function(input)
			if not dragEnabled then return end
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				local startPos = win.Position
				local startIn = input.Position
				trackDrag(input, function(i)
					local d = (i.Position - startIn) / math.max(0.05, winScale.Scale)
					local np2 = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
					win.Position = clampPos(np2, win.Size.Y.Offset * winScale.Scale / 2, 60)
				end, nil)
			end
		end)
	end
	dragify(header)
	dragify(titleLbl)
	dragify(subLbl)

	local tabs = {}
	tabsRef = tabs
	local tabGroupLabels = {}
	local lastTabGroup = nil
	lib = { Tabs = tabs, Gui = gui, Scale = winScale }
	local winTheme = T.Current

	local function relayout()
		local camNow = workspace.CurrentCamera
		if camNow then vp = camNow.ViewportSize end
		local cs = win.Size
		local sc = math.max(0.5, winScale.Scale)
		local targetW = desiredW or cs.X.Offset
		local targetH = desiredH or cs.Y.Offset
		local nw = (vp.X > 120) and math.min(targetW, math.max(220, (vp.X - 8) / sc)) or targetW
		local nh = (vp.Y > 120) and math.min(targetH, math.max(180, (vp.Y - 8) / sc)) or targetH
		if nw ~= cs.X.Offset or nh ~= cs.Y.Offset then win.Size = UDim2.new(0, nw, 0, nh) end
		layoutHeader(nw)
		local isCompact = S.Input.Compact
		if isCompact then
			sidebar.Visible = false
			strip.Visible = true
			tabHolder.Parent = strip
			tabHolder.Position = UDim2.new(0, 6, 0, 4)
			tabHolder.Size = UDim2.new(1, -12, 1, -8)
			tabLayout.FillDirection = Enum.FillDirection.Horizontal
			for _, gl in ipairs(tabGroupLabels) do gl.Visible = false end
			tabHolder.AutomaticCanvasSize = Enum.AutomaticSize.X
			pageHolder.Position = UDim2.new(0, 0, 0, 80)
			pageHolder.Size = UDim2.new(1, 0, 1, -80)
		else
			sidebar.Visible = true
			strip.Visible = false
			tabHolder.Parent = sidebar
			tabHolder.Position = UDim2.new(0, 8, 0, 10)
			tabHolder.Size = UDim2.new(1, -16, 1, -20)
			tabLayout.FillDirection = Enum.FillDirection.Vertical
			for _, gl in ipairs(tabGroupLabels) do gl.Visible = true end
			tabHolder.AutomaticCanvasSize = Enum.AutomaticSize.Y
			pageHolder.Position = UDim2.new(0, 136, 0, 42)
			pageHolder.Size = UDim2.new(1, -136, 1, -42)
		end
		for _, t in ipairs(tabs) do
			if isCompact then
				t.Button.Size = UDim2.new(0, 88, 1, 0)
			else
				t.Button.Size = UDim2.new(1, 0, 0, 34)
			end
		end
		S.Elements.ResizeAll()
	end

	local tabPill, currentTab = nil, nil
	local function ensurePill(btn)
		if tabPill then return end
		tabPill = Core.mk("Frame", {
			Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = T.Line, BackgroundTransparency = 1,
			BorderSizePixel = 0, ZIndex = 15, Visible = false,
		}, btn)
		Core.corner(tabPill, 10)
		local pillStroke = Core.stroke(tabPill, 0.55)
		pillStroke.Transparency = 0.92
	end
	local function showPill(tab, dir)
		ensurePill(tab.Button)
		tabPill.Parent = tab.Button
		tabPill.Visible = true
		tabPill.Position = UDim2.new(0, dir * 18, 0, 0)
		S.Tween(tabPill, { Position = UDim2.new(0, 0, 0, 0), BackgroundTransparency = 0.87 }, 0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
	end
	local function ghostPill(tab)
		ensurePill(tab.Button)
		if tabPill.Parent ~= tab.Button then
			tabPill.Parent = tab.Button
			tabPill.Position = UDim2.new(0, 0, 0, 0)
		end
		tabPill.Visible = true
		S.Tween(tabPill, { BackgroundTransparency = 0.94 }, 0.1)
	end
	local function hidePill()
		if tabPill then tabPill.Visible = false end
	end

	local function makeTab(name, icon, order)
		local btn = Core.mk("TextButton", {
			BackgroundColor3 = T.Panel, BackgroundTransparency = 1, AutoButtonColor = false, Text = "",
			LayoutOrder = order * 10, ZIndex = 15,
		}, tabHolder)
		Core.corner(btn, 10)
		local btnStroke = Core.stroke(btn, 0.6)
		btnStroke.Transparency = 1
		local mark = nil
		local iconImg = nil
		if type(icon) == "number" then iconImg = "rbxassetid://" .. tostring(icon)
		elseif type(icon) == "string" and icon ~= "" then iconImg = icon end
		if iconImg then
			mark = Core.mk("ImageLabel", {
				AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 8, 0.5, 0), Size = UDim2.new(0, 16, 0, 16),
				BackgroundTransparency = 1, Image = iconImg, ImageColor3 = T.SubOnDark, ZIndex = 16,
			}, btn)
		else
			mark = Core.mk("Frame", {
				AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 11, 0.5, 0), Size = UDim2.new(0, 6, 0, 6),
				BackgroundColor3 = T.Text, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 16,
			}, btn)
			Core.corner(mark, 2)
		end
		local label = Core.mk("TextLabel", {
			Position = UDim2.new(0, 26, 0, 0), Size = UDim2.new(1, -34, 1, 0), BackgroundTransparency = 1,
			Text = name, TextColor3 = T.SubOnDark, Font = Enum.Font.BuilderSans, TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 16,
		}, btn)
		if S.Anim then
			S.Delay((math.min(order, 8) - 1) * 0.04, function()
				if not mark.Parent then return end
				S.Anim.nudge(mark, -6, 0, 0.16)
				S.Anim.nudge(label, -6, 0, 0.16)
			end)
		end
		local badge = Core.mk("TextLabel", {
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -6, 0, 4), Size = UDim2.new(0, 20, 0, 14),
			BackgroundColor3 = T.PanelDark, TextColor3 = T.TextOnDark, Font = Enum.Font.BuilderSansBold,
			TextSize = 10, ZIndex = 17, Visible = false, Text = "",
		}, btn)
		Core.corner(badge, 7)
		local page = Core.mk("ScrollingFrame", {
			Size = UDim2.new(1, -8, 1, -8), Position = UDim2.new(0, 4, 0, 4),
			BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4,
			ScrollBarImageColor3 = T.Line, CanvasSize = UDim2.new(0, 0, 0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false, ZIndex = 14,
		}, pageHolder)
		page.ScrollBarImageTransparency = 0.45
		local sbToken = 0
		page:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
			page.ScrollBarImageTransparency = 0
			sbToken += 1
			local tk = sbToken
			S.Delay(0.9, function()
				if sbToken == tk and page.Parent then page.ScrollBarImageTransparency = 0.45 end
			end)
		end)
		Core.mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, page)
		Core.mk("UIPadding", { PaddingTop = UDim.new(0, 1), PaddingLeft = UDim.new(0, 1), PaddingRight = UDim.new(0, 2), PaddingBottom = UDim.new(0, 26) }, page)
		local tab = { Button = btn, Page = page, Name = name, Stroke = btnStroke, Label = label, Order = order, Mark = mark, Badge = badge }
		local function deselect(t)
			t.Page.Visible = false
			if tabPill and tabPill.Parent == t.Button and t ~= currentTab then hidePill() end
			if t.Label then
				t.Label.TextColor3 = T.SubOnDark
				t.Label.Font = Enum.Font.BuilderSans
			end
			if t.Mark then
				if t.Mark:IsA("ImageLabel") then t.Mark.ImageColor3 = T.SubOnDark
				else t.Mark.BackgroundTransparency = 1 end
			end
		end
		local function select()
			if currentTab == tab then return end
			local dir = 0
			if currentTab then dir = (order > currentTab.Order) and 1 or -1 end
			for _, t in ipairs(tabs) do deselect(t) end
			currentTab = tab
			page.Visible = true
			if S.Anim then S.Anim.nudge(page, 10, 6, 0.25, Enum.EasingStyle.Quint) end
			showPill(tab, dir)
			label.TextColor3 = T.Text
			label.Font = Enum.Font.BuilderSansBold
			if mark:IsA("ImageLabel") then mark.ImageColor3 = T.Text
			else mark.BackgroundTransparency = 0 end
		end
		function tab.SetBadge(a, b)
			local v
			if a == tab then v = b else v = a end
			if v == nil or v == false or v == 0 or v == "" then badge.Visible = false return end
			badge.Text = tostring(v)
			badge.Visible = true
		end
		tab.Select = select
		btn.Activated:Connect(select)
		btn.MouseEnter:Connect(function() if not page.Visible then ghostPill(tab) end end)
		btn.MouseLeave:Connect(function()
			if not page.Visible and tabPill and tabPill.Parent == btn then
				if currentTab and currentTab ~= tab then
					showPill(currentTab, 0)
				else
					hidePill()
				end
			end
		end)
		return tab
	end

	local firstUserTab = true
	local userTabCount = 0
	function lib.Tab(a, b, c, d)
		if not gui.Parent then return end
		local name, icon, group
		if type(a) == "table" then
			name, icon, group = b, c, d
		else
			name, icon, group = a, b, c
		end
		if type(name) == "number" then name = tostring(name) elseif type(name) ~= "string" then name = "" end
		if type(group) == "string" and group ~= "" and group ~= lastTabGroup then
			lastTabGroup = group
			local gl = Core.mk("TextLabel", {
				Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, Text = group,
				TextColor3 = T.SubOnDark, Font = Enum.Font.BuilderSansBold, TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = (userTabCount + 1) * 10 - 5, ZIndex = 15,
			}, tabHolder)
			Core.mk("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingTop = UDim.new(0, 7) }, gl)
			table.insert(tabGroupLabels, gl)
		end
		userTabCount += 1
		local tab = makeTab(name, icon, userTabCount)
		table.insert(tabs, tab)
		if firstUserTab then firstUserTab = false tab.Select() end
		relayout()
		local api = S.Elements.New(tab.Page)
		api.Select = function() if tab.Button.Visible then tab.Select() end end
		api.SetVisible = function(a, b)
			local v
			if a == api then v = b else v = a end
			local show = v and true or false
			tab.Button.Visible = show
			if show and currentTab == nil then tab.Select() end
			if not show and designPrev == tab then designPrev = nil end
			if not show and tab.Page.Visible then
				local fell = false
				for _, t in ipairs(tabs) do
					if t ~= tab and t.Button.Visible then t.Select() fell = true break end
				end
				if not fell then
					tab.Page.Visible = false
					if currentTab == tab then currentTab = nil end
					if tabPill then tabPill.Visible = false end
				end
			end
		end
		api.SetBadge = function(a, b)
			local v = a
			if a == api then v = b end
			tab.SetBadge(v)
		end
		return api
	end

	if designBtn then
		local dtab = makeTab("デザイン", nil, 999)
		table.insert(tabs, dtab)
		dtab.Button.Visible = false
		designTab = dtab
		closeDesignFn = function()
			local target = nil
			if designPrev and designPrev ~= designTab and designPrev.Button.Visible then target = designPrev end
			if not target then
				for _, t in ipairs(tabs) do
					if t ~= designTab and t.Button.Visible then target = t break end
				end
			end
			if target then
				target.Select()
			else
				if designTab.Label then
					designTab.Label.TextColor3 = T.SubOnDark
					designTab.Label.Font = Enum.Font.BuilderSans
				end
				if designTab.Mark then
					if designTab.Mark:IsA("ImageLabel") then designTab.Mark.ImageColor3 = T.SubOnDark
					else designTab.Mark.BackgroundTransparency = 1 end
				end
				designTab.Page.Visible = false
				if currentTab == designTab then currentTab = nil end
				if tabPill then tabPill.Visible = false end
			end
		end
		local designHomeTheme = winTheme
		local designBuilt = false
		local designBuildBody
		buildDesignFn = function()
			if designBuilt then return end
			local before = {}
			before[dtab.Page] = true
			for _, d in ipairs(dtab.Page:GetDescendants()) do before[d] = true end
			local okB, errB = pcall(function() designBuildBody() end)
			if okB then
				designBuilt = true
			else
				pcall(function() warn("OSAGE UI design:", tostring(errB)) end)
				if S.Err then S.Err.note("element") end
				for _, d in ipairs(dtab.Page:GetDescendants()) do
					if not before[d] and d.Parent and before[d.Parent] then d:Destroy() end
				end
			end
		end
		designBuildBody = function()
			local dapi = S.Elements.New(dtab.Page)
			local building = true
			local function mk(fn)
				local ok, r = pcall(fn)
				if ok then return r end
				if S.Err then S.Err.note("element") end
				return nil
			end
			mk(function() dapi.Button({ Text = "← 戻る", Callback = function()
				if closeDesignFn then closeDesignFn() end
			end }) end)
			mk(function() dapi.Label({ Text = "背景と大きさ" }) end)
			designCtl.scale = mk(function() return dapi.Slider({ Text = "大きさ", Min = 0.5, Max = 2, Step = 0.05, Decimals = 2, Default = baseScale, Callback = function(v)
				if not building then lib.SetScale(v) end
			end }) end)
			designCtl.bg = mk(function() return dapi.Dropdown({ Text = "背景の見せ方", Options = { "通常", "薄く", "オフ" }, Default = (lib._bg and lib._bg.Mode) or "通常", Callback = function(v)
				if not building then lib.SetBackground(v) end
			end }) end)
			designCtl.veil = mk(function() return dapi.Slider({ Text = "ベールの濃さ", Min = 0, Max = 1, Step = 0.02, Decimals = 2, Default = (lib._bg and lib._bg.Veil and lib._bg.Veil.BackgroundTransparency) or 0.85, Callback = function(v)
				if not building then lib.SetVeil(v) end
			end }) end)
			mk(function() dapi.Label({ Text = "テーマ" }) end)
			local themeNames = { "ガラス", "モノクロ", "ダーク", "ライト", "ミッドナイト" }
			local seenT = {}
			for _, n in ipairs(themeNames) do seenT[n] = true end
			for n in pairs(T.Palettes or {}) do
				if not seenT[n] then table.insert(themeNames, n) seenT[n] = true end
			end
			local ddTheme = mk(function() return dapi.Dropdown({ Text = "テーマ", Options = themeNames, Default = winTheme, Callback = function(v)
				if not building then lib.SetTheme(v) end
			end }) end)
			designCtl.theme = ddTheme
			mk(function() dapi.Label({ Text = "自分の色（変えると「カスタム」になる）" }) end)
			local pal0 = T.Palettes[winTheme] or T.Palettes["ガラス"]
			local cpPanel, cpAccent, cpText, cpBg
			local function applyCustom()
				if building then return end
				if not (cpPanel and cpAccent and cpText and cpBg) then return end
				local cols = { Panel = cpPanel:Get(), PanelDark = cpAccent:Get(), Text = cpText:Get(), Bg = cpBg:Get() }
				local prevPal = T.Palettes["カスタム"]
				local okR = S.Lib.RegisterTheme("カスタム", cols)
				if not okR then return end
				if not seenT["カスタム"] then
					seenT["カスタム"] = true
					table.insert(themeNames, "カスタム")
				end
				for n in pairs(T.Palettes or {}) do
					if not seenT[n] then table.insert(themeNames, n) seenT[n] = true end
				end
				if ddTheme then ddTheme:SetOptions(themeNames) end
				if prevPal then lib.SetTheme("カスタム", prevPal) else lib.SetTheme("カスタム") end
				cpPanel:Set(cols.Panel, true)
				cpAccent:Set(cols.PanelDark, true)
				cpText:Set(cols.Text, true)
				cpBg:Set(cols.Bg, true)
				if ddTheme then ddTheme:Set("カスタム", true) end
			end
			cpPanel = mk(function() return dapi.ColorPicker({ Text = "カードの色", Default = pal0.Panel, Callback = applyCustom }) end)
			cpAccent = mk(function() return dapi.ColorPicker({ Text = "アクセント", Default = pal0.PanelDark, Callback = applyCustom }) end)
			cpText = mk(function() return dapi.ColorPicker({ Text = "文字の色", Default = pal0.Text, Callback = applyCustom }) end)
			cpBg = mk(function() return dapi.ColorPicker({ Text = "背景の色", Default = pal0.Bg, Callback = applyCustom }) end)
			designCtl.pickers = {}
			if cpPanel then designCtl.pickers.Panel = cpPanel end
			if cpAccent then designCtl.pickers.PanelDark = cpAccent end
			if cpText then designCtl.pickers.Text = cpText end
			if cpBg then designCtl.pickers.Bg = cpBg end
			mk(function() dapi.Button({ Text = "デザインをリセット", Callback = function()
				lib.ResetDesign()
			end }) end)
			mk(function() dapi.Label({ Text = "設定プロファイル" }) end)
			local function unescapeName(esc)
				local out = {}
				local i = 1
				while i <= #esc do
					local c = string.sub(esc, i, i)
					if c == "_" then
						local n1, n2 = string.sub(esc, i + 1, i + 1), string.sub(esc, i + 2, i + 2)
						if n1 == "_" then
							out[#out + 1] = "_"
							i += 2
						elseif string.match(n1, "%x") and string.match(n2, "%x") then
							out[#out + 1] = string.char(tonumber(n1 .. n2, 16))
							i += 3
						else
							out[#out + 1] = "_"
							i += 1
						end
					else
						out[#out + 1] = c
						i += 1
					end
				end
				return table.concat(out)
			end
			local function listProfiles()
				local map, displays = {}, {}
				local function addDisp(disp, prof)
					if map[disp] ~= nil then return end
					map[disp] = prof or false
					displays[#displays + 1] = disp
				end
				local found, raws = {}, {}
				if listfiles then
					local okF, files = pcall(listfiles, "")
					if okF and type(files) == "table" then
						for _, f in ipairs(files) do
							if type(f) == "string" then
								local base = string.match(f, "([^/\\]+)$") or f
								if base ~= S.Settings.ConfigFile and string.sub(base, 1, 6) == "osage_" and string.sub(base, -5) == ".json" then
									local esc = string.sub(base, 7, -6)
									local name, viaP = nil, false
									if string.sub(esc, -2) == "_p" and unescapeName(string.sub(esc, 1, -3)) == "config" then
										name = "config"
										viaP = true
									else
										name = unescapeName(esc)
									end
									if name ~= "" then found[name] = true end
									-- Pre-escape-era files carry the RAW profile name as
									-- the filename middle; list it too (SetProfile finds
									-- it through storage's legacy probe).
									if not viaP and esc ~= "" and esc ~= name then raws[#raws + 1] = esc end
								end
							end
						end
					end
				end
				-- A real profile named 標準 must stay reachable: the reserved
				-- default entry takes a qualified label when the name is taken.
				addDisp(found["標準"] and "標準（初期）" or "標準", nil)
				local names = {}
				for n in pairs(found) do names[#names + 1] = n end
				table.sort(names)
				for _, n in ipairs(names) do addDisp(n, n) end
				table.sort(raws)
				for _, n in ipairs(raws) do addDisp(n, n) end
				local cur = S.Store.Profile
				if cur and not found[cur] then addDisp(cur, cur) end
				return displays, map
			end
			local renderCfg
			local cfgRows = {}
			local function clearCfgRows()
				for _, f in ipairs(cfgRows) do pcall(function() f:Destroy() end) end
				cfgRows = {}
			end
			local function profileRow(prof, disp, isCurrent, order)
				local row = Core.mk("Frame", {
					Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = T.Panel, BackgroundTransparency = 0.3,
					LayoutOrder = order, ZIndex = 15,
				}, dtab.Page)
				Core.corner(row, 10)
				Core.mk("TextLabel", {
					Position = UDim2.new(0, 10, 0, 0), Size = UDim2.new(1, -128, 1, 0), BackgroundTransparency = 1,
					Text = isCurrent and (disp .. "（使用中）") or disp, TextColor3 = T.Text,
					Font = Enum.Font.BuilderSansBold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 16,
				}, row)
				local function smallBtn(text, xOff, primary)
					local b = Core.mk("TextButton", {
						AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, xOff, 0.5, 0), Size = UDim2.new(0, 52, 0, 26),
						BackgroundColor3 = primary and T.PanelDark or T.Panel, BackgroundTransparency = primary and 0 or 0.3,
						Text = text, TextColor3 = primary and T.TextOnDark or T.Text,
						Font = Enum.Font.BuilderSansBold, TextSize = 12, ZIndex = 16,
					}, row)
					Core.corner(b, 8)
					return b
				end
				local target = prof
				if target == false then target = nil end
				local loadB = smallBtn("読込", -8, true)
				loadB.Activated:Connect(function()
					S.Store.SetProfile(target)
					renderCfg()
				end)
				if not isCurrent then
					local delB = smallBtn("消す", -68, false)
					delB.TextColor3 = Color3.fromRGB(255, 110, 110)
					delB.Activated:Connect(function()
						lib.Prompt({ Title = "確認", Text = "「" .. disp .. "」を消しますか？", Buttons = {
							{ Text = "やめる" },
							{ Text = "消す", Callback = function()
								if S.Store.DeleteProfile then S.Store.DeleteProfile(target) end
								renderCfg()
							end },
						} })
					end)
				end
				cfgRows[#cfgRows + 1] = row
			end
			renderCfg = function()
				clearCfgRows()
				local displays, map = listProfiles()
				local order = 900
				for _, disp in ipairs(displays) do
					local prof = map[disp]
					profileRow(prof, disp, prof == (S.Store.Profile or false), order)
					order += 1
				end
			end
			designCtl.refreshCfg = renderCfg
			mk(function() return dapi.Button({ Text = "名前を付けて保存", Callback = function()
				lib.Prompt({ Title = "設定を保存", Text = "プロファイル名を入力してください", Input = true, Buttons = {
					{ Text = "やめる" },
					{ Text = "保存", Callback = function(name)
						if S.Store.SaveAs and S.Store.SaveAs(name) then renderCfg() end
					end },
				} })
			end }) end)
			renderCfg()
			building = false
		end
	end

	local applySearch
	local clearBtn = Core.mk("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -4, 0.5, 0),
		Size = UDim2.new(0, 16, 0, 16), BackgroundTransparency = 1, Text = "×",
		TextColor3 = T.Sub, Font = Enum.Font.BuilderSansBold, TextSize = 12,
		Visible = false, ZIndex = 15,
	}, search)
	clearBtn.Activated:Connect(function() search.Text = "" end)
	local searchToken = 0
	local searchWasActive = false
	search:GetPropertyChangedSignal("Text"):Connect(function()
		clearBtn.Visible = search.Text ~= ""
		-- Maintain the global count of windows with an active search so
		-- element creation can skip the search-hook fan-out entirely when
		-- nobody is searching (the overwhelmingly common case).
		local nowActive = search.Text ~= ""
		if nowActive ~= searchWasActive then
			searchWasActive = nowActive
			S._searchActive = (S._searchActive or 0) + (nowActive and 1 or -1)
		end
		searchToken += 1
		local my = searchToken
		local ok = S.Delay(0.15, function()
			if my ~= searchToken or not search.Parent then return end
			if applySearch then applySearch() end
		end)
		if not ok and applySearch then applySearch() end
	end)

	applySearch = function()
		local q = string.lower(search.Text or "")
		local function inWindow(e)
			local node = e
			while node do
				if node == gui then return true end
				node = node.Parent
			end
			return false
		end
		local lowerCache = setmetatable({}, { __mode = "k" })
		local function nameHit(e)
			local low = lowerCache[e]
			if not low then low = string.lower(e:GetAttribute("SearchName") or "") lowerCache[e] = low end
			return string.find(low, q, 1, true) ~= nil
		end
		local function matches(e)
			if nameHit(e) then return true end
			local par = e.Parent
			while par and par ~= pageHolder do
				if par:GetAttribute("SearchName") and nameHit(par) then return true end
				par = par.Parent
			end
			return false
		end
		local mine = {}
		for _, e in ipairs(S.Elements.All) do
			if inWindow(e) then
				table.insert(mine, e)
				local want = q ~= "" and not matches(e)
				if e:GetAttribute("SearchHidden") ~= want then e:SetAttribute("SearchHidden", want) end
			end
		end
		if q ~= "" then
			local unhidden = {}
			for _, e in ipairs(mine) do
				if not e:GetAttribute("SearchHidden") then
					local par = e.Parent
					while par and par ~= pageHolder and not unhidden[par] do
						unhidden[par] = true
						if par:GetAttribute("SearchName") and par:GetAttribute("SearchHidden") ~= false then
							par:SetAttribute("SearchHidden", false)
						end
						par = par.Parent
					end
				end
			end
		end
		for _, e in ipairs(mine) do S.Elements.UpdateVisible(e) end
		local sections = {}
		for _, e in ipairs(mine) do
			local par = e.Parent
			while par and par ~= pageHolder do
				if par:GetAttribute("OsageSectionContent") then
					sections[par] = sections[par] or (q ~= "" and not e:GetAttribute("SearchHidden"))
				end
				par = par.Parent
			end
		end
		for sec, hasMatch in pairs(sections) do
			if q ~= "" and hasMatch then
				sec.Visible = true
				sec:SetAttribute("OsageSearchOpened", true)
			elseif sec:GetAttribute("OsageSearchOpened") then
				sec:SetAttribute("OsageSearchOpened", nil)
				sec.Visible = not sec:GetAttribute("OsageCollapsed")
			end
		end
	end

	S._searchHooks = S._searchHooks or {}
	local searchHook = function(newEl)
		if winRegistered and not gui.Parent then
			if S._searchHooks then
				for i, h in ipairs(S._searchHooks) do
					if h == searchHook then table.remove(S._searchHooks, i) break end
				end
			end
			return
		end
		if search.Text == "" then return end
		if newEl then
			local node = newEl
			local inside = false
			while node do if node == gui then inside = true break end node = node.Parent end
			if not inside then return end
		end
		applySearch()
	end
	table.insert(S._searchHooks, searchHook)

	function lib.Prompt(a, b)
		local opts = (a == lib) and b or a
		if type(opts) ~= "table" then opts = {} end
		if promptClose then promptClose() end
		local overlay = Core.mk("Frame", { Visible = isOpen,
			Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 1, Active = true, ZIndex = 80,
		}, gui)
		overlay:SetAttribute("NoTheme", true)
		promptOverlay = overlay
		promptClose = function()
			if promptOverlay == overlay then promptOverlay = nil end
			overlay:Destroy()
		end
		S.Tween(overlay, { BackgroundTransparency = 0.5 }, 0.25)
		local boxW = math.min(360, win.Size.X.Offset - 32)
		local card = Core.mk("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
			Size = UDim2.new(0, boxW, 0, opts.Input and 194 or 150), BackgroundColor3 = T.Pop, ZIndex = 81,
		}, overlay)
		Core.corner(card, 16)
		Core.strokeFx(card, 0.8)
		local cardScale = Core.mk("UIScale", { Scale = 0.95 }, card)
		S.Tween(cardScale, { Scale = 1 }, 0.25, Enum.EasingStyle.Quint)
		Core.mk("TextLabel", {
			Position = UDim2.new(0, 14, 0, 10), Size = UDim2.new(1, -28, 0, 24), BackgroundTransparency = 1,
			Text = tostring(opts.Title or "確認"), TextColor3 = T.Text, Font = Enum.Font.BuilderSansBold,
			TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 82,
		}, card)
		Core.mk("TextLabel", {
			Position = UDim2.new(0, 14, 0, 38), Size = UDim2.new(1, -28, 0, 52), BackgroundTransparency = 1,
			Text = tostring(opts.Text or ""), TextColor3 = T.Sub, Font = Enum.Font.BuilderSans,
			TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, LineHeight = 1.4,
			TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 82,
		}, card)

		local inputBox = nil
		if opts.Input then
			inputBox = Core.mk("TextBox", {
				Position = UDim2.new(0, 14, 0, 98), Size = UDim2.new(1, -28, 0, 34),
				BackgroundColor3 = T.Panel, BackgroundTransparency = 0.3, Text = tostring(opts.Default or ""),
				PlaceholderText = tostring(opts.Placeholder or ""), PlaceholderColor3 = T.Sub,
				TextColor3 = T.Text, Font = Enum.Font.BuilderSans, TextSize = 13, ZIndex = 82,
				ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left,
			}, card)
			Core.corner(inputBox, 8)
			Core.mk("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, inputBox)
		end
		local holder = Core.mk("Frame", {
			AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 14, 1, -12),
			Size = UDim2.new(1, -28, 0, 36), BackgroundTransparency = 1, ZIndex = 82,
		}, card)
		Core.mk("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right }, holder)
		local function close()
			if promptClose == close then promptClose = nil end
			if promptOverlay == overlay then promptOverlay = nil end
			overlay:Destroy()
		end
		promptClose = close
		local pbuttons = opts.Buttons
		if type(pbuttons) ~= "table" then pbuttons = {} end
		local pfiltered = {}
		for _, b in ipairs(pbuttons) do if type(b) == "table" then pfiltered[#pfiltered + 1] = b end end
		pbuttons = pfiltered
		if #pbuttons == 0 then pbuttons = { { Text = "閉じる" } } end
		local btnW = math.min(96, math.floor((boxW - 28 - (#pbuttons - 1) * 8) / #pbuttons))
		if btnW < 30 then btnW = 30 end
		for i, b in ipairs(pbuttons) do
			local primary = i == #pbuttons
			local btn = Core.mk("TextButton", {
				Size = UDim2.new(0, btnW, 0, 36), BackgroundColor3 = primary and T.PanelDark or T.Panel,
				BackgroundTransparency = primary and 0 or 0.3,
				Text = tostring(b.Text or ""),
				TextColor3 = primary and T.TextOnDark or T.Text, Font = Enum.Font.BuilderSansBold, TextSize = 13,
				LayoutOrder = i, ZIndex = 83,
			}, holder)
			Core.corner(btn, 8)
			if primary then Core.grad(btn, 230) else Core.stroke(btn, 0.6) end
			Core.dip(btn, 0.25, primary and 0 or 0.3)
			btn.Activated:Connect(function()
				close()
				if inputBox then S.Safe(b.Callback, inputBox.Text) else S.Safe(b.Callback) end
			end)
		end
		return close
	end

	local grip = Core.mk("TextButton", {
		AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, 0, 1, 0),
		Size = UDim2.new(0, 40, 0, 40), BackgroundTransparency = 1, Text = "",
		AutoButtonColor = false, ZIndex = 20,
	}, win)
	for i = 0, 1 do
		Core.mk("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 31 - i * 6, 0, 31 - i * 6),
			Size = UDim2.new(0, 12 - i * 4, 0, 3), BackgroundColor3 = T.Sub, BackgroundTransparency = 0.4,
			BorderSizePixel = 0, Rotation = -45, ZIndex = 21,
		}, grip)
	end
	grip.InputBegan:Connect(function(input)
		if not dragEnabled then return end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			local startSize = win.Size
			local startPos = win.Position
			local startIn = input.Position
			trackDrag(input, function(i)
				local sc = math.max(0.5, winScale.Scale)
				local d = (i.Position - startIn) / sc
				local camNow = workspace.CurrentCamera
				local v = camNow and camNow.ViewportSize or Vector2.new(1024, 768)
				local maxW = (v.X > 120) and math.min(980, (v.X - 8) / sc) or 980
				local maxH = (v.Y > 120) and math.min(760, (v.Y - 8) / sc) or 760
				local nw = math.clamp(startSize.X.Offset + d.X, math.min(340, maxW), maxW)
				local nh = math.clamp(startSize.Y.Offset + d.Y, math.min(300, maxH), maxH)
				win.Size = UDim2.new(0, nw, 0, nh)
				desiredW, desiredH = nw, nh
				layoutHeader(nw)
				local moved = UDim2.new(
					startPos.X.Scale, startPos.X.Offset + (nw - startSize.X.Offset) / 2,
					startPos.Y.Scale, startPos.Y.Offset + (nh - startSize.Y.Offset) / 2
				)
				win.Position = clampPos(moved, nh * sc / 2, 60)
			end, nil)
		end
	end)

	function lib.SetTheme(a, b, c)
		local name, from
		if a == lib then name, from = b, c else name, from = a, b end
		from = from or winTheme
		if not gui.Parent then return false end
		if S.Theme.Swap(gui, name, from) then
			winTheme = name
			if lib._bg then
				lib._bg.Veil.BackgroundColor3 = S.Theme.Veil
				if lib._bg.Mode ~= "薄く" then
					lib._bg.Veil.BackgroundTransparency = (S.Theme.VeilA and S.Theme.VeilA[name]) or 0.85
				end
			end
			titleLbl.TextColor3 = S.Theme.HeaderText
			subLbl.TextColor3 = S.Theme.HeaderSub
			sidebarBg.BackgroundColor3 = S.Theme.Side
			if syncDesignFn then syncDesignFn() end
			return true
		end
		return false
	end

	function lib.SetBackground(a, b)
		if not gui.Parent then return end
		local mode = (a == lib) and b or a
		local bg = lib._bg
		if not bg then return end
		bg.Mode = (mode == "オフ" or mode == "薄く") and mode or "通常"
		if mode == "オフ" then
			bg.Img.Visible = false
			bg.Veil.BackgroundTransparency = (S.Theme.VeilA and S.Theme.VeilA[winTheme]) or 0.85
		elseif mode == "薄く" then
			bg.Img.Visible = true
			bg.Img.ImageTransparency = 0.5
			bg.Veil.BackgroundTransparency = 0.92
		else
			bg.Img.Visible = true
			bg.Img.ImageTransparency = 0.5
			bg.Veil.BackgroundTransparency = (S.Theme.VeilA and S.Theme.VeilA[winTheme]) or 0.85
		end
		if designCtl.bg then designCtl.bg:Set(bg.Mode, true) end
		if designCtl.veil then designCtl.veil:Set(bg.Veil.BackgroundTransparency, true) end
	end

	function lib.Toggle()
		if not gui.Parent then return end
		setOpen(not isOpen)
	end

	function lib.SetOpen(a, b)
		if not gui.Parent then return end
		local v
		if a == lib then v = b else v = a end
		setOpen(v and true or false)
	end

	function lib.SetTitle(a, b)
		local v = (a == lib) and b or a
		if type(v) == "string" then titleLbl.Text = v end
	end

	function lib.SetSubtitle(a, b)
		local v
		if a == lib then v = b else v = a end
		if type(v) == "string" then subLbl.Text = subFull(v) end
	end

	function lib.SetDraggable(a, b)
		local v
		if a == lib then v = b else v = a end
		dragEnabled = v and true or false
		if not dragEnabled then stopAllDrags() end
	end

	function lib.SetSize(a, b, c)
		if not gui.Parent then return end
		local w, h
		if a == lib then w, h = b, c else w, h = a, b end
		if (type(w) == "number" and w == w) or (type(h) == "number" and h == h) then stopAllDrags() end
		if type(w) == "number" and w == w then desiredW = math.clamp(math.floor(w), 340, 900) win.Size = UDim2.new(0, desiredW, 0, win.Size.Y.Offset) end
		if type(h) == "number" and h == h then desiredH = math.clamp(math.floor(h), 240, 700) win.Size = UDim2.new(0, win.Size.X.Offset, 0, desiredH) end
		relayout()
	end

	function lib.SetPosition(a, b, c)
		if not gui.Parent then return end
		local x, y
		if a == lib then x, y = b, c else x, y = a, b end
		if (type(x) == "number" and x == x) or (type(y) == "number" and y == y) then stopAllDrags() end
		local px = (type(x) == "number" and x == x and x ~= math.huge and x ~= -math.huge) and x or win.Position.X.Offset
		local py = (type(y) == "number" and y == y and y ~= math.huge and y ~= -math.huge) and y or win.Position.Y.Offset
		local np = UDim2.new(win.Position.X.Scale, px, win.Position.Y.Scale, py)
		win.Position = clampPos(np, win.Size.Y.Offset * winScale.Scale / 2, 60)
	end

	function lib.SetVeil(a, b)
		if not gui.Parent then return end
		local v
		if a == lib then v = b else v = a end
		if type(v) == "number" and v == v and lib._bg then
			local nv = math.clamp(v, 0, 1)
			lib._bg.Veil.BackgroundTransparency = nv
			if designCtl.veil then designCtl.veil:Set(nv, true) end
		end
	end

	function lib.JumpTo(a, b)
		local q = (a == lib) and b or a
		if type(q) ~= "string" then return false end
		for _, e in ipairs(S.Elements and S.Elements.All or {}) do
			if e and e.Parent and e:GetAttribute("SearchName") == q then
				local node = e
				while node and not (node:IsA("ScrollingFrame") and node.Parent == pageHolder) do node = node.Parent end
				if node then
					local selected = false
					for _, t in ipairs(tabs) do
						if t.Page == node then
							if t == designTab then
								if buildDesignFn then buildDesignFn() end
								for _, t2 in ipairs(tabs) do if t2.Page.Visible then designPrev = t2 end end
								t.Select()
								selected = true
							elseif t.Button.Visible then
								t.Select()
								selected = true
							end
							break
						end
					end
					if not selected then return false end
					if e.AbsolutePosition and node.AbsolutePosition then
						local dy = (e.AbsolutePosition.Y - node.AbsolutePosition.Y) + (node.CanvasPosition and node.CanvasPosition.Y or 0) - 8
						node.CanvasPosition = Vector2.new(0, math.max(0, dy))
					end
					return true
				end
			end
		end
		return false
	end

	function lib.Destroy()
		pcall(function() S.Store.Flush() end)
		gui:Destroy()
	end

	function lib.Select(a, b)
		if not gui.Parent then return end
		local nameOrIndex = (a == lib) and b or a
		if type(nameOrIndex) == "number" then
			local n = 0
			for _, t in ipairs(tabs) do
				if t ~= designTab and t.Button.Visible then
					n += 1
					if n == nameOrIndex then t.Select() return end
				end
			end
			return
		end
		for _, t in ipairs(tabs) do
			if t.Name == nameOrIndex and (t == designTab or t.Button.Visible) then
				if t == designTab and not t.Page.Visible then
					if buildDesignFn then buildDesignFn() end
					for _, t2 in ipairs(tabs) do if t2.Page.Visible then designPrev = t2 end end
				end
				if t.Select then t.Select() end
				return
			end
		end
	end

	local keyConn
	local toggleKeyName = type(opts.ToggleKey) == "string" and opts.ToggleKey or ((typeof(opts.ToggleKey) == "EnumItem" or type(opts.ToggleKey) == "table" or type(opts.ToggleKey) == "userdata") and opts.ToggleKey.Name or nil)
	if type(toggleKeyName) == "string" and toggleKeyName ~= "" then
		local UIS = game:GetService("UserInputService")
		local offTK = S.Input.OnKey(function(input, gpe, ended)
			if winRegistered and not gui.Parent then offTK() return end
			if ended or gpe then return end
			if S.__kbCapCancel or S.__kbCapInput == input then return end
			if UIS:GetFocusedTextBox() then return end
			local uit = input.UserInputType
			if (uit == Enum.UserInputType.Keyboard or (type(uit.Name) == "string" and string.sub(uit.Name, 1, 7) == "Gamepad")) and input.KeyCode.Name == toggleKeyName then
				setOpen(not isOpen)
				return true
			end
		end)
		keyConn = { Disconnect = function() offTK() end }
	end

	local function saneScale(v)
		if type(v) == "number" and v == v then return math.clamp(v, 0.5, 2) end
		return nil
	end
	function lib.SetScale(a, b)
		if not gui.Parent then return end
		local v = (a == lib) and b or a
		local sv = saneScale(v)
		if not sv then return end
		stopAllDrags()
		if S.Cancel then S.Cancel(winScale) end
		winScale.Scale = sv
		baseScale = winScale.Scale
		S.Store.Set("__osage_scale", winScale.Scale)
		relayout()
		if designCtl.scale then designCtl.scale:Set(baseScale, true) end
	end
	local savedScale = S.Store.Get("__osage_scale", nil)
	local svS = saneScale(savedScale)
	if svS then winScale.Scale = svS end
	local svO = saneScale(opts.Scale)
	if svO then winScale.Scale = svO end
	if not savedScale and not opts.Scale then winScale.Scale = 0.9 end
	baseScale = winScale.Scale
	local homeScale = baseScale
	local homeTheme = winTheme
	syncDesignFn = function()
		local ctl = designCtl
		if ctl.theme then
			if ctl.theme.SetOptions then
				local names = { "ガラス", "モノクロ", "ダーク", "ライト", "ミッドナイト" }
				local seen = {}
				for _, n in ipairs(names) do seen[n] = true end
				for n in pairs(T.Palettes or {}) do
					if not seen[n] then seen[n] = true table.insert(names, n) end
				end
				ctl.theme:SetOptions(names)
			end
			ctl.theme:Set(winTheme, true)
		end
		local pal = T.Palettes[winTheme] or T.Palettes["ガラス"]
		if ctl.pickers and pal then
			if ctl.pickers.Panel then ctl.pickers.Panel:Set(pal.Panel, true) end
			if ctl.pickers.PanelDark then ctl.pickers.PanelDark:Set(pal.PanelDark, true) end
			if ctl.pickers.Text then ctl.pickers.Text:Set(pal.Text, true) end
			if ctl.pickers.Bg then ctl.pickers.Bg:Set(pal.Bg, true) end
		end
		if ctl.bg and lib._bg then ctl.bg:Set(lib._bg.Mode or "通常", true) end
		if ctl.veil and lib._bg and lib._bg.Veil then ctl.veil:Set(lib._bg.Veil.BackgroundTransparency, true) end
		if ctl.scale then ctl.scale:Set(baseScale, true) end
		if ctl.refreshCfg then pcall(ctl.refreshCfg) end
	end
	lib._syncDesign = function() if syncDesignFn then syncDesignFn() end end
	function lib.ResetDesign(a)
		if not gui.Parent then return false end
		lib.SetBackground("通常")
		lib.SetTheme(homeTheme)
		lib.SetScale(homeScale)
		local pal = T.Palettes[homeTheme] or T.Palettes["ガラス"]
		local ctl = designCtl
		if ctl.theme then ctl.theme:Set(homeTheme, true) end
		if ctl.bg then ctl.bg:Set("通常", true) end
		if ctl.scale then ctl.scale:Set(homeScale, true) end
		if ctl.veil and lib._bg and lib._bg.Veil then ctl.veil:Set(lib._bg.Veil.BackgroundTransparency, true) end
		if ctl.pickers and pal then
			if ctl.pickers.Panel then ctl.pickers.Panel:Set(pal.Panel, true) end
			if ctl.pickers.PanelDark then ctl.pickers.PanelDark:Set(pal.PanelDark, true) end
			if ctl.pickers.Text then ctl.pickers.Text:Set(pal.Text, true) end
			if ctl.pickers.Bg then ctl.pickers.Bg:Set(pal.Bg, true) end
		end
		return true
	end

	local offRelayout = S.Input.OnChange(function() relayout() end)
	local function fitToViewport()
		local c = workspace.CurrentCamera
		local v = c and c.ViewportSize or Vector2.new(1024, 768)
		if v.X <= 120 or v.Y <= 120 then return end
		local sc = math.max(0.5, winScale.Scale)
		local hw, hh = win.Size.X.Offset * sc / 2, win.Size.Y.Offset * sc / 2
		local p = win.Position
		local cx = p.X.Scale * v.X + p.X.Offset * sc
		local cy = p.Y.Scale * v.Y + p.Y.Offset * sc
		cx = math.clamp(cx, math.min(hw, v.X / 2), math.max(v.X - hw, v.X / 2))
		cy = math.clamp(cy, math.min(hh, v.Y / 2), math.max(v.Y - hh, v.Y / 2))
		win.Position = UDim2.new(p.X.Scale, (cx - p.X.Scale * v.X) / sc, p.Y.Scale, (cy - p.Y.Scale * v.Y) / sc)
	end
	local camConn
	local function bindCamera()
		if camConn then pcall(function() camConn:Disconnect() end) camConn = nil end
		local c = workspace.CurrentCamera
		if c then
			pcall(function()
				camConn = c:GetPropertyChangedSignal("ViewportSize"):Connect(function()
					relayout()
					fitToViewport()
				end)
			end)
		end
	end
	bindCamera()
	local camSwitch
	pcall(function() camSwitch = workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindCamera) end)
	local tornDown = false
	local function teardownWin()
		if tornDown then return end
		tornDown = true
		pcall(function() S.Store.Flush() end)
		if searchWasActive then
			searchWasActive = false
			S._searchActive = (S._searchActive or 1) - 1
		end
		if S._searchHooks then
			for i, h in ipairs(S._searchHooks) do
				if h == searchHook then table.remove(S._searchHooks, i) break end
			end
		end
		pcall(offRelayout)
		if camConn then pcall(function() camConn:Disconnect() end) end
		if camSwitch then pcall(function() camSwitch:Disconnect() end) end
		if keyConn then pcall(function() keyConn:Disconnect() end) end
		if S.Windows then
			for i, w in ipairs(S.Windows) do
				if w == lib then table.remove(S.Windows, i) break end
			end
			if #S.Windows == 0 and S.Reg then
				S.Reg.drain("conn")
				S.Reg.drain("timer")
			end
		end
	end
	lib._teardown = teardownWin
	gui.Destroying:Connect(teardownWin)
	relayout()


	lib._bg = bgRef
	S.Windows = S.Windows or {}
	table.insert(S.Windows, lib)
	winRegistered = true
	lastGen = S.Store.Gen or 0
	return lib
end

