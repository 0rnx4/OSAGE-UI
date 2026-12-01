local S = select(1, ...) or _G.__OSAGE

local Anim = {}
S.Anim = Anim

local homes = setmetatable({}, { __mode = "k" })

function Anim.rise(obj, dy, dur, style)
	if not obj then return end
	local home = homes[obj] or obj.Position
	homes[obj] = home
	obj.Position = UDim2.new(home.X.Scale, home.X.Offset, home.Y.Scale, home.Y.Offset + (dy or 10))
	S.Tween(obj, { Position = home }, dur or 0.18, style)
end

function Anim.nudge(obj, dx, dy, dur, style)
	if not obj then return end
	local home = homes[obj] or obj.Position
	homes[obj] = home
	obj.Position = UDim2.new(home.X.Scale, home.X.Offset + (dx or 0), home.Y.Scale, home.Y.Offset + (dy or 0))
	S.Tween(obj, { Position = home }, dur or 0.18, style)
end

function Anim.popScale(scaleObj, from, to, dur)
	if not scaleObj then return end
	scaleObj.Scale = from
	S.Tween(scaleObj, { Scale = to }, dur or 0.15)
end
