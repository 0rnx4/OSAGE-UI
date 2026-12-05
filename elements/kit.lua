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

local lastResizeCompact = nil
function Elements.ResizeAll()
	local cNow = (S.Input and S.Input.Compact) and true or false
	if lastResizeCompact == cNow then return end
	lastResizeCompact = cNow
	for _, f in ipairs(Elements.All) do
		local base = f:GetAttribute("BaseH")
		if base then
			if S.Cancel then S.Cancel(f, "Size") end
			f.Size = UDim2.new(1, 0, 0, rowH(base) + (f:GetAttribute("Extra") or 0))
			local hooks = Elements._relayoutHooks
			if hooks and hooks[f] then pcall(hooks[f]) end
		end
	end
end

function Elements.UpdateVisible(f)
	f.Visible = not (f:GetAttribute("DepHidden") or f:GetAttribute("SearchHidden") or f:GetAttribute("HostHidden") or f:GetAttribute("OsageDismissed"))
	if f:GetAttribute("OsageGroup") and f.Parent then
		local seenVisible = false
		for _, sib in ipairs(f.Parent:GetChildren()) do
			if sib:GetAttribute("OsageGroup") then
				for _, ch in ipairs(sib:GetChildren()) do
					if ch:GetAttribute("OsageDivider") then ch.Visible = seenVisible and sib.Visible end
				end
				if sib.Visible then seenVisible = true end
			end
		end
	end
end

