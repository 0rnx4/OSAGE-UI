local PIN = "445430e232a7eb570a70a3872d5c02e07bd98885"
local REPO = "0rnx4/OSAGE-UI"
local MODULES = {
	{ name = "theme", size = 733, hash = 1641004111 },
	{ name = "core", size = 1464, hash = 3412849691 },
	{ name = "input", size = 1422, hash = 99235525 },
	{ name = "storage", size = 1081, hash = 3964159044 },
	{ name = "notify", size = 1252, hash = 1205711217 },
	{ name = "elements", size = 9608, hash = 1930049052 },
	{ name = "window", size = 10607, hash = 2264326134 },
	{ name = "main", size = 1656, hash = 2396564446 },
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
	return nil
end

local bases = {
	"https://raw.githubusercontent.com/" .. REPO .. "/" .. PIN .. "/modules/",
	"https://cdn.jsdelivr.net/gh/" .. REPO .. "@" .. PIN .. "/modules/",
}

local shared = {}
if getgenv then shared = getgenv() end
shared.__OSAGE = {}
_G.__OSAGE = shared.__OSAGE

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
	fn()
end

return shared.__OSAGE.Lib

