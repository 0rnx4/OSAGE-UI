local PIN = "02bf0bb2d6b0877890c729a5645857fa4a48a759"
local REPO = "0rnx4/OSAGE-UI"
local MODULES = {
	{ name = "theme", size = 2911, hash = 127173027 },
	{ name = "core", size = 1862, hash = 3492385365 },
	{ name = "input", size = 2368, hash = 2557736857 },
	{ name = "storage", size = 2354, hash = 2875744273 },
	{ name = "notify", size = 1317, hash = 1260207252 },
	{ name = "elements", size = 30597, hash = 4167795237 },
	{ name = "window", size = 16371, hash = 3617472599 },
	{ name = "main", size = 967, hash = 1496689108 },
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

for _, m in ipairs(MODULES) do
	local src = nil
	for _, base in ipairs(bases) do
		local got = fetch(base .. m.name .. ".lua")
		if got and #got == m.size and fnv(got) == m.hash then
			src = got
			break
		end
	end
	if not src then error("OSAGE UI: 読み込み失敗 " .. m.name) end
	local fn, err = loadstr(src, m.name)
	if not fn then error("OSAGE UI: 起動失敗 " .. m.name .. " " .. tostring(err)) end
	fn(shared.__OSAGE)
end

return shared.__OSAGE.Lib

