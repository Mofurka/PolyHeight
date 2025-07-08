require("/struct/PolyHeightStruct.lua")
require("/scripts/messageutil.lua")

local function isEmpty(s)
    return s == nil or s == ''
end

function init()
    local POLY_SETTINGS = "poly_settings"
    local POLY_SCALE = "poly_scale"
    local POLY_HEIGHT = "poly_height"
    local params = PolyHeightStruct.newFromData(status.statusProperty(POLY_SETTINGS))

    local function reapplyAll()
        if params:getHeightEnabled() then
            status.clearPersistentEffects(POLY_HEIGHT)
            status.setPersistentEffects(POLY_HEIGHT, { POLY_HEIGHT })
        end
        if params:getScaleEnabled() then
            status.clearPersistentEffects(POLY_SCALE)
            status.setPersistentEffects(POLY_SCALE, { POLY_SCALE })
        end
    end

    local function clearAll()
        status.clearPersistentEffects(POLY_HEIGHT)
        status.clearPersistentEffects(POLY_SCALE)
    end

    message.setHandler("/polyheight", localHandler(function(args)
        if isEmpty(args) then
            params:setHeightEnabled(false)
            clearAll()
            return "Polygon height disabled"
        end
        local bool, a, b = chat.parseArguments(args)

        params:setHeightEnabled(true)
        params:setTop(a)
        params:setBottom(b)
        params:setInverse(bool)
        status.setStatusProperty(POLY_SETTINGS, params)
        reapplyAll()
        return string.format("Adjusted polygon top by %s, bottom by %s", params:getTop(), params:getBottom())
    end))

    message.setHandler("/polyscale", localHandler(function(args)
        if isEmpty(args) then
            params:setScaleEnabled(false)
            status.setStatusProperty(POLY_SETTINGS, params)
            clearAll()
            reapplyAll()
            return "Polygon scale disabled"
        end
        local player_height = chat.parseArguments(args)
        params:setPlayerHeight(player_height)
        if params:getHeightEnabled() and params:getPlayerHeight() ~= 0 then
            params:setScaleEnabled(true)
            status.setStatusProperty(POLY_SETTINGS, params)
            reapplyAll()
            return string.format("Adjusted player height to %s", params:getPlayerHeight())
        elseif params:getHeightEnabled() and params:getPlayerHeight() == 0 then
            return string.format("Can't adjust player height to %s", params:getPlayerHeight())
        else
            return string.format("Polygon height disabled. Can't adjust player height to %s", params:getPlayerHeight())
        end
    end))


end



