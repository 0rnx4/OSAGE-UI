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
	pcall(function() o.Parent = parent end)
	return o
end

function Core.corner(parent, r)
	return Core.mk("UICorner", { CornerRadius = UDim.new(0, r or S.Theme.Radius) }, parent)
end

function Core.stroke(parent, a)
	return Core.mk("UIStroke", { Color = S.Theme.Line, Transparency = a or 0.6, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, parent)
end

function Core.strokeFx(parent, a)
	local st = Core.stroke(parent, a)
	Core.mk("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.45),
			NumberSequenceKeypoint.new(0.4, 0.9),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Rotation = 90,
	}, st)
	return st
end

function Core.grad(parent, bottom)
	return Core.mk("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
			ColorSequenceKeypoint.new(0.35, Color3.fromRGB(238, 238, 238)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(bottom, bottom, bottom)),
		}),
		Rotation = 90,
	}, parent)
end

function Core.sheen(parent, radius)
	local f = Core.mk("Frame", {
		Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderSizePixel = 0, ZIndex = 13,
	}, parent)
	if radius then Core.corner(f, radius) end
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

local Reg = S.Reg or { list = {} }
S.Reg = Reg

function Reg.add(kind, off)
	if type(off) ~= "function" then return nil end
	local item = { kind = kind, off = off }
	table.insert(Reg.list, item)
	return item
end

function Reg.drop(item)
	if not item then return end
	for i, v in ipairs(Reg.list) do
		if v == item then table.remove(Reg.list, i) break end
	end
end

function Reg.drain(kind)
	local keep, run = {}, {}
	for _, it in ipairs(Reg.list) do
		if kind == nil or it.kind == kind then table.insert(run, it) else table.insert(keep, it) end
	end
	Reg.list = keep
	for i = #run, 1, -1 do pcall(run[i].off) end
end

function Reg.count(kind)
	if not kind then return #Reg.list end
	local n = 0
	for _, it in ipairs(Reg.list) do if it.kind == kind then n += 1 end end
	return n
end

local Err = S.Err or { counts = {} }
S.Err = Err

function Err.note(name)
	Err.counts[name] = (Err.counts[name] or 0) + 1
end

function Err.total()
	local n = 0
	for _, v in pairs(Err.counts) do n += v end
	return n
end

function S.Safe(fn, ...)
	if type(fn) ~= "function" then return end
	local ok, err = pcall(fn, ...)
	if not ok then if S.Err then S.Err.note("callback") end warn("OSAGE UI: " .. tostring(err)) end
end

function Core.firer()
	local busy = false
	return function(fn, ...)
		if busy then return end
		busy = true
		S.Safe(fn, ...)
		busy = false
	end
end

function Core.dualize(obj)
	if obj.Hide == nil and obj.Frame and obj.Frame.SetAttribute and S.Elements and S.Elements.UpdateVisible then
		local fr = obj.Frame
		obj.Hide = function() fr:SetAttribute("HostHidden", true) S.Elements.UpdateVisible(fr) end
		obj.Show = function() fr:SetAttribute("HostHidden", false) S.Elements.UpdateVisible(fr) end
		obj.IsHidden = function() return fr:GetAttribute("HostHidden") == true end
	end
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

local b64byte = {}
do
	local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
	for i = 1, #chars do b64byte[chars:byte(i)] = i - 1 end
end

