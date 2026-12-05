local S = select(1, ...) or _G.__OSAGE
local UIS = game:GetService("UserInputService")

if S.Input and S.Input.Destroy then pcall(S.Input.Destroy) end
local Input = { Callbacks = {}, Compact = false, Touch = false }
S.Input = Input
local conns = {}
local function track(c)
	if c then table.insert(conns, c) end
	return c
end

local alive = false
local dead = false
local deadLib = nil
local polls = {}
local camConn = nil

local function evaluate()
	local cam = workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(1024, 768)
	local compact = vp.X < 600 or vp.Y < 400
	local touch = false
	pcall(function() touch = UIS.PreferredInput == Enum.PreferredInput.Touch end)
	if not touch then pcall(function() if UIS.TouchEnabled and not UIS.KeyboardEnabled then touch = true end end) end
	if compact ~= Input.Compact or touch ~= Input.Touch then
		Input.Compact = compact
		Input.Touch = touch
		local cbs = {}
		for i, cb in ipairs(Input.Callbacks) do cbs[i] = cb end
		for _, cb in ipairs(cbs) do
			if not alive then break end
			local ok = pcall(cb, compact, touch)
			if not ok and S.Err then S.Err.note("input") end
		end
	end
	return compact, touch
end

local function bindCamera()
	if camConn then pcall(function() camConn:Disconnect() end) camConn = nil end
	local cam = workspace.CurrentCamera
	if cam then
		pcall(function()
			camConn = cam:GetPropertyChangedSignal("ViewportSize"):Connect(evaluate)
		end)
	end
	evaluate()
end

local function registerAll()
	if alive then return end
	alive = true
	track(UIS.InputBegan:Connect(function(input, gpe)
		local handlers = {}
		for i, cb in ipairs(Input.KeyHandlers) do handlers[i] = cb end
		for _, cb in ipairs(handlers) do
			if not alive then break end
			local ok, stop = pcall(cb, input, gpe, false)
			if ok and stop then break end
		end
	end))
	track(UIS.InputEnded:Connect(function(input, gpe)
		local handlers = {}
		for i, cb in ipairs(Input.KeyHandlers) do handlers[i] = cb end
		for _, cb in ipairs(handlers) do
			if not alive then break end
			local ok, stop = pcall(cb, input, gpe, true)
			if ok and stop then break end
		end
	end))
	pcall(function()
		track(UIS:GetPropertyChangedSignal("PreferredInput"):Connect(evaluate))
	end)
	pcall(function()
		track(UIS:GetPropertyChangedSignal("TouchEnabled"):Connect(evaluate))
	end)
	pcall(function()
		track(UIS:GetPropertyChangedSignal("KeyboardEnabled"):Connect(evaluate))
	end)
	pcall(function()
		track(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindCamera))
	end)
	bindCamera()
	evaluate()
end

local function ensure()
	if dead then
		if S.Lib and S.Lib ~= deadLib then
			dead = false
			deadLib = nil
		else
			return
		end
	end
	if not alive then registerAll() end
end

local RunService = game:GetService("RunService")

function Input.Poll(input, move, done)
	ensure()
	local conn
	local stop
	local uisA, uisB
	local function baseStop(cancelled)
		if not conn then return end
		conn:Disconnect()
		conn = nil
		if uisA then pcall(function() uisA:Disconnect() end) uisA = nil end
		if uisB then pcall(function() uisB:Disconnect() end) uisB = nil end
		if stop then polls[stop] = nil end
		if done then pcall(done, cancelled) end
	end
	local function inputState()
		return pcall(function() return input.UserInputState end)
	end
	conn = RunService.Heartbeat:Connect(function()
		local okS, st = inputState()
		if not okS then stop(false) return end
		if st == Enum.UserInputState.End or st == Enum.UserInputState.Cancel then
			stop(st == Enum.UserInputState.Cancel)
			return
		end
		if not pcall(move, input) then stop(false) end
	end)
	stop = baseStop
	if S.Reg then
		local okR, item = pcall(S.Reg.add, "poll", function() baseStop(false) end)
		if okR and item then
			stop = function(cancelled)
				if item then S.Reg.drop(item) item = nil end
				baseStop(cancelled)
			end
		end
	end
	-- Device belt-and-braces: a ScrollingFrame ancestor can stop feeding the
	-- captured InputObject, but UserInputService keeps reporting the gesture.
	pcall(function()
		local uis = game:GetService("UserInputService")
		if uis and uis.InputChanged then
			uisA = uis.InputChanged:Connect(function(i2)
				if i2 == input then pcall(move, i2) end
			end)
		end
		if uis and uis.InputEnded then
			uisB = uis.InputEnded:Connect(function(i2)
				if i2 == input then
				local okE, stE = pcall(function() return i2.UserInputState end)
				stop(okE and stE == Enum.UserInputState.Cancel)
			end
			end)
		end
	end)
	polls[stop] = true
	local ok0, st0 = inputState()
	if not (ok0 and (st0 == Enum.UserInputState.End or st0 == Enum.UserInputState.Cancel)) then
		pcall(move, input)
	end
	return stop
end

function Input.Start(input, move, done)
	return Input.Poll(input, move, done)
end

function Input.Get()
	ensure()
	return Input.Compact, Input.Touch
end

function Input.OnChange(cb)
	ensure()
	table.insert(Input.Callbacks, cb)
	return function()
		for i, v in ipairs(Input.Callbacks) do
			if v == cb then table.remove(Input.Callbacks, i) break end
		end
	end
end

Input.KeyHandlers = {}

function Input.OnKey(cb)
	ensure()
	table.insert(Input.KeyHandlers, cb)
	return function()
		for i, v in ipairs(Input.KeyHandlers) do
			if v == cb then table.remove(Input.KeyHandlers, i) break end
		end
	end
end

function Input.Destroy()
	dead = true
	deadLib = S.Lib
	local stops = {}
	for stop in pairs(polls) do table.insert(stops, stop) end
	for _, stop in ipairs(stops) do pcall(stop, false) end
	for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
	conns = {}
	if camConn then pcall(function() camConn:Disconnect() end) camConn = nil end
	alive = false
	Input.Compact = false
	Input.Touch = false
	Input.KeyHandlers = {}
	Input.Callbacks = {}
end

registerAll()
