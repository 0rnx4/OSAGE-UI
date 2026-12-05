local S = select(1, ...) or _G.__OSAGE
local Core = S.Core
local T = S.Theme

S.ElementsParts = S.ElementsParts or {}

S.ElementsParts.Panels = function(ctx)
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

	function P.Log(text, opt)
		opt = norm(opt or {})
		local logH = opt.Height or 110
		if type(logH) ~= "number" or logH ~= logH or logH < 40 then logH = 110 end
		if logH > 400 then logH = 400 end
		local maxLines = tonumber(opt.MaxLines) or 80
		if maxLines ~= maxLines or maxLines == math.huge or maxLines < 5 then maxLines = 80 end
		if maxLines > 2000 then maxLines = 2000 end
		maxLines = math.floor(maxLines)
		local f = card(text, 40 + logH + extraH(opt))
		titleIn(f, text)
		descIn(f, opt.Desc, 34 + logH)
		local scroll = Core.mk("ScrollingFrame", {
			Position = UDim2.new(0, 6, 0, 34), Size = UDim2.new(1, -12, 0, logH),
			BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
			ScrollBarImageColor3 = T.Line, CanvasSize = UDim2.new(0, 0, 0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 16,
		}, f)
		local label = Core.mk("TextLabel", {
			Size = UDim2.new(1, -4, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
			Text = "", TextColor3 = T.Sub, Font = Enum.Font.BuilderSans, TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
			TextWrapped = true, LineHeight = 1.4, ZIndex = 16,
		}, scroll)
		local lines = {}
		local function render()
			label.Text = table.concat(lines, "\n")
			scroll.CanvasPosition = Vector2.new(0, 99999)
			if task and task.defer then
				task.defer(function()
					if scroll.Parent then scroll.CanvasPosition = Vector2.new(0, 99999) end
				end)
			end
		end
		local obj = { Frame = f }
		function obj.Add(line)
			if line == nil then return end
			table.insert(lines, tostring(line))
			if #lines > maxLines then
				local drop = #lines - maxLines
				if maxLines > 32 then drop = drop + 16 end
				local kept = {}
				for i = drop + 1, #lines do kept[#kept + 1] = lines[i] end
				lines = kept
			end
			render()
		end
		function obj.Clear()
			lines = {}
			render()
		end
		function obj.Get()
			local c = {}
			for i, v in ipairs(lines) do c[i] = v end
			return c
		end
		depend(f, opt)
		tooltip(f, opt)
		return Core.dualize(obj)
	end


	return P
end
