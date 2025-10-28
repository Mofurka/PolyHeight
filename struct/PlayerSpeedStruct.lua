---@class PlayerSpeedStruct
PlayerSpeedStruct = {}
PlayerSpeedStruct.__index = PlayerSpeedStruct

function PlayerSpeedStruct.new(walkSpeed, runSpeed)
    return setmetatable({
        walkSpeed = (type(walkSpeed) == 'number') and walkSpeed or 8,
        runSpeed = (type(runSpeed) == 'number') and runSpeed or 14,
    }, PlayerSpeedStruct)
end

function PlayerSpeedStruct.newFromData(d)
    if type(d) == "table" then
        return PlayerSpeedStruct.new(d.walkSpeed, d.runSpeed)
    else
        return PlayerSpeedStruct.new()
    end
end

function PlayerSpeedStruct:merge(d)
    if d.walkSpeed ~= nil then
        local v = tonumber(d.walkSpeed)
        if v then
            self.walkSpeed = v
        end
    end
    if d.runSpeed ~= nil then
        local v = tonumber(d.runSpeed)
        if v then
            self.runSpeed = v
        end
    end
end

function PlayerSpeedStruct:getWalkSpeed()
    return tonumber(self.walkSpeed) or 8
end

function PlayerSpeedStruct:setWalkSpeed(val)
    local v = tonumber(val)
    if v then
        self.walkSpeed = v
    end
end

function PlayerSpeedStruct:getRunSpeed()
    return tonumber(self.runSpeed) or 14
end

function PlayerSpeedStruct:setRunSpeed(val)
    local v = tonumber(val)
    if v then
        self.runSpeed = v
    end
end

return PlayerSpeedStruct