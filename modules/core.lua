local S = select(1, ...) or _G.__OSAGE

local Core = {}
S.Core = Core

function Core.mk(class, props, parent)
	local o = Instance.new(class)
	props = props or {}
	local ok = pcall(function()
		for k, v in pairs(props) do
			if k ~= "Parent" then o[k] = v end
		end
	end)
	if not ok then
		for k, v in pairs(props) do
			if k ~= "Parent" then pcall(function() o[k] = v end) end
		end
	end
	o.Parent = parent
	return o
end

function Core.corner(parent, r)
	return Core.mk("UICorner", { CornerRadius = UDim.new(0, r or S.Theme.Radius) }, parent)
end

function Core.stroke(parent, a)
	return Core.mk("UIStroke", { Color = S.Theme.Line, Transparency = a or 0.6, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, parent)
end

function Core.grad(parent, bottom)
	return Core.mk("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
			ColorSequenceKeypoint.new(0.12, Color3.fromRGB(240, 240, 240)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(bottom, bottom, bottom)),
		}),
		Rotation = 90,
	}, parent)
end

function Core.sheen(parent)
	local f = Core.mk("Frame", {
		Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderSizePixel = 0, ZIndex = 13,
	}, parent)
	f:SetAttribute("NoTheme", true)
	Core.mk("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.88),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Rotation = 90,
	}, f)
	return f
end

function S.Safe(fn, ...)
	if type(fn) ~= "function" then return end
	local ok, err = pcall(fn, ...)
	if not ok then warn("OSAGE UI: " .. tostring(err)) end
end

function Core.dualize(obj)
	for k, fn in pairs(obj) do
		if type(fn) == "function" then
			obj[k] = function(a, ...)
				if a == obj then return fn(...) end
				return fn(a, ...)
			end
		end
	end
	return obj
end

local orderCounter = 0
function Core.nextOrder()
	orderCounter += 1
	return orderCounter
end

local b64rev = {}
do
	local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
	for i = 1, #chars do b64rev[chars:sub(i, i)] = i - 1 end
end

local function b64decode(data)
	data = data:gsub("%s", ""):gsub("=", "")
	local out = {}
	for i = 1, #data, 4 do
		local a = b64rev[data:sub(i, i)] or 0
		local b = b64rev[data:sub(i + 1, i + 1)] or 0
		local cs = data:sub(i + 2, i + 2)
		local ds = data:sub(i + 3, i + 3)
		local c = b64rev[cs] or 0
		local d = b64rev[ds] or 0
		local n = a * 262144 + b * 4096 + c * 64 + d
		out[#out + 1] = string.char(math.floor(n / 65536) % 256)
		if cs ~= "" then out[#out + 1] = string.char(math.floor(n / 256) % 256) end
		if ds ~= "" then out[#out + 1] = string.char(n % 256) end
	end
	return table.concat(out)
end

local function tryGetters(name)
	local getters = { getcustomasset, getsynasset, getasset }
	for i = 1, 3 do
		local getter = getters[i]
		if getter then
			local ok, res = pcall(getter, name)
			if ok and type(res) == "string" and res ~= "" then
				return res
			end
		end
	end
	return nil
end

local function embeddedSource(asset)
	local name = asset.Name or "ui_bg.jpg"
	local need = true
	if isfile and readfile then
		local okF, exists = pcall(isfile, name)
		if okF and exists then
			local okR, cur = pcall(readfile, name)
			if okR and type(cur) == "string" and #cur == (asset.Size or -1) then need = false end
		end
	end
	if need then pcall(writefile, name, b64decode(asset.B64)) end
	return tryGetters(name)
end

function Core.bgSourceFor(assetId, file)
	if assetId and assetId ~= "" then
		if type(assetId) == "string" and string.find(assetId, "://", 1, true) then return assetId end
		return "rbxassetid://" .. tostring(assetId)
	end
	if S.Asset and S.Asset.B64 and writefile then
		local embedded = embeddedSource(S.Asset)
		if embedded then return embedded end
	end
	local seen = {}
	for _, name in ipairs({ file or S.Settings.BackgroundFile, "ui_bg.jpg", "ui_bg.png", "ui_bg.jpeg" }) do
		if name and not seen[name] then
			seen[name] = true
			local got = tryGetters(name)
			if got then return got end
		end
	end
	return ""
end

function Core.bgSource()
	return Core.bgSourceFor(S.Settings.BackgroundAssetId, S.Settings.BackgroundFile)
end

function Core.iconSource()
	if S.AssetIcon and S.AssetIcon.B64 and writefile then
		local got = embeddedSource(S.AssetIcon)
		if got then return got end
	end
	return Core.bgSource()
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

function S.Delay(t, fn, ...)
	if task and task.delay then
		task.delay(t, fn, ...)
		return true
	end
	return false
end

function S.Tween(obj, props, dur)
	if S._tweenOk == nil then
		S._tweenOk = false
		pcall(function()
			local ts = game:GetService("TweenService")
			if ts and ts.Create and TweenInfo and TweenInfo.new then
				S._tweenSvc = ts
				S._tweenOk = true
			end
		end)
	end
	local done = false
	if S._tweenOk then
		pcall(function()
			local tw = S._tweenSvc:Create(obj, TweenInfo.new(dur or 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
			if tw and tw.Play then
				tw:Play()
				done = true
			end
		end)
	end
	if not done then
		for k, v in pairs(props) do
			pcall(function() obj[k] = v end)
		end
	end
end