local function b64decode(data)
	if string.find(data, "%s") then data = data:gsub("%s", "") end
	local len = #data
	while len > 0 and data:byte(len) == 61 do len -= 1 end
	local out = {}
	local o = 0
	local i = 1
	while i + 3 <= len do
		local a, b, c, d = data:byte(i, i + 3)
		local v = (b64byte[a] or 0) * 262144 + (b64byte[b] or 0) * 4096 + (b64byte[c] or 0) * 64 + (b64byte[d] or 0)
		o += 1
		out[o] = string.char(math.floor(v / 65536) % 256, math.floor(v / 256) % 256, v % 256)
		i += 4
	end
	local rem = len - i + 1
	if rem == 2 then
		local a, b = data:byte(i, i + 1)
		local v = (b64byte[a] or 0) * 262144 + (b64byte[b] or 0) * 4096
		out[o + 1] = string.char(math.floor(v / 65536) % 256)
	elseif rem == 3 then
		local a, b, c = data:byte(i, i + 2)
		local v = (b64byte[a] or 0) * 262144 + (b64byte[b] or 0) * 4096 + (b64byte[c] or 0) * 64
		out[o + 1] = string.char(math.floor(v / 65536) % 256, math.floor(v / 256) % 256)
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
	if asset.Checksum then
		local stem, ext = string.match(name, "^(.-)(%.[^%.]*)$")
		if stem then name = stem .. "_" .. tostring(asset.Checksum) .. ext end
	end
	local function cksum(data)
		local sum = 0
		for i = 1, #data do sum = (sum + data:byte(i)) % 1000003 end
		return sum
	end
	local need = true
	if isfile and readfile then
		local okF, exists = pcall(isfile, name)
		if okF and exists then
			local okR, cur = pcall(readfile, name)
			if okR and type(cur) == "string" and #cur == (asset.Size or -1) then
				if not asset.Checksum or cksum(cur) == asset.Checksum then need = false end
			end
		end
	end
	if need then
		local data = b64decode(asset.B64)
		if asset.Checksum and cksum(data) ~= asset.Checksum then
			if S.Err then S.Err.note("store") end
			return nil, name
		end
		pcall(writefile, name, data)
	end
	return tryGetters(name), name
end

local bgCacheB64, bgCacheSrc, bgCacheFile = nil, nil, nil
local iconCacheB64, iconCacheSrc, iconCacheFile, iconFailB64, iconFailAt = nil, nil, nil, nil, 0

function Core.bgSourceFor(assetId, file)
	if not assetId and not file and S.Asset and bgCacheB64 == S.Asset.B64 and bgCacheSrc ~= nil then
		return bgCacheSrc
	end
	if assetId and assetId ~= "" then
		if type(assetId) == "string" and string.find(assetId, "://", 1, true) then return assetId end
		return "rbxassetid://" .. tostring(assetId)
	end
	if file then
		local got = tryGetters(file)
		if got then return got, file end
	end
	if S.Asset and S.Asset.B64 and writefile then
		local embedded, eName = embeddedSource(S.Asset)
		if embedded then return embedded, eName end
	end
	local seen = {}
	for _, name in ipairs({ file or S.Settings.BackgroundFile, "ui_bg.jpg", "ui_bg.png", "ui_bg.jpeg" }) do
		if name and not seen[name] then
			seen[name] = true
			local got = tryGetters(name)
			if got then return got, name end
		end
	end
	return ""
end

local bgResolve = Core.bgSourceFor
function Core.bgSourceFor(assetId, file)
	if not assetId and not file and S.Asset and bgCacheB64 == S.Asset.B64 and bgCacheSrc ~= nil then
		if bgCacheFile and isfile then
			local okF, exists = pcall(isfile, bgCacheFile)
			if okF and not exists then
				bgCacheB64, bgCacheSrc, bgCacheFile = nil, nil, nil
			else
				return bgCacheSrc
			end
		else
			return bgCacheSrc
		end
	end
	local r, rName = bgResolve(assetId, file)
	if not assetId and not file and S.Asset and r ~= "" then
		bgCacheB64, bgCacheSrc, bgCacheFile = S.Asset.B64, r, rName
	end
	return r, rName
end

function Core.bgSource()
	return Core.bgSourceFor(S.Settings.BackgroundAssetId, S.Settings.BackgroundFile)
end

function Core.iconSource()
	if S.AssetIcon and iconCacheB64 == S.AssetIcon.B64 and iconCacheSrc ~= nil then
		if iconCacheFile and isfile then
			local okF, exists = pcall(isfile, iconCacheFile)
			if okF and not exists then
				iconCacheB64, iconCacheSrc, iconCacheFile = nil, nil, nil
			else
				return iconCacheSrc
			end
		else
			return iconCacheSrc
		end
	end
	local r, rName
	if S.AssetIcon and S.AssetIcon.B64 and writefile and (iconFailB64 ~= S.AssetIcon.B64 or (os.clock() - iconFailAt) > 5) then
		r, rName = embeddedSource(S.AssetIcon)
		if not (r and r ~= "") then iconFailB64 = S.AssetIcon.B64 iconFailAt = os.clock() end
	end
	if r and r ~= "" then
		iconCacheB64, iconCacheSrc, iconCacheFile = S.AssetIcon.B64, r, rName
		iconFailB64 = nil
		return r
	end
	return Core.bgSource()
