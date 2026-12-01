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

local active = nil
local alive = false
local camConn = nil

local function evaluate()
	local cam = workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(1024, 768)
	local compact = vp.X < 600 or vp.Y < 400
	local touch = false
	pcall(function() touch = UIS.PreferredInput == Enum.PreferredInput.Touch end)
	if not touch and UIS.TouchEnabled and not UIS.KeyboardEnabled then touch = true end
	if compact ~= Input.Compact or touch ~= Input.Touch then
		Input.Compact = compact
		Input.Touch = touch
		local cbs = {}
		for i, cb in ipairs(Input.Callbacks) do cbs[i] = cb end
		for _, cb in ipairs(cbs) do
			pcall(cb, compact, touch)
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
end

local function registerAll()
	if alive then return end
	alive = true
	track(UIS.InputChanged:Connect(function(input)
		if active and (input == active.input or (input.UserInputType == Enum.UserInputType.MouseMovement and active.input.UserInputType ~= Enum.UserInputType.Touch)) then
			pcall(active.move, input)
		end
	end))
	track(UIS.InputEnded:Connect(function(input)
		if active and input == active.input then
			local d = active.done
			active = nil
			if d then pcall(d) end
		end
	end))
	track(UIS.InputBegan:Connect(function(input, gpe)
		local handlers = {}
		for i, cb in ipairs(Input.KeyHandlers) do handlers[i] = cb end
		for _, cb in ipairs(handlers) do
			local ok, stop = pcall(cb, input, gpe, false)
			if ok and stop then break end
		end
	end))
	track(UIS.InputEnded:Connect(function(input, gpe)
		local handlers = {}
		for i, cb in ipairs(Input.KeyHandlers) do handlers[i] = cb end
		for _, cb in ipairs(handlers) do
			local ok, stop = pcall(cb, input, gpe, true)
			if ok and stop then break end
		end
	end))
	pcall(function()
		track(UIS:GetPropertyChangedSignal("PreferredInput"):Connect(evaluate))
	end)
	pcall(function()
		track(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindCamera))
	end)
	bindCamera()
	evaluate()
end

local function ensure()
	if not alive then registerAll() end
end

function Input.Start(input, move, done)
	ensure()
	if active then
		local prev = active.done
		active = nil
		if prev then pcall(prev, true) end
	end
	active = { input = input, move = move, done = done }
	pcall(move, input)
end

function Input.Get()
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
	if active then
		local d = active.done
		active = nil
		if d then pcall(d) end
	end
	for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
	conns = {}
	if camConn then pcall(function() camConn:Disconnect() end) camConn = nil end
	alive = false
	Input.KeyHandlers = {}
	Input.Callbacks = {}
end

registerAll()
