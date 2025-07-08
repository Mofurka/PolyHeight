---@class PolyHeightStruct
PolyHeightStruct = {}
PolyHeightStruct.__index = PolyHeightStruct

function PolyHeightStruct.new(enabled, top, bottom, inverse)
    return setmetatable({
        enabled = (type(enabled) == 'boolean') and enabled or false,
        top = (type(top) == 'number') and top or 0.0,
        bottom = (type(bottom) == 'number') and bottom or 0.0,
        inverse = (type(inverse) == 'boolean') and inverse or false,
    }, PolyHeightStruct)
end

function PolyHeightStruct.newFromData(data)
    return PolyHeightStruct.new(data.enabled, data.top, data.bottom, data.inverse)
end

function PolyHeightStruct:merge(data)
    if data.enabled ~= nil and type(data.enabled) == 'boolean' then self.enabled = data.enabled end
    if data.top ~= nil then local v=tonumber(data.top) if v then self.top=v end end
    if data.bottom ~= nil then local v=tonumber(data.bottom) if v then self.bottom=v end end
    if data.inverse ~= nil and type(data.inverse) == 'boolean' then self.inverse = data.inverse end
end

function PolyHeightStruct:getEnabled()
    return type(self.enabled)=='boolean' and self.enabled or false
end

function PolyHeightStruct:setEnabled(value)
    if type(value)=='boolean' then self.enabled=value end
end

function PolyHeightStruct:getTop()
    return tonumber(self.top) or 0.0
end

function PolyHeightStruct:setTop(value)
    local v=tonumber(value) if v then self.top=v end
end

function PolyHeightStruct:getBottom()
    return tonumber(self.bottom) or 0.0
end

function PolyHeightStruct:setBottom(value)
    local v=tonumber(value) if v then self.bottom=v end
end

function PolyHeightStruct:getInverse()
    return type(self.inverse)=='boolean' and self.inverse or false
end

function PolyHeightStruct:setInverse(value)
    if type(value)=='boolean' then self.inverse=value end
end

return PolyHeightStruct
