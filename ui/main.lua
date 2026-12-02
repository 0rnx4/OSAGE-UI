local S = select(1, ...) or _G.__OSAGE

S.Store.LoadRemembered()

if S.Lib and S.Lib.Unload then pcall(S.Lib.Unload) end

local Lib = {}
Lib.Version = "1.6"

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
	for _, w in ipairs(S.Windows or {}) do
		if w.SetTheme and w.SetTheme(name) then ok = true end
	end
	if ok then
		S.Theme.Current = name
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
	end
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
	S.Store.Set(name, value)
	S.Store.Flush()
	refreshAll()
end

function Lib.GetTheme()
	return S.Theme and S.Theme.Current or nil
end

function Lib.RegisterTheme(a, b, c)
	local name, pal
	if a == Lib then name, pal = b, c else name, pal = a, b end
	if S.Theme and S.Theme.Register then return S.Theme.Register(name, pal) end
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
		return game:GetService("HttpService"):JSONEncode(S.Store.Data)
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
	for k, v in pairs(data) do
		if type(k) == "string" then S.Store.Set(k, v) end
	end
	S.Store.Flush()
	refreshAll()
	return true
end

function Lib.Unload()
	if S._unloadHooks then
		for _, fn in ipairs(S._unloadHooks) do
			local okH = pcall(fn)
			if not okH and S.Err then S.Err.note("unload") end
		end
		S._unloadHooks = {}
	end
	S.Store.Flush()
	local wins = {}
	for _, w in ipairs(S.Windows or {}) do table.insert(wins, w) end
	for _, w in ipairs(wins) do
		pcall(function() w.Gui:Destroy() end)
	end
	S.Windows = {}
	if S.Input and S.Input.Destroy then pcall(S.Input.Destroy) end
	if S.CancelAll then pcall(S.CancelAll) end
	if S.Reg and S.Reg.drain then pcall(function() S.Reg.drain() end) end
	if getgenv then pcall(function() getgenv()["OSAGE UI"] = nil end) end
	pcall(function() _G["OSAGE UI"] = nil end)
end

function Lib.Health()
	local errs = {}
	if S.Err then for k, v in pairs(S.Err.counts) do errs[k] = v end end
	return {
		Version = Lib.Version,
		Windows = S.Windows and #S.Windows or 0,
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
