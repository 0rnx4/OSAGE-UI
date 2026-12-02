local S = select(1, ...) or _G.__OSAGE
local Core = S.Core
local T = S.Theme

S.ElementsParts = S.ElementsParts or {}

S.ElementsParts.Toggle = function(ctx)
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
	local bindChip = ctx.bindChip
	local trackAll = ctx.trackAll
	local rowH = ctx.rowH
	local scrollPage = ctx.scrollPage
	local makeApi = ctx.makeApi
	local P = {}

	function P.Toggle(text, opt)
		opt = norm(opt or {})
		local fire = Core.firer()
		local function read()
			local sv = S.Store.Get(opt.Flag, opt.Default and true or false)
			if type(sv) ~= "boolean" then sv = opt.Default and true or false end
			return sv
		end
		local state = read()
		local f = card(text, 44 + extraH(opt))
		local hit = Core.mk("TextButton", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", ZIndex = 16 }, f)
		titleIn(f, text, opt.Bind and 132 or 72)
		descIn(f, opt.Desc, 37, 20)
		local sw = Core.mk("Frame", {
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 7),
			Size = UDim2.new(0, 50, 0, 30), ZIndex = 16,
		}, f)
		Core.corner(sw, 15)
		Core.grad(sw, 232)
		local swStroke = Core.stroke(sw, 0.9)
		local knob = Core.mk("Frame", {
			AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.new(0, 26, 0, 26),
			BackgroundColor3 = T.Panel, ZIndex = 17,
		}, sw)
		Core.corner(knob, 13)
		Core.grad(knob, 215)
		Core.stroke(knob, 0.65)
		local function render(instant)
			sw:SetAttribute("OsageBgRole", state and "PanelDark" or "Off")
			swStroke.Transparency = state and 0.35 or 0.9
			local col = state and T.PanelDark or T.Off
			local pos = state and UDim2.new(1, -28, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)
			if instant then
				sw.BackgroundColor3 = col
				knob.Position = pos
			else
				S.Tween(sw, { BackgroundColor3 = col }, 0.15)
				S.Tween(knob, { Position = pos }, 0.18, Enum.EasingStyle.Back)
			end
		end
		hit.Activated:Connect(function()
			state = not state
			render()
			S.Store.Set(opt.Flag, state)
			S.Store.Flush()
			fire(opt.Callback, state)
		end)
		render(true)
		if opt.Flag then
			regRef(f, function()
				state = read()
				render()
				fire(opt.Callback, state)
			end)
		end
		syncFlag(f, opt.Flag, function(v)
			if type(v) == "boolean" and v ~= state then state = v render() end
		end)
		depend(f, opt)
		tooltip(f, opt)
		local obj = { Frame = f }
		function obj.Set(v, silent)
			local nv = v and true or false
			if nv == state then return end
			state = nv
			render()
			S.Store.Set(opt.Flag, state)
			S.Store.Flush()
			if not silent then fire(opt.Callback, state) end
		end
		function obj.Get() return state end
		fire(opt.Callback, state)
		bindChip(f, opt, function() obj.Set(not state) end)
		attachVis(f, obj)
		return Core.dualize(obj)
	end

	return P
end
