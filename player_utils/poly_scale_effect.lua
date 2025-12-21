require("/struct/PolyHeightStruct.lua")
require("/scripts/vec2.lua")
require("/player_utils/constants/player_utils_constants.lua")

function init()
    cfg = PolyHeightStruct.newFromData(status.statusProperty(POLY_SETTINGS))
    local scale = (cfg:getPlayerHeight() / 180)
    effect.setParentDirectives("?scalenearest=" .. scale )
    -- .. ";?replace;68658a=765a8a;a49dae=ac98ae;d7cada=dac5d3;"
end

function update(dt)
    local players = world.players()
    for _, player in ipairs(players) do
        if player ~= entity.id() then
            local pos = world.entityPosition(player)
            local aimPos = world.entityAimPosition(player)
            world.debugPoint(aimPos, "yellow")
            world.debugPoint(pos, "green")
            world.debugLine(pos, aimPos, "yellow")
        end
    end
end

