local S = select(1, ...) or _G.__OSAGE
if not S then S = {} end
pcall(function() _G.__OSAGE = S end)
if getgenv then pcall(function() getgenv().__OSAGE = S end) end

S.Theme = {
	Bg = Color3.fromRGB(154, 154, 154),
	Panel = Color3.fromRGB(255, 255, 255),
	PanelDark = Color3.fromRGB(14, 14, 14),
	Text = Color3.fromRGB(14, 14, 14),
	TextOnDark = Color3.fromRGB(242, 242, 242),
	Sub = Color3.fromRGB(70, 70, 70),
	SubOnDark = Color3.fromRGB(184, 184, 184),
	Line = Color3.fromRGB(30, 30, 30),
	Track = Color3.fromRGB(110, 110, 110),
	Off = Color3.fromRGB(120, 120, 120),
	Radius = 10,
	RowWide = 44,
	RowCompact = 52,
}

S.Settings = {
	Title = "OSAGE UI",
	Subtitle = "original",
	Footer = "OSAGE UI",
	BackgroundAssetId = "",
	BackgroundFile = "ui_bg.jpg",
	ConfigFile = "osage_config.json",
}
