local PIN = "d286a4642f8d6c563a3cc6263967f6f77ad93fe9"
local REPO = "0rnx4/OSAGE-UI"
local MODULES = {
	{ name = "theme", size = 2911, hash = 127173027 },
	{ name = "core", size = 1862, hash = 3492385365 },
	{ name = "input", size = 1652, hash = 2597238369 },
	{ name = "storage", size = 1692, hash = 3909642363 },
	{ name = "notify", size = 1287, hash = 2102877297 },
	{ name = "elements", size = 23134, hash = 2358224463 },
	{ name = "window", size = 12215, hash = 906033081 },
	{ name = "main", size = 788, hash = 322379632 },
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
	if not src then error("OSAGE UI: 読み込み失敗 " .. m.name) end
	local fn, err = loadstring(src, m.name)
	if not fn then error("OSAGE UI: 起動失敗 " .. m.name .. " " .. tostring(err)) end
	fn(shared.__OSAGE)
end

return shared.__OSAGE.Lib

