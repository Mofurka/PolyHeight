require("/struct/PlayerSpeedStruct.lua")

local cfg
local params

function init()
    cfg = PlayerSpeedStruct.newFromData(status.statusProperty("player_speed_settings"))
    params = {
        walkSpeed = cfg:getWalkSpeed(),
        runSpeed = cfg:getRunSpeed()
    }

end

function update(dt)
    mcontroller.controlParameters(params)
    sb.setLogMap("Player Speed: ", "Walk: %s, Run: %s", params.walkSpeed, params.runSpeed)
end

function uninit()

end