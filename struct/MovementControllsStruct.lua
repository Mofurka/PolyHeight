
---@class MovementControllerStruct
MovementControllsStruct = {}
MovementControllsStruct.__index = MovementControllsStruct

function MovementControllsStruct.newFromData(data)
    if data == nil then
        return MovementControllsStruct.new()
    end
    local var = MovementControllsStruct.new()
    if data.enabled ~= nil and type(data.enabled) == 'boolean' then
        var:setEnabled(data.enabled)
    end
    return var
end

function MovementControllsStruct.new(enabled)
    local instance = setmetatable({
        _enabled = enabled or true
    }, MovementControllsStruct)

    function instance:isEnabled()
        return self._enabled
    end

    function instance:setEnabled(value)
        if type(value) == 'boolean' then
            self._enabled = value
        end
    end

    function instance:toJSON()
        return {
            enabled = self._enabled
        }
    end

    return instance
end

