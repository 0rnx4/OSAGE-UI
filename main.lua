local PIN = "23b919ade7e559811a453b053248860576c1c788"
local REPO = "0rnx4/OSAGE-UI"
local MODULES = {
	{ name = "theme", path = "base/theme.lua", size = 8780, hash = 2365151959, md5 = "ec7dc9f086697637ddfd65f5e3b37e10" },
	{ name = "core", path = "base/core.lua", size = 15095, hash = 4116060174, md5 = "f78491a063901d44c4422447eade73d0" },
	{ name = "anim", path = "base/anim.lua", size = 813, hash = 3362726611, md5 = "f20a7075612123f857b4aff0795f6cfd" },
	{ name = "assetdata", path = "base/assetdata.lua", size = 67684, hash = 2440790164, md5 = "10e1b804d6ccedb67c00a323ca547e1f" },
	{ name = "input", path = "base/input.lua", size = 5620, hash = 1590669597, md5 = "e116b931e092cc5a5f07404dcbb5d8b7" },
	{ name = "storage", path = "base/storage.lua", size = 7830, hash = 946891586, md5 = "e4716cd345fbf160938e68e27f905b90" },
	{ name = "kit", path = "elements/kit.lua", size = 14407, hash = 3631107627, md5 = "067bd922701dd968466a0c62b7f4b6c0" },
	{ name = "basics", path = "elements/basics.lua", size = 13485, hash = 4275455940, md5 = "792ad1455b3aaeeb72de8528df59b554" },
	{ name = "extras", path = "elements/extras.lua", size = 11272, hash = 2621442955, md5 = "af5316407bddfbe02c035168cfef0ead" },
	{ name = "forms", path = "elements/forms.lua", size = 8440, hash = 1726706170, md5 = "303ae763e4d50d719756cea2319fe40a" },
	{ name = "panels", path = "elements/panels.lua", size = 18300, hash = 3364430507, md5 = "dfb6b1546c5a78ec32403ed3e101ec35" },
	{ name = "widgets", path = "elements/widgets.lua", size = 17497, hash = 2832744891, md5 = "d8bd8b75327650cdc1f27dec5af0f57a" },
	{ name = "pickers", path = "elements/pickers.lua", size = 17927, hash = 3375307108, md5 = "c6eaa445cb95a72b7b54f2f4115dddda" },
	{ name = "toggle", path = "elements/toggle.lua", size = 2965, hash = 1489582366, md5 = "8226614e35174457a8b2413874aba6f4" },
	{ name = "slider", path = "elements/slider.lua", size = 8380, hash = 3550356943, md5 = "e04a0ab3b7cfec60e4b70882626cd4a3" },
	{ name = "textbox", path = "elements/textbox.lua", size = 4292, hash = 747792410, md5 = "cb50f688b05408acf0be39d3336d2547" },
	{ name = "dropdown", path = "elements/dropdown.lua", size = 11119, hash = 547801734, md5 = "4600bae8f595b80ba3d09fcccfbe33b4" },
	{ name = "keybind", path = "elements/keybind.lua", size = 6155, hash = 4139935299, md5 = "089b859aafb7ac86e3940e974a2815d6" },
	{ name = "colorpicker", path = "elements/colorpicker.lua", size = 10636, hash = 2463770536, md5 = "e46e8d13a5637226d40c6b595334a7df" },
	{ name = "window", path = "ui/window.lua", size = 48295, hash = 1230716738, md5 = "0c60ea00624bdf7e1bcaefa6da7e4375" },
	{ name = "main", path = "ui/main.lua", size = 10872, hash = 2973711996, md5 = "e99905cd3f5ac01b7cd89727d65b85f9" },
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

