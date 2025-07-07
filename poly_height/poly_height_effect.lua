local SHIFT = 0.125
local inf, mmax, mmin = math.huge, math.max, math.min
local BOTTOM_STEP = 0.2
local blocksForUpdateCollision = {
    dirt = 1,
    rock12 = 2,
    rock14 = 2,
    rock15 = 2,
    rock17 = 2,
    rock19 = 2,
    rock20 = 2,
    grassy = 1,
    rustymetal = 1,
    sand = 1,
    sand2 = 1,
    sandstone01 = 2,
    sandstoneblock = 1,
    seawage = 1,
    shadowblock = 2,
    shadowwallblock = 1,
    shojiscreenpanel = 1,
    shroomblock = 1,
    silverblock = 1,
    silverscrew = 1,
    slime = 2,
    slopedhullpanel = 1,
    slopedinsetpanel = 1,
    slopedglasspanel = 1,
    slopedpolygon = 1,
    slopedrustypanel = 1,
    slopedscrappanel = 1,
    slush = 1,
    smoothmetal = 1,
    snow = 1,
    spidersilkblock = 1,
    stomachblock = 1,
    stonerubble = 2,
    stonetiles = 1,
    supermatter = 3,
    temple1 = 1,
    temple2 = 1,
    temple3 = 1,
    temple4 = 1,
    thatch = 1,
    throwingblock = 1,
    tombbrick = 1,
    tombbrick2 = 1,
    tombbrick3 = 1,
    tombbrick4 = 1,
    tombbrick5 = 1,
    treasurehoard = 1,
    vine = 1,
    wallpaper = 1,
    woodbridge = 1,
    wicker = 1,
    wickersupport = 1,
    woodenwindow1 = 1,
    woodenwindow2 = 1,
    woodpanelling = 1,
    wetdirt = 1,
    apexshipsupport = 1,
    asphalt = 1,
    aztec = 1,
    aztectech = 1,
    techhull1 = 1,
    bamboo = 1,
    bars = 3,
    baseboard = 1,
    biorock = 2,
    biorock2 = 2,
    blackblock = 1,
    blackglass = 1,
    cabinroofing = 1,
    cactiblock = 2,
    ash = 1,
    blaststone = 2,
    rooftiles = 1,
    rockbrick = 2,
    gravel = 1,
    castlewalls1 = 1,
    castlewalls2 = 1,
    logblock = 1,
    fullwood2 = 1,
    outpost = 1,
    outpostsupport = 1,
    outpostwall1 = 1,
    grassyrock = 1,
    packeddirt = 1,
    plantblock = 1,
    plate = 1,
    platinumblock = 1,
    purplecrystal = 1,
    rainbowwood = 1,
    rainbowwoodblock = 1,
    redtoyblock = 3,
    pressuriseddurasteel = 1,
    reedsmaterial = 1,
    rock01 = 2,
    rock02 = 2,
    rock03 = 2,
    rock04 = 2,
    deadcore = 2,
    pressurisedgirder = 1,
    cloudblock = 3
}

-- флаги и переменные состояния
local invertSign = false
local top, bottom = 0, 0     -- текущие параметры warp
local targetBottom = 0        -- к какому bottom мы стремимся
local lastBlockName = nil      -- предыдущий блок под ногами

-- исходные полигоны из baseParameters()
local baseStandingPoly, baseCrouchingPoly
-- локальная Y-координата низа стоячего хитбокса
local standingMinY

-- параметры, которые отдадим в mcontroller.controlParameters()
local params = {}

-- Функция warp: сдвигает вершины полигонов вверх/вниз
local function warp(poly)
    local highest, lowest = -inf, inf
    for i = 1, #poly do
        local y = poly[i][2]
        if y > highest then
            highest = y
        end
        if y < lowest then
            lowest = y
        end
    end
    local mid = (highest + lowest) * 0.5

    local out = {}
    for i = 1, #poly do
        local x, y = poly[i][1], poly[i][2]
        local shift = ((y > mid) and top or bottom) * SHIFT
        out[i] = { x, y + shift }
    end
    return out
end

-- Пересчёт standingPoly и crouchingPoly
local function recalcParams()
    params.standingPoly = warp(baseStandingPoly)
    params.crouchingPoly = warp(baseCrouchingPoly)
end

-- Простая функция знака
local function sign(x)
    return x > 0 and 1 or x < 0 and -1 or 0
end

function init()
    local cfg = status.statusProperty("poly_height") or {}
    invertSign = cfg.inverse == true
    top = tonumber(cfg.top) or top
    bottom = tonumber(cfg.bottom) or bottom
    targetBottom = bottom

    -- Берём неизменяемые полигоны из движка
    local bp = mcontroller.baseParameters()
    baseStandingPoly = bp.standingPoly
    baseCrouchingPoly = bp.crouchingPoly

    -- Один раз вычисляем нижнюю Y-координату boundBox
    standingMinY = mcontroller.boundBox()[2]

    recalcParams()
    script.setUpdateDelta(1)
end

function update()
    local pos = mcontroller.position()
    -- точка прямо под ногами в мире
    local underY = pos[2] + standingMinY - 0.5
    local currentBlock = world.material({ pos[1], underY }, "foreground")

    -- при смене блока корректируем целевой bottom
    if currentBlock ~= lastBlockName then
        if lastBlockName and blocksForUpdateCollision[lastBlockName] then
            local d = blocksForUpdateCollision[lastBlockName] * (invertSign and -1 or 1)
            targetBottom = targetBottom - d
        end
        if currentBlock and blocksForUpdateCollision[currentBlock] then
            local d = blocksForUpdateCollision[currentBlock] * (invertSign and -1 or 1)
            targetBottom = targetBottom + d
        end
        lastBlockName = currentBlock
    end

    -- плавно приближаем actual bottom к targetBottom
    if bottom ~= targetBottom then
        local diff = targetBottom - bottom
        local step = mmin(math.abs(diff), BOTTOM_STEP)
        bottom = bottom + sign(diff) * step
        recalcParams()
    end

    -- отдаём обновлённые полигоны движку
    mcontroller.controlParameters(params)
end
