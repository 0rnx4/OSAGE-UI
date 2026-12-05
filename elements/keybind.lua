local S = select(1, ...) or _G.__OSAGE
local Core = S.Core
local T = S.Theme

S.ElementsParts = S.ElementsParts or {}
local Input = S.Input

S.ElementsParts.Keybind = function(ctx)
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
	function P.Keybind(text, opt)
		opt = norm(opt or {})
		local mode = opt.Mode or "実行"
		local f = card(text, 44 + extraH(opt))
		titleIn(f, text, 170)
		descIn(f, opt.Desc, 26, 166)
		local btn = Core.mk("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0),
			Size = UDim2.new(0, 150, 0, 32), BackgroundColor3 = T.PanelDark, TextColor3 = T.TextOnDark,
			Font = Enum.Font.BuilderSansBold, TextSize = 13, ZIndex = 16,
		}, f)
		Core.corner(btn, 8)
		Core.dip(btn, 0.25, 0)
		local function keyStr(k)
			if k == nil then return "None" end
			if type(k) == "string" then return k end
			if type(k) == "userdata" or type(k) == "table" then
				local n = k.Name
				if type(n) == "string" then return n end
			end
			return "None"
		end
		local capCancel = nil
		local capInput = nil
		local dead = false
		local storedKb = S.Store.Get(opt.Flag, keyStr(opt.Default))
		local keyName = (type(storedKb) == "string") and storedKb or keyStr(opt.Default)
		local capturing = false
		local capGen = 0
		local held = false
		local function render()
			local _, touch = S.Input.Get()
			if not capturing then
				if S.Cancel then S.Cancel(btn, "BackgroundTransparency") end
				btn.BackgroundTransparency = 0
			end
			btn.BackgroundColor3 = capturing and T.Off or T.PanelDark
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
				if capturing then
					if capCancel then capCancel() end
					return
				end
				release()
				if S.__kbCapCancel then pcall(S.__kbCapCancel) end
				capturing = true
				capCancel = function()
					S.__kbCapInput = nil
					if capturing then capturing = false render() end
					if S.__kbCapCancel == capCancel then S.__kbCapCancel = nil end
				end
				S.__kbCapCancel = capCancel
				render()
				capGen += 1
				local gen = capGen
				local pulseN = 0
				local function pulse()
					if not capturing or dead or gen ~= capGen then return end
					pulseN += 1
					if pulseN > 22 then if capCancel then capCancel() end return end
					S.Tween(btn, { BackgroundTransparency = 0.55 }, 0.45)
					S.Delay(0.45, function()
						if not capturing or dead or gen ~= capGen then return end
						S.Tween(btn, { BackgroundTransparency = 0.3 }, 0.45)
						S.Delay(0.45, pulse)
					end)
				end
				pulse()
			end
		end)
		local pressSet = {}
		local function srcReleased(input)
			if pressSet[input] then
				pressSet[input] = nil
				if not next(pressSet) then release() end
			end
		end
		btn.InputBegan:Connect(function(input)
			local _, touch = S.Input.Get()
			if touch and mode == "長押し" and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then
				if Core.inGrip(btn, input) then return end
				pressSet[input] = true
				press()
			end
		end)
		btn.InputEnded:Connect(function(input)
			if mode == "長押し" then srcReleased(input) end
		end)
		local uisK = nil
		pcall(function() uisK = game:GetService("UserInputService") end)
		local netK = nil
		if uisK and uisK.InputEnded then
			netK = uisK.InputEnded:Connect(function(i2)
				if mode == "長押し" then srcReleased(i2) end
			end)
		end
		local offKey = S.Input.OnKey(function(input, gpe, ended)
			if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
			if not ended and capturing and not gpe then
				capGen += 1
				capturing = false
				capInput = input
				S.__kbCapInput = input
				if S.__kbCapCancel == capCancel then S.__kbCapCancel = nil end
				local kn = input.KeyCode.Name
				if kn == "Escape" then render() return true end
				keyName = (kn == "Backspace" or kn == "Delete") and "None" or kn
				S.Store.Set(opt.Flag, keyName)
				render()
				return true
			end
			if S.__kbCapInput == input then S.__kbCapInput = nil capInput = nil return end
			if keyName == "None" or input.KeyCode.Name ~= keyName then return end
			if ended then
				release()
			elseif not gpe and not S.__kbCapCancel then
				press()
			end
		end)
		syncFlag(f, opt.Flag, function(v)
			if type(v) == "string" then
				if v ~= keyName then keyName = v render() end
			else
				keyName = keyStr(opt.Default)
				render()
			end
		end)
		local offChange = S.Input.OnChange(render)
		f.Destroying:Connect(function()
			dead = true
			if capCancel and S.__kbCapCancel == capCancel then S.__kbCapCancel = nil end
			if capInput and S.__kbCapInput == capInput then S.__kbCapInput = nil end
			if netK then pcall(function() netK:Disconnect() end) end
			offKey()
			offChange()
		end)
		render()
		if opt.Flag then
			regRef(f, function()
				local sv = S.Store.Get(opt.Flag, keyStr(opt.Default))
				keyName = (type(sv) == "string") and sv or keyStr(opt.Default)
				render()
			end)
		end
		depend(f, opt)
		tooltip(f, opt)
		local obj = { Frame = f }
		function obj.GetState() return held end
		function obj.SetValue(key, m)
			held = false
			for k in pairs(pressSet) do pressSet[k] = nil end
			if key then
				local kn = nil
				if type(key) == "string" then kn = key
				elseif (type(key) == "table" or type(key) == "userdata") and type(key.Name) == "string" then kn = key.Name end
				if kn then
					keyName = kn
					S.Store.Set(opt.Flag, keyName)
				end
			end
			if m then mode = m end
			render()
		end
		function obj.Get() return keyName end
		function obj.Set(key) obj.SetValue(key) end
		attachVis(f, obj)
		return Core.dualize(obj)
	end

	return P
end
