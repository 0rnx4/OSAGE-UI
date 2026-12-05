local S = select(1, ...) or _G.__OSAGE

local Anim = {}
S.Anim = Anim

local homes = setmetatable({}, { __mode = "k" })
local nudging = setmetatable({}, { __mode = "k" })

local nudgeGen = setmetatable({}, { __mode = "k" })

function Anim.nudge(obj, dx, dy, dur, style)
	if not obj then return end
	if type(dur) ~= "number" or dur ~= dur or dur == math.huge or dur == -math.huge or dur < 0 then dur = 0.18 end
	local home
	if nudging[obj] and homes[obj] then
		home = homes[obj]
	else
		local okP, pos = pcall(function() return obj.Position end)
		if not okP or not pos then return end
		home = pos
		homes[obj] = home
	end
	local gen = (nudgeGen[obj] or 0) + 1
	nudgeGen[obj] = gen
	local okW = pcall(function()
		obj.Position = UDim2.new(home.X.Scale, home.X.Offset + (dx or 0), home.Y.Scale, home.Y.Offset + (dy or 0))
	end)
	if not okW then nudging[obj] = nil homes[obj] = nil return end
	nudging[obj] = true
	S.Tween(obj, { Position = home }, dur, style)
	local function clearNudge() if nudgeGen[obj] == gen then nudging[obj] = nil end end
	if not S.Delay(dur + 0.05, clearNudge) then
		S.Cancel(obj, "Position")
		pcall(function() obj.Position = home end)
		clearNudge()
	end
end

function Anim.popScale(scaleObj, from, to, dur)
	if not scaleObj then return end
	pcall(function() scaleObj.Scale = from end)
	S.Tween(scaleObj, { Scale = to }, dur or 0.15)
end
