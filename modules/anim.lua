local S = select(1, ...) or _G.__OSAGE

local Anim = {}
S.Anim = Anim

function Anim.rise(obj, dy, dur)
	if not obj then return end
	local p = obj.Position
	obj.Position = UDim2.new(p.X.Scale, p.X.Offset, p.Y.Scale, p.Y.Offset + (dy or 10))
	S.Tween(obj, { Position = p }, dur or 0.18)
end

function Anim.nudge(obj, dx, dy, dur)
	if not obj then return end
	local p = obj.Position
	obj.Position = UDim2.new(p.X.Scale, p.X.Offset + (dx or 0), p.Y.Scale, p.Y.Offset + (dy or 0))
	S.Tween(obj, { Position = p }, dur or 0.18)
end

function Anim.popScale(scaleObj, from, to, dur)
	if not scaleObj then return end
	scaleObj.Scale = from
	S.Tween(scaleObj, { Scale = to }, dur or 0.15)
end
