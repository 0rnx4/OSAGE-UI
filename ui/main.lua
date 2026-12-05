local S = select(1, ...) or _G.__OSAGE

pcall(function() S.Store.LoadRemembered() end)

if S.Lib and S.Lib.Unload then pcall(S.Lib.Unload) end
if S.Windows and next(S.Windows) then
	local wins0 = {}
	for _, w in pairs(S.Windows) do table.insert(wins0, w) end
	for _, w in ipairs(wins0) do pcall(function() w:Destroy() end) end
end

local Lib = {}
Lib.Version = "2.19"

function Lib.CreateWindow(a, b)
	local opts
	if a == Lib then opts = b else opts = a end
	if type(opts) ~= "table" then opts = {} end
	return S.Window.Create(opts)
end

function Lib.Notify() end

function Lib.SetTheme(a, b)
	local name = (a == Lib) and b or a
	local ok = false
	for _, w in pairs(S.Windows or {}) do
		if w.SetTheme then
			local okW, resW = pcall(w.SetTheme, name)
			if okW and resW then ok = true end
			if not okW and S.Err then S.Err.note("theme") end
		end
	end
	if ok then
		if S.Theme.Apply then S.Theme.Apply(name) else S.Theme.Current = name end
	elseif S.Theme.Apply and S.Theme.Apply(name) then
		ok = true
	end
	return ok
end

function Lib.RegisterElement(a, b, c)
	local name, fn = (a == Lib) and b or a, (a == Lib) and c or b
	if type(name) == "string" and type(fn) == "function" then
		S.CustomElements = S.CustomElements or {}
		S.CustomElements[name] = fn
		if S.Windows and next(S.Windows) and S.Err then S.Err.note("element") end
	end
end

function Lib.SaveAs(a, b)
	local name
	if a == Lib then name = b else name = a end
	if S.Store and S.Store.SaveAs then return S.Store.SaveAs(name) end
	return false
end

function Lib.DeleteProfile(a, b)
	local name
	if a == Lib then name = b else name = a end
	if S.Store and S.Store.DeleteProfile then return S.Store.DeleteProfile(name) end
	return false
end

function Lib.SetProfile(a, b)
	local name
	if a == Lib then name = b else name = a end
	S.Store.SetProfile(name)
end

function Lib.Config(a, b)
	local name
	if a == Lib then name = b else name = a end
	S.Store.SetProfile(name, true)
end

function Lib.FormatNumber(a, b)
	local n
	if a == Lib then n = b else n = a end
	if type(n) ~= "number" or n ~= n or n == math.huge or n == -math.huge then return "0" end
	local neg = n < 0
	local int = math.floor(math.abs(n))
	if int == 0 then neg = false end
	local str = string.format("%.0f", int)
	local out = ""
	while #str > 3 do
		out = "," .. string.sub(str, -3) .. out
		str = string.sub(str, 1, -4)
	end
	return (neg and "-" or "") .. str .. out
end

function Lib.FormatCompact(a, b)
	local n
	if a == Lib then n = b else n = a end
	if type(n) ~= "number" or n ~= n or n == math.huge or n == -math.huge then return "0" end
	local abs = math.abs(n)
	if abs >= 1e6 then return string.format("%.1fM", n / 1e6) end
	if abs >= 1e3 then
		local kv = n / 1e3
		if math.abs(kv) < 999.95 then return string.format("%.1fK", kv) end
		return string.format("%.1fM", n / 1e6)
	end
	local int = math.floor(abs)
	if int == 0 then return "0" end
	return (n < 0 and "-" or "") .. tostring(int)
end

function Lib.FormatTime(a, b)
	local sec
	if a == Lib then sec = b else sec = a end
	if type(sec) ~= "number" or sec ~= sec or sec < 0 or sec == math.huge then sec = 0 end
	sec = math.floor(sec)
	if sec > 1e15 then sec = 1e15 end
	local h = math.floor(sec / 3600)
	local m = math.floor((sec % 3600) / 60)
	local s2 = sec % 60
	if h > 0 then return string.format("%d:%02d:%02d", h, m, s2) end
	return string.format("%d:%02d", m, s2)
