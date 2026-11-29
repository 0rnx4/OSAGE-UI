local S = select(1, ...) or _G.__OSAGE
local Core = S.Core
local T = S.Theme

S.ElementsParts = S.ElementsParts or {}

S.ElementsParts.Textbox = function(ctx)
	local card = ctx.card
	local titleIn = ctx.titleIn
	local descIn = ctx.descIn
	local depend = ctx.depend
	local tooltip = ctx.tooltip
	local norm = ctx.norm
	local extraH = ctx.extraH
	local regRef = ctx.regRef
	local attachVis = ctx.attachVis
	local trackAll = ctx.trackAll
	local rowH = ctx.rowH
	local scrollPage = ctx.scrollPage
	local makeApi = ctx.makeApi
	local P = {}

	function P.Textbox(text, opt)
		opt = norm(opt or {})
		local fire = Core.firer()
		local f = card(text, 44 + extraH(opt))
		titleIn(f, text, 190)
		descIn(f, opt.Desc, 26, 190)
		local function stored()
			return S.Store.Get(opt.Flag, opt.Default or (opt.Number and 0 or ""))
		end
		local box = Core.mk("TextBox", {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0),
			Size = UDim2.new(0, 170, 0, 32), BackgroundColor3 = T.Panel, BackgroundTransparency = 0.05,
			Text = tostring(stored()), PlaceholderText = opt.Placeholder or "", PlaceholderColor3 = T.Sub,
			TextColor3 = T.Text, Font = Enum.Font.BuilderSans, TextSize = 14, ClearTextOnFocus = false, ZIndex = 16,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, f)
		Core.corner(box, 7)
		local boxStroke = Core.stroke(box, 0.8)
		box.Focused:Connect(function() S.Tween(boxStroke, { Transparency = 0.25 }, 0.12) end)
		box.FocusLost:Connect(function() S.Tween(boxStroke, { Transparency = 0.8 }, 0.12) end)
		local lastText = box.Text
		local function commit(silent)
			local v = box.Text
			if opt.Number then
				v = tonumber(v)
				if v == nil then
					box.Text = opt.Flag and tostring(stored()) or lastText
					return
				end
				box.Text = tostring(v)
				lastText = box.Text
			end
			S.Store.Set(opt.Flag, v)
			if not silent then fire(opt.Callback, v) end
		end
		box.FocusLost:Connect(function() commit() end)
		if opt.Flag then
			regRef(f, function()
				box.Text = tostring(stored())
				lastText = box.Text
			end)
		end
		depend(f, opt)
		tooltip(f, opt)
		local obj = { Frame = f }
		function obj.Set(v, silent)
			box.Text = tostring(v)
			commit(silent)
		end
		function obj.Get()
			if opt.Number then return tonumber(box.Text) end
			return box.Text
		end
		attachVis(f, obj)
		return Core.dualize(obj)
	end

	return P
end
