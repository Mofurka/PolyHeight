require("/struct/PolyHeightStruct.lua")

function init()
    cfg = PolyHeightStruct.newFromData(status.statusProperty("poly_settings"))
    local scale = (cfg:getPlayerHeight()/180)
    effect.setParentDirectives("?scalenearest="..scale)
end

