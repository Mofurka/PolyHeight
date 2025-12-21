require("/struct/PlayerSpeedStruct.lua")
require("/player_utils/constants/player_utils_constants.lua")
local cfg
local params

function init()
    cfg = PlayerSpeedStruct.newFromData(status.statusProperty(SPEED_SETTINGS))
    params = {
        walkSpeed = cfg:getWalkSpeed(),
        runSpeed = cfg:getRunSpeed()
    }
    mcontroller.setAutoClearControls(false)
    mcontroller.controlParameters(params)
end

function update(dt)
    sb.setLogMap("Player Speed: ", "Walk: %s, Run: %s", params.walkSpeed, params.runSpeed)
end

function uninit()
    mcontroller.setAutoClearControls(true)
end