end

function Core.guiParents(lp)
	local list = {}
	pcall(function()
		local cg = game:GetService("CoreGui")
		if cg then table.insert(list, cg) end
	end)
	if lp then
		local pg = lp:FindFirstChildOfClass("PlayerGui") or lp:WaitForChild("PlayerGui", 5)
		if pg then table.insert(list, 1, pg) end
	end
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
	local parents = Core.guiParents(lp)
	local main = parents[1]
	for _, parent in ipairs(parents) do
		if parent ~= main then
			local stale = parent:FindFirstChild(name)
			if stale then
				local live = false
				for _, w in ipairs(S.Windows or {}) do
					if w.Gui == stale then live = true break end
				end
				if not live then stale:Destroy() end
			end
		end
	end
end

function S.CancelAll()
	if not S._tweens then return end
	local seen = {}
	for _, props in pairs(S._tweens) do
		for _, e in pairs(props) do
			if e and e.tw and not seen[e.tw] then
				seen[e.tw] = true
				pcall(function() e.tw:Cancel() end)
			end
		end
	end
	S._tweens = setmetatable({}, { __mode = "k" })
end

function S.Delay(t, fn, ...)
	if task and task.delay then
		local okD = pcall(task.delay, t, fn, ...)
		return okD
	end
	return false
end

function Core.inGrip(obj, input)
	if not (input and input.Position) then return false end
	local node = obj
	while node and node.Parent and not node.Parent:IsA("ScreenGui") do node = node.Parent end
	if not node or not node:IsA("GuiObject") then return false end
	local p, s = node.AbsolutePosition, node.AbsoluteSize
	local z = 40
	local us = node:FindFirstChildOfClass("UIScale")
	if us and type(us.Scale) == "number" and us.Scale == us.Scale and us.Scale > 0 then z = 40 * math.min(us.Scale, 4) end
	local x, y = input.Position.X, input.Position.Y
	return x >= p.X + s.X - z and y >= p.Y + s.Y - z and x <= p.X + s.X and y <= p.Y + s.Y
end

function Core.dip(obj, down, up)
	local sc = nil
	local scHome = nil
	local dipSet = {}
	local dipCount = 0
	local uisConn = nil
	local uis = nil
	pcall(function() uis = game:GetService("UserInputService") end)
	local function dipRestore()
		if uisConn then pcall(function() uisConn:Disconnect() end) uisConn = nil end
		dipSet = {}
		dipCount = 0
		S.Tween(obj, { BackgroundTransparency = up }, 0.16)
		if sc then S.Tween(sc, { Scale = scHome or 1 }, 0.16, Enum.EasingStyle.Quint) end
	end
	local function srcEnded(input)
		if not dipSet[input] then return end
		dipSet[input] = nil
		dipCount -= 1
		if dipCount <= 0 then dipRestore() end
	end
	obj.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			if not dipSet[input] then dipSet[input] = true dipCount += 1 end
			if uis and uis.InputEnded and not uisConn then
				uisConn = uis.InputEnded:Connect(function(inp) srcEnded(inp) end)
			end
			S.Tween(obj, { BackgroundTransparency = down }, 0.1)
			if not sc then
				sc = obj:FindFirstChildOfClass("UIScale") or Core.mk("UIScale", {}, obj)
			end
			if dipCount == 1 then
				-- First press of a new gesture: the resting scale NOW is the home.
				-- (Capturing it once forever would undo any later legitimate
				-- change of the object's resting scale.)
				local goal = nil
				local reg = S._tweens and S._tweens[sc]
				local e = reg and reg.Scale
				if e and e.tw and e.goals and type(e.goals.Scale) == "number" then
					local playing = false
					pcall(function() playing = e.tw.PlaybackState == Enum.PlaybackState.Playing end)
					if playing then goal = e.goals.Scale end
				end
				if goal then
					scHome = goal
				else
					local okSc, cur = pcall(function() return sc.Scale end)
					scHome = (okSc and type(cur) == "number" and cur == cur and cur > 0) and cur or 1
				end
			end
			S.Tween(sc, { Scale = (scHome or 1) * 0.95 }, 0.1)
		end
	end)
	obj.InputEnded:Connect(function(input) srcEnded(input) end)
	-- NOTE: no InputCanceled hookup — that event does not exist on the user's
	-- Delta client (probe2, 2026-12-05); InputEnded + the UIS safety net cover it.
	obj.Destroying:Connect(function()
		if uisConn then pcall(function() uisConn:Disconnect() end) uisConn = nil end
		dipSet = {}
		dipCount = 0
	end)
