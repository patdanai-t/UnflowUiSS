local Signal = {}
Signal.__index = Signal
function Signal.new() return setmetatable({ _h = {} }, Signal) end
function Signal:Connect(fn)
	local h = self._h
	local c = { fn = fn }
	h[c] = true
	function c:Disconnect() h[c] = nil end
	return c
end
function Signal:Fire(...)
	for c in pairs(table.clone(self._h)) do task.spawn(c.fn, ...) end
end
function Signal:Destroy() table.clear(self._h) end
return Signal
