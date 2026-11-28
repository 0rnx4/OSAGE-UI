local S = select(1, ...) or _G.__OSAGE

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
	local target = file or S.Settings.BackgroundFile
	for _, getter in ipairs({ getcustomasset, getsynasset, getasset }) do
		if getter then
			local ok, res = pcall(getter, target)
			if ok and type(res) == "string" and res ~= "" then
				return res
			end
		end
	end
	return ""
end

function Core.bgSource()
	return Core.bgSourceFor(S.Settings.BackgroundAssetId, S.Settings.BackgroundFile)
end

function Core.guiParents(lp)
	local list = {}
	local pg = lp:FindFirstChildOfClass("PlayerGui") or lp:WaitForChild("PlayerGui", 5)
	if pg then table.insert(list, pg) end
	pcall(function()
		local cg = game:GetService("CoreGui")
		if cg then table.insert(list, cg) end
	end)
	if gethui then
		local ok, hui = pcall(gethui)
		if ok and hui then table.insert(list, hui) end
	end
	table.insert(list, lp)
	return list
end

function Core.clampGuiParent(lp)
	return Core.guiParents(lp)[1]
end

function Core.destroyStale(name)
	local lp = game:GetService("Players").LocalPlayer
	if not lp then return end
	local main = Core.clampGuiParent(lp)
	for _, parent in ipairs(Core.guiParents(lp)) do
		if parent ~= main then
			local stale = parent:FindFirstChild(name)
			if stale then stale:Destroy() end
		end
	end
end
