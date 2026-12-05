local S = select(1, ...) or _G.__OSAGE
local Core = S.Core
local T = S.Theme

S.ElementsParts = S.ElementsParts or {}

S.ElementsParts.Forms = function(ctx)
	local card = ctx.card
	local titleIn = ctx.titleIn
	local descIn = ctx.descIn
	local depend = ctx.depend
	local tooltip = ctx.tooltip
	local norm = ctx.norm
	local extraH = ctx.extraH
	local regRef = ctx.regRef
	local syncFlag = ctx.syncFlag
	local trackAll = ctx.trackAll
	local makeApi = ctx.makeApi
	local container = ctx.container
	local scrollPage = ctx.scrollPage
	local rowH = ctx.rowH
	local P = {}

	function P.Stepper(text, opt)
		opt = norm(opt or {})
		local fire = Core.firer()
		local min = tonumber(opt.Min) or 0
		local max = tonumber(opt.Max) or 100
		if min ~= min or min == math.huge or min == -math.huge then min = 0 end
		if max ~= max or max == math.huge or max == -math.huge then max = 100 end
		if min > max then min, max = max, min end
		local step = opt.Step or 1
		if type(step) ~= "number" or step ~= step or step <= 0 or step == math.huge then step = 1 end
		local stepDec = 0
		while stepDec < 9 and math.abs(step * 10 ^ stepDec - math.floor(step * 10 ^ stepDec + 0.5)) > 1e-9 do stepDec += 1 end
		local function roundStep(v)
			if stepDec > 0 and v < 1e300 and v > -1e300 then
				local m = 10 ^ stepDec
				v = math.floor(v * m + 0.5) / m
			else
				v = math.floor(v + 0.5)
			end
			if v == 0 then v = 0 end
			return v
		end
		local function clampV(v)
			if type(v) ~= "number" or v ~= v then
				v = tonumber(opt.Default)
				if type(v) ~= "number" or v ~= v then v = min end
			end
			return math.clamp(roundStep(v), min, max)
		end
		local function read() return clampV(S.Store.Get(opt.Flag, opt.Default)) end
		local value = read()
		local f = card(text, 44 + extraH(opt))
		titleIn(f, text, 208)
		descIn(f, opt.Desc, 37, 20)
		local val = Core.mk("TextLabel", {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -144, 0.5, 0), Size = UDim2.new(0, 58, 0, 24),
			BackgroundTransparency = 1, Text = "", TextColor3 = T.Text, Font = Enum.Font.BuilderSansBold,
			TextSize = 14, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 16,
		}, f)
		local suffix = (type(opt.Suffix) == "string" or type(opt.Suffix) == "number") and tostring(opt.Suffix) or ""
		local function fmtNum(v)
			if type(v) ~= "number" or v ~= v or v == math.huge or v == -math.huge then return tostring(v) end
			if v == math.floor(v) then return string.format("%.0f", v) end
			if v ~= 0 and v < 1 and v > -1 then
				local t = string.format("%.10f", v)
				t = string.gsub(t, "0+$", "")
				t = string.gsub(t, "%.$", "")
				if t ~= "" and t ~= "-0" and t ~= "0" then return t end
			end
			return tostring(v)
		end
		local function render() val.Text = fmtNum(value) .. suffix end
		local function mkBtn(x, glyph, delta)
			local b = Core.mk("TextButton", {
				AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, x, 0, 7), Size = UDim2.new(0, 30, 0, 30),
				BackgroundColor3 = T.PanelDark, Text = glyph, TextColor3 = T.TextOnDark,
				Font = Enum.Font.BuilderSansBold, TextSize = 15, ZIndex = 17,
			}, f)
			Core.corner(b, 8)
			Core.dip(b, 0.25, 0)
			b.Activated:Connect(function()
				local nv = clampV(value + delta)
				if nv == value then return end
				value = nv
				render()
				S.Store.Set(opt.Flag, value)
				S.Store.Flush()
				fire(opt.Callback, value)
			end)
			return b
		end
		mkBtn(-40, "+", step)
		mkBtn(-108, "−", -step)
		render()
		if opt.Flag then
			regRef(f, function()
				value = read()
				render()
				fire(opt.Callback, value)
			end)
		end
		syncFlag(f, opt.Flag, function(v)
			if type(v) == "number" then local nv = clampV(v) if nv ~= value then value = nv render() end end
		end)
		depend(f, opt)
		tooltip(f, opt)
		local obj = { Frame = f }
		function obj.Set(v, silent)
			local nv = clampV(v)
			if nv == value then return end
			value = nv
			render()
			S.Store.Set(opt.Flag, value)
			S.Store.Flush()
			if not silent then fire(opt.Callback, value) end
		end
		function obj.Get() return value end
		fire(opt.Callback, value)
		return Core.dualize(obj)
	end

	function P.Password(text, opt)
		opt = norm(opt or {})
		if opt.Flag then
			S.PasswordFlags = S.PasswordFlags or {}
			S.PasswordFlags[opt.Flag] = true
			S._pwRefs = S._pwRefs or {}
			S._pwRefs[opt.Flag] = (S._pwRefs[opt.Flag] or 0) + 1
		end
		local fire = Core.firer()
		local real = S.Store.Get(opt.Flag, opt.Default or "")
		if type(real) ~= "string" then real = (type(opt.Default) == "string" and opt.Default) or (type(opt.Default) == "number" and tostring(opt.Default)) or "" end
		local f = card(text, 44 + extraH(opt))
		if opt.Flag then
			f.Destroying:Connect(function()
				if S._pwRefs and S._pwRefs[opt.Flag] then
					S._pwRefs[opt.Flag] -= 1
					if S._pwRefs[opt.Flag] <= 0 then S._pwRefs[opt.Flag] = nil if S.PasswordFlags then S.PasswordFlags[opt.Flag] = nil end end
				end
			end)
		end
		titleIn(f, text, 170)
		descIn(f, opt.Desc, 37, 20)
		local box = Core.mk("TextBox", {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.new(0, 150, 0, 30),
			BackgroundColor3 = T.Panel, BackgroundTransparency = 0.3, Text = "", PlaceholderText = opt.Placeholder or "パスワード",
			PlaceholderColor3 = T.Sub, TextColor3 = T.Text, Font = Enum.Font.BuilderSans, TextSize = 13,
			ClearTextOnFocus = false, ZIndex = 16, TextXAlignment = Enum.TextXAlignment.Left,
		}, f)
		Core.corner(box, 8)
		Core.mk("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, box)
		local focused = false
		local deferredVal = nil
		local deferredSilent = false
		local function mask()
			local n = utf8.len(real) or #real
			return string.rep("•", n)
		end
		box.Text = mask()
		box.Focused:Connect(function()
			focused = true
			box.Text = real
		end)
		box.FocusLost:Connect(function(enter)
			focused = false
			local nextVal = box.Text
			if nextVal == real then
				box.Text = mask()
				if deferredVal ~= nil then
					real = deferredVal
					deferredVal = nil
					box.Text = mask()
					S.Store.Set(opt.Flag, real)
					S.Store.Flush()
					if not deferredSilent then fire(opt.Callback, real) end
					deferredSilent = false
				end
				return
			end
			deferredVal = nil
			real = nextVal
			box.Text = mask()
			S.Store.Set(opt.Flag, real)
			S.Store.Flush()
			fire(opt.Callback, real)
		end)
		if opt.Flag then
			regRef(f, function()
				local sv = S.Store.Get(opt.Flag, opt.Default or "")
				if type(sv) == "string" and sv ~= real then
					if focused then deferredVal = sv deferredSilent = false
					else real = sv box.Text = mask() fire(opt.Callback, real) end
				end
			end)
		end
		syncFlag(f, opt.Flag, function(v)
			if type(v) == "string" and v ~= real then
				if focused then deferredVal = v deferredSilent = true
				else real = v box.Text = mask() end
			end
		end)
		depend(f, opt)
		tooltip(f, opt)
		local obj = { Frame = f }
		function obj.Set(v, silent)
			if type(v) ~= "string" then return end
			if focused then
				if v == deferredVal then return end
				if v == real then deferredVal = nil deferredSilent = false return end
				deferredVal = v
				deferredSilent = silent and true or false
				return
			end
			if v == real then return end
			real = v box.Text = mask()
			S.Store.Set(opt.Flag, real)
			S.Store.Flush()
			if not silent then fire(opt.Callback, real) end
		end
		function obj.Get() return real end
		return Core.dualize(obj)
	end

	function P.TextArea(text, opt)
		opt = norm(opt or {})
		local fire = Core.firer()
		local value = S.Store.Get(opt.Flag, opt.Default or "")
		if type(value) ~= "string" then value = (type(opt.Default) == "string" and opt.Default) or (type(opt.Default) == "number" and tostring(opt.Default)) or "" end
		local f = card(text, 116 + extraH(opt))
		titleIn(f, text)
		descIn(f, opt.Desc, 104)
		local box = Core.mk("TextBox", {
			Position = UDim2.new(0, 10, 0, 32), Size = UDim2.new(1, -20, 0, 74),
			BackgroundColor3 = T.Panel, BackgroundTransparency = 0.3, Text = value, PlaceholderText = opt.Placeholder or "",
			PlaceholderColor3 = T.Sub, TextColor3 = T.Text, Font = Enum.Font.BuilderSans, TextSize = 13,
			ClearTextOnFocus = false, MultiLine = true, ZIndex = 16,
			TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
		}, f)
		Core.corner(box, 8)
		Core.mk("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingTop = UDim.new(0, 6) }, box)
		local taFocused = false
		local taDeferred = nil
		local taDeferredSilent = false
		box.Focused:Connect(function() taFocused = true end)
		box.FocusLost:Connect(function()
			taFocused = false
			if box.Text == value then
				if taDeferred ~= nil then
					value = taDeferred box.Text = value taDeferred = nil
					S.Store.Set(opt.Flag, value)
					S.Store.Flush()
					if not taDeferredSilent then fire(opt.Callback, value) end
					taDeferredSilent = false
				end
				return
			end
			taDeferred = nil
			value = box.Text
			S.Store.Set(opt.Flag, value)
			S.Store.Flush()
			fire(opt.Callback, value)
		end)
		if opt.Flag then
			regRef(f, function()
				local sv = S.Store.Get(opt.Flag, opt.Default or "")
				if type(sv) == "string" and sv ~= value then
					if taFocused then taDeferred = sv taDeferredSilent = false
					else value = sv box.Text = sv fire(opt.Callback, value) end
				end
			end)
		end
		syncFlag(f, opt.Flag, function(v)
			if type(v) == "string" and v ~= value then
				if taFocused then taDeferred = v taDeferredSilent = true
				else value = v box.Text = v end
			end
		end)
		depend(f, opt)
		tooltip(f, opt)
		local obj = { Frame = f }
		function obj.Set(v, silent)
			if type(v) ~= "string" then return end
			if taFocused then
				if v == taDeferred then return end
				if v == value then taDeferred = nil taDeferredSilent = false return end
				taDeferred = v
				taDeferredSilent = silent and true or false
				return
			end
			if v == value then return end
			value = v box.Text = v
			S.Store.Set(opt.Flag, v)
			S.Store.Flush()
			if not silent then fire(opt.Callback, value) end
		end
		function obj.Get() return value end
		return Core.dualize(obj)
	end

	return P
end
