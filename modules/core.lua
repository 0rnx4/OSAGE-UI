local S = _G.__OSAGE

local Core = {}
S.Core = Core

function Core.mk(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props or {}) do
		if k ~= "Parent" then
			pcall(function() o[k] = v end)
		end
	end
	o.Parent = parent
	return o
end

function Core.corner(parent, r)
	return Core.mk("UICorner", { CornerRadius = UDim.new(0, r or S.Theme.Radius) }, parent)
end

function Core.stroke(parent, a)
	return Core.mk("UIStroke", { Color = S.Theme.Line, Transparency = a or 0.6, Thickness = 1 }, parent)
end

function Core.bgSource()
	local cfg = S.Settings
	if cfg.BackgroundAssetId ~= "" then
		return "rbxassetid://" .. cfg.BackgroundAssetId
	end
	if getcustomasset then
		local ok, res = pcall(getcustomasset, cfg.BackgroundFile)
		if ok and type(res) == "string" and res ~= "" then
			return res
		end
	end
	return ""
end

function Core.clampGuiParent(lp)
	local parent = lp:WaitForChild("PlayerGui")
	if gethui then
		local ok, hui = pcall(gethui)
		if ok and hui then parent = hui end
	end
	return parent
end
