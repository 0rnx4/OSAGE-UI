local PIN = "45ac9e5969047192745fc0903aee123791f70287"
local REPO = "0rnx4/OSAGE-UI"
local MODULES = {
	{ name = "theme", path = "base/theme.lua", size = 9439, hash = 391378355, md5 = "bb9924cf554c578b6614765d53b9f03f" },
	{ name = "core", path = "base/core.lua", size = 16092, hash = 1617751267, md5 = "0e3c44959a85a5a60af7150898b97a4a" },
	{ name = "anim", path = "base/anim.lua", size = 1365, hash = 2296551121, md5 = "c4f7ed74f1146e74ee73cc5fcc5e830b" },
	{ name = "assetdata", path = "base/assetdata.lua", size = 67684, hash = 2440790164, md5 = "10e1b804d6ccedb67c00a323ca547e1f" },
	{ name = "input", path = "base/input.lua", size = 5725, hash = 1829855001, md5 = "7959b2a528c3725b8d4b5076d6c10edc" },
	{ name = "storage", path = "base/storage.lua", size = 9977, hash = 3778278463, md5 = "567667a851bea86052b1c1d5805a250f" },
	{ name = "kit", path = "elements/kit.lua", size = 15688, hash = 352583852, md5 = "ffaf8e8d63db8aa762b5417a292e1d0f" },
	{ name = "basics", path = "elements/basics.lua", size = 15892, hash = 3200919923, md5 = "62057ecddd653d68d897f9d448484108" },
	{ name = "extras", path = "elements/extras.lua", size = 11993, hash = 3050264013, md5 = "bb3d57173d2142c53e0c4e2ffa8fdb39" },
	{ name = "forms", path = "elements/forms.lua", size = 10163, hash = 4008863355, md5 = "c5f3d62c41141c4f59953109fd828811" },
	{ name = "panels", path = "elements/panels.lua", size = 18571, hash = 150388004, md5 = "7e4ac6e13640592ca1c4de7d1a254023" },
	{ name = "widgets", path = "elements/widgets.lua", size = 20142, hash = 1672419748, md5 = "31066abf3c95cf61705a7a300aefb30c" },
	{ name = "pickers", path = "elements/pickers.lua", size = 18760, hash = 112899238, md5 = "18fe3ea32a59a6690fd5d5100f7996ec" },
	{ name = "toggle", path = "elements/toggle.lua", size = 2965, hash = 1489582366, md5 = "8226614e35174457a8b2413874aba6f4" },
	{ name = "slider", path = "elements/slider.lua", size = 9178, hash = 1385651049, md5 = "c6f42d5651bbdaff6cdd8f45ad8dfe96" },
	{ name = "textbox", path = "elements/textbox.lua", size = 4879, hash = 3456934645, md5 = "25a17080e12aa968f70bda5a9d61a625" },
	{ name = "dropdown", path = "elements/dropdown.lua", size = 12404, hash = 3962364019, md5 = "32add7767a5dcbf5b651825978e76bc7" },
	{ name = "keybind", path = "elements/keybind.lua", size = 6849, hash = 966462150, md5 = "cdc0cbf7e6aca1d65f8112f796af4079" },
	{ name = "colorpicker", path = "elements/colorpicker.lua", size = 11392, hash = 3338706470, md5 = "f53d4b7831ed23c30c86bf0da0f75182" },
	{ name = "window", path = "ui/window.lua", size = 49264, hash = 1045600476, md5 = "4211d55de032a3254f3ecd208d2e1485" },
	{ name = "main", path = "ui/main.lua", size = 12713, hash = 1399409179, md5 = "6f0bc47f0c5641fc86180dbb6a7e7281" },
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

local function fetchTransport(url, t)
	if t == 1 then
		local ok, res = pcall(function() return game:HttpGet(url) end)
		if ok and type(res) == "string" then return res end
	elseif t == 2 then
		local okA, resA = pcall(function() return game:HttpGetAsync(url) end)
		if okA and type(resA) == "string" then return resA end
	else
		local req = request or http_request
		if not req and syn then req = syn.request end
		if req then
			local okR, resR = pcall(function() return req({ Url = url, Method = "GET" }) end)
			if okR and type(resR) == "table" and type(resR.Body) == "string" then
				local sc = resR.StatusCode
				if type(sc) ~= "number" or (sc >= 200 and sc < 300) then return resR.Body end
			end
		end
	end
	return nil
end

local bases = {
	"https://raw.githubusercontent.com/" .. REPO .. "/" .. PIN .. "/",
	"https://cdn.jsdelivr.net/gh/" .. REPO .. "@" .. PIN .. "/",
}
if PIN ~= "main" then
	bases[#bases + 1] = "https://raw.githubusercontent.com/" .. REPO .. "/main/"
	bases[#bases + 1] = "https://cdn.jsdelivr.net/gh/" .. REPO .. "@main/"
end
local loadstr = loadstring or load

local shared = nil
pcall(function()
	if getgenv then
		local env = getgenv()
		if type(env) == "table" then
			local t = env.__OSAGE
			if type(t) ~= "table" then t = {} env.__OSAGE = t end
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

if not (bit32 and bit32.bxor and bit32.bor and bit32.band and bit32.bnot and bit32.lrotate) then error("OSAGE UI: bit32 が必要です") end
if not loadstr then error("OSAGE UI: loadstring が必要です") end

local S0 = shared.__OSAGE
if S0.__loading and task and task.wait and os and os.clock then
	local waitStart = os.clock()
	while S0.__loading and (os.clock() - waitStart) < 25 do
		if not pcall(task.wait, 0.1) then break end
	end
end
S0.__loadGen = (S0.__loadGen or 0) + 1
local myGen = S0.__loadGen
local function genOk() return S0.__loadGen == myGen end
local myStamp = myGen
S0.__loading = myStamp
local prevLib = S0.Lib
local prevUnload = nil
if type(prevLib) == "table" or type(prevLib) == "userdata" then pcall(function() prevUnload = prevLib.Unload end) end
if prevUnload then pcall(prevUnload) end
S0.Lib = nil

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

local fetchErrs = {}
local function fetchModule(m, skipCache)
	if not skipCache then
		local cached = readCache(m)
		if cached then return cached end
	end
	local sawBody = false
	for _, base in ipairs(bases) do
		for t = 1, 3 do
			local got = fetchTransport(base .. m.path, t)
			if got then
				sawBody = true
				if #got == m.size and fnv(got) == m.hash and md5(got) == m.md5 then
					if genOk() then writeCache(m, got) end
					return got
				end
			end
		end
	end
	fetchErrs[m.name] = sawBody and "size/hash mismatch" or "no response"
	return nil
end

local sources = {}
local missing = {}
for i, m in ipairs(MODULES) do
	sources[i] = readCache(m)
	if not sources[i] then table.insert(missing, i) end
end
local timedOut = false
local loadStart = 0
pcall(function() loadStart = os.clock() end)
if #missing > 0 and task and task.spawn and task.wait then
	local pending = 0
	local spawnFailed = false
	for _, i in ipairs(missing) do
		pending += 1
		local okSp = pcall(task.spawn, function()
			local okS, res = pcall(fetchModule, MODULES[i], true)
			if okS then sources[i] = res end
			pending -= 1
		end)
		if not okSp then pending -= 1 spawnFailed = true end
	end
	local deadline = loadStart + 20
	local okWait = pcall(function()
		while pending > 0 and os.clock() < deadline do
			task.wait(0.05)
		end
	end)
	if pending > 0 and okWait then timedOut = true end
end
local function sweepCache()
	pcall(function()
		if listfiles and delfile then
			local keepNames = {}
			for _, m in ipairs(MODULES) do keepNames[cacheName(m)] = true end
			for _, f in ipairs(listfiles("")) do
				local name = string.match(f, "([^/\\]+)$") or f
				local modName = string.match(name, "^osage_mod_([a-z]+)_")
				if modName and not keepNames[name] then
					pcall(delfile, f)
				end
			end
		end
	end)
end
local okRun, errRun = pcall(function()
	for i, m in ipairs(MODULES) do
		if not genOk() then error("OSAGE UI: 世代が古いため中断 " .. m.name) end
		local src = sources[i]
		if not src then
			if os and os.clock and os.clock() >= loadStart + 20 then timedOut = true end
			if not timedOut then src = fetchModule(m, true) end
		end
		if not genOk() then error("OSAGE UI: 世代が古いため中断 " .. m.name) end
		if not src then error("OSAGE UI: 読み込み失敗 " .. m.name .. " (" .. tostring(fetchErrs[m.name] or (timedOut and "timeout") or "?") .. ")") end
		local okL, fn, err = pcall(loadstr, src, m.name)
		if not okL then error("OSAGE UI: 起動失敗 " .. m.name .. " " .. tostring(fn)) end
		if not fn then error("OSAGE UI: 起動失敗 " .. m.name .. " " .. tostring(err)) end
		local okM, errM = pcall(fn, shared.__OSAGE)
		if not okM then error("OSAGE UI: 実行失敗 " .. m.name .. " " .. tostring(errM)) end
	end
end)
if genOk() then sweepCache() end
if S0.__loading == myStamp then S0.__loading = nil end
if not okRun then
	if genOk() then
		local pl = S0.Lib
		if pl and (type(pl) == "table" or type(pl) == "userdata") then
			local pu
			pcall(function() pu = pl.Unload end)
			if pu then pcall(pu) end
		end
		S0.Lib = nil
	end
	error(errRun)
end


local libOut = shared.__OSAGE.Lib
if not libOut then error("OSAGE UI: Lib が初期化されませんでした") end
return libOut

