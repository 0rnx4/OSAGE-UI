local PIN = "b575163242269e297e60cbc770d4ac4cdef695cf"
local REPO = "0rnx4/OSAGE-UI"
local MODULES = {
	{ name = "theme", path = "base/theme.lua", size = 7728, hash = 967603357 },
	{ name = "core", path = "base/core.lua", size = 13878, hash = 3540506395 },
	{ name = "anim", path = "base/anim.lua", size = 778, hash = 2205802916 },
	{ name = "assetdata", path = "base/assetdata.lua", size = 83083, hash = 3861307946 },
	{ name = "input", path = "base/input.lua", size = 4111, hash = 3821202848 },
	{ name = "storage", path = "base/storage.lua", size = 7579, hash = 1152501166 },
	{ name = "kit", path = "elements/kit.lua", size = 13224, hash = 4127833072 },
	{ name = "basics", path = "elements/basics.lua", size = 12567, hash = 3025866988 },
	{ name = "extras", path = "elements/extras.lua", size = 33001, hash = 356012179 },
	{ name = "widgets", path = "elements/widgets.lua", size = 31743, hash = 621804806 },
	{ name = "toggle", path = "elements/toggle.lua", size = 2965, hash = 1489582366 },
	{ name = "slider", path = "elements/slider.lua", size = 8145, hash = 256174637 },
	{ name = "textbox", path = "elements/textbox.lua", size = 4210, hash = 1186035501 },
	{ name = "dropdown", path = "elements/dropdown.lua", size = 10999, hash = 3872847814 },
	{ name = "keybind", path = "elements/keybind.lua", size = 5896, hash = 957994076 },
	{ name = "colorpicker", path = "elements/colorpicker.lua", size = 10542, hash = 3582961141 },
	{ name = "window", path = "ui/window.lua", size = 41580, hash = 1344853663 },
	{ name = "main", path = "ui/main.lua", size = 10284, hash = 844763404 },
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
	local deadline = os.clock() + 20
	while pending > 0 and os.clock() < deadline do
		task.wait(0.05)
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
	local okM, errM = pcall(fn, shared.__OSAGE)
	if not okM then error("OSAGE UI: 実行失敗 " .. m.name .. " " .. tostring(errM)) end
end

return shared.__OSAGE.Lib