end

local function isColor(v)
	if typeof(v) == "Color3" then
		return v.R == v.R and v.G == v.G and v.B == v.B
			and math.abs(v.R) ~= math.huge and math.abs(v.G) ~= math.huge and math.abs(v.B) ~= math.huge
	end
	if type(v) ~= "table" then return false end
	for _, k in ipairs({ "R", "G", "B" }) do
		local c = v[k]
		if type(c) ~= "number" or c ~= c or c == math.huge or c == -math.huge then return false end
	end
	return true
end

function Lib.LerpColor(a, b, c, d)
	local c1, c2, t
	if a == Lib then c1, c2, t = b, c, d else c1, c2, t = a, b, c end
	if not isColor(c1) or not isColor(c2) then return c1 end
	if type(t) ~= "number" or t ~= t then t = 0 end
	t = math.clamp(t, 0, 1)
	return Color3.new(c1.R + (c2.R - c1.R) * t, c1.G + (c2.G - c1.G) * t, c1.B + (c2.B - c1.B) * t)
end

function Lib.Darken(a, b, c)
	local col, amt
	if a == Lib then col, amt = b, c else col, amt = a, b end
	if not isColor(col) then return col end
	if type(amt) ~= "number" or amt ~= amt then amt = 0.2 end
	amt = math.clamp(amt, 0, 1)
	return Color3.new(col.R * (1 - amt), col.G * (1 - amt), col.B * (1 - amt))
end

function Lib.Lighten(a, b, c)
	local col, amt
	if a == Lib then col, amt = b, c else col, amt = a, b end
	if not isColor(col) then return col end
	if type(amt) ~= "number" or amt ~= amt then amt = 0.2 end
	amt = math.clamp(amt, 0, 1)
	return Color3.new(col.R + (1 - col.R) * amt, col.G + (1 - col.G) * amt, col.B + (1 - col.B) * amt)
end

function Lib.Debounce(a, b, c)
	local fn, wait
	if a == Lib then fn, wait = b, c else fn, wait = a, b end
	if type(fn) ~= "function" then return function() end end
	if type(wait) ~= "number" or wait ~= wait or wait < 0 or wait == math.huge then wait = 0.3 end
	local gen = 0
	local flag = { alive = true }
	Lib.__debFlags = Lib.__debFlags or setmetatable({}, { __mode = "k" })
	Lib.__debFlags[flag] = true
	return function(...)
		gen += 1
		local g = gen
		local args = { ... }
		local argc = select("#", ...)
		local okD = S.Delay(wait, function()
			if flag.alive and gen == g then S.Safe(fn, table.unpack(args, 1, argc)) end
		end)
		if not okD and flag.alive and gen == g then S.Safe(fn, table.unpack(args, 1, argc)) end
	end
end

function Lib.Throttle(a, b, c)
	local fn, wait
	if a == Lib then fn, wait = b, c else fn, wait = a, b end
	if type(fn) ~= "function" then return function() end end
	if type(wait) ~= "number" or wait ~= wait or wait < 0 or wait == math.huge then wait = 0.3 end
	local last = -math.huge
	return function(...)
		local now = os.clock()
		if now - last >= wait then
			last = now
			S.Safe(fn, ...)
		end
	end
end

function Lib.Watch(a, b, c)
	local flag, fn
	if a == Lib then flag, fn = b, c else flag, fn = a, b end
	if type(flag) ~= "string" or type(fn) ~= "function" then return function() end end
	local rawOff = S.Store.OnFlag(flag, function(_, v) S.Safe(fn, v) end)
	local regItem
	local function off()
		rawOff()
		if regItem then S.Reg.drop(regItem) regItem = nil end
	end
	if S.Reg then regItem = S.Reg.add("conn", off) end
	return off
end

