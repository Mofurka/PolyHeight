---@class PlayerSpeedStruct
PlayerSpeedStruct = {}
PlayerSpeedStruct.__index = PlayerSpeedStruct

function PlayerSpeedStruct.newFromData(data)
    if data == nil then
        return PlayerSpeedStruct.new()
    end
    local var = PlayerSpeedStruct.new()
    if data.walkSpeed ~= nil then
        local ws = tonumber(data.walkSpeed)
        if ws then
            var:setWalkSpeed(ws)
        end
    end
    if data.runSpeed ~= nil then
        local rs = tonumber(data.runSpeed)
        if rs then
            var:setRunSpeed(rs)
        end
    end
    if data.firstTime ~= nil then
        local ft = tonumber(data.firstTime)
        if ft then
            var:setFirstInit(ft)
        end
    end
    return var
end

function PlayerSpeedStruct.new(walkSpeed, runSpeed, firstTime)
    local instance = setmetatable({
        _walkSpeed = walkSpeed or 8,
        _runSpeed = runSpeed or 14,
        _firstTime = firstTime or 1
    }, PlayerSpeedStruct)

    function instance:getWalkSpeed()
        return instance._walkSpeed
    end

    function instance:setWalkSpeed(value)
        instance._walkSpeed = value
    end

    function instance:getRunSpeed()
        return instance._runSpeed
    end

    function instance:setRunSpeed(value)
        instance._runSpeed = value
    end

    function instance:isFirstInit()
        return instance._firstTime
    end

    function instance:setFirstInit(value)
        instance._firstTime = value
    end

    function instance:toJSON()
        return {
            walkSpeed = instance._walkSpeed,
            runSpeed = instance._runSpeed,
            firstInit = instance._firstTime,
        }
    end

    return instance
end