local PIN = "92fa3e519e8bf9c205f33f9a474f7a1b220b2962"
local REPO = "0rnx4/OSAGE-UI"
local MODULES = {
	{ name = "theme", size = 3310, hash = 2491397581 },
	{ name = "core", size = 3535, hash = 1541638203 },
	{ name = "asset", size = 44711, hash = 3838599225 },
	{ name = "input", size = 2368, hash = 2557736857 },
	{ name = "storage", size = 2685, hash = 1193016189 },
	{ name = "notify", size = 1315, hash = 2351693561 },
	{ name = "elements", size = 17643, hash = 4239987174 },
	{ name = "selects", size = 8175, hash = 85643637 },
	{ name = "pickers", size = 9670, hash = 1128310803 },
	{ name = "window", size = 17227, hash = 2140935947 },
	{ name = "main", size = 1248, hash = 1571106542 },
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