function Lib.BindKey(a, b, c)
	local keyName, fn
	if a == Lib then keyName, fn = b, c else keyName, fn = a, b end
	if type(keyName) ~= "string" or type(fn) ~= "function" then return function() end end
	local okK, kc = pcall(function() return Enum.KeyCode[keyName] end)
	if not okK or not kc then return function() end end
	local UIS = game:GetService("UserInputService")
	local offK = S.Input.OnKey(function(input, gpe, ended)
		if ended or gpe then return end
		if UIS:GetFocusedTextBox() then return end
		if S.__kbCapCancel or S.__kbCapInput == input then return end
		local uit = input.UserInputType
		if (uit == Enum.UserInputType.Keyboard or (type(uit.Name) == "string" and string.sub(uit.Name, 1, 7) == "Gamepad")) and input.KeyCode == kc then
			local okF, resF = pcall(fn)
			if not okF and S.Err then S.Err.note("callback") end
			if okF and resF == true then return true end
		end
	end)
	local regItem
	local function off()
		offK()
		if regItem then S.Reg.drop(regItem) regItem = nil end
	end
	if S.Reg then regItem = S.Reg.add("conn", off) end
	return off
end

function Lib.Every(a, b, c)
	local sec, fn
	if a == Lib then sec, fn = b, c else sec, fn = a, b end
	if type(fn) ~= "function" then return function() end end
	if type(sec) ~= "number" or sec ~= sec or sec <= 0 or sec == math.huge then sec = 1 end
	local alive = true
	local function step()
		if not alive then return end
		S.Safe(fn)
		if alive and not S.Delay(sec, step) then alive = false end
	end
	if not S.Delay(sec, step) then S.Safe(fn) alive = false end
	local regItem
	local function stop()
		alive = false
		if regItem then S.Reg.drop(regItem) regItem = nil end
	end
	if S.Reg then regItem = S.Reg.add("timer", stop) end
	return stop
end

local function mnum(x, d)
	local n = tonumber(x)
	if n == nil or n ~= n or n == math.huge or n == -math.huge then return d end
	return n
end

Lib.Math = {
	Clamp = function(v, lo, hi)
		v, lo, hi = mnum(v, 0), mnum(lo, 0), mnum(hi, 0)
		if lo > hi then lo, hi = hi, lo end
		return math.clamp(v, lo, hi)
	end,
	Lerp = function(a2, b2, t)
		a2, b2, t = mnum(a2, 0), mnum(b2, 0), mnum(t, 0)
		local r = a2 + (b2 - a2) * t
		if r ~= r or r == math.huge or r == -math.huge then r = (a2 / 2 + (b2 / 2 - a2 / 2) * t) * 2 end
		return r
	end,
	Round = function(v, dec)
		local m = 10 ^ math.clamp(mnum(dec, 0), 0, 10)
		local x = mnum(v, 0)
		local r = math.floor(x * m + 0.5) / m
		if r ~= r or r == math.huge or r == -math.huge then return x end
		return r
	end,
	Map = function(v, a2, b2, c2, d2)
		v, a2, b2, c2, d2 = mnum(v, 0), mnum(a2, 0), mnum(b2, 0), mnum(c2, 0), mnum(d2, 0)
		if b2 == a2 then return c2 end
		local span = b2 - a2
		if span == math.huge or span == -math.huge then v, a2, b2 = v / 2, a2 / 2, b2 / 2 span = b2 - a2 end
		local ospan = d2 - c2
		local oHalved = false
		if ospan == math.huge or ospan == -math.huge then c2, d2 = c2 / 2, d2 / 2 ospan = d2 - c2 oHalved = true end
		local r = c2 + math.clamp((v - a2) / span, 0, 1) * ospan
		if oHalved then r = r * 2 end
		return r
	end,
}

local function refreshAll()
	local refs = {}
	for i, fn in ipairs(S.Refreshers or {}) do refs[i] = fn end
	for _, fn in ipairs(refs) do
		local okR = pcall(fn)
		if not okR and S.Err then S.Err.note("refresh") end
	end
end

function Lib.GetConfig(a, b)
	local name = (a == Lib) and b or a
	if type(name) ~= "string" then return nil end
	return S.Store.Get(name, nil)
end

function Lib.SetConfig(a, b, c)
	local name, value
	if a == Lib then name, value = b, c else name, value = a, b end
	if type(name) ~= "string" then return end
	local before = S.Store.Peek(name)
	S.Store.Set(name, value)
	if not S.Store.DeepEq(S.Store.Peek(name), before) then refreshAll() end
