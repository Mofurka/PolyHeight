---@class PolyHeightStruct
PolyHeightStruct = {}
PolyHeightStruct.__index = PolyHeightStruct

function PolyHeightStruct.new(heightEnabled, top, bottom, inverse, scaleEnabled, playerHeight)
    return setmetatable({
        heightEnabled = (type(heightEnabled) == 'boolean') and heightEnabled or false,
        top = (type(top) == 'number') and top or 0,
        bottom = (type(bottom) == 'number') and bottom or 0,
        inverse = (type(inverse) == 'boolean') and inverse or false,
        scaleEnabled = (type(scaleEnabled) == 'boolean') and scaleEnabled or false,
        playerHeight = (type(playerHeight) == 'number') and playerHeight or 180,
    }, PolyHeightStruct)
end

function PolyHeightStruct.newFromData(d)
    if d then
        return PolyHeightStruct.new(d.heightEnabled, d.top, d.bottom, d.inverse, d.scaleEnabled, d.playerHeight)
    else
        return PolyHeightStruct.new()
    end
end

function PolyHeightStruct:merge(d)
    if d.heightEnabled ~= nil and type(d.heightEnabled) == 'boolean' then self.heightEnabled = d.heightEnabled end
    if d.top ~= nil then local v=tonumber(d.top) if v then self.top=v end end
    if d.bottom ~= nil then local v=tonumber(d.bottom) if v then self.bottom=v end end
    if d.inverse ~= nil and type(d.inverse) == 'boolean' then self.inverse = d.inverse end
    if d.scaleEnabled ~= nil and type(d.scaleEnabled) == 'boolean' then self.scaleEnabled = d.scaleEnabled end
    if d.playerHeight ~= nil then local v=tonumber(d.playerHeight) if v then self.playerHeight=v end end
end

function PolyHeightStruct:getHeightEnabled()
    return type(self.heightEnabled)=='boolean' and self.heightEnabled or false
end

function PolyHeightStruct:setHeightEnabled(val)
    if type(val)=='boolean' then self.heightEnabled = val end
end

function PolyHeightStruct:getTop()
    return tonumber(self.top) or 0
end

function PolyHeightStruct:setTop(val)
    local v=tonumber(val) if v then self.top = v end
end

function PolyHeightStruct:getBottom()
    return tonumber(self.bottom) or 0
end

function PolyHeightStruct:setBottom(val)
    local v=tonumber(val) if v then self.bottom = v end
end

function PolyHeightStruct:getInverse()
    return type(self.inverse)=='boolean' and self.inverse or false
end

function PolyHeightStruct:setInverse(val)
    if type(val)=='boolean' then self.inverse = val end
end

function PolyHeightStruct:getScaleEnabled()
    return type(self.scaleEnabled)=='boolean' and self.scaleEnabled or false
end

function PolyHeightStruct:setScaleEnabled(val)
    if type(val)=='boolean' then self.scaleEnabled = val end
end

function PolyHeightStruct:getPlayerHeight()
    return tonumber(self.playerHeight) or 180
end

function PolyHeightStruct:setPlayerHeight(val)
    local v=tonumber(val) if v then self.playerHeight = v end
end

return PolyHeightStruct