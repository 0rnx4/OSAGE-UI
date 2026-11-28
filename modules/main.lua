local S = select(1, ...) or _G.__OSAGE

S.Store.LoadRemembered()

local Lib = {}
S.Lib = Lib

function Lib.CreateWindow(opts)
	return S.Window.Create(opts)
end

function Lib.Notify(text, dur)
	S.Notify.Push(text, dur)
end

function Lib.SetTheme(name)
	local ok = false
	for _, w in ipairs(S.Windows or {}) do
		if w.SetTheme and w.SetTheme(name) then ok = true end
	end
	return ok
end

function Lib.SetProfile(name)
	S.Store.SetProfile(name)
end

function Lib.Unload()
	for _, w in ipairs(S.Windows or {}) do
		pcall(function() w.Gui:Destroy() end)
	end
	S.Windows = {}
	if getgenv then pcall(function() getgenv()["OSAGE UI"] = nil end) end
	pcall(function() _G["OSAGE UI"] = nil end)
end

if getgenv then pcall(function() getgenv()["OSAGE UI"] = Lib end) end
pcall(function() _G["OSAGE UI"] = Lib end)
return Lib
