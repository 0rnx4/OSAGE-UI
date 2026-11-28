local S = select(1, ...) or _G.__OSAGE
if not S then S = {} end
pcall(function() _G.__OSAGE = S end)
if getgenv then pcall(function() getgenv().__OSAGE = S end) end

local Palettes = {
	["モノクロ"] = {
		Bg = Color3.fromRGB(154, 154, 154), Panel = Color3.fromRGB(255, 255, 255),
		PanelDark = Color3.fromRGB(14, 14, 14), Text = Color3.fromRGB(14, 14, 14),
		TextOnDark = Color3.fromRGB(242, 242, 242), Sub = Color3.fromRGB(70, 70, 70),
		SubOnDark = Color3.fromRGB(184, 184, 184), Line = Color3.fromRGB(30, 30, 30),
		Track = Color3.fromRGB(110, 110, 110), Off = Color3.fromRGB(120, 120, 120),
		Veil = Color3.fromRGB(235, 235, 235),
	},
	["ダーク"] = {
		Bg = Color3.fromRGB(18, 18, 18), Panel = Color3.fromRGB(30, 30, 30),
		PanelDark = Color3.fromRGB(240, 240, 240), Text = Color3.fromRGB(242, 242, 242),
		TextOnDark = Color3.fromRGB(14, 14, 14), Sub = Color3.fromRGB(170, 170, 170),
		SubOnDark = Color3.fromRGB(40, 40, 40), Line = Color3.fromRGB(70, 70, 70),
		Track = Color3.fromRGB(70, 70, 70), Off = Color3.fromRGB(80, 80, 80),
		Veil = Color3.fromRGB(10, 10, 10),
	},
	["ライト"] = {
		Bg = Color3.fromRGB(225, 225, 225), Panel = Color3.fromRGB(255, 255, 255),
		PanelDark = Color3.fromRGB(30, 30, 30), Text = Color3.fromRGB(20, 20, 20),
		TextOnDark = Color3.fromRGB(250, 250, 250), Sub = Color3.fromRGB(100, 100, 100),
		SubOnDark = Color3.fromRGB(200, 200, 200), Line = Color3.fromRGB(160, 160, 160),
		Track = Color3.fromRGB(190, 190, 190), Off = Color3.fromRGB(180, 180, 180),
		Veil = Color3.fromRGB(255, 255, 255),
	},
}

local Theme = { Radius = 10, RowWide = 44, RowCompact = 52, Current = "モノクロ", Palettes = Palettes }
S.Theme = Theme

local function applyPalette(name)
	local pal = Palettes[name]
	if not pal then return false end
	for k, v in pairs(pal) do Theme[k] = v end
	Theme.Current = name
	return true
end
applyPalette("モノクロ")

function Theme.Swap(root, name)
	local old = Palettes[Theme.Current]
	local new = Palettes[name]
	if not old or not new or not root then return false end
	local keys = {}
	for k in pairs(new) do table.insert(keys, k) end
	local function swapColor(cur)
		for _, k in ipairs(keys) do
			if cur == old[k] then return new[k] end
		end
		return nil
	end
	local function visit(o)
		if o:IsA("GuiObject") then
			local bg = swapColor(o.BackgroundColor3)
			if bg then o.BackgroundColor3 = bg end
		end
		if o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox") then
			local tc = swapColor(o.TextColor3)
			if tc then o.TextColor3 = tc end
		end
		if o:IsA("UIStroke") then
			local sc = swapColor(o.Color)
			if sc then o.Color = sc end
		end
	end
	visit(root)
	for _, o in ipairs(root:GetDescendants()) do visit(o) end
	applyPalette(name)
	return true
end

S.Settings = {
	Title = "OSAGE UI",
	Subtitle = "",
	Footer = "OSAGE UI",
	BackgroundAssetId = "",
	BackgroundFile = "ui_bg.jpg",
	ConfigFile = "osage_config.json",
}
