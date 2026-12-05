local S = select(1, ...) or _G.__OSAGE
local Core = S.Core
local T = S.Theme

S.ElementsParts = S.ElementsParts or {}

S.ElementsParts.Basics = function(ctx)
	local card = ctx.card
	local announce = ctx.announce
	local titleIn = ctx.titleIn
	local descIn = ctx.descIn
	local depend = ctx.depend
	local tooltip = ctx.tooltip
	local norm = ctx.norm
	local extraH = ctx.extraH
	local regRef = ctx.regRef
	local trackAll = ctx.trackAll
	local rowH = ctx.rowH
	local scrollPage = ctx.scrollPage
	local makeApi = ctx.makeApi
	local attachVis = ctx.attachVis
	local container = ctx.container
	local P = {}


	function P.Label(text, opt)
		opt = norm(opt or {})
		local f = card(text, 34)
		local l = titleIn(f, text)
		l.Font = Enum.Font.BuilderSans
		l.Size = UDim2.new(1, -16, 1, 0)
		l.Position = UDim2.new(0, 8, 0, 0)
		depend(f, opt)
		tooltip(f, opt)
		return f
	end

	function P.Paragraph(text, opt)
		opt = norm(opt or {})
		if type(text) == "table" then
			text = tostring(text.Title or "") .. (text.Content and ("\n" .. tostring(text.Content)) or "")
		end
		text = tostring(text)
		if type(opt.Content) == "string" and opt.Content ~= "" and not string.find(text, opt.Content, 1, true) then
			text = (text ~= "" and (text .. "\n") or "") .. opt.Content
		end
		local f = card(text, 30)
		f:SetAttribute("BaseH", nil)
		f.Size = UDim2.new(1, 0, 0, 0)
		f.AutomaticSize = Enum.AutomaticSize.Y
		Core.mk("UIPadding", { PaddingTop = UDim.new(0, 7), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, f)
		local l = titleIn(f, text)
		l.Font = Enum.Font.BuilderSans
		l.TextSize = 12
		l.TextColor3 = T.Sub
		l.Size = UDim2.new(1, 0, 0, 0)
		l.Position = UDim2.new(0, 0, 0, 0)
		l.AutomaticSize = Enum.AutomaticSize.Y
		l.TextTruncate = Enum.TextTruncate.None
		l.TextWrapped = true
		l.LineHeight = 1.4
		l.TextYAlignment = Enum.TextYAlignment.Top
		depend(f, opt)
		tooltip(f, opt)
		return f
	end

	function P.Section(text, opt)
		opt = norm(opt or {})
		local f = Core.mk("Frame", {
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = T.Panel, BackgroundTransparency = 1, ZIndex = 15,
			LayoutOrder = Core.nextOrder(),
		}, container)
		Core.corner(f, 12)
		f:SetAttribute("SearchName", (type(text) == "string" or type(text) == "number") and tostring(text) or "")
		trackAll(f)
		announce(f)
		local head = Core.mk("TextLabel", {
			Size = UDim2.new(1, -16, 0, 26), Position = UDim2.new(0, 8, 0, 2),
			BackgroundTransparency = 1, Text = text, TextColor3 = T.Sub,
			Font = Enum.Font.BuilderSansBold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 16,
		}, f)
		Core.mk("UIPadding", { PaddingLeft = UDim.new(0, 10) }, head)
		local bar = Core.mk("Frame", {
			Position = UDim2.new(0, -10, 0, 6), Size = UDim2.new(0, 3, 0, 14),
			BackgroundColor3 = T.PanelDark, ZIndex = 16,
		}, head)
		local content = Core.mk("Frame", {
			Position = UDim2.new(0, 6, 0, 30), Size = UDim2.new(1, -12, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = T.Panel, BackgroundTransparency = 0.3, ZIndex = 15,
		}, f)
		Core.corner(content, 14)
		Core.grad(content, 196)
		Core.strokeFx(content, 0.8)
		content:SetAttribute("OsageGroup", true)
		content:SetAttribute("OsageSectionContent", true)
		Core.mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, content)
		Core.mk("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4) }, content)
		local chev = Core.mk("TextLabel", {
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 2), Size = UDim2.new(0, 26, 0, 26),
			BackgroundTransparency = 1, Text = "▼", TextColor3 = T.Sub,
			Font = Enum.Font.BuilderSansBold, TextSize = 12, ZIndex = 16,
		}, f)
		local hbtn = Core.mk("TextButton", {
			Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, Text = "", ZIndex = 17,
		}, f)
		local collapsed = opt.Collapsed and true or false
		content:SetAttribute("OsageCollapsed", collapsed)
		if collapsed then
			content.Visible = false
			chev.Rotation = -90
		end
		hbtn.Activated:Connect(function()
			collapsed = not collapsed
			content:SetAttribute("OsageCollapsed", collapsed)
			content.Visible = not collapsed
			S.Tween(chev, { Rotation = collapsed and -90 or 0 }, 0.15)
		end)
		depend(f, opt)
		tooltip(f, opt)
		local secApi = makeApi(content, scrollPage)
		secApi.Frame = f
		if attachVis then attachVis(f, secApi) end
		return secApi
	end

	function P.Button(text, cb)
		local opt = nil
		if type(cb) == "table" then
			opt = cb
			cb = opt.Callback
		end
		local hasDesc = opt and opt.Desc
		local f = card(text, 44 + (opt and extraH(opt) or 0))
		local b = Core.mk("TextButton", {
			Size = UDim2.new(1, 0, 1, hasDesc and -34 or 0), BackgroundTransparency = 1, Text = text,
			TextColor3 = T.Text, Font = Enum.Font.BuilderSansBold, TextSize = 15, ZIndex = 16,
		}, f)
		local restT = f.BackgroundTransparency
		local pressT = (restT >= 1) and 0.88 or 0.18
		local btnHovered = false
		f.MouseEnter:Connect(function() btnHovered = true end)
		f.MouseLeave:Connect(function() btnHovered = false end)
		local restoreBtnBg
		local pressSetB = {}
		local liveNets = {}
		b.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				pressSetB[input] = true
				f.BackgroundTransparency = pressT
				local uisB = nil
				pcall(function() uisB = game:GetService("UserInputService") end)
				if uisB and uisB.InputEnded then
					local cB = nil
					cB = uisB.InputEnded:Connect(function(i2)
						if i2 == input then
							liveNets[cB] = nil
							if cB then cB:Disconnect() end
							pressSetB[i2] = nil
							if restoreBtnBg then restoreBtnBg() end
						end
					end)
					if cB then liveNets[cB] = true end
				end
			end
		end)
		f.Destroying:Connect(function()
			for cB in pairs(liveNets) do pcall(function() cB:Disconnect() end) end
			liveNets = {}
		end)
		restoreBtnBg = function()
			if btnHovered and not (S.Input and S.Input.Touch) then
				f.BackgroundTransparency = f:GetAttribute("OsageGroup") and 0.88 or 0.22
			else
				f.BackgroundTransparency = restT
			end
		end
		b.InputEnded:Connect(function(input)
			if pressSetB[input] then pressSetB[input] = nil if restoreBtnBg then restoreBtnBg() end end
		end)
		-- (no InputCanceled: absent on Delta; InputEnded covers the restore)
		if opt then
			local dl = descIn(f, opt.Desc, 37)
			if dl then dl.Position = UDim2.new(0, 10, 1, -36) dl.Size = UDim2.new(1, -20, 0, 30) end
			depend(f, opt)
			tooltip(f, opt)
		end
		local armed = false
		local armGen = 0
		local function activate()
			if opt and opt.DoubleClick then
				if not armed then
					armed = true
					armGen += 1
					local gen = armGen
					b.Text = "もう一度押すと実行"
					S.Delay(1.2, function()
						if armGen == gen then
							armed = false
							if b.Parent then b.Text = text end
						end
					end)
				else
					armed = false
					b.Text = text
					S.Safe(cb)
				end
			else
				S.Safe(cb)
			end
		end
		b.Activated:Connect(activate)
		if opt and opt.Bind then ctx.bindChip(f, opt, activate) end
		return f
	end


	return P
end
