local PIN = "ede0630f897f67a29b78d2b2c74c1b73ca865ec4"
local REPO = "0rnx4/OSAGE-UI"
local MODULES = {
	{ name = "theme", path = "base/theme.lua", size = 8673, hash = 1489612298, md5 = "11afea94d33264f062ac696346cb9b1b" },
	{ name = "core", path = "base/core.lua", size = 14222, hash = 4045806003, md5 = "0ad1a47a4b5f047795b00baf9e63c405" },
	{ name = "anim", path = "base/anim.lua", size = 778, hash = 2205802916, md5 = "f2de68e002b44d9deacacc592f7b8b58" },
	{ name = "assetdata", path = "base/assetdata.lua", size = 83083, hash = 3861307946, md5 = "8554adaa901f1fae1aba00443e2d428b" },
	{ name = "input", path = "base/input.lua", size = 4728, hash = 2094002743, md5 = "7dce4b21d1db55c063dec40428f0ce64" },
	{ name = "storage", path = "base/storage.lua", size = 7579, hash = 1152501166, md5 = "73eadc36cbfc5d825d94723f7c3c32e4" },
	{ name = "kit", path = "elements/kit.lua", size = 13224, hash = 4127833072, md5 = "b12de2041170455ed77c2b09cc25677e" },
	{ name = "basics", path = "elements/basics.lua", size = 12567, hash = 3025866988, md5 = "22f16fe8450a94863c18c79c71b69f34" },
	{ name = "extras", path = "elements/extras.lua", size = 33001, hash = 356012179, md5 = "2a46be1c9e2ad0a2ebe63d6470d68dac" },
	{ name = "widgets", path = "elements/widgets.lua", size = 31743, hash = 621804806, md5 = "c6b44565efebf5600c0657f56b9300c0" },
	{ name = "toggle", path = "elements/toggle.lua", size = 2965, hash = 1489582366, md5 = "8226614e35174457a8b2413874aba6f4" },
	{ name = "slider", path = "elements/slider.lua", size = 8145, hash = 256174637, md5 = "099f90610d13456ef3c217780cf6bd73" },
	{ name = "textbox", path = "elements/textbox.lua", size = 4210, hash = 1186035501, md5 = "bcd43cc75bf914e0e4e756b5429a63c7" },
	{ name = "dropdown", path = "elements/dropdown.lua", size = 10999, hash = 3872847814, md5 = "1b1421f7edfdd0c93044a24ffb6b24d0" },
	{ name = "keybind", path = "elements/keybind.lua", size = 5896, hash = 957994076, md5 = "207111c2efbdccf02aba44f3d214b404" },
	{ name = "colorpicker", path = "elements/colorpicker.lua", size = 10542, hash = 3582961141, md5 = "c4b095116b2b8a170f7bcea85fd898e5" },
	{ name = "window", path = "ui/window.lua", size = 41620, hash = 3316173607, md5 = "8a33225145e1a639d9c42ed355e26c67" },
	{ name = "main", path = "ui/main.lua", size = 10335, hash = 1722092135, md5 = "6fd5759150a62356263cfbac238bba2d" },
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

local shared = nil
pcall(function()
	if getgenv then
		local env = getgenv()
		if type(env) == "table" then
			if type(env.__OSAGE) ~= "table" then env.__OSAGE = {} end
			shared = env
		end
	end
end)
if not shared then
	local g = nil
	pcall(function() g = _G.__OSAGE end)
	if type(g) == "table" then shared = { __OSAGE = g } else shared = { __OSAGE = {} } end
end
pcall(function() _G.__OSAGE = shared.__OSAGE end)

local K = { 3614090360, 3905402710, 606105819, 3250441966, 4118548399, 1200080426, 2821735955, 4249261313, 1770035416, 2336552879, 4294925233, 2304563134, 1804603682, 4254626195, 2792965006, 1236535329, 4129170786, 3225465664, 643717713, 3921069994, 3593408605, 38016083, 3634488961, 3889429448, 568446438, 3275163606, 4107603335, 1163531501, 2850285829, 4243563512, 1735328473, 2368359562, 4294588738, 2272392833, 1839030562, 4259657740, 2763975236, 1272893353, 4139469664, 3200236656, 681279174, 3936430074, 3572445317, 76029189, 3654602809, 3873151461, 530742520, 3299628645, 4096336452, 1126891415, 2878612391, 4237533241, 1700485571, 2399980690, 4293915773, 2240044497, 1873313359, 4264355552, 2734768916, 1309151649, 4149444226, 3174756917, 718787259, 3951481745 }
local SH = { 7, 12, 17, 22, 7, 12, 17, 22, 7, 12, 17, 22, 7, 12, 17, 22, 5, 9, 14, 20, 5, 9, 14, 20, 5, 9, 14, 20, 5, 9, 14, 20, 4, 11, 16, 23, 4, 11, 16, 23, 4, 11, 16, 23, 4, 11, 16, 23, 6, 10, 15, 21, 6, 10, 15, 21, 6, 10, 15, 21, 6, 10, 15, 21 }
local function md5(s)
	local bit32 = bit32
	local a0, b0, c0, d0 = 1732584193, 4023233417, 2562383102, 271733878
	local len = #s
	local padLen = ((56 - (len + 1) % 64) + 64) % 64
	local bitLen = len * 8
	local lo = bitLen % 4294967296
	local hi = math.floor(bitLen / 4294967296) % 4294967296
	local tail = "\128" .. string.rep("\0", padLen)
	for i = 0, 3 do tail = tail .. string.char(math.floor(lo / 256 ^ i) % 256) end
	for i = 0, 3 do tail = tail .. string.char(math.floor(hi / 256 ^ i) % 256) end
	s = s .. tail
	for chunk = 1, #s, 64 do
		local M = {}
		for j = 0, 15 do
			local p = chunk + j * 4
			local b1, b2, b3, b4 = string.byte(s, p, p + 3)
			M[j] = b1 + b2 * 256 + b3 * 65536 + b4 * 16777216
		end
		local A, B, C, D = a0, b0, c0, d0
		for i = 0, 63 do
			local F, g
			if i < 16 then
				F = bit32.bor(bit32.band(B, C), bit32.band(bit32.bnot(B), D)) g = i
			elseif i < 32 then
				F = bit32.bor(bit32.band(D, B), bit32.band(bit32.bnot(D), C)) g = (5 * i + 1) % 16
			elseif i < 48 then
				F = bit32.bxor(B, C, D) g = (3 * i + 5) % 16
			else
				F = bit32.bxor(C, bit32.bor(B, bit32.bnot(D))) g = (7 * i) % 16
			end
			F = (F + A + K[i + 1] + M[g]) % 4294967296
			A = D D = C C = B
			B = (B + bit32.lrotate(F, SH[i + 1])) % 4294967296
		end
		a0 = (a0 + A) % 4294967296
		b0 = (b0 + B) % 4294967296
		c0 = (c0 + C) % 4294967296
		d0 = (d0 + D) % 4294967296
	end
	local function hexle(x)
		local t = {}
		for i = 0, 3 do t[#t + 1] = string.format("%02x", math.floor(x / 256 ^ i) % 256) end
		return table.concat(t)
	end
	return hexle(a0) .. hexle(b0) .. hexle(c0) .. hexle(d0)
end

local function cacheName(m)
	return "osage_mod_" .. m.name .. "_" .. m.hash .. ".lua"
end

local function readCache(m)
	if not (readfile and isfile) then return nil end
	local okF, ex = pcall(isfile, cacheName(m))
	if not (okF and ex) then return nil end
	local okR, data = pcall(readfile, cacheName(m))
	if okR and type(data) == "string" and #data == m.size and fnv(data) == m.hash and md5(data) == m.md5 then
		return data
	end
	return nil
end

local function writeCache(m, src)
	if writefile then pcall(writefile, cacheName(m), src) end
end

local function fetchModule(m, skipCache)
	if not skipCache then
		local cached = readCache(m)
		if cached then return cached end
	end
	for _, base in ipairs(bases) do
		local got = fetch(base .. m.path)
		if got and #got == m.size and fnv(got) == m.hash and md5(got) == m.md5 then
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
local timedOut = false
if #missing > 0 and task and task.spawn and task.wait then
	local pending = 0
	for _, i in ipairs(missing) do
		pending += 1
		task.spawn(function()
			local okS, res = pcall(fetchModule, MODULES[i], true)
			if okS then sources[i] = res end
			pending -= 1
		end)
	end
	local deadline = os.clock() + 20
	while pending > 0 and os.clock() < deadline do
		task.wait(0.05)
	end
	if pending > 0 then timedOut = true end
end
for i, m in ipairs(MODULES) do
	local src = sources[i]
	if not src and not timedOut then src = fetchModule(m, true) end
	if not src then error("OSAGE UI: 読み込み失敗 " .. m.name) end
	local fn, err = loadstr(src, m.name)
	if not fn then error("OSAGE UI: 起動失敗 " .. m.name .. " " .. tostring(err)) end
	local okM, errM = pcall(fn, shared.__OSAGE)
	if not okM then error("OSAGE UI: 実行失敗 " .. m.name .. " " .. tostring(errM)) end
end


pcall(function()
	if listfiles and delfile then
		local keepNames = {}
		for _, m in ipairs(MODULES) do keepNames[m.name] = true end
		for _, f in ipairs(listfiles("")) do
			local name = string.match(f, "([^/\\]+)$") or f
			local modName = string.match(name, "^osage_mod_([a-z]+)_")
			if modName and not keepNames[modName] then
				pcall(delfile, f)
			end
		end
	end
end)

return shared.__OSAGE.Lib

