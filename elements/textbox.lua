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
	local syncFlag = ctx.syncFlag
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
		local function fmtNum(v)
			if v == math.floor(v) then return string.format("%.0f", v) end
			if v ~= 0 and v < 1 and v > -1 then
				local t = string.format("%.10f", v)
				t = string.gsub(t, "0+$", "")
				t = string.gsub(t, "%.$", "")
				if t ~= "" and t ~= "-0" and t ~= "0" then return t end
			end
			return tostring(v)
		end
		local function stored()
			local v = S.Store.Get(opt.Flag, opt.Default or (opt.Number and 0 or ""))
			if type(v) ~= "string" and type(v) ~= "number" then
				v = opt.Default or (opt.Number and 0 or "")
			end
			if opt.Number then
				local n = tonumber(v)
				if n == nil or n ~= n or n == math.huge or n == -math.huge then
					v = opt.Default or 0
					local dn = tonumber(v)
					if dn == nil or dn ~= dn or dn == math.huge or dn == -math.huge then v = 0 end
				end
			end
			return v
		end
		local box = Core.mk("TextBox", {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0),
			Size = UDim2.new(0, 170, 0, 32), BackgroundColor3 = T.Panel, BackgroundTransparency = 0.05,
			Text = tostring(stored()), PlaceholderText = opt.Placeholder or "", PlaceholderColor3 = T.Sub,
			TextColor3 = T.Text, Font = Enum.Font.BuilderSans, TextSize = 14, ClearTextOnFocus = false, ZIndex = 16,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, f)
		Core.corner(box, 8)
		local boxStroke = Core.stroke(box, 0.8)
		box.Focused:Connect(function() S.Tween(boxStroke, { Transparency = 0.25 }, 0.12) end)
		box.FocusLost:Connect(function() S.Tween(boxStroke, { Transparency = 0.8 }, 0.12) end)
		local lastText = box.Text
		local lastCommitted = opt.Number and tonumber(box.Text) or box.Text
		local focused = false
		local deferredQueue = {}
		local function deferApply(fn)
			if focused then deferredQueue[#deferredQueue + 1] = fn else fn() end
		end
		box.Focused:Connect(function() focused = true end)
		local function commit(silent)
			local v = box.Text
			if opt.Number then
				v = tonumber(v)
				if v == nil or v ~= v or v == math.huge or v == -math.huge then
					box.Text = opt.Flag and tostring(stored()) or lastText
					lastText = box.Text
					lastCommitted = tonumber(box.Text) or lastCommitted
					return
				end
				box.Text = fmtNum(v)
			end
			lastText = box.Text
			if v == lastCommitted then return end
			lastCommitted = v
			S.Store.Set(opt.Flag, v)
			if not silent then fire(opt.Callback, v) end
		end
		box.FocusLost:Connect(function()
			if #deferredQueue > 0 then
				if box.Text == lastText then
					-- focused stays true during the drain: a re-entrant Set from a
					-- callback queues behind the older entries instead of jumping them
					while #deferredQueue > 0 do
						local q = deferredQueue
						deferredQueue = {}
						for _, fn in ipairs(q) do fn() end
					end
				else
					deferredQueue = {}
				end
			end
			focused = false
			commit()
		end)
		if opt.Flag then
			regRef(f, function()
				local function apply()
					box.Text = tostring(stored())
					lastText = box.Text
					lastCommitted = opt.Number and tonumber(box.Text) or box.Text
				end
				deferApply(apply)
			end)
		end
		syncFlag(f, opt.Flag, function(v)
			if type(v) == "string" or type(v) == "number" then
				local function apply()
				if opt.Number then
					local n = tonumber(v)
					if n == nil or n ~= n or n == math.huge or n == -math.huge then return end
					box.Text = fmtNum(n)
					lastText = box.Text
					lastCommitted = n
				else
					box.Text = tostring(v)
					lastText = box.Text
					lastCommitted = box.Text
				end
				end
				deferApply(apply)
			end
		end)
		depend(f, opt)
		tooltip(f, opt)
		local obj = { Frame = f }
		function obj.Set(v, silent)
			if v == nil then v = "" elseif type(v) == "number" then v = tostring(v) elseif type(v) ~= "string" then return end
			local function apply()
				box.Text = v
				commit(silent)
			end
			deferApply(apply)
		end
		function obj.Get()
			if opt.Number then
				local n = tonumber(box.Text)
				if n == nil or n ~= n or n == math.huge or n == -math.huge then return lastCommitted end
				return n
			end
			return box.Text
		end
		attachVis(f, obj)
		return Core.dualize(obj)
	end

	return P
end
