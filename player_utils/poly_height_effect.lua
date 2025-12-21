require("/struct/PolyHeightStruct.lua")
require("/player_utils/blocks.lua")
require("/player_utils/constants/player_utils_constants.lua")

local cfg

local SHIFT         = 0.125
local inf, mmin     = math.huge, math.min
local BOTTOM_STEP   = 0.2


local blocks = blocksForUpdateCollision


local top            = 0
local baseBottom     = 0
local blockBottom    = 0
local targetBlockBot = 0
local invertSign     = false

local firstInit      = true
local lastBlockName

-- кеш оригинальных полигонов
local baseStandingPoly, baseCrouchingPoly
-- текущие полигоны для контроллера
local params = {}
-- минимальная Y-точка после controlParameters
local standingMinY

local function sign(x) return x>0 and 1 or x<0 and -1 or 0 end


local function findMinimumY(poly)
    local m = inf
    for _, v in ipairs(poly) do
        if v[2] < m then m = v[2] end
    end
    return m
end

local function warp(poly)
    local scale = cfg:getScaleEnabled() and cfg:getPlayerHeight()/180 or 1


    local hi, lo = -inf, inf
    for _,v in ipairs(poly) do
        local y = v[2] * scale
        if y>hi then hi=y end
        if y<lo then lo=y end
    end
    local mid = (hi + lo)*0.5

    local out = {}
    for i,v in ipairs(poly) do
        local x = v[1]*scale
        local y = v[2]*scale

        local baseOff = ((y>mid and top or baseBottom) * SHIFT) * scale

        local blockOff = blockBottom * SHIFT
        out[i] = { x, y + baseOff + blockOff }
    end
    return out
end

local function recalcParams()
    params.standingPoly  = warp(baseStandingPoly)
    params.crouchingPoly = warp(baseCrouchingPoly)
    standingMinY = findMinimumY(params.standingPoly)
    mcontroller.controlParameters(params)
end

function init()
    cfg = PolyHeightStruct.newFromData(status.statusProperty(POLY_SETTINGS))
    invertSign  = cfg:getInverse()
    top         = cfg:getTop()
    baseBottom  = cfg:getBottom()


    blockBottom    = 0
    targetBlockBot = 0
    firstInit      = false


    local bp = mcontroller.baseParameters()
    baseStandingPoly  = bp.standingPoly
    baseCrouchingPoly = bp.crouchingPoly

    mcontroller.setAutoClearControls(false)
    recalcParams()
    script.setUpdateDelta(1)
end

function update(_)
    local pos    = mcontroller.position()
    local underY = pos[2] + standingMinY - 0.5
    local blk    = world.material({ pos[1], underY }, "foreground")
    local debugPos = { math.floor(pos[1]), math.floor(underY) }
    world.debugPoly({ debugPos , {debugPos[1] + 1, debugPos[2]}, {debugPos[1] + 1, debugPos[2] + 1}, { debugPos[1], debugPos[2] + 1} }, "yellow")
    if blk ~= lastBlockName then
        if lastBlockName and blocks[lastBlockName] then
            local d = blocks[lastBlockName] * (invertSign and -1 or 1)
            targetBlockBot = targetBlockBot - d
        end
        if blk and blocks[blk] then
            local d = blocks[blk] * (invertSign and -1 or 1)
            targetBlockBot = targetBlockBot + d
        end
        lastBlockName = blk
    end

    if blockBottom ~= targetBlockBot then
        local diff = targetBlockBot - blockBottom
        local step = mmin(math.abs(diff), BOTTOM_STEP)
        blockBottom = blockBottom + sign(diff)*step
        recalcParams()
    end
end

function uninit()
    mcontroller.setAutoClearControls(true)
end
