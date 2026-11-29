local PIN = "fc67b9fb15dca768a5e4865e07531e991a42e9eb"
local REPO = "0rnx4/OSAGE-UI"
local MODULES = {
	{ name = "theme", size = 3734, hash = 3020111495 },
	{ name = "core", size = 4788, hash = 3521922519 },
	{ name = "assetdata", size = 44711, hash = 3838599225 },
	{ name = "input", size = 2523, hash = 2946743804 },
	{ name = "storage", size = 3395, hash = 3426967628 },
	{ name = "kit", size = 6456, hash = 2747577889 },
	{ name = "basics", size = 5777, hash = 2696819016 },
	{ name = "toggle", size = 2313, hash = 2765223264 },
	{ name = "slider", size = 5750, hash = 2561027908 },
	{ name = "textbox", size = 2056, hash = 3666153294 },
	{ name = "dropdown", size = 8061, hash = 1316533783 },
	{ name = "keybind", size = 3994, hash = 8279581 },
	{ name = "colorpicker", size = 8310, hash = 1821921187 },
	{ name = "window", size = 23210, hash = 3669552773 },
	{ name = "main", size = 1316, hash = 597511599 },
}

local function fnv(s)
	local h = 2166136261
	for i = 1, #s do
		h = bit32.bxor(h, string.byte(s, i))
		h = (h * 16777619) % 4294967296
	end
	return h
end

local function fetch(url)
	local ok, res = pcall(function() return game:HttpGet(url) end)
	if ok and type(res) == "string" then return res end
	local okA, resA = pcall(function() return game:HttpGetAsync(url) end)
	if okA and type(resA) == "string" then return resA end
	local req = request or http_request
	if not req and syn then req = syn.request end
	if req then
		local okR, resR = pcall(function() return req({ Url = url, Method = "GET" }) end)
		if okR and type(resR) == "table" and type(resR.Body) == "string" then return resR.Body end
	end
	return nil
end

local bases = {
	"https://raw.githubusercontent.com/" .. REPO .. "/" .. PIN .. "/modules/",
	"https://cdn.jsdelivr.net/gh/" .. REPO .. "@" .. PIN .. "/modules/",
	"https://raw.githubusercontent.com/" .. REPO .. "/main/modules/",
	"https://cdn.jsdelivr.net/gh/" .. REPO .. "@main/modules/",
}
local loadstr = loadstring or load

local shared = {}
if getgenv then pcall(function() shared = getgenv() end) end
shared.__OSAGE = {}
pcall(function() _G.__OSAGE = shared.__OSAGE end)

local function fetchModule(m)
	for _, base in ipairs(bases) do
		local got = fetch(base .. m.name .. ".lua")
		if got and #got == m.size and fnv(got) == m.hash then
			return got
		end
	end
	return nil
end

local sources = {}
if task and task.spawn and task.wait then
	local pending = 0
	for i, m in ipairs(MODULES) do
		pending += 1
		task.spawn(function()
			sources[i] = fetchModule(m)
			pending -= 1
		end)
	end
	local waited = 0
	while pending > 0 and waited < 20 do
		task.wait(0.05)
		waited += 0.05
	end
end
for i, m in ipairs(MODULES) do
	local src = sources[i] or fetchModule(m)
	if not src then error("OSAGE UI: 読み込み失敗 " .. m.name) end
	local fn, err = loadstr(src, m.name)
	if not fn then error("OSAGE UI: 起動失敗 " .. m.name .. " " .. tostring(err)) end
	fn(shared.__OSAGE)
end

return shared.__OSAGE.Lib

