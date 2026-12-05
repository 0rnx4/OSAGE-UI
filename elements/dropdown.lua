local S = select(1, ...) or _G.__OSAGE
local Core = S.Core
local T = S.Theme

S.ElementsParts = S.ElementsParts or {}

local ROW = 34
local MAXLIST = 210

S.ElementsParts.Dropdown = function(ctx)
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
	local rowH = ctx.rowH
	local P = {}

	local function dropShell(text, baseH)
		local f = card(text, baseH)
		f.ClipsDescendants = true
		titleIn(f, text, 148)
		local btn = Core.mk("TextButton", {
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 8),
			Size = UDim2.new(0, 132, 0, 28), BackgroundColor3 = T.PanelDark, TextColor3 = T.TextOnDark,
			Font = Enum.Font.BuilderSansBold, TextSize = 13, ZIndex = 16, TextTruncate = Enum.TextTruncate.AtEnd,
		}, f)
		Core.corner(btn, 8)
		local list = Core.mk("ScrollingFrame", {
			Position = UDim2.new(0, 8, 0, rowH(baseH) - 2), Size = UDim2.new(1, -16, 0, 0),
			BackgroundColor3 = T.Pop, BackgroundTransparency = 0.04, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = T.Line,
			CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
			Visible = false, ZIndex = 16,
		}, f)
		Core.corner(list, 10)
		Core.strokeFx(list, 0.8)
		Core.mk("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, list)
		list.Position = UDim2.new(0, 8, 0, rowH(baseH) - 2)
		S.Elements._relayoutHooks = S.Elements._relayoutHooks or {}
		S.Elements._relayoutHooks[f] = function() list.Position = UDim2.new(0, 8, 0, rowH(baseH) - 2) end
		f.Destroying:Connect(function() if S.Elements._relayoutHooks then S.Elements._relayoutHooks[f] = nil end end)
		local ctl = { open = false }
		function ctl.Layout(rows)
			local h = math.min(rows * ROW, MAXLIST)
			list.Size = UDim2.new(1, -16, 0, h)
			local extra = (ctl.open and rows > 0) and (h + 6) or 0
			f:SetAttribute("Extra", extra)
			list.Position = UDim2.new(0, 8, 0, rowH(baseH) - 2)
			local target = UDim2.new(1, 0, 0, rowH(baseH) + extra)
			ctl.hideToken = (ctl.hideToken or 0) + 1
			if ctl.open then
				list.Visible = true
				S.Tween(f, { Size = target }, 0.25, Enum.EasingStyle.Quint)
			elseif list.Visible then
				local tk = ctl.hideToken
				S.Tween(f, { Size = target }, 0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
				S.Delay(0.17, function()
					if ctl.hideToken == tk and not ctl.open and list.Parent then list.Visible = false end
				end)
			else
				f.Size = target
			end
		end
		return f, btn, list, ctl
	end

	local function fmtValD(v)
		if type(v) ~= "number" then return tostring(v) end
		if v == math.floor(v) then return string.format("%.0f", v) end
		if v ~= 0 and v < 1 and v > -1 then
			local t = string.format("%.10f", v)
			t = string.gsub(t, "0+$", "")
			t = string.gsub(t, "%.$", "")
			if t ~= "" and t ~= "-0" and t ~= "0" then return t end
		end
		return tostring(v)
	end

	local function build(text, opt)
		local fire = Core.firer()
		local options = {}
		if type(opt.Options) == "table" then
			local seen = {}
			for _, o in ipairs(opt.Options) do
				if (type(o) == "string" or type(o) == "number") and o == o and o ~= math.huge and o ~= -math.huge and not seen[o] then seen[o] = true table.insert(options, o) end
			end
		end
		local value
		local function inOptions(v)
			for _, o in ipairs(options) do if o == v then return true end end
			return false
		end
		local function fallback()
			if (type(opt.Default) == "string" or type(opt.Default) == "number") and inOptions(opt.Default) then return opt.Default end
			return options[1] or ""
		end
		value = S.Store.Get(opt.Flag, opt.Default or options[1] or "")
		if (type(value) ~= "string" and type(value) ~= "number") or not inOptions(value) then
			local rawV = value
			value = fallback()
			if opt.Flag and value ~= rawV then S.Store.Set(opt.Flag, value) end
		end
		local baseH = 44 + extraH(opt)
		local f, btn, list, ctl = dropShell(text, baseH)
		descIn(f, opt.Desc, 38, 20)

		local btns = {}
		local btnLowers = {}
		local built = false
		local optsDirty = false
		local sb = nil

		local function isSel(name)
			return name == value
		end
		local function renderBtn()
			local arrow = ctl.open and "  ▲" or "  ▼"
			btn.Text = fmtValD(value) .. arrow
		end
		local function paint(name)
			local ob = btns[name]
			if not ob then return end
			local sel = isSel(name)
			ob.Text = (sel and "✓ " or "　") .. fmtValD(name)
			ob.BackgroundColor3 = sel and T.PanelDark or T.Panel
			ob.TextColor3 = sel and T.TextOnDark or T.Text
		end
		local function paintAll() for name in pairs(btns) do paint(name) end end
		local function relayout()
			local n = sb and 1 or 0
			for _, ob in pairs(btns) do
				if ob.Visible then n += 1 end
			end
			ctl.Layout(built and n or (#options + (sb and 1 or 0)))
		end
		local function applyFilter()
			local q = sb and string.lower(sb.Text or "") or ""
			for _, name in ipairs(options) do
				local ob = btns[name]
				if ob then
					ob.Visible = (q == "") or (string.find(btnLowers[name] or string.lower(tostring(name)), q, 1, true) ~= nil)
				end
			end
			if ctl.open then relayout() end
		end
		local buildOpts
		buildOpts = function()
			if built and not optsDirty then return end
			built = true
			optsDirty = false
			for i, name in ipairs(options) do
				local ob = btns[name]
				if ob then
					-- SetOptions kept this option: reuse its button (its
					-- Activated closure already captures this name).
					ob.LayoutOrder = i
					paint(name)
				else
					ob = Core.mk("TextButton", {
						Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = T.Panel, BackgroundTransparency = 0.22,
						TextColor3 = T.Text, Font = Enum.Font.BuilderSans, TextSize = 13, ZIndex = 17, LayoutOrder = i,
						TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
					}, list)
					Core.corner(ob, 8)
					ob.MouseEnter:Connect(function() ob.BackgroundTransparency = 0.08 end)
					ob.MouseLeave:Connect(function() ob.BackgroundTransparency = 0.22 end)
					btns[name] = ob
					btnLowers[name] = string.lower(tostring(name))
					paint(name)
					ob.Activated:Connect(function()
						local changed = name ~= value
						value = name
						paintAll()
						ctl.open = false
						ctl.Layout(0)
						renderBtn()
						if changed then
							S.Store.Set(opt.Flag, value)
							fire(opt.Callback, value)
						end
					end)
				end
			end
		end
		local function syncSearch()
			local want = #options > 6
			if want and not sb then
				sb = Core.mk("TextBox", {
					Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = T.Panel, BackgroundTransparency = 0.22,
					Text = "", PlaceholderText = "検索", PlaceholderColor3 = T.Sub, TextColor3 = T.Text,
					Font = Enum.Font.BuilderSans, TextSize = 13, ClearTextOnFocus = false, ZIndex = 17, LayoutOrder = 0,
				}, list)
				Core.corner(sb, 8)
				Core.stroke(sb, 0.8)
				sb:GetPropertyChangedSignal("Text"):Connect(applyFilter)
			elseif not want and sb then
				sb:Destroy()
				sb = nil
			end
		end

		btn.Activated:Connect(function()
			btn.BackgroundTransparency = 0.3
			S.Tween(btn, { BackgroundTransparency = 0 }, 0.2)
			ctl.open = not ctl.open
			if ctl.open then
				buildOpts()
				applyFilter()
			else
				ctl.Layout(0)
			end
			renderBtn()
		end)
		syncSearch()
		renderBtn()

		local function reload()
			local sv = S.Store.Get(opt.Flag, opt.Default or options[1] or "")
			if (type(sv) ~= "string" and type(sv) ~= "number") or not inOptions(sv) then
				local rawSv = sv
				sv = fallback()
				if opt.Flag and sv ~= rawSv then S.Store.Set(opt.Flag, sv) end
			end
			value = sv
			paintAll()
			ctl.open = false
			ctl.Layout(0)
			renderBtn()
			fire(opt.Callback, value)
		end
		if opt.Flag then regRef(f, reload) end
		depend(f, opt)
		tooltip(f, opt)

		local obj = { Frame = f }
		function obj.Get()
			return value
		end
		function obj.Set(v, silent)
			if not inOptions(v) or v == value then return end
			value = v
			paintAll()
			renderBtn()
			S.Store.Set(opt.Flag, value)
			if not silent then fire(opt.Callback, value) end
		end
		function obj.SetOptions(newOpts)
			if type(newOpts) ~= "table" then return end
			local newOptions = {}
			do
				local seen = {}
				for _, o in ipairs(newOpts) do
					if (type(o) == "string" or type(o) == "number") and o == o and o ~= math.huge and o ~= -math.huge and not seen[o] then seen[o] = true table.insert(newOptions, o) end
				end
			end
			local before = value
			-- Destroy only the buttons whose option vanished; survivors are
			-- reused by buildOpts (rebuilding all 50 buttons per call was
			-- the dropdown's hottest path).
			local keep = {}
			for _, o in ipairs(newOptions) do keep[o] = true end
			for name, ob in pairs(btns) do
				if not keep[name] then
					ob:Destroy()
					btns[name] = nil
					btnLowers[name] = nil
				end
			end
			options = newOptions
			optsDirty = true
			syncSearch()
			local found = false
			for _, n in ipairs(options) do
				if n == value then found = true break end
			end
			if not found then
				value = options[1] or ""
				S.Store.Set(opt.Flag, value)
			end
			if ctl.open then
				buildOpts()
				applyFilter()
			else
				ctl.Layout(0)
			end
			renderBtn()
			local after = value
			if after ~= before then
				fire(opt.Callback, value)
			end
		end
		syncFlag(f, opt.Flag, function(v)
			if inOptions(v) and v ~= value then
				value = v
				paintAll()
				renderBtn()
			end
		end)
		fire(opt.Callback, value)
		attachVis(f, obj)
		return Core.dualize(obj)
	end

	function P.Dropdown(text, opt)
		opt = norm(opt or {})
		return build(text, opt)
	end

	return P
end
