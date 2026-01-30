require("/struct/PolyHeightStruct.lua")
require("/struct/PlayerSpeedStruct.lua")
require("/struct/MovementControllsStruct.lua")

require("/scripts/doubleTap.lua")
require("/scripts/messageutil.lua")
require("/player_utils/constants/player_utils_constants.lua")

local function isEmpty(s)
    return s == nil or s == ''
end

function init()

    isOsb = root.assetOrigin and root.assetOrigin("/opensb/coconut.png")
    if not isOsb then
        script.setUpdateDelta(0)
        sb.logError("OpenSB not found! https://github.com/OpenStarbound/OpenStarbound")
    end


    -- #region config
    polyParams = PolyHeightStruct.newFromData(status.statusProperty(POLY_SETTINGS))
    speedParams = PlayerSpeedStruct.newFromData(status.statusProperty(SPEED_SETTINGS))
    cmc = MovementControllsStruct.newFromData(status.statusProperty(CMC_SETTINGS))
    -- #endregion



    local function reapplyAll()
        status.clearPersistentEffects(POLY_HEIGHT)
        status.clearPersistentEffects(POLY_SCALE)
        status.clearPersistentEffects(PLAYER_SPEED)
        if polyParams:getHeightEnabled() then
            status.setPersistentEffects(POLY_HEIGHT, { POLY_HEIGHT })
        end
        if polyParams:getScaleEnabled() then
            status.setPersistentEffects(POLY_SCALE, { POLY_SCALE })
        end
        if speedParams:getWalkSpeed() ~= 0 and speedParams:getRunSpeed() ~= 0 then
            status.setPersistentEffects(PLAYER_SPEED, { PLAYER_SPEED })
        end
    end

    local function applySettings(name, settings)
        status.setStatusProperty(name, settings)
    end


    -- #region init first time run
    if speedParams:isFirstInit() ~= 12 then
        speedParams:setFirstInit(12)
        speedParams:setRunSpeed(10)
        speedParams:setWalkSpeed(5) -- Оптимальная скорость, видно что нога действительно словно наступает и двигает персонажа, а не скользит
        applySettings(SPEED_SETTINGS, speedParams:toJSON())
        reapplyAll()
    end
    -- #endregion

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
        applySettings(POLY_SETTINGS, polyParams)
        reapplyAll()
        return string.format("Adjusted polygon top by %s, bottom by %s", polyParams:getTop(), polyParams:getBottom())
    end))

    message.setHandler("/polyscale", localHandler(function(args)
        if isEmpty(args) then
            polyParams:setScaleEnabled(false)
            applySettings(POLY_SETTINGS, polyParams)
            reapplyAll()
            return "Polygon scale disabled"
        end
        local player_height = chat.parseArguments(args)
        polyParams:setPlayerHeight(player_height)
        if polyParams:getPlayerHeight() ~= 0 then
            polyParams:setScaleEnabled(true)
            applySettings(POLY_SETTINGS, polyParams)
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
            applySettings(SPEED_SETTINGS, speedParams)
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
        speedParams:setFirstInit(false)
        applySettings(SPEED_SETTINGS, speedParams:toJSON())
        status.clearPersistentEffects(PLAYER_SPEED)
        status.setPersistentEffects(PLAYER_SPEED, { PLAYER_SPEED })
        return string.format("Player speed set to walk: %s, run: %s", speedParams:getWalkSpeed(), speedParams:getRunSpeed())
    end))



    message.setHandler("/invertWalking", localHandler(function()
        if cmc:isEnabled() then
            cmc:setEnabled(false)
            applySettings(CMC_SETTINGS, cmc:toJSON())
        else
            cmc:setEnabled(true)
            applySettings(CMC_SETTINGS, cmc:toJSON())
        end
        return string.format("Custom Movement Controlls %s", cmc:isEnabled() and "enabled" or "disabled")
    end))



    message.setHandler("/footstepSound", localHandler(function(args)
        local bool = status.statusProperty(SOUND_CONTROLLER_EFFECT, false)
        status.setStatusProperty(SOUND_CONTROLLER_EFFECT, not bool)
        local soundEffect = not bool and "enabled" or "disabled"
        if bool then
            status.clearPersistentEffects(SOUND_CONTROLLER_EFFECT)
        else
            status.setPersistentEffects(SOUND_CONTROLLER_EFFECT, { SOUND_CONTROLLER_EFFECT })
        end
        return string.format("Footstep sound effect set to %s", soundEffect)
    end))

    self.controlCrouch = false
    self.doubleTap = DoubleTap:new({ "S" }, 0.25, function(key)
        if key == "S" then
            if self.controlCrouch then
                self.controlCrouch = false
            else
                self.controlCrouch = true
            end
        end
    end)



end

local function controlMove(a, d, w, s, run)
    local moveDir = (a and -1 or 0) + (d and 1 or 0)
    if moveDir ~= 0 then
        mcontroller.controlMove(moveDir, run)
    end

    if s then
        mcontroller.controlCrouch()
    end
end

function update(dt)
    self.doubleTap:update(dt)
    if cmc:isEnabled() then
        controlMove(input.key("A"), input.key("D"), input.key("W"), input.key("S") or self.controlCrouch, input.key("LShift") or input.key("RShift"))
    end
    if input.keyDown("F5") then
        chat.command("/hotreload")
    end

end

function uninit()

end

