local blockSoundMap = {
    ["/sfx/blocks/footstep_crystal.ogg"] = "/sfx/tech/mech_horn_toy.ogg",
    ["/sfx/blocks/footstep_dirt.ogg"] = "/sfx/tech/mech_horn_toy.ogg",
    ["/sfx/blocks/footstep_drydirt.ogg"] = "/sfx/tech/mech_horn_toy.ogg",
    ["/sfx/blocks/footstep_girder.ogg"] = "/sfx/tech/mech_horn_toy.ogg",
    ["/sfx/blocks/footstep_glass.ogg"] = "/sfx/tech/mech_horn_toy.ogg",
    ["/sfx/blocks/footstep_grass.ogg"] = "/sfx/tech/mech_horn_toy.ogg",
    ["/sfx/blocks/footstep_gravel.ogg"] = "/sfx/tech/mech_horn_toy.ogg",
    ["/sfx/blocks/footstep_ice.ogg"] = "/sfx/tech/mech_horn_toy.ogg",
    ["/sfx/blocks/footstep_lightmetal.ogg"] = "/sfx/tech/mech_horn_toy.ogg",
    ["/sfx/blocks/footstep_lightwood.ogg"] = "/sfx/tech/mech_horn_toy.ogg",
    ["/sfx/blocks/footstep_metallic.ogg"] = "/sfx/tech/mech_horn_toy.ogg",
    ["/sfx/blocks/footstep_mud.ogg"] = "/sfx/tech/mech_horn_toy.ogg",
    ["/sfx/blocks/footstep_rock.ogg"] = "/sfx/tech/mech_horn_toy.ogg",
    ["/sfx/blocks/footstep_rooftile.ogg"] = "/sfx/tech/mech_horn_toy.ogg",
    ["/sfx/blocks/footstep_sand.ogg"] = "/sfx/tech/mech_horn_toy.ogg",
    ["/sfx/blocks/footstep_sand2.ogg"] = "/sfx/tech/mech_horn_toy.ogg",
    ["/sfx/blocks/footstep_slush.ogg"] = "/sfx/tech/mech_horn_toy.ogg",
    ["/sfx/blocks/footstep_snow.ogg"] = "/sfx/tech/mech_horn_toy.ogg",
    ["/sfx/blocks/footstep_stone.ogg"] = "/sfx/tech/mech_horn_toy.ogg",
    ["/sfx/blocks/footstep_stone2.ogg"] = "/sfx/tech/mech_horn_toy.ogg",
    ["/sfx/blocks/footstep_stone3.ogg"] = "/sfx/tech/mech_horn_toy.ogg",
    ["/sfx/blocks/footstep_tallgrass.ogg"] = "/sfx/tech/mech_horn_toy.ogg",
    ["/sfx/blocks/footstep_treasure.ogg"] = "/sfx/tech/mech_horn_toy.ogg",
    ["/sfx/blocks/footstep_wetclay.ogg"] = "/sfx/tech/mech_horn_toy.ogg",
    ["/sfx/blocks/footstep_wood.ogg"] = "/sfx/tech/mech_horn_toy.ogg",
    ["/sfx/blocks/lava_burn.ogg"] = "/sfx/tech/mech_horn_toy.ogg",
    ["/sfx/blocks/sand_fall1.ogg"] = "/sfx/tech/mech_horn_toy.ogg",
    ["/sfx/blocks/sand_fall2.ogg"] = "/sfx/tech/mech_horn_toy.ogg",
    ["/sfx/blocks/sand_fall3.ogg"] = "/sfx/tech/mech_horn_toy.ogg",
    ["/sfx/blocks/sand_fall4.ogg"] = "/sfx/tech/mech_horn_toy.ogg",
    ["/sfx/blocks/sand_fall5.ogg"] = "/sfx/tech/mech_horn_toy.ogg",
    ["/sfx/blocks/sand_fall6.ogg"] = "/sfx/tech/mech_horn_toy.ogg",
    ["/sfx/blocks/sand_fall7.ogg"] = "/sfx/tech/mech_horn_toy.ogg",
    ["/sfx/blocks/sand_fall8.ogg"] = "/sfx/tech/mech_horn_toy.ogg",
    ["/sfx/blocks/sand_fall9.ogg"] = "/sfx/tech/mech_horn_toy.ogg",
    ["/sfx/blocks/water_getout.ogg"] = "/sfx/tech/mech_horn_toy.ogg",
    ["/sfx/blocks/water_puddlemod.ogg"] = "/sfx/tech/mech_horn_toy.ogg",
    ["/sfx/blocks/water_splash_normal.ogg"] = "/sfx/tech/mech_horn_toy.ogg",
    ["/sfx/blocks/water_splash_small.ogg"] = "/sfx/tech/mech_horn_toy.ogg",
    ["/sfx/blocks/water_swim.ogg"] = "/sfx/tech/mech_horn_toy.ogg",
    ["/sfx/blocks/footstep_ash.ogg"] = "/sfx/tech/mech_horn_toy.ogg",
    ["/sfx/blocks/footstep_bone.ogg"] = "/sfx/tech/mech_horn_toy.ogg",
    ["/sfx/blocks/footstep_brains.ogg"] = "/sfx/tech/mech_horn_toy.ogg",
    ["/sfx/blocks/footstep_composite.ogg"] ="/sfx/tech/mech_horn_toy.ogg",
    ["default"] = "/sfx/tech/mech_horn_toy.ogg"
}

require("/scripts/rect.lua")
require("/scripts/util.lua")
local inf = math.huge
local function findMinimumY(poly)
    local m = inf
    for _, v in ipairs(poly) do
        if v[2] < m then m = v[2] end
    end
    return m
end

function init()
    self.currentBlock = nil
    self.currentSound = nil
    self.underY = findMinimumY(mcontroller.baseParameters().standingPoly)
    self.soundTimer = 0
    self.soundInterval = 0.4
    self.soundPitch = 1.5
    self.soundVolume = 1.2
end

function update(dt)
    local pos = mcontroller.position()
    local isMoving = mcontroller.running() or mcontroller.walking()
    local onGround = mcontroller.onGround()

    if onGround then
        local materialPos = {pos[1], pos[2] + self.underY - 0.5}
        local material = world.material(materialPos, "foreground")
        sb.setLogMap("SoundController:position: ", sb.printJson(materialPos))
        world.debugPoint(materialPos, "blue")

        if material then
            sb.setLogMap("SoundController:material: ", material)
            local footstepSound = root.materialFootstepSound(material)
            local mappedSound = blockSoundMap[footstepSound] or blockSoundMap["default"]


            if mappedSound ~= nil then
                if self.currentSound ~= mappedSound then
                    self.currentSound = mappedSound
                    self.currentBlock = material
                    animator.setSoundPool("timefreeze_start", {mappedSound})
                    animator.setSoundPitch("timefreeze_start", self.soundPitch)
                    animator.setSoundVolume("timefreeze_start", self.soundVolume)
                    chat.addMessage("Changed sound for block: " .. material)
                    self.soundTimer = self.soundInterval
                end

                if isMoving then
                    self.soundTimer = self.soundTimer + dt
                    if self.soundTimer >= self.soundInterval then
                        animator.playSound("timefreeze_start", 0)
                        self.soundTimer = 0
                    end
                end
            else
                self.currentSound = nil
                self.currentBlock = nil
                self.soundTimer = 0
            end
        end
    end
end

function uninit()
end

function onExpire()
end
