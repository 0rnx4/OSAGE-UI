local S = select(1, ...) or _G.__OSAGE
local Core = S.Core
local T = S.Theme

S.ElementsParts = S.ElementsParts or {}

S.ElementsParts.Slider = function(ctx)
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
	local makeApi = ctx.makeApi
	local P = {}

	local function decimalsOf(step)
		local d = 0
		while d < 6 and math.abs(step * 10 ^ d - math.floor(step * 10 ^ d + 0.5)) > 1e-9 do d += 1 end
		return d
	end

	function P.Slider(text, opt)
		opt = norm(opt or {})
		local fire = Core.firer()
		local minV, maxV = tonumber(opt.Min) or 0, tonumber(opt.Max) or 100
		if minV ~= minV then minV = 0 end
		if maxV ~= maxV then maxV = 100 end
		if minV == math.huge or minV == -math.huge then minV = 0 end
		if maxV == math.huge or maxV == -math.huge then maxV = 100 end
		if minV > maxV then minV, maxV = maxV, minV end
		if (maxV - minV) == math.huge then minV, maxV = 0, 100 end
		local decN = tonumber(opt.Decimals)
		if decN and decN ~= decN then decN = nil end
		if decN then decN = math.clamp(math.floor(decN), 0, 6) end
		local step = tonumber(opt.Step) or (decN and decN > 0 and (10 ^ -decN) or 1)
		if step ~= step or step <= 0 or step == math.huge then step = 1 end
		local dec = decN or decimalsOf(step)
		local function snap(v)
			local stepped = minV + math.floor((v - minV) / step + 0.5) * step
			if stepped == stepped and stepped ~= math.huge and stepped ~= -math.huge then v = stepped end
			if v < 1e300 and v > -1e300 then v = math.floor(v * 10 ^ dec + 0.5) / 10 ^ dec end
			v = math.clamp(v, minV, maxV)
			if v == 0 then v = 0 end
			return v
		end
		local function sane(v)
			if type(v) ~= "number" or v ~= v then return minV end
			return math.clamp(v, minV, maxV)
		end
		local function storedOrDefault()
			local rv = S.Store.Get(opt.Flag, opt.Default or minV)
			if type(rv) ~= "number" then rv = opt.Default or minV end
			return sane(rv)
		end
		local value = snap(storedOrDefault())
		local f = card(text, 62 + extraH(opt))
		titleIn(f, text, 130)
		descIn(f, opt.Desc, 24)
		local lab = Core.mk("TextLabel", {
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -76, 0, 3),
			Size = UDim2.new(0, 48, 0, 22), BackgroundTransparency = 1, TextColor3 = T.Text,
			Font = Enum.Font.BuilderSansBold, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 16,
		}, f)
		local hitbox = Core.mk("TextButton", {
			AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 10, 1, -6),
			Size = UDim2.new(1, -20, 0, 44), BackgroundTransparency = 1, Active = true, ZIndex = 16,
			Text = "", AutoButtonColor = false,
		}, f)
		local track = Core.mk("Frame", {
			AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
			Size = UDim2.new(1, 0, 0, 8), BackgroundColor3 = T.Track, ZIndex = 16, ClipsDescendants = true,
		}, hitbox)
		Core.corner(track, 4)
		local fill = Core.mk("Frame", { BackgroundColor3 = T.PanelDark, ZIndex = 17, Size = UDim2.new(0, 0, 1, 0) }, track)
		Core.grad(fill, 230)
		local knob = Core.mk("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(0, 22, 0, 22),
			BackgroundColor3 = T.Panel, ZIndex = 18,
		}, hitbox)
		Core.corner(knob, 11)
		Core.grad(knob, 215)
		Core.stroke(knob, 0.5)
		local function stepBtn(txt, off)
			return Core.mk("TextButton", {
				AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, off, 0, 3), Size = UDim2.new(0, 28, 0, 24),
				BackgroundColor3 = T.PanelDark, Text = txt, TextColor3 = T.TextOnDark,
				Font = Enum.Font.BuilderSansBold, TextSize = 14, ZIndex = 17,
			}, f)
		end
		local minus = stepBtn("-", -42)
		local plus = stepBtn("+", -10)
		Core.corner(minus, 6)
		Core.corner(plus, 6)
		Core.dip(minus, 0.25, 0)
		Core.dip(plus, 0.25, 0)
		local knobScale = nil
		local dragging = false
		local stopDrag = nil
		hitbox.MouseEnter:Connect(function()
			if dragging then return end
			if not knobScale then knobScale = knob:FindFirstChildOfClass("UIScale") or Core.mk("UIScale", {}, knob) end
			S.Tween(knobScale, { Scale = 1.12 }, 0.12)
		end)
		hitbox.MouseLeave:Connect(function()
			if dragging then return end
			if knobScale then S.Tween(knobScale, { Scale = 1 }, 0.12) end
		end)
		local suffix = (type(opt.Suffix) == "string" or type(opt.Suffix) == "number") and tostring(opt.Suffix) or ""
		local fmtStr = "%." .. dec .. "f"
		local function lockScroll(d)
			local n = (scrollPage:GetAttribute("OsageSLock") or 0) + d
			if n < 0 then n = 0 end
			scrollPage:SetAttribute("OsageSLock", n)
			scrollPage.ScrollingEnabled = n <= 0
		end
		local function fmtInt(v)
			if v == math.floor(v) then return string.format("%.0f", v) end
			return tostring(v)
		end
		local function render()
			local p = (value - minV) / math.max(0.000001, maxV - minV)
			fill.Size = UDim2.new(p, 0, 1, 0)
			knob.Position = UDim2.new(p, 0, 0.5, 0)
			if dec > 0 then
				lab.Text = string.format(fmtStr, value) .. suffix
			else
				lab.Text = fmtInt(value) .. suffix
			end
		end
		local lastFired = nil
		local function commit(silent)
			S.Store.Set(opt.Flag, value)
			if silent then lastFired = value end
			if not silent and value ~= lastFired then
				lastFired = value
				fire(opt.Callback, value)
			end
		end
		local extYield = false
		local function setFromX(x)
			if extYield then return end
			local p = math.clamp((x - hitbox.AbsolutePosition.X) / math.max(1, hitbox.AbsoluteSize.X), 0, 1)
			local nv = (p >= 1) and maxV or snap(minV + (maxV - minV) * p)
			if nv ~= value then value = nv render() end
		end
		hitbox.InputBegan:Connect(function(input)
			if dragging then return end
			if Core.inGrip(hitbox, input) then return end
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				if not knobScale then knobScale = knob:FindFirstChildOfClass("UIScale") or Core.mk("UIScale", {}, knob) end
				S.Tween(knobScale, { Scale = 1.18 }, 0.1)
				local okP, sp = pcall(S.Input.Poll, input, function(i) setFromX(i.Position.X) end, function(preempted)
					dragging = false
					extYield = false
					stopDrag = nil
					lockScroll(-1)
					if knobScale then S.Tween(knobScale, { Scale = 1 }, 0.1) end
					if not preempted then commit() end
				end)
				if okP and sp then stopDrag = sp lockScroll(1) else dragging = false end
			end
		end)
		minus.Activated:Connect(function() if dragging then return end value = snap(value - step) render() commit() end)
		plus.Activated:Connect(function() if dragging then return end value = snap(value + step) render() commit() end)
		render()
		if opt.Flag then
			regRef(f, function()
				value = snap(storedOrDefault())
				render()
				lastFired = value
				if dragging then extYield = true end
				fire(opt.Callback, value)
			end)
		end
		syncFlag(f, opt.Flag, function(v)
			if type(v) == "number" and v == v then
				local nv = snap(sane(v))
				if nv ~= value then value = nv lastFired = nv render() end
				if dragging then extYield = true end
			end
		end)
		depend(f, opt)
		tooltip(f, opt)
		f.Destroying:Connect(function() if stopDrag then stopDrag(false) stopDrag = nil end end)
		local obj = { Frame = f }
		function obj.Set(v, silent)
			if type(v) ~= "number" or v ~= v then return end
			value = snap(sane(v))
			render()
			if dragging then extYield = true end
			commit(silent)
		end
		function obj.Get() return value end
		lastFired = value
		fire(opt.Callback, value)
		attachVis(f, obj)
		return Core.dualize(obj)
	end

	function P.Progress(text, opt)
		opt = norm(opt or {})
		local fire = Core.firer()
		local value = math.clamp(tonumber(opt.Default) or 0, 0, 100)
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
			Size = UDim2.new(1, -20, 0, 12), BackgroundColor3 = T.Track, ZIndex = 16, ClipsDescendants = true,
		}, f)
		Core.corner(track, 6)
		local fill = Core.mk("Frame", { BackgroundColor3 = T.PanelDark, ZIndex = 17, Size = UDim2.new(0, 0, 1, 0) }, track)
		Core.grad(fill, 230)
		local obj = { Frame = f }
		local rendered = false
		function obj.Set(v)
			if type(v) ~= "number" or v ~= v then v = 0 end
			local nv = math.clamp(v, 0, 100)
			if rendered and nv == value then return end
			rendered = true
			value = nv
			S.Tween(fill, { Size = UDim2.new(value / 100, 0, 1, 0) }, 0.25)
			lab.Text = tostring(math.floor(value + 0.5)) .. "%"
		end
		function obj.Get() return value end
		obj.Set(value)
		depend(f, opt)
		tooltip(f, opt)
		attachVis(f, obj)
		return Core.dualize(obj)
	end

	return P
end
