local S = select(1, ...) or _G.__OSAGE
local Http = game:GetService("HttpService")

local Store = { Data = {}, Loaded = false, Pending = false }
S.Store = Store

function Store.Load()
	if Store.Loaded then return end
	Store.Loaded = true
	if readfile and isfile then
		local ok, isf = pcall(isfile, S.Settings.ConfigFile)
		if ok and isf then
			local okR, raw = pcall(readfile, S.Settings.ConfigFile)
			if okR and type(raw) == "string" then
				local okJ, data = pcall(function() return Http:JSONDecode(raw) end)
				if okJ and type(data) == "table" then Store.Data = data end
			end
		end
	end
end

function Store.Save()
	if Store.Pending then return end
	Store.Pending = true
	task.delay(0.4, function()
		Store.Pending = false
		if writefile then
			pcall(function()
				writefile(S.Settings.ConfigFile, Http:JSONEncode(Store.Data))
			end)
		end
	end)
end

function Store.Get(flag, default)
	Store.Load()
	local v = Store.Data[flag]
	if v == nil then return default end
	return v
end

function Store.Set(flag, value)
	if flag == nil then return end
	Store.Data[flag] = value
	Store.Save()
end