end

function Lib.GetTheme()
	return S.Theme and S.Theme.Current or nil
end

function Lib.RegisterTheme(a, b, c)
	local name, pal
	if a == Lib then name, pal = b, c else name, pal = a, b end
	if S.Theme and S.Theme.Register then
		local oldPal = (type(name) == "string") and S.Theme.Palettes[name] or nil
		local wasActive = oldPal ~= nil and S.Theme.Current == name
		local okR, whyR = S.Theme.Register(name, pal)
		if okR then
			if wasActive then
				for _, w in pairs(S.Windows or {}) do
					if w.SetTheme then
						local okW, resW = pcall(w.SetTheme, name, oldPal)
						if not okW or resW == false then if S.Err then S.Err.note("theme") end end
					end
				end
			end
			for _, w in pairs(S.Windows or {}) do
				if w._syncDesign then pcall(w._syncDesign) end
			end
		end
		return okR, whyR
	end
	return false
end

function Lib.OnUnload(a, b)
	local fn = (a == Lib) and b or a
	if type(fn) == "function" then
		S._unloadHooks = S._unloadHooks or {}
		table.insert(S._unloadHooks, fn)
	end
end

function Lib.ExportConfig()
	local ok, str = pcall(function()
		local data = S.Store.Data
		if S.PasswordFlags then
			local copy = {}
			for k, v in pairs(data) do if not S.PasswordFlags[k] then copy[k] = v end end
			data = copy
		end
		return game:GetService("HttpService"):JSONEncode(data)
	end)
	return ok and str or nil
end

function Lib.ImportConfig(a, b)
	local str = (a == Lib) and b or a
	if type(str) ~= "string" then return false end
	local ok, data = pcall(function()
		return game:GetService("HttpService"):JSONDecode(str)
	end)
	if not ok or type(data) ~= "table" then return false end
	local imported, changed = 0, false
	for k, v in pairs(data) do
		if type(k) == "string" then
			imported += 1
			if not S.Store.DeepEq(S.Store.Peek(k), v) then changed = true end
			S.Store.Set(k, v)
		end
	end
	if imported == 0 then return false end
	local okFl = pcall(function() S.Store.Flush() end)
	if not okFl and S.Err then S.Err.note("store") end
	if changed then refreshAll() end
	return true
end

function Lib.Unload()
	if Lib.__debFlags then
		for flag in pairs(Lib.__debFlags) do flag.alive = false end
	end
	if S._unloadHooks then
		for _, fn in ipairs(S._unloadHooks) do
			local okH = pcall(fn)
			if not okH and S.Err then S.Err.note("unload") end
		end
		S._unloadHooks = {}
	end
	pcall(function() S.Store.Flush() end)
	local wins = {}
	for _, w in pairs(S.Windows or {}) do table.insert(wins, w) end
	for _, w in ipairs(wins) do
		pcall(function() w.Gui:Destroy() end)
	end
	S.Windows = {}
	S.Refreshers = {}
	if S.Input and S.Input.Destroy then pcall(S.Input.Destroy) end
	if S.CancelAll then pcall(S.CancelAll) end
	S._tweenInfos = nil
	if S.Reg and S.Reg.drain then pcall(function() S.Reg.drain() end) end
	if getgenv then pcall(function() getgenv()["OSAGE UI"] = nil end) end
	pcall(function() _G["OSAGE UI"] = nil end)
end

function Lib.Health()
	local errs = {}
	if S.Err then for k, v in pairs(S.Err.counts) do errs[k] = v end end
	return {
		Version = Lib.Version,
		Windows = (function() local n = 0 if S.Windows then for _ in pairs(S.Windows) do n += 1 end end return n end)(),
		Registry = S.Reg and S.Reg.count() or 0,
		Errors = errs,
		Profile = S.Store and S.Store.Profile or nil,
		Theme = S.Theme and S.Theme.Current or nil,
	}
end

S.Lib = Lib

if getgenv then pcall(function() getgenv()["OSAGE UI"] = Lib end) end
pcall(function() _G["OSAGE UI"] = Lib end)
return Lib
