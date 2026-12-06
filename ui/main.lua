local S = select(1, ...) or _G.__OSAGE

pcall(function() S.Store.LoadRemembered() end)

if S.Lib and S.Lib.Unload then pcall(S.Lib.Unload) end
if S.Windows and next(S.Windows) then
	local wins0 = {}
	for _, w in pairs(S.Windows) do table.insert(wins0, w) end
	for _, w in ipairs(wins0) do pcall(function() w:Destroy() end) end
end

local Lib = {}
Lib.Version = "2.20"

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

function Lib.Unload()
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

S.Lib = Lib

if getgenv then pcall(function() getgenv()["OSAGE UI"] = Lib end) end
pcall(function() _G["OSAGE UI"] = Lib end)
return Lib
