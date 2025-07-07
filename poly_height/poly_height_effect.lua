local SHIFT = 0.125
local inf   = math.huge

local blocksForUpdateCollision = {
    dirt         = 1,
    grassy       = 1,
    woodbridge   = 1,
    ash          = 1,
    blaststone   = 2,
    rooftiles    = 1,
    rockbrick    = 1,
    gravel       = 1,
    castlewalls1 = 1,
    castlewalls2 = 1,
    logblock     = 1,
    fullwood2    = 1,
    grassyrock   = 2,
    cloudblock   = 3
}

local invertSign = false
local top, bottom = 0, 0
local lastBlockName


local baseStandingPoly, baseCrouchingPoly

local standingMinY

local params = {}

local function warp(poly)
    local highest, lowest = -inf, inf
    for i = 1, #poly do
        local y = poly[i][2]
        if y > highest then highest = y end
        if y < lowest  then lowest  = y end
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
    params.standingPoly  = warp(baseStandingPoly)
    params.crouchingPoly = warp(baseCrouchingPoly)
end

function init()
    local cfg = status.statusProperty("poly_height") or {}
    invertSign = cfg.inverse == true
    top        = tonumber(cfg.top)    or top
    bottom     = tonumber(cfg.bottom) or bottom

    local bp = mcontroller.baseParameters()
    baseStandingPoly  = bp.standingPoly
    baseCrouchingPoly = bp.crouchingPoly

    standingMinY = mcontroller.boundBox()[2]

    recalcParams()
    script.setUpdateDelta(1)
end

function update()
    local pos = mcontroller.position()
    local underY = pos[2] + standingMinY + bottom * SHIFT - 0.5
    local currentBlock = world.material({ pos[1], underY }, "foreground")

    if currentBlock ~= lastBlockName then
        if lastBlockName and blocksForUpdateCollision[lastBlockName] then
            local d = blocksForUpdateCollision[lastBlockName] * (invertSign and -1 or 1)
            bottom = bottom - d
        end
        if currentBlock and blocksForUpdateCollision[currentBlock] then
            local d = blocksForUpdateCollision[currentBlock] * (invertSign and -1 or 1)
            bottom = bottom + d
        end

        lastBlockName = currentBlock

        recalcParams()
    end

    mcontroller.controlParameters(params)
end
