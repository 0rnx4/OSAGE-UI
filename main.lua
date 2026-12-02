local PIN = "816e2aff768f0b00ecf7ac5f946d9d4b6149bc71"
local REPO = "0rnx4/OSAGE-UI"
local MODULES = {
	{ name = "theme", path = "base/theme.lua", size = 7207, hash = 49747218 },
	{ name = "core", path = "base/core.lua", size = 13528, hash = 2514022678 },
	{ name = "anim", path = "base/anim.lua", size = 578, hash = 3556530450 },
	{ name = "assetdata", path = "base/assetdata.lua", size = 83083, hash = 3861307946 },
	{ name = "input", path = "base/input.lua", size = 4081, hash = 4129322161 },
	{ name = "storage", path = "base/storage.lua", size = 5545, hash = 338720926 },
	{ name = "kit", path = "elements/kit.lua", size = 11877, hash = 2522931345 },
	{ name = "basics", path = "elements/basics.lua", size = 11913, hash = 3207655581 },
	{ name = "extras", path = "elements/extras.lua", size = 32346, hash = 410948032 },
	{ name = "widgets", path = "elements/widgets.lua", size = 30896, hash = 1870827288 },
	{ name = "toggle", path = "elements/toggle.lua", size = 2965, hash = 1489582366 },
	{ name = "slider", path = "elements/slider.lua", size = 7845, hash = 2541535636 },
	{ name = "textbox", path = "elements/textbox.lua", size = 4117, hash = 1782286863 },
	{ name = "dropdown", path = "elements/dropdown.lua", size = 10798, hash = 1963328336 },
	{ name = "keybind", path = "elements/keybind.lua", size = 5695, hash = 3817640998 },
	{ name = "colorpicker", path = "elements/colorpicker.lua", size = 10110, hash = 3072611999 },
	{ name = "window", path = "ui/window.lua", size = 38488, hash = 3171631125 },
	{ name = "main", path = "ui/main.lua", size = 8671, hash = 2856870452 },
}

local function fnv(s)
	local h = 2166136261
	for i = 1, #s do
		h = bit32.bxor(h, string.byte(s, i))
		local lo = h % 65536
		local hi = (h - lo) / 65536
		h = (((hi * 16777619) % 65536) * 65536 + lo * 16777619) % 4294967296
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
	"https://raw.githubusercontent.com/" .. REPO .. "/" .. PIN .. "/",
	"https://cdn.jsdelivr.net/gh/" .. REPO .. "@" .. PIN .. "/",
	"https://raw.githubusercontent.com/" .. REPO .. "/main/",
	"https://cdn.jsdelivr.net/gh/" .. REPO .. "@main/",
}
local loadstr = loadstring or load

local shared = { __OSAGE = {} }
pcall(function()
	if getgenv then
		local env = getgenv()
		if type(env) == "table" then
			if type(env.__OSAGE) ~= "table" then env.__OSAGE = {} end
			shared = env
		end
	end
end)
if type(shared.__OSAGE) ~= "table" then shared = { __OSAGE = {} } end
pcall(function() _G.__OSAGE = shared.__OSAGE end)

local function cacheName(m)
	return "osage_mod_" .. m.name .. "_" .. m.hash .. ".lua"
end

local function readCache(m)
	if not (readfile and isfile) then return nil end
	local okF, ex = pcall(isfile, cacheName(m))
	if not (okF and ex) then return nil end
	local okR, data = pcall(readfile, cacheName(m))
	if okR and type(data) == "string" and #data == m.size and fnv(data) == m.hash then
		return data
	end
	return nil
end

local function writeCache(m, src)
	if writefile then pcall(writefile, cacheName(m), src) end
end

local function fetchModule(m)
	local cached = readCache(m)
	if cached then return cached end
	for _, base in ipairs(bases) do
		local got = fetch(base .. m.path)
		if got and #got == m.size and fnv(got) == m.hash then
			writeCache(m, got)
			return got
		end
	end
	return nil
end

local sources = {}
local missing = {}
for i, m in ipairs(MODULES) do
	sources[i] = readCache(m)
	if not sources[i] then table.insert(missing, i) end
end
if #missing > 0 and task and task.spawn and task.wait then
	local pending = 0
	for _, i in ipairs(missing) do
		pending += 1
		task.spawn(function()
			sources[i] = fetchModule(MODULES[i])
			pending -= 1
		end)
	end
	local waited = 0
	while pending > 0 and waited < 20 do
		task.wait(0.05)
		waited += 0.05
	end
end
pcall(function()
	if listfiles and delfile then
		local keep = {}
		for _, m in ipairs(MODULES) do keep[cacheName(m)] = true end
		for _, f in ipairs(listfiles("")) do
			local name = string.match(f, "([^/\\]+)$") or f
			if string.sub(name, 1, 10) == "osage_mod_" and not keep[name] then
				pcall(delfile, f)
			end
		end
	end
end)
for i, m in ipairs(MODULES) do
	local src = sources[i] or fetchModule(m)
	if not src then error("OSAGE UI: 読み込み失敗 " .. m.name) end
	local fn, err = loadstr(src, m.name)
	if not fn then error("OSAGE UI: 起動失敗 " .. m.name .. " " .. tostring(err)) end
	fn(shared.__OSAGE)
end

return shared.__OSAGE.Lib

