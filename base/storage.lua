local S = select(1, ...) or _G.__OSAGE
local Http = game:GetService("HttpService")

if S.Store and S.Store.Flush then pcall(S.Store.Flush) end
local Store = { Data = {}, Defaults = {}, Loaded = false, Pending = false, Profile = nil, Listeners = {} }
S.Store = Store
S.Refreshers = S.Refreshers or {}

local function fnvHex(str)
	local h = 2166136261
	for i = 1, #str do
		h = bit32.bxor(h, string.byte(str, i))
		local lo = h % 65536
		local hi = (h - lo) / 65536
		h = (lo * 16777619) % 4294967296 + ((hi * 16777619) % 65536) * 65536
		h = h % 4294967296
	end
	return string.format("%08x", h)
end

local function fileFor(name)
	if name and name ~= "" then
		local safe = string.gsub(tostring(name), "[^%w%-%.]", function(ch)
			if ch == "_" then return "__" end
			return "_" .. string.format("%02x", string.byte(ch))
		end)
		safe = string.gsub(safe, "^%.+", function(m) return string.rep("_2e", #m) end)
		if safe ~= "" then
			local fn = "osage_" .. safe .. ".json"
			if fn == S.Settings.ConfigFile then fn = "osage_" .. safe .. "_p.json" end
			if #fn > 200 then fn = "osage_h" .. fnvHex(tostring(name)) .. ".json" end
			return fn
		end
		return S.Settings.ConfigFile
	end
	return S.Settings.ConfigFile
end

function Store.Load()
	if Store.Loaded then return end
	Store.Loaded = true
	Store.Gen = (Store.Gen or 0) + 1
	if readfile and isfile then
		local file = fileFor(Store.Profile)
		local ok, isf = pcall(isfile, file)
		if not (ok and isf) and Store.Profile then
			local rawP = tostring(Store.Profile)
			local legacy = nil
			if not string.find(rawP, "[/\\]") and not string.find(rawP, "..", 1, true) then legacy = "osage_" .. rawP .. ".json" end
			if legacy ~= file then
				local okL, isfL = pcall(isfile, legacy)
				if okL and isfL then file = legacy ok, isf = true, true end
			end
		end
		if not ok then
			Store.Loaded = false
			if S.Err then S.Err.note("store") end
			return
		end
		local decoded = false
		local readThrew = false
		if ok and isf then
			local okR, raw = pcall(readfile, file)
			if not okR then readThrew = true end
			if okR and type(raw) == "string" then
				local okJ, data = pcall(function() return Http:JSONDecode(raw) end)
				if okJ and type(data) == "table" then
					decoded = true
					if data[1] ~= nil then local clean = {} for k, v in pairs(data) do if type(k) == "string" then clean[k] = v end end data = clean end
					Store.Data = data
				end
			end
		end
		local preLoadData = Store.Data
		if not decoded and Store.Profile then
			local preData = Store.Data
			local rawP = tostring(Store.Profile)
			local legacy = nil
			if not string.find(rawP, "[/\\]") and not string.find(rawP, "..", 1, true) then legacy = "osage_" .. rawP .. ".json" end
			if legacy ~= file then
				local okL, isfL = pcall(isfile, legacy)
				if okL and isfL then
					local okR2, raw2 = pcall(readfile, legacy)
					if okR2 and type(raw2) == "string" then
						local okJ2, data2 = pcall(function() return Http:JSONDecode(raw2) end)
						if okJ2 and type(data2) == "table" then
							if data2[1] ~= nil then local clean = {} for k, v in pairs(data2) do if type(k) == "string" then clean[k] = v end end data2 = clean end
							Store.Data = data2
						end
					end
				end
			end
			-- (the single corrupt-file note fires after this block)
		end
		if not decoded and Store.Data == preLoadData and ok and isf then if S.Err then S.Err.note("store") end end
		if readThrew and not decoded and Store.Data == preLoadData then Store.Loaded = false end
	end
end

local SAN_DROP = {}
local function sanitize(v, depth, seen)
	if type(v) == "number" then
		if v ~= v or v == math.huge or v == -math.huge then return 0 end
		return v
	end
	if type(v) == "string" or type(v) == "boolean" then return v end
	if v == nil then return SAN_DROP end
	if type(v) ~= "table" then return SAN_DROP end
	if depth <= 0 or seen[v] then return {} end
	seen[v] = true
	local hasArr, hasHash = false, false
	for k in pairs(v) do
		if type(k) == "number" and k >= 1 and k == math.floor(k) then hasArr = true else hasHash = true end
	end
	local out = {}
	if hasArr and not hasHash then
		local n = 0
		for i = 1, #v do
			local sv = sanitize(v[i], depth - 1, seen)
			if sv ~= SAN_DROP then n += 1 out[n] = sv end
		end
	else
		for k, val in pairs(v) do
			if type(k) == "string" then
				local sv = sanitize(val, depth - 1, seen)
				if sv ~= SAN_DROP then out[k] = sv end
			end
		end
	end
	seen[v] = nil
	return out
end

local function writeNow()
	if writefile then
		local okE, enc = pcall(function() return Http:JSONEncode(Store.Data) end)
		if not okE then
			Store.Data = sanitize(Store.Data, 8, {})
			okE, enc = pcall(function() return Http:JSONEncode(Store.Data) end)
			if not okE then return false end
		end
		return pcall(function() writefile(fileFor(Store.Profile), enc) end)
	end
	return true
end

function Store.Save()
	Store.Dirty = true
	if Store.Pending then return end
	Store.Pending = true
	local ok = S.Delay(0.4, function()
		if S.Store ~= Store then return end
		Store.Pending = false
		if (Store._saveRetries or 0) > 2 then Store._saveRetries = 0 end
		if Store.Dirty then
			if writeNow() then
				Store.Dirty = false
				Store._saveRetries = 0
			else
				if S.Err then S.Err.note("store") end
				Store._saveRetries = (Store._saveRetries or 0) + 1
				if Store._saveRetries <= 2 then
					local function retry()
						if S.Store ~= Store then return end
						if not Store.Dirty then Store._saveRetries = 0 return end
						if writeNow() then
							Store.Dirty = false
							Store._saveRetries = 0
						else
							Store._saveRetries = (Store._saveRetries or 0) + 1
							if Store._saveRetries <= 2 then S.Delay(2, retry) end
						end
					end
					S.Delay(2, retry)
				end
			end
		end
	end)
	if not ok then
		Store.Pending = false
		if writeNow() then Store.Dirty = false end
	end
end

function Store.Flush()
	if Store.Dirty then
		if writeNow() then Store.Dirty = false return true
		elseif S.Err then S.Err.note("store") end
		return false
	end
	return true
end

local function notify(flag, value)
	local copy = {}
	for i, cb in ipairs(Store.Listeners) do copy[i] = cb end
	for _, cb in ipairs(copy) do
		local ok = pcall(cb, flag, value)
		if not ok and S.Err then S.Err.note("store") end
	end
end

-- Per-flag listener buckets: most listeners only care about ONE flag (every
-- element's sync closure self-filters on fl == flag), so dispatching a Set
-- to every listener ever registered is O(total listeners) per write. Bucket
-- listeners hear only their flag; OnChange listeners remain wildcard.
-- Dispatch order: the flag's bucket (registration order), then wildcards
-- (registration order) — the same relative order the common cases had.
local flagListeners = {}
local function dispatch(flag, value)
	local bucket = flagListeners[flag]
	if bucket then
		local copy = {}
		for i, cb in ipairs(bucket) do copy[i] = cb end
		for _, cb in ipairs(copy) do
			local ok = pcall(cb, flag, value)
			if not ok and S.Err then S.Err.note("store") end
		end
	end
	notify(flag, value)
end

function Store.OnFlag(flag, cb)
	if flag == nil or flag ~= flag or type(cb) ~= "function" then return function() end end
	local bucket = flagListeners[flag]
	if not bucket then bucket = {} flagListeners[flag] = bucket end
	table.insert(bucket, cb)
	return function()
		for i, v in ipairs(bucket) do
			if v == cb then table.remove(bucket, i) break end
		end
	end
end

function Store.Get(flag, default)
	if flag ~= flag then return default end
	Store.Load()
	local v = Store.Data[flag]
	if v == nil then
		if flag ~= nil and Store.Defaults[flag] ~= nil then return Store.Defaults[flag] end
		if flag ~= nil and default ~= nil then
			Store.Defaults[flag] = default
			dispatch(flag, default)
		end
		return default
	end
	return v
end

function Store.Peek(flag)
	Store.Load()
	local v = Store.Data[flag]
	if v == nil then return Store.Defaults[flag] end
	return v
end

function Store.Recheck()
	local seen = {}
	for k in pairs(Store.Data) do seen[k] = true end
	for k in pairs(Store.Defaults) do seen[k] = true end
	for k in pairs(seen) do
		dispatch(k, Store.Peek(k))
	end
end

local function deepEq(a, b, depth)
	if a == b then return true end
	if type(a) ~= "table" or type(b) ~= "table" then return false end
	if (depth or 0) <= 0 then return true end -- sanitize truncates here too; both sides stored as {}
	for k, v in pairs(a) do
		if not deepEq(v, b[k], (depth or 8) - 1) then return false end
	end
	for k in pairs(b) do
		if a[k] == nil then return false end
	end
	return true
end

function Store.DeepEq(a, b)
	return deepEq(a, b, 8)
end

function Store.Set(flag, value)
	if flag == nil or flag ~= flag then return end
	Store.Load()
	local tv = type(value)
	if tv == "function" or tv == "userdata" or tv == "thread" then return end
	if tv == "number" and (value ~= value or value == math.huge or value == -math.huge) then return end
	if tv == "table" then
		value = sanitize(value, 8, {})
		if deepEq(Store.Data[flag], value, 8) then return end
	elseif Store.Data[flag] == value then return end
	Store.Data[flag] = value
	Store.Gen = (Store.Gen or 0) + 1
	Store.Save()
	dispatch(flag, value)
end

function Store.OnChange(cb)
	table.insert(Store.Listeners, cb)
	return function()
		for i, v in ipairs(Store.Listeners) do
			if v == cb then table.remove(Store.Listeners, i) break end
		end
	end
end

function Store.RememberProfile()
	if writefile then
		pcall(function() writefile("osage_profile.txt", Store.Profile or "") end)
	end
end

function Store.LoadRemembered()
	Store.Flush()
	if readfile and isfile then
		local ok, isf = pcall(isfile, "osage_profile.txt")
		if ok and isf then
			local okR, raw = pcall(readfile, "osage_profile.txt")
			if okR and type(raw) == "string" then raw = string.match(raw, "^%s*(.-)%s*$") end
			if okR and type(raw) == "string" and raw ~= "" and raw ~= "default" then
				Store.Profile = raw
				Store.Data = {}
				Store.Loaded = false
				Store.Dirty = false
			end
		end
	end
end


local function hasFS()
	return writefile ~= nil and readfile ~= nil and isfile ~= nil
end

local memProfiles = {}

-- Shared tail for SetProfile/Reload: refresh elements and notify vanished
-- keys ONLY when the post-swap Load actually read the file. Returns whether
-- the swap is fully in effect.
local function finishSwap(oldKeys)
	if not Store.Loaded then return false end
	local refs = {}
	for i, fn in ipairs(S.Refreshers) do refs[i] = fn end
	for _, fn in ipairs(refs) do
		local ok = pcall(fn)
		if not ok and S.Err then S.Err.note("refresh") end
	end
	Store.Recheck()
	for k in pairs(oldKeys) do
		if Store.Data[k] == nil and Store.Defaults[k] == nil then
			dispatch(k, nil)
		end
	end
	return true
end

function Store.SetProfile(name, noRemember)
	if name ~= nil and type(name) ~= "string" then return end
	if type(name) == "string" then name = string.match(name, "^%s*(.-)%s*$") end
	if name == "" or name == "default" then name = nil end
	-- A failed flush must not cost the in-memory data: abort the swap.
	if Store.Dirty and not Store.Flush() then
		if S.Err then S.Err.note("store") end
		return false
	end
	local oldKeys = {}
	for k in pairs(Store.Data) do oldKeys[k] = true end
	local oldProfile = Store.Profile
	Store.Profile = name
	if not noRemember then Store.RememberProfile() end
	if not hasFS() then
		-- Memory-only environment: profiles live in a stash, never wiped.
		memProfiles[oldProfile or ""] = Store.Data
		Store.Data = memProfiles[name or ""] or {}
		Store.Dirty = false
		Store.Pending = false
		Store.Loaded = true
		finishSwap(oldKeys)
		return true
	end
	Store.Data = {}
	Store.Dirty = false
	Store.Pending = false
	Store.Loaded = false
	Store.Load()
	return finishSwap(oldKeys)
end

-- Save the CURRENT settings under a name WITHOUT switching to it
-- (the named snapshot appears in the profile list and can be loaded later).
function Store.SaveAs(name)
	if type(name) ~= "string" then return false end
	name = string.match(name, "^%s*(.-)%s*$")
	if name == "" or name == "default" then return false end
	if name == Store.Profile then return Store.Flush() end
	if not hasFS() then
		memProfiles[name] = sanitize(Store.Data, 8, {})
		return true
	end
	local prev = Store.Profile
	Store.Profile = name
	local ok = writeNow()
	Store.Profile = prev
	return ok
end

-- Delete a saved profile's file (name nil = the default profile). The
-- in-memory data of the CURRENT profile is untouched; its file is simply
-- gone until the next save recreates it.
function Store.DeleteProfile(name)
	if name ~= nil and type(name) ~= "string" then return false end
	if type(name) == "string" then
		name = string.match(name, "^%s*(.-)%s*$")
		if name == "" or name == "default" then name = nil end
	end
	if not hasFS() then
		memProfiles[name or ""] = nil
		return true
	end
	if not delfile then return false end
	return pcall(delfile, fileFor(name))
end

-- Re-read the current profile's file (e.g. after it changed on disk):
-- flush pending writes, swap Data for the file contents, refresh every element.
function Store.Reload()
	-- Nothing on disk to re-read: memory IS the store in that environment.
	if not hasFS() then return true end
	-- A failed flush must not cost the in-memory data: abort the reload.
	if Store.Dirty and not Store.Flush() then
		if S.Err then S.Err.note("store") end
		return false
	end
	local oldKeys = {}
	for k in pairs(Store.Data) do oldKeys[k] = true end
	local backup = Store.Data
	Store.Data = {}
	Store.Dirty = false
	Store.Pending = false
	Store.Loaded = false
	Store.Load()
	if not Store.Loaded then
		-- Transient read failure: keep the in-memory data, report failure.
		Store.Data = backup
		return false
	end
	return finishSwap(oldKeys)
end