end

local function tweenInfo(dur, style, dir)
	dur = dur or 0.15
	style = style or Enum.EasingStyle.Quad
	dir = dir or Enum.EasingDirection.Out
	S._tweenInfos = S._tweenInfos or {}
	local byDur = S._tweenInfos[dur]
	if not byDur then byDur = {} S._tweenInfos[dur] = byDur end
	local byStyle = byDur[style]
	if not byStyle then byStyle = {} byDur[style] = byStyle end
	local info = byStyle[dir]
	if not info then
		info = TweenInfo.new(dur, style, dir)
		byStyle[dir] = info
	end
	return info
end

function S.Tween(obj, props, dur, style, dir)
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
			local tw = S._tweenSvc:Create(obj, tweenInfo(dur, style, dir), props)
			if tw and tw.Play then
				S._tweens = S._tweens or setmetatable({}, { __mode = "k" })
				local reg = S._tweens[obj]
				if not reg then reg = {} S._tweens[obj] = reg end
				local cancelled = nil
				for k in pairs(props) do
					local old = reg[k]
					if old and old.tw and old.tw ~= tw and not (cancelled and cancelled[old.tw]) then
						cancelled = cancelled or {}
						cancelled[old.tw] = true
						local playing = false
						pcall(function() playing = old.tw.PlaybackState == Enum.PlaybackState.Playing end)
						pcall(function() old.tw:Cancel() end)
						local left = {}
						if playing then
							for pk, pv in pairs(old.goals) do
								if props[pk] == nil then left[pk] = pv end
							end
						end
						if next(left) then
							local oi = old.info
								local ltw = S._tweenSvc:Create(obj, oi and tweenInfo(oi[1], oi[2], oi[3]) or tweenInfo(dur, style, dir), left)
							if ltw and ltw.Play then
								for pk in pairs(left) do reg[pk] = { tw = ltw, goals = left, info = oi or { dur, style, dir } } end
								ltw:Play()
							end
						end
					end
					local goalsCopy = {}
					for pk, pv in pairs(props) do goalsCopy[pk] = pv end
					reg[k] = { tw = tw, goals = goalsCopy, info = { dur, style, dir } }
				end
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

function S.Cancel(obj, prop)
	if not S._tweens then return end
	local reg = S._tweens[obj]
	if not reg then return end
	if prop then
		local e = reg[prop]
		if e and e.tw then
			local left = {}
			for pk, pv in pairs(e.goals) do if pk ~= prop then left[pk] = pv end end
			local wasPlaying = false
			pcall(function() wasPlaying = e.tw.PlaybackState == Enum.PlaybackState.Playing end)
			pcall(function() e.tw:Cancel() end)
			for pk in pairs(e.goals) do if reg[pk] and reg[pk].tw == e.tw then reg[pk] = nil end end
			if wasPlaying and next(left) and S._tweenOk and S._tweenSvc then
				local oi = e.info
				local okL, ltw = pcall(function() return S._tweenSvc:Create(obj, oi and tweenInfo(oi[1], oi[2], oi[3]) or tweenInfo(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), left) end)
				if okL and ltw and ltw.Play then
					for pk in pairs(left) do reg[pk] = { tw = ltw, goals = left, info = oi } end
					pcall(function() ltw:Play() end)
				end
			end
		end
	else
		local seen = {}
		for _, e in pairs(reg) do
			if e.tw and not seen[e.tw] then
				seen[e.tw] = true
				pcall(function() e.tw:Cancel() end)
			end
		end
		S._tweens[obj] = nil
	end
end
