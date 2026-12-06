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
	f.Visible = not f:GetAttribute("SearchHidden")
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
		local off = S.Store.OnFlag(flag, function(_, v) apply(v) end)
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
		-- Fast path: with no active search in any window, every hook would
		-- early-return anyway — skip the per-element pcall fan-out.
		if S._searchActive and S._searchActive > 0 and S._searchHooks then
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
		f:SetAttribute("SearchName", (type(name) == "string" or type(name) == "number") and tostring(name) or "")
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

	local ctx = { makeApi = makeApi, container = container, card = card, titleIn = titleIn, descIn = descIn, norm = norm, extraH = extraH, regRef = regRef, syncFlag = syncFlag, trackAll = trackAll, rowH = rowH, scrollPage = scrollPage, Store = S.Store, Theme = T, Core = Core, announce = announceEl }
	for _, part in pairs(S.ElementsParts or {}) do
		local t = part(ctx)
		for k, v in pairs(t) do api[k] = v end
	end

	local function isOpts(t) return type(t) == "table" and t[1] == nil end
	for _, k in ipairs({ "Label", "Paragraph", "Section", "Button", "Toggle", "Slider", "Dropdown", "ColorPicker" }) do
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

	return api
end

function Elements.New(page)
	return makeApi(page, page)
end
