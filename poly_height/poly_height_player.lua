require ("/struct/PolyHeightStruct.lua")

local function isempty(s)
    return s == nil or s == ''
end

function init()
    local POLY_HEIGHT = "poly_height"

    message.setHandler("/polyheight", function(_, isLocal, args)
        if not isLocal then
            return
        end
        if isempty(args) then
            status.clearPersistentEffects(POLY_HEIGHT)
            return "Polygon height disabled"
        end
        local bool, a, b = chat.parseArguments(args)

        local newParams = PolyHeightStruct.new()
        newParams:setTop(a)
        newParams:setBottom(b)
        newParams:setInverse(bool)
        status.setStatusProperty(POLY_HEIGHT, newParams)
        status.clearPersistentEffects(POLY_HEIGHT)
        status.addPersistentEffect(POLY_HEIGHT, POLY_HEIGHT)
        return string.format("Adjusted polygon top by %s, bottom by %s", params:getTop(), params:getBottom())
    end)
end



