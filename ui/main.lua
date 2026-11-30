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

function Lib.Unload()
	S.Store.Flush()
	local wins = {}
	for _, w in ipairs(S.Windows or {}) do table.insert(wins, w) end
	for _, w in ipairs(wins) do
		pcall(function() w.Gui:Destroy() end)
	end
	S.Windows = {}
	if S.Input and S.Input.Destroy then pcall(S.Input.Destroy) end
	if getgenv then pcall(function() getgenv()["OSAGE UI"] = nil end) end
	pcall(function() _G["OSAGE UI"] = nil end)
end

S.Lib = Lib

if getgenv then pcall(function() getgenv()["OSAGE UI"] = Lib end) end
pcall(function() _G["OSAGE UI"] = Lib end)
return Lib
