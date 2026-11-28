local S = select(1, ...) or _G.__OSAGE
local Core = S.Core
local T = S.Theme

local Notify = { Holder = nil, Count = 0, Holders = {}, Seq = 0 }
S.Notify = Notify

function Notify.Init(gui)
	local holder = Core.mk("Frame", {
		Name = "Notify", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 48),
		Size = UDim2.new(0, 250, 0, 300), BackgroundTransparency = 1, ZIndex = 60,
	}, gui)
	Core.mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Right }, holder)
	table.insert(Notify.Holders, holder)
	Notify.Holder = holder
	return holder
end

local function liveHolder()
	for i = #Notify.Holders, 1, -1 do
		local h = Notify.Holders[i]
		if h and h.Parent then return h end
		table.remove(Notify.Holders, i)
	end
	return nil
end

function Notify.Push(text, dur)
	local holder = liveHolder()
	if not holder then return end
	if Notify.Count >= 4 then return end
	Notify.Count += 1
	Notify.Seq += 1
	local b = Core.mk("TextButton", {
		Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = T.PanelDark, BackgroundTransparency = 0.08,
		Text = tostring(text), TextColor3 = T.TextOnDark, Font = Enum.Font.BuilderSans, TextSize = 13,
		AutoButtonColor = true, ZIndex = 61, LayoutOrder = Notify.Seq,
	}, holder)
	Core.corner(b, 10)
	Core.stroke(b, 0.85)
	local gone = false
	local function dismiss()
		if gone then return end
		gone = true
		Notify.Count = math.max(0, Notify.Count - 1)
		b:Destroy()
	end
	b.Activated:Connect(dismiss)
	S.Delay(dur or 4, dismiss)
end
