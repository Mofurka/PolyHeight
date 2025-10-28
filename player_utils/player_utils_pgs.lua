require("/struct/PolyHeightStruct.lua")
require("/struct/PlayerSpeedStruct.lua")

require("/scripts/messageutil.lua")

local function isEmpty(s)
    return s == nil or s == ''
end

function init()
    isOsb = root.assetOrigin and root.assetOrigin("/opensb/coconut.png")
    if not isOsb then
        script.setUpdateDelta(0)
        sb.logError("OpenSB not found! https://github.com/OpenStarbound/OpenStarbound")
    end

    -- #region constants

    local POLY_SETTINGS = "poly_settings"
    local POLY_SCALE = "poly_scale"
    local POLY_HEIGHT = "poly_height"

    local SPEED_SETTINGS = "player_speed_settings"
    local PLAYER_SPEED = "player_speed"

    -- #endregion

    -- #region config

    local polyParams = PolyHeightStruct.newFromData(status.statusProperty(POLY_SETTINGS))
    local speedParams = PlayerSpeedStruct.newFromData(status.statusProperty(SPEED_SETTINGS))

    -- #endregion

    local function reapplyAll()
        status.clearPersistentEffects(POLY_HEIGHT)
        status.clearPersistentEffects(POLY_SCALE)
        if polyParams:getHeightEnabled() then
            status.setPersistentEffects(POLY_HEIGHT, { POLY_HEIGHT })
            if polyParams:getScaleEnabled() then
                status.setPersistentEffects(POLY_SCALE, { POLY_SCALE })
            end
        end
    end

    message.setHandler("/polyheight", localHandler(function(args)
        if isEmpty(args) then
            polyParams:setHeightEnabled(false)
            reapplyAll()
            return "Polygon height disabled"
        end
        local bool, a, b = chat.parseArguments(args)

        polyParams:setHeightEnabled(true)
        polyParams:setTop(a)
        polyParams:setBottom(b)
        polyParams:setInverse(bool)
        status.setStatusProperty(POLY_SETTINGS, polyParams)
        reapplyAll()
        return string.format("Adjusted polygon top by %s, bottom by %s", polyParams:getTop(), polyParams:getBottom())
    end))

    message.setHandler("/polyscale", localHandler(function(args)
        if isEmpty(args) then
            polyParams:setScaleEnabled(false)
            status.setStatusProperty(POLY_SETTINGS, polyParams)
            reapplyAll()
            return "Polygon scale disabled"
        end
        local player_height = chat.parseArguments(args)
        polyParams:setPlayerHeight(player_height)
        if polyParams:getHeightEnabled() and polyParams:getPlayerHeight() ~= 0 then
            polyParams:setScaleEnabled(true)
            status.setStatusProperty(POLY_SETTINGS, polyParams)
            reapplyAll()
            return string.format("Adjusted player height to %s", polyParams:getPlayerHeight())
        elseif polyParams:getHeightEnabled() and polyParams:getPlayerHeight() == 0 then
            return string.format("Can't adjust player height to %s", polyParams:getPlayerHeight())
        else
            return string.format("Polygon height disabled. Can't adjust player height to %s\n Use \"/polyheight true\" to enable", polyParams:getPlayerHeight())
        end
    end))

    message.setHandler("/playerspeed", localHandler(function(args)
        if isEmpty(args) then
            status.setStatusProperty(SPEED_SETTINGS, speedParams)
            status.clearPersistentEffects(PLAYER_SPEED)
            return "Player speed settings reset to defaults"
        end
        local a, b = chat.parseArguments(args)
        if type(a) == "string" then 
        if a == "help" then
            return "Usage: /playerspeed <walk_speed> <run_speed>\n" ..
                    "Example: /playerspeed 1 2\n" ..
                    "Sets the player's walk speed to 1.0 and run speed to 2.0"
        end
        if a == "get" then
            return string.format("Current player speed settings: walk: %s, run: %s", speedParams:getWalkSpeed(), speedParams:getRunSpeed())
        end
        end


        speedParams:setWalkSpeed(a)
        speedParams:setRunSpeed(b)

        status.setStatusProperty(SPEED_SETTINGS, speedParams)
        status.clearPersistentEffects(PLAYER_SPEED)
        status.setPersistentEffects(PLAYER_SPEED, { PLAYER_SPEED })
        return string.format("Player speed set to walk: %s, run: %s", speedParams:getWalkSpeed(), speedParams:getRunSpeed())
    end))


end

function update(dt)
    if input.keyDown("F2") then
        imguiEnabled = not imguiEnabled
    end
    if imguiEnabled then
        imGuiUpdate(dt)
    end

end

function imGuiUpdate(dt)
    imgui.Begin("Test", true, imgui.constant.WindowFlags.ShowBorders)
    imgui.Separator()
    if imgui.BeginListBox("Nearby Players") then
        for i, v in pairs(world.players()) do
            if v ~= player.id() then
            local pos = world.entityPosition(v)
            imgui.Text(string.format("%s '%s' at [%s, %s]",
                    v, sb.stripEscapeCodes(world.entityName(v) or "Unnamed"),
                    math.floor(pos[1] + .5), math.floor(pos[2] + .5))
            )
        end
        end
        imgui.EndListBox()
    end
    imgui.End()
end

