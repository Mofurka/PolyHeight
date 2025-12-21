require "/scripts/util.lua"
---@class DoubleTap
DoubleTap = {}

-- @param validKeys      { "A", "D", "W", "S", ... }
-- @param doubleTapTime  время окна дабл-тапа в секундах (например, 0.25)
-- @param tapCallback    function(key) вызывается на втором нажатии в окне
--- @return DoubleTap
function DoubleTap:new(validKeys, doubleTapTime, tapCallback)
    local o = {
        validKeys = validKeys or {},
        doubleTapTime = doubleTapTime or 0.25,
        tapCallback = tapCallback or function(_)
        end,
        timers = {}   -- per-key: оставшееся время окна второго тапа
    }
    setmetatable(o, extend(self))
    return o
end

function DoubleTap:reset()
    self.timers = {}
end

function DoubleTap:update(dt)
    for key, t in pairs(self.timers) do
        if t > 0 then
            self.timers[key] = math.max(0, t - dt)
        else
            self.timers[key] = nil
        end
    end

    for _, key in ipairs(self.validKeys) do
        if input.keyDown(key) then
            local t = self.timers[key]
            if t and t > 0 then
                self.timers[key] = nil
                self.tapCallback(key)
            else
                self.timers[key] = self.doubleTapTime
            end
        end
    end
end