local function makeApi(container, scrollPage)
	local api = {}

	local refIndex = setmetatable({}, { __mode = "k" })
	local function regRef(f, fn)
		table.insert(S.Refreshers, fn)
		refIndex[fn] = #S.Refreshers
		local function dropRef()
			local i = refIndex[fn]
			if i and S.Refreshers[i] == fn then
				local last = S.Refreshers[#S.Refreshers]
				S.Refreshers[i] = last
				if last ~= fn then refIndex[last] = i end
				S.Refreshers[#S.Refreshers] = nil
				refIndex[fn] = nil
			else
				for j, v in ipairs(S.Refreshers) do
					if v == fn then table.remove(S.Refreshers, j) break end
				end
				refIndex[fn] = nil
			end
		end
		local regItem = S.Reg and S.Reg.add("ref", dropRef)
		f.Destroying:Connect(function()
			dropRef()
			if regItem then S.Reg.drop(regItem) regItem = nil end
		end)
	end

	local function syncFlag(f, flag, apply)
		if not flag then return end
		local off = S.Store.OnChange(function(fl, v)
			if fl == flag then apply(v) end
		end)
		f.Destroying:Connect(off)
	end

	local allIndex = setmetatable({}, { __mode = "k" })
	local function trackAll(f)
		table.insert(Elements.All, f)
		allIndex[f] = #Elements.All
		f.Destroying:Connect(function()
			local i = allIndex[f]
			if i and Elements.All[i] == f then
				local last = Elements.All[#Elements.All]
				Elements.All[i] = last
				if last ~= f then allIndex[last] = i end
				Elements.All[#Elements.All] = nil
				allIndex[f] = nil
			else
				for j, v in ipairs(Elements.All) do
					if v == f then table.remove(Elements.All, j) break end
				end
				allIndex[f] = nil
			end
		end)
	end

	local function announceEl(f)
		if S._searchHooks then
			for _, h in ipairs(S._searchHooks) do pcall(h, f) end
		end
	end

	local function card(name, baseH)
		local grouped = container and container:GetAttribute("OsageGroup")
		local f = Core.mk("Frame", {
			Size = UDim2.new(1, 0, 0, rowH(baseH)), BackgroundColor3 = T.Panel,
			BackgroundTransparency = grouped and 1 or 0.3, ZIndex = 15, LayoutOrder = Core.nextOrder(),
		}, container)
		Core.corner(f, 14)
		if grouped then f:SetAttribute("OsageGroup", true) end
		if grouped then
			local gc = Elements._groupCounts
			if not gc then gc = setmetatable({}, { __mode = "k" }) Elements._groupCounts = gc end
			local sib = gc[container] or 0
			gc[container] = sib + 1
			f.Destroying:Connect(function()
				gc[container] = (gc[container] or 1) - 1
				S.Delay(0, function()
					for _, sibF in ipairs(container:GetChildren()) do
						if sibF:GetAttribute("OsageGroup") then Elements.UpdateVisible(sibF) break end
					end
				end)
			end)
			if sib > 0 then
				local div = Core.mk("Frame", {
					Position = UDim2.new(0, 10, 0, 0), Size = UDim2.new(1, -20, 0, 1),
					BackgroundColor3 = T.Line, BackgroundTransparency = 0.78, BorderSizePixel = 0, ZIndex = 16,
				}, f)
				div:SetAttribute("OsageDivider", true)
			end
		else
			Core.grad(f, 196)
			Core.strokeFx(f, 0.8)
		end
		f:SetAttribute("SearchName", name)
		f:SetAttribute("BaseH", baseH)
		f.MouseEnter:Connect(function()
			if not (S.Input and S.Input.Touch) then S.Tween(f, { BackgroundTransparency = grouped and 0.88 or 0.22 }, 0.1) end
		end)
		f.MouseLeave:Connect(function() S.Tween(f, { BackgroundTransparency = grouped and 1 or 0.3 }, 0.1) end)
		trackAll(f)
		announceEl(f)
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
			Size = UDim2.new(1, -(right or 20), 0, 30), Position = UDim2.new(0, 10, 0, y),
			BackgroundTransparency = 1, Text = text, TextColor3 = T.Sub,
			Font = Enum.Font.BuilderSans, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, LineHeight = 1.4, ZIndex = 16,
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
		return (opt and opt.Desc) and 30 or 0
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
	local tipGen = 0
	local function tooltip(f, opt)
		if not (opt and opt.Tooltip) then return end
		f.Active = true
		local function watchTip(gen)
			S.Delay(0.25, function()
				if (tipGen or 0) ~= gen or not tip or not tip.Parent or not tip.Visible then return end
				local node, vis = f, true
				while node and node:IsA("GuiObject") do
					if not node.Visible then vis = false break end
					node = node.Parent
				end
				if not vis then tip.Visible = false return end
				watchTip(gen)
			end)
		end
		f.MouseEnter:Connect(function()
			local root = f:FindFirstAncestorOfClass("ScreenGui")
			if not root then return end
			if tip and tip.Parent and tip:FindFirstAncestorOfClass("ScreenGui") ~= root then
				pcall(function() tip:Destroy() end)
				tip = nil
			end
			if not tip or not tip.Parent then
				tip = Core.mk("TextLabel", {
					BackgroundColor3 = T.Pop, TextColor3 = T.Text,
					Font = Enum.Font.BuilderSans, TextSize = 12, ZIndex = 90,
				}, root)
				Core.corner(tip, 6)
			end
			tip.Text = tostring(opt.Tooltip)
			local tw = math.max(90, (utf8.len(tostring(opt.Tooltip)) or 6) * 13 + 22)
			local rs = root.AbsoluteSize
			if rs.X > 0 then tw = math.min(tw, math.max(90, rs.X - 8)) end
			tip.Size = UDim2.new(0, tw, 0, 26)
			local tx = f.AbsolutePosition.X
			if rs.X > 0 then tx = math.clamp(tx, 4, math.max(4, rs.X - tw - 4)) end
			local ty = f.AbsolutePosition.Y - 28
			if ty < 4 then ty = f.AbsolutePosition.Y + f.AbsoluteSize.Y + 4 end
			if rs.Y > 0 then ty = math.clamp(ty, 4, math.max(4, rs.Y - 30)) end
			tip.Position = UDim2.new(0, tx, 0, ty)
			tip.Visible = true
			tipGen = (tipGen or 0) + 1
			watchTip(tipGen)
		end)
		f.MouseLeave:Connect(function()
			if tip then tip.Visible = false end
		end)
		f.Destroying:Connect(function()
			if tip then tip.Visible = false end
		end)
		local pressSet = {}
		f.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.Touch then
				pressSet[input] = true
				local myInput = input
				S.Delay(0.5, function()
					if pressSet[myInput] and f.Parent then
						local root = f:FindFirstAncestorOfClass("ScreenGui")
						if root then
							if not tip or not tip.Parent then
								tip = Core.mk("TextLabel", {
									BackgroundColor3 = T.Pop, TextColor3 = T.Text,
									Font = Enum.Font.BuilderSans, TextSize = 12, ZIndex = 90,
								}, root)
								Core.corner(tip, 6)
							end
							tip.Text = tostring(opt.Tooltip)
							local tw2 = math.max(90, (utf8.len(tostring(opt.Tooltip)) or 6) * 13 + 22)
							local rs2 = root.AbsoluteSize
							if rs2.X > 0 then tw2 = math.min(tw2, math.max(90, rs2.X - 8)) end
							tip.Size = UDim2.new(0, tw2, 0, 26)
							local tx2 = f.AbsolutePosition.X
							if rs2.X > 0 then tx2 = math.clamp(tx2, 4, math.max(4, rs2.X - tw2 - 4)) end
							local ty2 = f.AbsolutePosition.Y - 28
							if ty2 < 4 then ty2 = f.AbsolutePosition.Y + f.AbsoluteSize.Y + 4 end
							if rs2.Y > 0 then ty2 = math.clamp(ty2, 4, math.max(4, rs2.Y - 30)) end
							tip.Position = UDim2.new(0, tx2, 0, ty2)
							tip.Visible = true
							local gen = (tipGen or 0) + 1
						tipGen = gen
						S.Delay(2, function() if tip and tipGen == gen then tip.Visible = false end end)
						end
					end
				end)
			end
		end)
		f.InputEnded:Connect(function(input)
			pressSet[input] = nil
		end)
		-- (no InputCanceled: absent on Delta; InputEnded above covers the reset)
	end

	local function attachVis(f, obj)
		function obj.Hide()
			f:SetAttribute("HostHidden", true)
			Elements.UpdateVisible(f)
		end
		function obj.Show()
			f:SetAttribute("HostHidden", false)
			Elements.UpdateVisible(f)
		end
		function obj.IsHidden()
			return f:GetAttribute("HostHidden") == true
		end
	end


	local function bindChip(f, opt, action)
		if not opt.Bind then return nil end
		local flag = opt.Flag and (opt.Flag .. "_bind") or nil
		local keyName = "None"
		local hasStored = false
		if flag then
			local sv = S.Store.Get(flag, nil)
			if type(sv) == "string" then keyName = sv hasStored = true end
		end
		if not hasStored and type(opt.Bind) == "string" then keyName = opt.Bind end
		local chip = Core.mk("TextButton", {
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -68, 0, 9), Size = UDim2.new(0, 54, 0, 26),
			BackgroundColor3 = T.PanelDark, TextColor3 = T.TextOnDark, Font = Enum.Font.BuilderSansBold,
			TextSize = 11, ZIndex = 17, TextTruncate = Enum.TextTruncate.AtEnd,
		}, f)
		Core.corner(chip, 8)
		Core.dip(chip, 0.25, 0)
		local capturing = false
		local dead = false
		local capCancel = nil
		local capInput = nil
		local function render()
			chip.Text = capturing and "..." or (keyName == "None" and "キー" or keyName)
			chip.BackgroundColor3 = capturing and T.Off or T.PanelDark
		end
		local function stopCapture()
			capturing = false
			if capCancel and S.__kbCapCancel == capCancel then S.__kbCapCancel = nil end
			capCancel = nil
			render()
		end
		chip.Activated:Connect(function()
			if dead then return end
			if capturing then stopCapture() return end
			if S.__kbCapCancel then pcall(S.__kbCapCancel) end
			capturing = true
			capCancel = function() if not dead then stopCapture() end end
			S.__kbCapCancel = capCancel
			render()
		end)
		local offKey = S.Input.OnKey(function(input, gpe, ended)
			if dead or input.UserInputType ~= Enum.UserInputType.Keyboard then return end
			if not ended and capturing and not gpe then
				capturing = false
				capInput = input
				S.__kbCapInput = input
				if S.__kbCapCancel == capCancel then S.__kbCapCancel = nil end
				capCancel = nil
				local kn = input.KeyCode.Name
				if kn == "Escape" then render() return true end
				keyName = (kn == "Backspace" or kn == "Delete") and "None" or kn
				if flag then S.Store.Set(flag, keyName) end
				render()
				return true
			end
			if S.__kbCapInput == input then S.__kbCapInput = nil capInput = nil return end
			if ended or gpe or S.__kbCapCancel then return end
			if keyName ~= "None" and input.KeyCode.Name == keyName then
				action()
				return true
			end
		end)
		if flag then
			regRef(f, function()
				local sv = S.Store.Get(flag, nil)
				if type(sv) == "string" then keyName = sv
				elseif type(opt.Bind) == "string" then keyName = opt.Bind
				else keyName = "None" end
				render()
			end)
			syncFlag(f, flag, function(v)
				if type(v) == "string" and v ~= keyName then keyName = v render() end
			end)
		end
		f.Destroying:Connect(function()
			dead = true
			if capCancel and S.__kbCapCancel == capCancel then S.__kbCapCancel = nil end
			if capInput and S.__kbCapInput == capInput then S.__kbCapInput = nil end
			if offKey then offKey() end
		end)
		render()
		return chip
	end

	local ctx = { makeApi = makeApi, container = container, card = card, titleIn = titleIn, descIn = descIn, depend = depend, tooltip = tooltip, norm = norm, extraH = extraH, regRef = regRef, syncFlag = syncFlag, trackAll = trackAll, rowH = rowH, scrollPage = scrollPage, Store = S.Store, Theme = T, Core = Core, attachVis = attachVis, bindChip = bindChip, announce = announceEl }
	for _, part in pairs(S.ElementsParts or {}) do
		local t = part(ctx)
		for k, v in pairs(t) do api[k] = v end
	end

	for name, fn in pairs(S.CustomElements or {}) do
		if type(fn) == "function" and api[name] == nil then
			local raw = function(text, opt)
				local ok, r = pcall(fn, ctx, text, opt)
				if not ok then if S.Err then S.Err.note("element") end return nil end
				return r
			end
			api[name] = function(a, b, c)
				if a == api then return raw(b, c) end
				return raw(a, b, c)
			end
		end
	end

	local function isOpts(t) return type(t) == "table" and t[1] == nil end
	for _, k in ipairs({ "Label", "Paragraph", "Section", "Button", "Toggle", "Slider", "Dropdown", "MultiDropdown", "Textbox", "Keybind", "Progress", "ColorPicker", "Code", "Graph", "Stat", "Image", "HoldButton", "Divider", "Spacer", "Banner", "Radio", "Chips", "Segmented", "Stepper", "Password", "TextArea", "List", "Log", "Palette", "Rating", "Avatar", "Clock", "Timer", "SubTabs", "Table", "Tree", "ProgressRing", "Plot", "Gauge", "Carousel", "Seek", "DateInput", "TimeInput", "SearchList", "ColorHistory", "ToggleGroup", "NumberPad" }) do
		local fn = api[k]
		api[k] = function(a, b, c)
			if a == api then
				if isOpts(b) then return fn(b.Text or b.Name or b.Title or "", b) end
				if b == nil then b = "" end
				if type(c) ~= "table" and not (k == "Button" and type(c) == "function") then c = {} end
				return fn(b, c)
			end
			if isOpts(a) then return fn(a.Text or a.Name or a.Title or "", a) end
			if a == nil then a = "" end
			if type(b) ~= "table" and not (k == "Button" and type(b) == "function") then b = {} end
			return fn(a, b)
		end
	end

	if api.AddToggle == nil then api.AddToggle = api.Toggle end
	if api.AddSlider == nil then api.AddSlider = api.Slider end
	if api.AddButton == nil then api.AddButton = api.Button end
	if api.AddDropdown == nil then api.AddDropdown = api.Dropdown end
	if api.AddInput == nil then api.AddInput = api.Textbox end
	if api.AddParagraph == nil then api.AddParagraph = api.Paragraph end
	if api.AddSection == nil then api.AddSection = api.Section end
	if api.AddKeybind == nil then api.AddKeybind = api.Keybind end
	if api.AddColorPicker == nil then api.AddColorPicker = api.ColorPicker end
	if api.AddLabel == nil then api.AddLabel = api.Label end
	return api
end

function Elements.New(page)
	return makeApi(page, page)
end
