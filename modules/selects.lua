local S = select(1, ...) or _G.__OSAGE
local Core = S.Core
local T = S.Theme

S.ElementsParts = S.ElementsParts or {}

S.ElementsParts.Selects = function(ctx)
	local card = ctx.card
	local titleIn = ctx.titleIn
	local descIn = ctx.descIn
	local depend = ctx.depend
	local tooltip = ctx.tooltip
	local norm = ctx.norm
	local extraH = ctx.extraH
	local regRef = ctx.regRef
	local trackAll = ctx.trackAll
	local rowH = ctx.rowH
	local P = {}
	local function dropShell(text, opt, baseH)
		local f = card(text, baseH)
		f.ClipsDescendants = true
		titleIn(f, text, 170)
		local btn = Core.mk("TextButton", {
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 8),
			Size = UDim2.new(0, 132, 0, 28), BackgroundColor3 = T.PanelDark, TextColor3 = T.TextOnDark,
			Font = Enum.Font.BuilderSansBold, TextSize = 13, ZIndex = 16,
		}, f)
		Core.corner(btn, 7)
		local list = Core.mk("Frame", {
			Position = UDim2.new(0, 8, 0, baseH - 2), Size = UDim2.new(1, -16, 0, 0),
			BackgroundTransparency = 1, Visible = false, ZIndex = 16,
		}, f)
		Core.mk("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, list)
		return f, btn, list
	end

	local function dropToggle(f, btn, list, rowsCell, baseH, render)
		local open = false
		btn.Activated:Connect(function()
			open = not open
			list.Visible = open
			list.Size = UDim2.new(1, -16, 0, rowsCell.n * 34)
			f.Size = UDim2.new(1, 0, 0, rowH(baseH) + (open and (rowsCell.n * 34 + 6) or 0))
			render(open)
		end)
		return function()
			open = false
			list.Visible = false
			f.Size = UDim2.new(1, 0, 0, rowH(baseH))
			render(false)
		end
	end

	function P.Dropdown(text, opt)
		opt = norm(opt or {})
		if opt.Multi then return P.MultiDropdown(text, opt) end
		local options = opt.Options or {}
		local value = S.Store.Get(opt.Flag, opt.Default or options[1] or "")
		if type(value) ~= "string" and type(value) ~= "number" then
			value = (type(opt.Default) == "string" or type(opt.Default) == "number") and opt.Default or (options[1] or "")
		end
		local baseH = 44 + extraH(opt)
		local f, btn, list = dropShell(text, opt, baseH)
		descIn(f, opt.Desc, 24, 150)
		local withSearch = false
		local rowsCell = { n = #options + (withSearch and 1 or 0) }
		local render
		local buildOpts = nil
		local close = dropToggle(f, btn, list, rowsCell, baseH, function(open)
			if open and buildOpts then buildOpts() end
			render(open)
		end)
		render = function(open) btn.Text = tostring(value) .. (open and "  ▲" or "  ▼") end
		local btns = {}
		local builtOpts = false
		buildOpts = function()
			if builtOpts then return end
			builtOpts = true
		for i, name in ipairs(options) do
			local ob = Core.mk("TextButton", {
				Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = T.Panel, BackgroundTransparency = 0.05,
				Text = name, TextColor3 = T.Text, Font = Enum.Font.BuilderSans, TextSize = 13, ZIndex = 17, LayoutOrder = i + 1,
			}, list)
			Core.corner(ob, 6)
			ob.MouseEnter:Connect(function() ob.BackgroundTransparency = 0.6 end)
			ob.MouseLeave:Connect(function() ob.BackgroundTransparency = 0.05 end)
			btns[i] = ob
			ob.Activated:Connect(function()
				value = name
				close()
				S.Store.Set(opt.Flag, value)
				if opt.Callback then pcall(opt.Callback, value) end
			end)
		end
		end
		local sb
		local function syncSearch()
			local want = #options > 6
			if want ~= withSearch then
				withSearch = want
				if want then
					sb = Core.mk("TextBox", {
						Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = T.Panel, BackgroundTransparency = 0.05,
						Text = "", PlaceholderText = "検索", PlaceholderColor3 = T.Sub, TextColor3 = T.Text,
						Font = Enum.Font.BuilderSans, TextSize = 13, ClearTextOnFocus = false, ZIndex = 17, LayoutOrder = 0,
					}, list)
					Core.corner(sb, 6)
					sb:GetPropertyChangedSignal("Text"):Connect(function()
						local q = string.lower(sb.Text or "")
						for i, ob in ipairs(btns) do
							ob.Visible = (q == "") or (string.find(string.lower(options[i]), q, 1, true) ~= nil)
						end
					end)
				elseif sb then
					sb:Destroy()
					sb = nil
				end
			end
			rowsCell.n = #options + (withSearch and 1 or 0)
		end
		syncSearch()
		render(false)
		if opt.Flag then
			regRef(f, function()
				local sv = S.Store.Get(opt.Flag, opt.Default or options[1] or "")
				if type(sv) ~= "string" and type(sv) ~= "number" then
					sv = (type(opt.Default) == "string" or type(opt.Default) == "number") and opt.Default or (options[1] or "")
				end
				value = sv
				render(false)
			end)
		end
		depend(f, opt)
		tooltip(f, opt)
		local obj = { Frame = f }
		function obj.Get() return value end
		function obj.Set(v, silent)
			value = v
			render(false)
			S.Store.Set(opt.Flag, value)
			if opt.Callback and not silent then pcall(opt.Callback, value) end
		end
		function obj.SetOptions(newOpts)
			options = newOpts or {}
			for _, ob in ipairs(btns) do ob:Destroy() end
			btns = {}
			builtOpts = false
			syncSearch()
			local found = false
			for _, n in ipairs(options) do
				if n == value then found = true break end
			end
			if not found then
				value = options[1] or ""
				S.Store.Set(opt.Flag, value)
			end
			render(false)
			if list.Visible then
				buildOpts()
				list.Size = UDim2.new(1, -16, 0, rowsCell.n * 34)
				f.Size = UDim2.new(1, 0, 0, rowH(baseH) + rowsCell.n * 34 + 6)
			end
		end
		return obj
	end

	function P.MultiDropdown(text, opt)
		opt = norm(opt or {})
		local options = opt.Options or {}
		local saved = S.Store.Get(opt.Flag, opt.Default or {})
		if type(saved) ~= "table" then saved = {} end
		local chosen = {}
		for _, v in ipairs(saved) do chosen[v] = true end
		local baseH = 44 + extraH(opt)
		local f, btn, list = dropShell(text, opt, baseH)
		descIn(f, opt.Desc, 24, 150)
		local function selectedList()
			local out = {}
			for _, name in ipairs(options) do
				if chosen[name] then table.insert(out, name) end
			end
			return out
		end
		local render
		local buildMRef = nil
		local rowsCell = { n = #options }
		local close = dropToggle(f, btn, list, rowsCell, baseH, function(open)
			if open and buildMRef then buildMRef() end
			render(open)
		end)
		render = function(open)
			local n = #selectedList()
			btn.Text = (n == 0 and "未選択" or (n .. "個選択")) .. (open and "  ▲" or "  ▼")
		end
		local painters = {}
		local obs = {}
		local builtM = false
		local buildM
		buildM = function()
			if builtM then return end
			builtM = true
		for _, name in ipairs(options) do
			local ob = Core.mk("TextButton", {
				Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = T.Panel, BackgroundTransparency = 0.05,
				TextColor3 = T.Text, Font = Enum.Font.BuilderSans, TextSize = 13, ZIndex = 17,
			}, list)
			Core.corner(ob, 6)
			ob.MouseEnter:Connect(function() ob.BackgroundTransparency = 0.6 end)
			ob.MouseLeave:Connect(function() ob.BackgroundTransparency = 0.05 end)
			local function paint() ob.Text = (chosen[name] and "✓ " or "　") .. name end
			painters[name] = paint
			obs[name] = ob
			paint()
			ob.Activated:Connect(function()
				chosen[name] = not chosen[name] or nil
				paint()
				render(true)
				local out = selectedList()
				S.Store.Set(opt.Flag, out)
				if opt.Callback then pcall(opt.Callback, out) end
			end)
		end
		end
		buildMRef = buildM
		render(false)
		if opt.Flag then
			regRef(f, function()
				local sv = S.Store.Get(opt.Flag, opt.Default or {})
				if type(sv) ~= "table" then sv = {} end
				for k in pairs(chosen) do chosen[k] = nil end
				for _, v in ipairs(sv) do chosen[v] = true end
				for _, paint in pairs(painters) do paint() end
				render(false)
			end)
		end
		depend(f, opt)
		tooltip(f, opt)
		local obj = { Frame = f }
		function obj.Get() return selectedList() end
		function obj.Set(list, silent)
			for k in pairs(chosen) do chosen[k] = nil end
			for _, v in ipairs(list or {}) do chosen[v] = true end
			for _, paint in pairs(painters) do paint() end
			render(false)
			local out = selectedList()
			S.Store.Set(opt.Flag, out)
			if opt.Callback and not silent then pcall(opt.Callback, out) end
		end
		function obj.SetOptions(newOpts)
			options = newOpts or {}
			rowsCell.n = #options
			for _, ob in pairs(obs) do ob:Destroy() end
			obs = {}
			painters = {}
			builtM = false
			local valid = {}
			for _, n in ipairs(options) do valid[n] = true end
			for k in pairs(chosen) do
				if not valid[k] then chosen[k] = nil end
			end
			S.Store.Set(opt.Flag, selectedList())
			if list.Visible then
				buildM()
				list.Size = UDim2.new(1, -16, 0, rowsCell.n * 34)
				f.Size = UDim2.new(1, 0, 0, rowH(baseH) + rowsCell.n * 34 + 6)
			end
			render(false)
		end
		return obj
	end

	return P
end
