require("/struct/PolyHeightStruct.lua")
require("/scripts/vec2.lua")

function init()
    cfg = PolyHeightStruct.newFromData(status.statusProperty("poly_settings"))
    local scale = (cfg:getPlayerHeight()/180)
    effect.setParentDirectives("?scalenearest="..scale)
end


--function update(dt)
--    local players = world.players()
--    for _, player in ipairs(players) do
--        if player ~= entity.id() then
--            local pos = world.entityPosition(player)
--            local aimPos = world.entityAimPosition(player)
--            world.debugPoint(aimPos, "yellow")
--            world.debugPoint(pos, "green")
--            world.debugLine(pos, aimPos, "yellow")
--        end
--    end
--end

