local S = select(1, ...) or _G.__OSAGE

local Lib = {}
S.Lib = Lib

function Lib.CreateWindow(opts)
	return S.Window.Create(opts)
end

function Lib.Notify(text)
	S.Notify.Push(text)
end

if getgenv then pcall(function() getgenv()["OSAGE UI"] = Lib end) end
pcall(function() _G["OSAGE UI"] = Lib end)
return Lib
