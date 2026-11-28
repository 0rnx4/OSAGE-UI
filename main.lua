local PIN = "708a3d9ca67d223ac43ea8cb4f8e0129db7c76cd"
local REPO = "0rnx4/OSAGE-UI"
local MODULES = {
	{ name = "theme", size = 795, hash = 3759478492 },
	{ name = "core", size = 1862, hash = 3492385365 },
	{ name = "input", size = 1440, hash = 1334071204 },
	{ name = "storage", size = 1099, hash = 2375991383 },
	{ name = "notify", size = 1270, hash = 990704912 },
	{ name = "elements", size = 9626, hash = 4259076797 },
	{ name = "window", size = 10625, hash = 2763993413 },
	{ name = "main", size = 1700, hash = 315145280 },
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
}

local shared = {}
if getgenv then pcall(function() shared = getgenv() end) end
shared.__OSAGE = {}
pcall(function() _G.__OSAGE = shared.__OSAGE end)

for _, m in ipairs(MODULES) do
	local src = nil
	for _, base in ipairs(bases) do
		local got = fetch(base .. m.name .. ".lua")
		if got and #got == m.size and fnv(got) == m.hash then
			src = got
			break
		end
	end
	if not src then error("osage: module fetch failed: " .. m.name) end
	local fn, err = loadstring(src, m.name)
	if not fn then error("osage: load failed: " .. m.name .. " " .. tostring(err)) end
	fn(shared.__OSAGE)
end

return shared.__OSAGE.Lib

