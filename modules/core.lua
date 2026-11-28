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

function Core.bgSourceFor(assetId, file)
	if assetId and assetId ~= "" then
		return "rbxassetid://" .. assetId
	end
	if getcustomasset then
		local ok, res = pcall(getcustomasset, file or S.Settings.BackgroundFile)
		if ok and type(res) == "string" and res ~= "" then
			return res
		end
	end
	return ""
end

function Core.bgSource()
	return Core.bgSourceFor(S.Settings.BackgroundAssetId, S.Settings.BackgroundFile)
end

function Core.clampGuiParent(lp)
	local pg = lp:FindFirstChildOfClass("PlayerGui") or lp:WaitForChild("PlayerGui", 5)
	if pg then return pg end
	if gethui then
		local ok, hui = pcall(gethui)
		if ok and hui then return hui end
	end
	return lp
end

function Core.destroyStale(name)
	if gethui then
		local ok, hui = pcall(gethui)
		if ok and hui and hui ~= Core.clampGuiParent(game:GetService("Players").LocalPlayer) then
			local stale = hui:FindFirstChild(name)
			if stale then stale:Destroy() end
		end
	end
end
