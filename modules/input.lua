local S = select(1, ...) or _G.__OSAGE
local UIS = game:GetService("UserInputService")

local Input = { Callbacks = {}, Compact = false, Touch = false }
S.Input = Input

local active = nil

function Input.Start(input, move, done)
	active = { input = input, move = move, done = done }
	move(input)
end

UIS.InputChanged:Connect(function(input)
	if active and input == active.input then
		active.move(input)
	end
end)

UIS.InputEnded:Connect(function(input)
	if active and input == active.input then
		local d = active.done
		active = nil
		if d then d() end
	end
end)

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
		for _, cb in ipairs(Input.Callbacks) do
			pcall(cb, compact, touch)
		end
	end
	return compact, touch
end

function Input.Get()
	return Input.Compact, Input.Touch
end

function Input.OnChange(cb)
	table.insert(Input.Callbacks, cb)
end

pcall(function()
	UIS:GetPropertyChangedSignal("PreferredInput"):Connect(evaluate)
end)
local function bindCamera()
	local cam = workspace.CurrentCamera
	if cam then
		pcall(function()
			cam:GetPropertyChangedSignal("ViewportSize"):Connect(evaluate)
		end)
	end
end
pcall(function()
	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindCamera)
end)
bindCamera()
evaluate()
