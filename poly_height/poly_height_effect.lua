require ("/struct/PolyHeightStruct.lua")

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
    grassyrock = 2,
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
    cheapwallpaper = 1,
    clay = 1,
    cobblestone = 2,
    cobblestonebrick = 1,
    coconutblock = 1,
    composite01 = 1,
    copperblock = 2,
    copperroofing = 1,
    corruptdirt = 1,
    crosshatch = 1,
    crystallblock = 2,
    darksmoothstone = 1,
    darkwood = 1,
    dermisblock = 2,
    direstone = 2,
    drydirt = 1,
    drysand = 1,
    fadedblocks = 1,
    frozendirt = 2,
    frozenwater = 2,
    fullwood1 = 1,
    geodeblock = 1,
    geodestone = 1,
    glass = 1,
    goldblock = 1,
    hazard = 1,
    heavyironbars = 2,
    homewalls1 = 1,
    ice = 2,
    iceblock = 1,
    ironblock = 1,
    jellyblock = 1,
    junk = 1,
    junktech = 1,
    lightmetal = 1,
    limestone = 2,
    ornatewall = 1,
    ornatetiles = 1,
    ornateroofing = 3,
    obsidian = 2,
    neonblock = 1,
    mud = 1,
    mossypackeddirt = 1,
    moonstone = 1,
    moonrock = 2,
    moondust = 1,
    mirror = 1,
    meteoriterock = 1,
    metallic = 1,
    mediummetal = 1,
    magmarock = 2,
    cloudblock = 1
}

local SHIFT = 0.125
local inf, mmax, mmin = math.huge, math.max, math.min
local BOTTOM_STEP = 0.2

local invertSign = false
local top, bottom, targetBottom = 0, 0, 0
local lastBlockName
local firstInit = true

local baseStandingPoly, baseCrouchingPoly
local standingMinY
local params = {}

local function sign(x)
    return x > 0 and 1 or x < 0 and -1 or 0
end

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

local function recalcParams()
    params.standingPoly = warp(baseStandingPoly)
    params.crouchingPoly = warp(baseCrouchingPoly)
    standingMinY = mcontroller.boundBox()[2]
end

function init()
    local cfg = status.statusProperty("poly_height") or {}

    invertSign = cfg.inverse == true
    top = tonumber(cfg.top) or top

    local cfgBottom = tonumber(cfg.bottom) or bottom
    if firstInit then
        bottom = 0
        targetBottom = cfgBottom
        firstInit = false
    else
        bottom = cfgBottom
        targetBottom = cfgBottom
    end

    local bp = mcontroller.baseParameters()
    baseStandingPoly = bp.standingPoly
    baseCrouchingPoly = bp.crouchingPoly

    recalcParams()
    script.setUpdateDelta(1)

end

function update()
    local pos = mcontroller.position()
    local underY = pos[2] + standingMinY - 0.5
    local currentBlock = world.material({ pos[1], underY }, "foreground")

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

    if bottom ~= targetBottom then
        local diff = targetBottom - bottom
        local step = mmin(math.abs(diff), BOTTOM_STEP)
        bottom = bottom + sign(diff) * step
        recalcParams()
    end

    mcontroller.controlParameters(params)
end
