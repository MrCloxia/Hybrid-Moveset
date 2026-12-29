-- name:\\#ffdd00\\Hybrid \\#ffa600\\Moveset
-- incompatible: moveset
-- description: \\#ffdd00\\Hybrid \\#ffa600\\Moveset\n\\#ffffff\\created by: \\#46ff40\\MrCloxia\\#ffffff\\ and \\#ff91ca\\Sibottle\n\n\\#ffffff\\A moveset that mixes the best moves from various Super Mario games while also adding its own flairs!\n\nScript built on \\#ff5400\\MrCho\\#00ff00\\quin7\\#ffffff\\'s Moveset 64 Land

local allocate_mario_action, atan2s, sins, coss, mario_set_forward_vel, set_mario_action, play_mario_sound, play_sound, set_mario_animation, set_anim_to_frame,
check_fall_damage_or_get_stuck, common_air_action_step, perform_air_step, mario_drop_held_object =
    allocate_mario_action, atan2s, sins, coss, mario_set_forward_vel, set_mario_action, play_mario_sound, play_sound, set_mario_animation, set_anim_to_frame,
    check_fall_damage_or_get_stuck, common_air_action_step, perform_air_step, mario_drop_held_object

--[CUSTOM ACTIONS]

ACT_FAKE_FREEFALL = allocate_mario_action(ACT_GROUP_AIRBORNE | ACT_FLAG_AIR | ACT_FLAG_ALLOW_VERTICAL_WIND_ACTION)
ACT_REWORK_AIR_HIT_WALL = allocate_mario_action(ACT_GROUP_AIRBORNE | ACT_FLAG_AIR)
ACT_WALL_SLIDE = allocate_mario_action(ACT_GROUP_AIRBORNE | ACT_FLAG_AIR | ACT_FLAG_ALLOW_VERTICAL_WIND_ACTION)

ACT_STAR_SPIN = allocate_mario_action(ACT_GROUP_AIRBORNE | ACT_FLAG_AIR | ACT_FLAG_ALLOW_VERTICAL_WIND_ACTION | ACT_FLAG_ATTACKING)
ACT_STAR_SPIN_END = allocate_mario_action(ACT_GROUP_AIRBORNE | ACT_FLAG_AIR | ACT_FLAG_ALLOW_VERTICAL_WIND_ACTION)
ACT_AIR_DASH = allocate_mario_action(ACT_GROUP_AIRBORNE | ACT_FLAG_AIR | ACT_FLAG_ALLOW_VERTICAL_WIND_ACTION | ACT_FLAG_ATTACKING)
ACT_FLYING_AIR_DASH = allocate_mario_action(ACT_GROUP_AIRBORNE | ACT_FLAG_AIR | ACT_FLAG_ALLOW_VERTICAL_WIND_ACTION | ACT_FLAG_FLYING)
ACT_WHIRLWIND_GROUND = allocate_mario_action(ACT_GROUP_MOVING | ACT_FLAG_PAUSE_EXIT)
ACT_WHIRLWIND_AIR = allocate_mario_action(ACT_GROUP_AIRBORNE | ACT_FLAG_AIR | ACT_FLAG_ALLOW_VERTICAL_WIND_ACTION)
ACT_ROLL = allocate_mario_action(ACT_GROUP_MOVING | ACT_FLAG_PAUSE_EXIT)
ACT_ROLL_AIR = allocate_mario_action(ACT_GROUP_AIRBORNE | ACT_FLAG_AIR)
ACT_DRILL_DOWN = allocate_mario_action(ACT_GROUP_AIRBORNE | ACT_FLAG_AIR | ACT_FLAG_ALLOW_VERTICAL_WIND_ACTION | ACT_FLAG_ATTACKING)
ACT_DRILL_DOWN_LAND = allocate_mario_action(ACT_GROUP_STATIONARY | ACT_FLAG_ATTACKING | ACT_FLAG_PAUSE_EXIT)

ACT_SPECIAL_GROUND_POUND = allocate_mario_action(ACT_GROUP_AIRBORNE | ACT_FLAG_AIR | ACT_FLAG_ATTACKING)
ACT_SPECIAL_GROUND_POUND_LAND = allocate_mario_action(ACT_FLAG_ALLOW_VERTICAL_WIND_ACTION | ACT_FLAG_ATTACKING | ACT_FLAG_PAUSE_EXIT)

ACT_STAR_SWIM = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_SWIMMING)
ACT_DOLPHIN_DIVE = allocate_mario_action(ACT_GROUP_AIRBORNE | ACT_FLAG_AIR | ACT_FLAG_ALLOW_VERTICAL_WIND_ACTION | ACT_FLAG_ATTACKING)
ACT_WATER_GROUND_POUND = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_SWIMMING | ACT_FLAG_ATTACKING)
ACT_WATER_GROUND_POUND_LAND = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_SWIMMING | ACT_FLAG_ATTACKING)
ACT_WATER_POUND_JUMP = allocate_mario_action(ACT_GROUP_SUBMERGED | ACT_FLAG_SWIMMING)

ACT_LEDGE_JUMP = allocate_mario_action(ACT_GROUP_AIRBORNE | ACT_FLAG_AIR | ACT_FLAG_ALLOW_VERTICAL_WIND_ACTION)
ACT_GRABBED_JUMP = allocate_mario_action(ACT_GROUP_AIRBORNE | ACT_FLAG_AIR | ACT_FLAG_ALLOW_VERTICAL_WIND_ACTION)
ACT_UP_THROW = allocate_mario_action(ACT_GROUP_STATIONARY | ACT_FLAG_PAUSE_EXIT)
ACT_AIR_UP_THROW = allocate_mario_action(ACT_GROUP_AIRBORNE | ACT_FLAG_AIR | ACT_FLAG_ALLOW_VERTICAL_WIND_ACTION)
ACT_HOLD_CROUCH = allocate_mario_action(ACT_GROUP_STATIONARY | ACT_FLAG_PAUSE_EXIT)
ACT_HOLD_DOUBLE_JUMP = allocate_mario_action(ACT_GROUP_AIRBORNE | ACT_FLAG_AIR | ACT_FLAG_ALLOW_VERTICAL_WIND_ACTION)
ACT_HOLD_TRIPLE_JUMP = allocate_mario_action(ACT_GROUP_AIRBORNE | ACT_FLAG_AIR | ACT_FLAG_ALLOW_VERTICAL_WIND_ACTION)

ACT_EMOTE_SIT = allocate_mario_action(ACT_GROUP_STATIONARY | ACT_FLAG_IDLE)

--gLevelValues.entryLevel = LEVEL_SL--LEVEL START DEBUG [0D]

local starTimer = 14
local MAX_OXYGEN = 0x900
local FREEZE_LIMIT = 400
local PALETTE_PARTS = {PANTS, SHIRT, GLOVES, SHOES, HAIR, SKIN, CAP, EMBLEM}

local stream = {
    freeze = audio_stream_load("freeze.ogg")
}

audio_stream_play(stream.freeze, true, 0)
stream.freeze.looping = true
stream.freeze.channel = 2

local SPINACTIONS = {
    [ACT_JUMP] = true,
    [ACT_DOUBLE_JUMP] = true,
    [ACT_TRIPLE_JUMP] = true,
    [ACT_SPECIAL_TRIPLE_JUMP] = true,
    [ACT_LONG_JUMP] = true,
    [ACT_JUMP_KICK] = true,
    [ACT_SIDE_FLIP] = true,
    [ACT_DIVE] = true,
    [ACT_FORWARD_ROLLOUT] = true,
    [ACT_BACKWARD_ROLLOUT] = true,
    [ACT_WALL_KICK_AIR] = true,
    [ACT_BACKFLIP] = true,
    [ACT_FREEFALL] = true,
    [ACT_FLYING] = true,
    [ACT_WATER_JUMP] = true,
    [ACT_AIR_DASH] = true,
    [ACT_FLYING_AIR_DASH] = true,
    [ACT_BUTT_SLIDE_AIR] = true,
    [ACT_TOP_OF_POLE_JUMP] = true,
    [ACT_GRABBED_JUMP] = true,
    [ACT_LEDGE_JUMP] = true
}

local AIRDASHACTIONS = {
    [ACT_JUMP] = true,
    [ACT_DOUBLE_JUMP] = true,
    [ACT_TRIPLE_JUMP] = true,
    [ACT_LONG_JUMP] = true,
    [ACT_DIVE] = true,
    [ACT_FREEFALL] = true,
    [ACT_WALL_KICK_AIR] = true,
    [ACT_STAR_SPIN] = true,
    [ACT_STAR_SPIN_END] = true
}

local SHINESPINACTIONS = {
    [ACT_IDLE] = true,
    [ACT_WALKING] = true,
    [ACT_BRAKING] = true,
    [ACT_BRAKING_STOP] = true,
    [ACT_TURNING_AROUND] = true,
    [ACT_DECELERATING] = true,
    [ACT_PANTING] = true,
    [ACT_FREEFALL] = true,
    [ACT_BACKFLIP] = true,
    [ACT_JUMP] = true,
    [ACT_DOUBLE_JUMP] = true,
    [ACT_TRIPLE_JUMP] = true,
    [ACT_SPECIAL_TRIPLE_JUMP] = true,
    [ACT_LONG_JUMP] = true,
    [ACT_WALL_KICK_AIR] = true,
    [ACT_SIDE_FLIP] = true,
    [ACT_TOP_OF_POLE_JUMP] = true,
    [ACT_STAR_SPIN_END] = true
}

local WATERACTIONS = {
    [ACT_WATER_IDLE] = true,
    [ACT_WATER_PUNCH] = true,
    [ACT_WATER_PLUNGE] = true,
    [ACT_BREASTSTROKE] = true,
    [ACT_WATER_ACTION_END] = true,
    [ACT_SWIMMING_END] = true,
    [ACT_FLUTTER_KICK] = true,
    [ACT_STAR_SWIM] = true
}

local GROUNDACTIONS = {
    [ACT_IDLE] = true,
    [ACT_WALKING] = true,
    [ACT_PANTING] = true,
    [ACT_COUGHING] = true,
    [ACT_JUMP_LAND] = true,
    [ACT_DOUBLE_JUMP_LAND] = true,
    [ACT_TRIPLE_JUMP_LAND] = true,
    [ACT_BACKFLIP_LAND] = true,
    [ACT_SIDE_FLIP_LAND] = true,
    [ACT_FREEFALL_LAND] = true,
    [ACT_QUICKSAND_JUMP_LAND] = true,
    [ACT_TURNING_AROUND] = true,
    [ACT_FINISH_TURNING_AROUND] = true
}

local ALLOWPOUND = {
    [ACT_LONG_JUMP] = true,
    [ACT_TOP_OF_POLE_JUMP] = true,
    [ACT_GRABBED_JUMP] = true,
    [ACT_SHOT_FROM_CANNON] = true,
    [ACT_STAR_SPIN] = true,
    [ACT_STAR_SPIN_END] = true,
    [ACT_AIR_DASH] = true,
    [ACT_FLYING_AIR_DASH] = true,
    [ACT_LEDGE_JUMP] = true
}

local HOLDACTIONS = {
    [ACT_HOLD_IDLE] = true,
    [ACT_HOLD_PANTING_UNUSED] = true,
    [ACT_HOLD_WALKING] = true,
    [ACT_HOLD_DECELERATING] = true,
    [ACT_HOLD_JUMP] = true,
    [ACT_HOLD_JUMP_LAND] = true,
    [ACT_HOLD_JUMP_LAND_STOP] = true,
    [ACT_HOLD_FREEFALL] = true,
    [ACT_HOLD_FREEFALL_LAND] = true,
    [ACT_HOLD_FREEFALL_LAND_STOP] = true,
    [ACT_HOLD_BEGIN_SLIDING] = true,
    [ACT_HOLD_BUTT_SLIDE] = true,
    [ACT_HOLD_BUTT_SLIDE_STOP] = true,
    [ACT_HOLD_BUTT_SLIDE_AIR] = true,
    [ACT_HOLD_STOMACH_SLIDE] = true,
    [ACT_HOLD_QUICKSAND_JUMP_LAND] = true,
    [ACT_HOLD_WATER_JUMP] = true
}

local ROTATIONACTIONS = {
    [ACT_FIRST_PERSON] = true,
    [ACT_WALKING] = true,
    [ACT_BUTT_SLIDE] = true,
    [ACT_WALL_SLIDE] = true,
    [ACT_FLUTTER_KICK] = true,
    [ACT_STAR_SWIM] = true,
    [ACT_WATER_GROUND_POUND] = true,
    [ACT_EMOTE_SIT] = true
}

local GOALACTIONS = {
    [ACT_INTRO_CUTSCENE] = true,
    [ACT_STAR_DANCE_WATER] = true,
    [ACT_STAR_DANCE_EXIT] = true,
    [ACT_STAR_DANCE_NO_EXIT] = true,
    [ACT_JUMBO_STAR_CUTSCENE] = true,
    [ACT_END_PEACH_CUTSCENE] = true,
    [ACT_CREDITS_CUTSCENE] = true,
    [ACT_END_WAVING_CUTSCENE] = true
}

local convert_actions = {
    [ACT_AIR_HIT_WALL] = ACT_REWORK_AIR_HIT_WALL,
    [ACT_WATER_JUMP] = ACT_JUMP,
    [ACT_HOLD_WATER_JUMP] = ACT_HOLD_JUMP,
    [ACT_SOFT_BONK] = ACT_FREEFALL
}

local gMarioStateExtras = {}

for i = 0, (MAX_PLAYERS - 1) do
    gMarioStateExtras[i] = {}
    local m = gMarioStates[i]
    local e = gMarioStateExtras[i]
    s = gPlayerSyncTable[i]

    s.usingHybird = mod_storage_load_bool("usingHybird", true)
    s.allowfaDa = mod_storage_load_bool("allowfaDa", false)
    s.allowOxygen = mod_storage_load_bool("allowOxygen", true)
    s.allowFIndi = mod_storage_load_bool("allowFIndi", true)
    s.allowSTJ = mod_storage_load_bool("allowSTJ", false)
    s.swapWaterSet = mod_storage_load_bool("swapWaterSet", false)
    s.allowAiDa = mod_storage_load_bool("allowAiDa", true)
    s.dashPresses = mod_storage_load_number("dashPresses", 1)
    s.allowWhirl = mod_storage_load_bool("allowWhirl", true)
    s.whirlStrength = mod_storage_load_number("whirlStrength", 13)

    e.hObj = false
    e.curObj = nil
    e.hObjJumps = 0
    e.hObjTimer = 0

    e.lastPos = {}
    if m and m.pos then
        e.lastPos.x = m.pos.x
        e.lastPos.y = m.pos.y
        e.lastPos.z = m.pos.z
    else
        e.lastPos.x = 0
        e.lastPos.y = 0
        e.lastPos.z = 0
    end

    e.fakeSavedAction = 0
    e.fakeSavedPrevAction = 0
    e.fakeSavedActionTimer = 0
    e.fakeWroteAction = 0
    e.fakeSaved = false

    e.stored_wall_speed = 0
    e.stored_velocity = 0
    e.lastTerrain = nil

    e.fromSTJ = false
    e.touchGround = 0
    e.SRollTimer = 0
    e.SRollJump = 0
    e.poundTimer = 0
    
    e.starTimer = 0
    e.spinSpeed = 0
    e.spinBufferTimer = 0
    e.spinCooldown = 0
    e.spinAngle = 0
    e.didSpin = false

    e.hangSpeed = 0

    e.dashPress = 0
    e.didAirDash = false

    e.twirlTimer = 0
    e.twirlSpeed = 0
    e.twirlWalls = 2
    e.twirlSFX = 0
    e.twirlYaw = 0
    e.twirlCon = 0
    e.fromWall = false

    e.voiceCooldown = 0

    e.slideBounce = false
    e.slBoCooldown = 0

    e.angleVel = 0

    e.didGPCancel = false
    e.GPcontinue = false
    e.driWater = false
    e.WGPTimer = 0
    e.velSpeed = 0

    e.grabEscape = 0
    e.nexAnim = 1
    e.animTimer = 0
    e.grabStruggle = false
    e.lastAnaDir = 0
    e.modelPos = 0

    e.didRoLoTrick = false
    e.ssCooldown = 0
    e.ssWaterSpeed = 0
    e.isWaterSliding = false

    e.lastHealth = 0x800
    e.oxygenAmount = MAX_OXYGEN
    e.lastOxygen = MAX_OXYGEN
    e.oxygenCooldown = 0
    e.oxygenHeal = 0
    e.oxygenGiven = 0x20
    e.wasinToxic = false
    e.oxyDrainHealth = false
    e.freezeTimer = 0
    e.freezeCooldown = 0
    e.freezeDrain = false
    e.freezeTint = 0
    e.flashTint = 0

    e.prevShadeR = 100
    e.prevShadeG = 100
    e.prevShadeB = 100

    e.lastLives = m.numLives

    e.syncedHeadAngle = {}
    e.syncedHeadAngle.x = 0
    e.syncedHeadAngle.y = 0
    e.syncedHeadAngle.z = 0
    e.isLaying = false
    e.isCoughing = false
    s.coughTimer = 0
    s.painFelt = 0
    e.coughMoments = {
    [225] = true,
    [235] = true,
    [250] = true,
    [258] = true,
    [271] = true,
    [280] = true
    }
end

local hybird_cmd = function(_, value)
    gPlayerSyncTable[0].usingHybird = value
    mod_storage_save_bool("usingHybird", value)
end

local allowFall_cmd = function(_, value) 
    gPlayerSyncTable[0].allowfaDa = value
    mod_storage_save_bool("allowfaDa", value)
end

local allowOxygen_cmd = function (ind, value)
    gPlayerSyncTable[0].allowOxygen = value
    mod_storage_save_bool("allowOxygen", value) 
end

local allowFIndi_cmd = function (ind, value)
    gPlayerSyncTable[0].allowFIndi = value
    mod_storage_save_bool("allowFIndi", value)
end

local allowSTJ_cmd = function(ind, value)
    gPlayerSyncTable[0].allowSTJ = value
    mod_storage_save_bool("allowSTJ", value)
end

local swapWabind_cmd = function(_, value)
    gPlayerSyncTable[0].swapWaterSet = value
    mod_storage_save_bool("swapWaterSet", value)
end

local allowAirDash_cmd = function (ind, value)
    gPlayerSyncTable[0].allowAiDa = value
    mod_storage_save_bool("allowAiDa", value)
end

local aida_Presses_cmd = function (ind, value)
    gPlayerSyncTable[0].dashPresses = value
    mod_storage_save_number("dashPresses", value)
end

local allowWhirl_cmd = function (ind, value)
    gPlayerSyncTable[0].allowWhirl = value
    mod_storage_save_bool("allowWhirl", value)
end

local whirl_Strength_cmd = function (ind, value)
    gPlayerSyncTable[0].whirlStrength = value
    mod_storage_save_number("whirlStrength", value)
end

local function random_float(min, max)
    return min + math.random() * (max - min)
end

local function limit_angle(a)
    return (a + 0x8000) % 0x10000 - 0x8000
end

local function approach_yaw(current, target, maxTurn)
    local diff = (target - current) % 65536
    if diff > 32768 then
        diff = diff - 65536
    end

    if diff > maxTurn then
        diff = maxTurn
    elseif diff < -maxTurn then
        diff = -maxTurn
    end

    return (current + diff) % 65536
end

function no_fall_damage(m)
    local s = gPlayerSyncTable[m.playerIndex]
    if not m or m.playerIndex == nil then 
        return 
    end
    if not s.usingHybird or s.allowfaDa then 
        return 
    end
    m.peakHeight = m.pos.y
end

local function custom_slope_physics(m, slopeAccel, slopeLoss)--[1F] CUSTOM SLOPE PHYSICS
    if m.floor == nil then
        return
    end

    local floorSurface = mario_get_floor_class(m)
    local intendedDYaw = m.intendedYaw - m.slideYaw
    local forward = coss(intendedDYaw)
    local slopeAngle = atan2s(m.floor.normal.z, m.floor.normal.x)
    local slopeSteep = math.sqrt(m.floor.normal.x * m.floor.normal.x + m.floor.normal.z * m.floor.normal.z)
    local accel, loss, baseLoss

    if (forward < 0 and m.forwardVel >= 0) then
        forward = forward * (0.5 + 0.5 * m.forwardVel / 100)
    end

    local mainSpeed = m.intendedMag / 32 * forward * 0.02

    if floorSurface == SURFACE_CLASS_VERY_SLIPPERY then
        accel = 10
        baseLoss = mainSpeed + 0.98
    elseif floorSurface == SURFACE_CLASS_SLIPPERY then
        accel = 8
        baseLoss = mainSpeed + 0.96
    elseif floorSurface == SURFACE_CLASS_NOT_SLIPPERY then
        accel = 5
        baseLoss = mainSpeed + 0.92
    else
        accel = 7
        baseLoss = mainSpeed + 0.92
    end

    local slopeInfluence = math.max(0, math.min((slopeSteep - 0.05) / (0.25 - 0.05), 1))

    accel = accel * slopeInfluence
    loss = ((mainSpeed + baseLoss) - 1) * slopeInfluence

    m.slideVelX = m.slideVelX + (accel * slopeSteep * sins(slopeAngle)) * slopeAccel
    m.slideVelZ = m.slideVelZ + (accel * slopeSteep * coss(slopeAngle)) * slopeAccel

    m.slideVelX = m.slideVelX * (loss * slopeLoss + 1)
    m.slideVelZ = m.slideVelZ * (loss * slopeLoss + 1)

    m.slideYaw = atan2s(m.slideVelZ, m.slideVelX)

    local facingDYaw = (m.faceAngle.y - m.slideYaw + 0x8000) % 0x10000 - 0x8000
    local newFacingDYaw = facingDYaw

    if newFacingDYaw > 0 and newFacingDYaw <= 0x4000 then
        newFacingDYaw = math.max(0, newFacingDYaw - 0x200)
    elseif newFacingDYaw < 0 and newFacingDYaw > -0x4000 then
        newFacingDYaw = math.min(0, newFacingDYaw + 0x200)
    elseif newFacingDYaw > 0x4000 and newFacingDYaw < 0x8000 then
        newFacingDYaw = math.min(0x8000, newFacingDYaw + 0x200)
    elseif newFacingDYaw < -0x4000 and newFacingDYaw > -0x8000 then
        newFacingDYaw = math.max(-0x8000, newFacingDYaw - 0x200)
    end

    m.faceAngle.y = m.slideYaw + newFacingDYaw
    
    m.vel.x = m.slideVelX
    m.vel.z = m.slideVelZ

    mario_update_moving_sand(m)
    mario_update_windy_ground(m)

    m.forwardVel = math.sqrt(m.slideVelX * m.slideVelX + m.slideVelZ * m.slideVelZ)

    if newFacingDYaw < -0x4000 or newFacingDYaw > 0x4000 then
        m.forwardVel = -m.forwardVel
    end
end

local function detect_slope_cooldown(m, OspecificTypes, ObeginSlide, typeVal, cooldownVal)--[2F] DETECT SLOPE COOLDOWN
    local upHill = math.abs((m.floorAngle - m.slideYaw + 0x8000) % 0x10000 - 0x8000) > 0x4000
    local flatSurface = math.abs(m.floorAngle) < 0x1000
    local slopeTypes = (m.floor.type == SURFACE_CLASS_VERY_SLIPPERY or m.area.terrainType == TERRAIN_SLIDE)
    local startSlide = should_begin_sliding(m) ~= 0

    if OspecificTypes == nil then
        OspecificTypes = false
    end

    if ObeginSlide == nil then
        ObeginSlide = true
    end

    if upHill and not flatSurface and ((OspecificTypes and slopeTypes) or (ObeginSlide and startSlide)) then
        typeVal = cooldownVal
    end

    return typeVal
end

local function update_mario_control_speed(m, maxSpeed, removeSpeed, allowTurn, turnSpeed, maxReverseSpeed, allowReverseTurn, slopeAccel, slopeLoss)--[3F] UPDATE MARIO CONTROL SPEED
    local inWind = check_horizontal_wind(m) ~= 0

    --DEFAULT VALUES
    if maxSpeed == nil then
        maxSpeed = 32
    end
    if removeSpeed == nil then
        removeSpeed = 1
    end
    if allowTurn == nil then
        allowTurn = false
    end
    if turnSpeed == nil then
        turnSpeed = 1024
    end
    if maxReverseSpeed == nil then
        maxReverseSpeed = 0
    end
    if allowReverseTurn == nil then
        allowReverseTurn = true
    end
    if slopeAccel == nil then
        slopeAccel = 0
    end
    if slopeLoss == nil then
        slopeLoss = 0
    end

    if (m.input & INPUT_NONZERO_ANALOG) ~= 0 then
        local intDYaw = m.intendedYaw - m.faceAngle.y;
        local intMag = m.intendedMag / 32

        m.forwardVel = m.forwardVel + coss(intDYaw) * intMag
        if allowTurn then
            m.faceAngle.y = m.faceAngle.y + sins(intDYaw) * intMag * turnSpeed
        end

        if m.forwardVel < maxReverseSpeed then
            if allowReverseTurn then
                m.faceAngle.y = m.faceAngle.y + 0x8000;
                m.forwardVel = m.forwardVel * -1.0
            else
                m.forwardVel = maxReverseSpeed
            end
        end

        if inWind then
            return check_horizontal_wind(m)
        end

        if m.forwardVel > maxSpeed then
            m.forwardVel = m.forwardVel - removeSpeed
        end
    end

    m.slideVelX = m.forwardVel * sins(m.faceAngle.y)
    m.slideVelZ = m.forwardVel * coss(m.faceAngle.y)

    if (m.floorHeight == m.pos.y) then
        custom_slope_physics(m, slopeAccel, slopeLoss)
    else
        m.vel.x = m.slideVelX
        m.vel.z = m.slideVelZ
    end
end

local function custom_ledge_check(m, height, action, actionArg, forceTurn, settoFloor)--[4F] CUSTOM LEDGE CHECK
    if height == nil then
        height = 200
    end
    if action == nil then
        action = ACT_LEDGE_GRAB
    end
    if actionArg == nil then
        actionArg = 0
    end
    if forceTurn == nil then
        forceTurn = false
    end
    if settoFloor == nil then
        settoFloor = true
    end

    if m.wall then
        local wallTipX = m.pos.x - m.wall.normal.x * 60
        local wallTipZ = m.pos.z - m.wall.normal.z * 60
        local floorHeight = find_floor(wallTipX, m.pos.y + m.marioObj.hitboxHeight, wallTipZ)

        if floorHeight ~= nil and floorHeight - m.pos.y >= height then
            if forceTurn then
                m.faceAngle.y = limit_angle(atan2s(m.wall.normal.z, m.wall.normal.x) + 0x8000)
            end

            if settoFloor then
                m.pos.x = wallTipX
                m.pos.y = floorHeight
                m.pos.z = wallTipZ
                m.floorHeight = floorHeight
            end
            set_mario_action(m, action, actionArg)
            return true
        end
    end
end

local function check_fallHeight(m, stuckAct, stuckArg, action, actionArg)--[5F] CHECK FALL HEIGHT
    local s = gPlayerSyncTable[m.playerIndex]

    if stuckAct == nil then
        stuckAct = ACT_FEET_STUCK_IN_GROUND
    end
    if stuckArg == nil then
        stuckArg = 0
    end
    if action == nil then
        action = ACT_FREEFALL_LAND
    end
    if actionArg == nil then
        actionArg = 0
    end

    if s.allowfaDa then
        if should_get_stuck_in_ground(m) ~= 0 then
            m.flags = m.flags & ~MARIO_MARIO_SOUND_PLAYED
            play_mario_sound(m, 0, CHAR_SOUND_OOOF2)
            set_mario_particle_flags(m, PARTICLE_MIST_CIRCLE, 0)
            return set_mario_action(m, stuckAct, stuckArg)
        end

        if check_fall_damage(m, ACT_HARD_BACKWARD_GROUND_KB) ~= 0 then
            return 1
        end
    end
    return set_mario_action(m, action, actionArg)
end

local function update_mario_water_physics(m, shouldBonk, bonkReqSped, invertSpeed, turnYSped, turnXSped, maxTurnY, maxTurnX, doSurfAction, surfAction, surfArg, surfReqAng, visualRotate, visualRoY, visualRoZ)--[6F] UPDATE MARIO WATER PHYSICS
    if shouldBonk == nil then
        shouldBonk = true
    end
    if bonkReqSped == nil then
        bonkReqSped = 30
    end
    if invertSpeed == nil then
        invertSpeed = -20
    end
    if turnYSped == nil then
        turnYSped = 100
    end
    if turnXSped == nil then
        turnXSped = 10
    end
    if maxTurnY == nil then
        maxTurnY = 252
    end
    if maxTurnX == nil then
        maxTurnX = 10
    end
    if doSurfAction == nil then
        doSurfAction = false
    end
    if surfAction == nil then
        surfAction = ACT_DOLPHIN_DIVE
    end
    if surfArg == nil then
        surfArg = 0
    end
    if surfReqAng == nil then
        surfReqAng = 7000
    end
    if visualRotate == nil then
        visualRotate = false
    end
    if visualRoY == nil then--I mean this is basically an Y rotation
        visualRoY = 0x0880
    end
    if visualRoZ == nil then
        visualRoZ = 0x0958
    end

    if doSurfAction and m.faceAngle.x >= surfReqAng then
        if (m.pos.y + 1.5) >= m.waterLevel - 80 then --Perform action above the water surface during the current water action.
            set_mario_action(m, surfAction, surfArg)
            return true
        end
    end

    if visualRotate then
        m.marioBodyState.allowPartRotation = 1
        m.marioBodyState.torsoAngle.x = math.max(-visualRoY, math.min(-m.faceAngle.x, visualRoY))
        m.marioBodyState.torsoAngle.z = math.max(-visualRoZ, math.min(m.faceAngle.z, visualRoZ))
    end

    local targetPitch = -maxTurnY * m.controller.stickY
    local pitchVel;

    if (m.faceAngle.x < 0) then
        pitchVel = turnYSped
    else
        pitchVel = turnYSped + 100
    end

    if (m.faceAngle.x < targetPitch) then
        m.faceAngle.x = m.faceAngle.x + pitchVel
        if (m.faceAngle.x > targetPitch) then
            m.faceAngle.x = targetPitch;
        end
    elseif (m.faceAngle.x > targetPitch) then
        m.faceAngle.x = m.faceAngle.x - pitchVel
        if (m.faceAngle.x < targetPitch) then
            m.faceAngle.x = targetPitch;
        end
    end
    
    local targetYawVel = -(maxTurnX * m.controller.stickX);

    if (targetYawVel > 0) then
        if (m.angleVel.y < 0) then
            m.angleVel.y = m.angleVel.y + 0x40;
            if (m.angleVel.y > 0x10) then
                m.angleVel.y = 0x10;
            end
        else
            m.angleVel.y = approach_s32(m.angleVel.y, targetYawVel, turnXSped, turnXSped + 10);
        end
    elseif (targetYawVel < 0) then
        if (m.angleVel.y > 0) then
            m.angleVel.y = m.angleVel.y - 0x40;
            if (m.angleVel.y < -0x10) then
                m.angleVel.y = -0x10;
            end
        else
            m.angleVel.y = approach_s32(m.angleVel.y, targetYawVel, turnXSped + 10, turnXSped);
        end
    else
        m.angleVel.y = approach_s32(m.angleVel.y, 0, turnXSped + 30, turnXSped + 30);
    end

    m.faceAngle.y = m.faceAngle.y + m.angleVel.y;
    m.faceAngle.z = -m.angleVel.y * 8;

    local wcd = collision_get_temp_wall_collision_data()
    resolve_and_return_wall_collisions_data(m.pos, 0, 120.0, wcd)

    m.vel.x = m.forwardVel * sins(m.faceAngle.y) * coss(m.faceAngle.x)
    m.vel.y = m.forwardVel * sins(m.faceAngle.x)
    m.vel.z = m.forwardVel * coss(m.faceAngle.y) * coss(m.faceAngle.x)

    local waterStep = perform_water_step(m)

    if wcd.numWalls > 0 and (waterStep == WATER_STEP_HIT_WALL or m.wall ~= nil) and shouldBonk then
        for i = 0, (wcd.numWalls - 1) do
            local wall = wcd.walls[i + 1]
            local wallAngle = atan2s(wall.normal.z, wall.normal.x);
            local dWallAngle = limit_angle(wallAngle - m.faceAngle.y)

            if (dWallAngle <= -0x71C8 or dWallAngle >= 0x71C8) then
                m.vel.y = (-m.vel.y * 0.5)--bonk invert speed
            end
        end
    end

    if waterStep == WATER_STEP_HIT_FLOOR then
        floorPitch = -find_floor_slope(m, -0x8000);
        if (m.faceAngle.x < floorPitch) then
            m.faceAngle.x = floorPitch
        end
    elseif waterStep == WATER_STEP_HIT_CEILING then
        if (m.faceAngle.x > -0x3000) then
            m.faceAngle.x = m.faceAngle.x - 0x100
        end
    elseif waterStep == WATER_STEP_HIT_WALL then
        if (m.controller.stickY == 0.0) then
            if (m.faceAngle.x > 0.0) then
                m.faceAngle.x = m.faceAngle.x + 0x200
                if (m.faceAngle.x > 0x3F00) then
                    m.faceAngle.x = 0x3F00
                end
            else
                m.faceAngle.x = m.faceAngle.x - 0x200;
                if (m.faceAngle.x < -0x3F00) then
                    m.faceAngle.x = -0x3F00;
                end
            end
        end
    end

    if wcd.numWalls > 0 and (waterStep == WATER_STEP_HIT_WALL or m.wall ~= nil) and shouldBonk then--bonk logic
        for i = 0, (wcd.numWalls - 1) do
            local wall = wcd.walls[i + 1]
            local wallAngle = atan2s(wall.normal.z, wall.normal.x);
            local dWallAngle = limit_angle(wallAngle - m.faceAngle.y)

            if m.forwardVel > bonkReqSped and (dWallAngle <= -0x71C8 or dWallAngle >= 0x71C8) then
                mario_set_forward_vel(m, invertSpeed)
                set_mario_action(m, ACT_BACKWARD_WATER_KB, 0)
                stop_sounds_from_source(m.marioObj.header.gfx.cameraToObject)
                m.flags = m.flags & ~MARIO_MARIO_SOUND_PLAYED
                m.flags = m.flags & ~MARIO_ACTION_SOUND_PLAYED
                play_sound_with_freq_scale(SOUND_GENERAL_MOVING_WATER, m.marioObj.header.gfx.cameraToObject, 0.85)
                play_mario_sound(m, SOUND_ACTION_HIT, CHAR_SOUND_OOOF2)
                set_mario_particle_flags(m, PARTICLE_VERTICAL_STAR, 0)
            end
        end
    end
end

local function same_palette_color(a, b)
    return a and b and a.r == b.r and a.g == b.g and a.b == b.b
end

local function update_white_palette(m, amount, shade)--[7F] WHITE PALETTE
    local e = gMarioStateExtras[m.playerIndex]
    local nP = gNetworkPlayers[m.playerIndex]

    amount = math.max(0, math.min(amount, 1))

    e.palBase = e.palBase or {}
    e.palLast = e.palLast or {}

    if shade == 0 and m.marioBodyState.shadeR == 255 and m.marioBodyState.shadeG == 255 and m.marioBodyState.shadeB == 255 then
        m.marioBodyState.shadeR = e.prevShadeR
        m.marioBodyState.shadeG = e.prevShadeG
        m.marioBodyState.shadeB = e.prevShadeB
    elseif shade ~= 0 and (m.marioBodyState.shadeR ~= 255 or m.marioBodyState.shadeG ~= 255 or m.marioBodyState.shadeB ~= 255) then
            e.prevShadeR = m.marioBodyState.shadeR
            e.prevShadeG = m.marioBodyState.shadeG
            e.prevShadeB = m.marioBodyState.shadeB
            m.marioBodyState.shadeR = 255
            m.marioBodyState.shadeG = 255
            m.marioBodyState.shadeB = 255
    end

    for _, clothPart in ipairs(PALETTE_PARTS) do
        local current = network_player_get_override_palette_color(nP, clothPart)
        local last = e.palLast[clothPart]

        if not e.palBase[clothPart] or not same_palette_color(current, last) then
            e.palBase[clothPart] = {r = current.r, g = current.g, b = current.b}
        end

        local OG = e.palBase[clothPart]
        local color = {r = math.floor(OG.r + (255 - OG.r) * amount), g = math.floor(OG.g + (255 - OG.g) * amount), b = math.floor(OG.b + (255 - OG.b) * amount)}
        network_player_set_override_palette_color(nP, clothPart, color)
        e.palLast[clothPart] = {r = color.r, g = color.g, b = color.b}
    end
end

local function act_fake_freefall(m)--[0] FAKE FREEFALL
    common_air_action_step(m, ACT_FREEFALL, CHAR_ANIM_GENERAL_FALL, AIR_STEP_CHECK_LEDGE_GRAB | AIR_STEP_CHECK_HANG)
end

local function act_air_hit_wall(m)--[1] AIR HIT WALL (REWORK_AIR_HIT_WALL)
    local e = gMarioStateExtras[m.playerIndex]

    if m.heldObj ~= nil then--Currently spams the sound of bonking for a few seconds, perhaps there's a better method to do this?
        mario_bonk_reflection(m, false)
        set_mario_action(m, ACT_HOLD_FREEFALL, 0)
        return
    end

    set_mario_particle_flags(m, (m.actionTimer == 0 and PARTICLE_TRIANGLE or 0), 0)

    if m.actionTimer <= 1 and (m.input & INPUT_A_PRESSED) ~= 0 then
        m.vel.y = 52.0
        m.faceAngle.y = limit_angle(m.faceAngle.y + 0x8000)
        if e.fromWall then
            e.twirlWalls = e.twirlWalls - 1
        end
        return set_mario_action(m, ACT_WALL_KICK_AIR, 0)
    else
        if m.vel.y > 0 and m.forwardVel >= 38.0 then
            m.vel.y = 0
        end
        m.faceAngle.y = limit_angle(m.faceAngle.y + 0x8000)
        set_mario_particle_flags(m, (m.forwardVel >= 38.0 and PARTICLE_VERTICAL_STAR or 0), 0)
        return set_mario_action(m, ACT_WALL_SLIDE, 0)
    end
    
    m.actionTimer = m.actionTimer + 1
    return set_mario_animation(m, CHAR_ANIM_START_WALLKICK)
end

local function act_wall_slide_gravity(m)
    local e = gMarioStateExtras[m.playerIndex]
    
    m.vel.y = e.stored_velocity > 0 and m.actionTimer < math.max(1, math.min(8, 8 - (e.stored_velocity / 10))) and e.stored_velocity or (m.vel.y - (m.vel.y <= -30 and 0.5 or m.vel.y >= 30 and 6 or 2))
    if m.vel.y < -64 then
        m.vel.y = -64
    end
end

local function act_wall_slide(m)--[2] WALL SLIDE
    local e = gMarioStateExtras[m.playerIndex]
    local stepResult = perform_air_step(m, 0)
    local bodyTilt = math.sin(m.actionTimer * 0.127) * 0x500
    m.peakHeight = m.pos.y--No scream

    custom_ledge_check(m, 200, nil, nil, true, true)

    if m.actionTimer == 0 then
        e.stored_wall_speed = (e.fromSTJ and 70 or m.forwardVel)
        m.marioBodyState.allowPartRotation = 1
    end

    if not e.fromSTJ then
        m.marioBodyState.handState = MARIO_HAND_OPEN
        m.marioBodyState.torsoAngle.x = bodyTilt
        m.marioBodyState.headAngle.x = -bodyTilt
    end
    
    play_sound_with_freq_scale(SOUND_MOVING_TERRAIN_SLIDE + (e.lastTerrain ~= nil and e.lastTerrain or SOUND_TERRAIN_SPOOKY), m.marioObj.header.gfx.cameraToObject, math.max(0.93, math.min(math.abs(m.vel.y) / 25, 7.5)))
    set_mario_particle_flags(m, PARTICLE_DUST, 0)
    set_mario_animation(m, (e.fromSTJ and CHAR_ANIM_SLIDE_KICK or CHAR_ANIM_START_WALLKICK))

    if (not m.wall or e.fromSTJ) and m.actionTimer > (e.fromSTJ and 10 or 2) then
        if e.fromSTJ then
            m.faceAngle.y = limit_angle(m.faceAngle.y + 0x8000)
            play_mario_sound(m, ((m.flags & MARIO_METAL_CAP) ~= 0 and SOUND_ACTION_METAL_BONK or SOUND_ACTION_BONK), CHAR_SOUND_UH)
        end
        mario_set_forward_vel(m, (e.fromSTJ and -20 or 0))
        return set_mario_action(m, ACT_FREEFALL, 0)
    end

    if stepResult == AIR_STEP_LANDED then
        mario_set_forward_vel(m, 0.0)
        if check_fall_damage_or_get_stuck(m, ACT_HARD_BACKWARD_GROUND_KB) == 0 then
            return set_mario_action(m, ACT_FREEFALL_LAND, 0)
        end
    end

    if (m.input & INPUT_A_PRESSED) ~= 0 then
        m.vel.y = 52.0
        mario_set_forward_vel(m, e.stored_wall_speed)
        if e.fromWall then
            e.twirlWalls = e.twirlWalls - 1
        end
        return set_mario_action(m, ACT_WALL_KICK_AIR, 0)
    end

    e.stored_wall_speed = math.max(-1, e.stored_wall_speed - 5)
    mario_set_forward_vel(m, -1)

    if e.fromSTJ then
        m.marioObj.header.gfx.angle.y = limit_angle(m.faceAngle.y + 0x8000)
    end

    m.actionTimer = m.actionTimer + 1
end

function act_wall_kick_air(m)--[3] WALL KICK AIR
    local e = gMarioStateExtras[m.playerIndex]

    if m.actionTimer == 0 then
        swjVoice = {CHAR_SOUND_PUNCH_YAH, CHAR_SOUND_PUNCH_WAH, CHAR_SOUND_PUNCH_HOO, CHAR_SOUND_WAH2, CHAR_SOUND_HOOHOO}
        selVoice = math.random(1, #swjVoice)
        play_character_sound_offset(m, (e.fromSTJ and swjVoice[selVoice] or CHAR_SOUND_YAH_WAH_HOO), (e.fromSTJ and 0 or math.random(0, 2) << 16))
        set_mario_particle_flags(m, (e.fromSTJ and PARTICLE_VERTICAL_STAR or 0) | PARTICLE_DUST, 0)
        if e.fromSTJ then
            m.vel.y = m.vel.y + 10
        end
    end

    if (m.input & INPUT_B_PRESSED) ~= 0 then
        return set_mario_action(m, ACT_DIVE, 0);
    end

    if (m.input & INPUT_Z_PRESSED) ~= 0 then
        return set_mario_action(m, (e.fromSTJ and ACT_SPECIAL_GROUND_POUND or ACT_GROUND_POUND), 0);
    end
    
    if e.fromSTJ then--SPECIAL WALL JUMP
        m.peakHeight = m.pos.y--No scream
        play_flip_sounds(m, 2, 3, 17);
        set_mario_particle_flags(m, (m.actionTimer == 0 and (PARTICLE_VERTICAL_STAR | PARTICLE_DUST) or 0) | PARTICLE_SPARKLES, 0)
        local yawDiff = ((m.intendedYaw - m.faceAngle.y + 0x8000) & 0xFFFF) - 0x8000
        m.faceAngle.y = m.faceAngle.y + math.max(-0x350, math.min(yawDiff / 3, 0x350))
    end

    common_air_action_step(m, (e.fromSTJ and ACT_SPECIAL_TRIPLE_JUMP or ACT_DOUBLE_JUMP_LAND_STOP), (e.fromSTJ and CHAR_ANIM_FORWARD_SPINNING or CHAR_ANIM_SLIDEJUMP), (e.fromSTJ and 0 or AIR_STEP_CHECK_LEDGE_GRAB));

    m.actionTimer = m.actionTimer + 1
    return
end

function act_ground_pound(m)--[4] PATCHED GROUND POUND
    local e = gMarioStateExtras[m.playerIndex]
    local s = gPlayerSyncTable[m.playerIndex]
    local stepResult
    local yOffset

    play_sound_if_no_flag(m, SOUND_ACTION_THROW, MARIO_ACTION_SOUND_PLAYED);

    --AIR DIVE
    if (m.input & INPUT_B_PRESSED) ~= 0 and s.usingHybird then
        mario_set_forward_vel(m, 22.2)
        m.vel.y = 37.7
        set_mario_action(m, ACT_DIVE, 0)
        m.faceAngle.y = m.intendedYaw
        set_mario_particle_flags(m, PARTICLE_MIST_CIRCLE, 0)
        play_sound(SOUND_GENERAL_SWISH_WATER, m.marioObj.header.gfx.cameraToObject)
        return
    end

    if (m.actionState == 0) and not e.GPcontinue then
        if (m.actionTimer < 10) and not e.didGPCancel then
            yOffset = 20 - 2 * m.actionTimer
            if (m.pos.y + yOffset + 160.0 < m.ceilHeight) then
                m.pos.y = m.pos.y + yOffset
                m.peakHeight = m.pos.y
                vec3f_copy(m.marioObj.header.gfx.pos, m.pos)
            end
        end

        if not e.didGPCancel then
            m.vel.y = -50.0
        end
        mario_set_forward_vel(m, 0.0)

        set_character_animation(m, (m.actionArg == 0 and CHAR_ANIM_START_GROUND_POUND or CHAR_ANIM_TRIPLE_JUMP_GROUND_POUND))
        if (m.actionTimer == 0) then
            play_sound(SOUND_ACTION_SPIN, m.marioObj.header.gfx.cameraToObject)
        end

        m.actionTimer = m.actionTimer + 1
        if (m.actionTimer >= m.marioObj.header.gfx.animInfo.curAnim.loopEnd + 4) then
            play_character_sound(m, CHAR_SOUND_GROUND_POUND_WAH)
            m.actionState = 1
        end
    elseif (m.input & INPUT_Z_PRESSED) ~= 0 and s.usingHybird then--GROUND POUND CANCEL
        m.vel.y = -10
        play_sound(SOUND_ACTION_THROW, m.marioObj.header.gfx.cameraToObject)
        e.didGPCancel = true
        set_mario_action(m, ACT_FREEFALL, 1)
    else
        set_character_animation(m, CHAR_ANIM_GROUND_POUND)

        stepResult = perform_air_step(m, 0);
        if (stepResult == AIR_STEP_LANDED) then
            check_fallHeight(m, ACT_BUTT_STUCK_IN_GROUND, nil, ACT_GROUND_POUND_LAND, 0)
            play_mario_heavy_landing_sound(m, SOUND_ACTION_TERRAIN_HEAVY_LANDING)
            set_mario_particle_flags(m, (PARTICLE_MIST_CIRCLE | PARTICLE_HORIZONTAL_STAR), false);
            if (m.playerIndex == 0) then 
                set_camera_shake_from_hit(SHAKE_GROUND_POUND) 
            end
        end
    end
end

function starSpin_states(m)
    local stepResult = perform_air_step(m, AIR_STEP_CHECK_LEDGE_GRAB | AIR_STEP_CHECK_HANG)
    local e = gMarioStateExtras[m.playerIndex]

    update_mario_control_speed(m, 40, 2, false, nil, -20, false)

    if stepResult == AIR_STEP_HIT_LAVA_WALL then
        lava_boost_on_wall(m)
        return
    end

    if stepResult == AIR_STEP_GRABBED_CEILING then
        e.didSpin = false
        set_mario_action(m, ACT_START_HANGING, 0)
    end

    if stepResult == AIR_STEP_GRABBED_LEDGE then
        e.didSpin = false
        set_mario_action(m, ACT_LEDGE_GRAB, 0)
    end
    
    if stepResult == AIR_STEP_HIT_WALL and m.actionArg ~= 1 then
        if e.starTimer < starTimer then
            stop_sounds_from_source(m.marioObj.header.gfx.cameraToObject)
            mario_bonk_reflection(m, false)
            m.flags = m.flags & ~MARIO_MARIO_SOUND_PLAYED
            m.vel.y = math.max(-m.vel.y, -20)
            set_mario_particle_flags(m, PARTICLE_VERTICAL_STAR, 0)
            play_mario_sound(m, 0, CHAR_SOUND_UH)
            play_sound(SOUND_ACTION_HIT, m.marioObj.header.gfx.cameraToObject)
            return set_mario_action(m, ACT_FREEFALL, 0)
        else
            return set_mario_action(m, ACT_AIR_HIT_WALL, 0)
        end
    elseif stepResult == AIR_STEP_LANDED then
        check_fallHeight(m, nil, nil, (e.hObj and ACT_HOLD_FREEFALL_LAND or (m.actionArg == 1 and ACT_DOUBLE_JUMP_LAND_STOP or ACT_FREEFALL_LAND)), 0)
    end
end

local function act_star_spin(m)--[5] (1) GALAXY SPIN / STAR SPIN / SPIN JUMP
    local e = gMarioStateExtras[m.playerIndex]
    local metalCap = (m.flags & MARIO_METAL_CAP) ~= 0

    if m.actionTimer == 0 then
        e.starTimer = 0
        m.faceAngle.y = m.intendedYaw
        starVoices = {CHAR_SOUND_PUNCH_HOO, CHAR_SOUND_HOOHOO}
        selVoice = math.random(1, #starVoices)
        play_mario_sound(m, (m.actionArg == 1 and SOUND_ACTION_TWIRL or SOUND_GENERAL_SWISH_AIR_2), starVoices[selVoice])
        play_sound_with_freq_scale(SOUND_ARG_LOAD(SOUND_BANK_GENERAL2, 0x57, 0xFF, SOUND_DISCRETE), m.marioObj.header.gfx.cameraToObject, 1.4)
        queue_rumble_data_mario(m, 0.75, (m.actionArg == 1 and 3 or 16))
        if m.actionArg == 1 then
            play_sound((metalCap and SOUND_ACTION_METAL_JUMP or SOUND_ACTION_TERRAIN_JUMP + m.terrainSoundAddend), m.marioObj.header.gfx.cameraToObject);
        end
        set_mario_animation(m, CHAR_ANIM_BREAKDANCE)--Needs to be different cause for an example, doing Star Spin then an Whirlwind, it'll not actually change the animation to the custom one due to it before being the same animation. 
        smlua_anim_util_set_animation(m.marioObj, (m.actionArg == 1 and "star_spin_ground" or "star_spin"))
    end

    set_mario_particle_flags(m, (m.actionTimer < starTimer and PARTICLE_SPARKLES | ((m.actionArg ~= 1 and m.actionTimer == 3) and PARTICLE_MIST_CIRCLE or 0) or 0) | ((m.pos.y <= m.waterLevel) and PARTICLE_SHALLOW_WATER_SPLASH or 0 | m.area.terrainType == TERRAIN_SNOW and (m.floorHeight == m.pos.y) and PARTICLE_SNOW or 0), 0)
    starSpin_states(m)

    if m.actionTimer < starTimer then
        if (m.marioObj.collidedObjInteractTypes & INTERACT_GRABBABLE) ~= 0 and mario_check_object_grab(m) then
            local mColObj = mario_get_collided_object(m, INTERACT_GRABBABLE)
            local objID = get_id_from_behavior(mColObj.behavior)
            local Browser = obj_get_first_with_behavior_id(id_bhvBowser)
            
            m.usedObj = mColObj

            if (m.usedObj.oInteractionSubtype & INT_SUBTYPE_GRABS_MARIO) == 0 and objID ~= id_bhvBobomb and not obj_check_hitbox_overlap(m.marioObj, Browser) then 
                mario_grab_used_object(m)

                if m.heldObj ~= nil then
                    m.marioBodyState.grabPos = GRAB_POS_LIGHT_OBJ
                end
            end
        end
    else
        set_mario_action(m, ACT_STAR_SPIN_END, 0)
    end

    e.starTimer = e.starTimer + 1
    m.actionTimer = m.actionTimer + 1
end

--STAR SPIN END only exists just so you don't break boxes on landing or hitting players after the sparkles.
local function act_star_spin_end(m)--[5] (2) GALAXY SPIN END / STAR SPIN END / SPIN JUMP END
    local yawDiff = (m.intendedYaw - m.faceAngle.y + 0x8000) % 0x10000 - 0x8000

    if m.action ~= ACT_LEDGE_JUMP then
        starSpin_states(m)
    end

    if (m.input & INPUT_B_PRESSED) ~= 0 then
        if m.forwardVel < 35 or m.action == ACT_LEDGE_JUMP then
            m.faceAngle.y = m.intendedYaw
            m.vel.y = 45
            mario_set_forward_vel(m, m.forwardVel * 1.35)
            play_sound_with_freq_scale((math.abs(yawDiff) > 0x4000 and SOUND_GENERAL_SWISH_WATER or SOUND_GENERAL_SWISH_AIR), m.marioObj.header.gfx.cameraToObject, 1.4)
            return set_mario_action(m, ACT_JUMP_KICK, 0)
        else
            return set_mario_action(m, ACT_DIVE, 0)
        end
    end
end

local function act_air_dash(m)--[6] AIR DASH
    local e = gMarioStateExtras[m.playerIndex]
    local stepResult = perform_air_step(m, AIR_STEP_CHECK_LEDGE_GRAB)
    local yawDiff = (m.intendedYaw - m.faceAngle.y)
    local wingCap = (m.flags & MARIO_WING_CAP) ~= 0
    local metalCap = (m.flags & MARIO_METAL_CAP) ~= 0
    local onLedge = custom_ledge_check(m, 50, ACT_LEDGE_JUMP, 0, false, false)

    if m.actionTimer == 0 then
        e.flashTint = 2
        m.faceAngle.y = m.intendedYaw
        m.flags = m.flags & ~MARIO_MARIO_SOUND_PLAYED
        play_character_sound(m, CHAR_SOUND_YAHOO)
        play_sound_with_freq_scale(SOUND_ACTION_TWIRL, m.marioObj.header.gfx.cameraToObject, 1.45)
        set_mario_animation(m, CHAR_ANIM_SLIDE_KICK)
        mario_set_forward_vel(m, math.max(math.min(m.forwardVel + 25, 85), 65))
    elseif m.actionTimer == 1 then
        play_sound_with_freq_scale(SOUND_ACTION_FLYING_FAST, m.marioObj.header.gfx.cameraToObject, 2.45)
    end

    m.marioBodyState.wingFlutter = wingCap

    m.vel.y = - (wingCap and 0 or 5)
    set_mario_particle_flags(m, (m.forwardVel > 5 and PARTICLE_DUST or 0) | (m.actionTimer == 0 and PARTICLE_VERTICAL_STAR or 0), 0)

    if m.intendedMag > 0 and m.actionTimer > 2 then
        mario_set_forward_vel(m, math.max(math.min(m.forwardVel + (math.abs(yawDiff) > 0x4000 and -2 or 1), 120), 0))
    end

    if m.actionTimer > 4 then
        mario_set_forward_vel(m, math.max(m.forwardVel - 4, 0))
    end

    if stepResult == AIR_STEP_HIT_LAVA_WALL then
        lava_boost_on_wall(m)
        return
    end

    if stepResult == AIR_STEP_HIT_WALL then
        if onLedge then
            return onLedge
        end

        stop_sounds_from_source(m.marioObj.header.gfx.cameraToObject)
        play_sound((metalCap and SOUND_ACTION_METAL_BONK or SOUND_ACTION_BONK), m.marioObj.header.gfx.cameraToObject)
        return set_mario_action(m, ACT_AIR_HIT_WALL, 0)
    end

    if stepResult == AIR_STEP_LANDED then
        return set_mario_action(m, ACT_SLIDE_KICK_SLIDE, 0)
    end

    if (m.controller.buttonDown & B_BUTTON) ~= 0 and wingCap then
        return set_mario_action(m, ACT_FLYING_AIR_DASH, 0)
    end

    if (m.forwardVel <= 5 or (m.controller.buttonDown & A_BUTTON) == 0) and stepResult ~= AIR_STEP_GRABBED_LEDGE then
        if (m.controller.buttonDown & A_BUTTON) == 0 then
            stop_sounds_from_source(m.marioObj.header.gfx.cameraToObject)
            m.flags = m.flags | MARIO_MARIO_SOUND_PLAYED
            play_sound_with_freq_scale(SOUND_MOVING_FLYING, m.marioObj.header.gfx.cameraToObject, 1.5)--Works as an stopping sound despite of it being one to continue to play, ha.
        end
        return set_mario_action(m, ACT_FREEFALL, 2)
    end
    
    m.actionTimer = m.actionTimer + 1
end

local function act_flying_air_dash(m)--[6] (A) AIR DASH TRANSITION TO FLYING
    local stepResult = perform_air_step(m, 0)
    local yawDiff = ((m.intendedYaw - m.faceAngle.y + 0x8000) & 0xFFFF) - 0x8000
    local wingCap = (m.flags & MARIO_WING_CAP) ~= 0
    local flyLength = 12
    
    if not wingCap then
        return set_mario_action(m, ACT_FREEFALL, 0)
    end

    if m.actionTimer == 0 then
        set_mario_animation(m, CHAR_ANIM_FORWARD_SPINNING_FLIP)
        play_character_sound_offset(m, CHAR_SOUND_YAHOO_WAHA_YIPPEE, math.random(3, 4) << 16)
        play_sound(SOUND_ACTION_SPIN, m.marioObj.header.gfx.cameraToObject) 
    elseif m.actionTimer == 13 then
        play_sound(SOUND_ACTION_INTRO_UNK45E, m.marioObj.header.gfx.cameraToObject)
    end

    if m.actionTimer % 6 == 0 and m.actionTimer <= 12 then
        play_sound(SOUND_ACTION_SPIN, m.marioObj.header.gfx.cameraToObject) 
    end

    if stepResult == AIR_STEP_HIT_WALL then
        stop_sounds_from_source(m.marioObj.header.gfx.cameraToObject)
        m.flags = m.flags & ~MARIO_MARIO_SOUND_PLAYED
        set_mario_particle_flags(m, PARTICLE_VERTICAL_STAR, 0)
        play_mario_sound(m, 0, CHAR_SOUND_UH)
        play_sound(((m.flags & MARIO_METAL_CAP) ~= 0 and SOUND_ACTION_METAL_BONK or SOUND_ACTION_BONK), m.marioObj.header.gfx.cameraToObject)
        return set_mario_action(m, ACT_BACKWARD_AIR_KB, 0)
    end

    if stepResult == AIR_STEP_HIT_LAVA_WALL then
        lava_boost_on_wall(m)
        return
    end

    if stepResult == AIR_STEP_LANDED then
        return set_mario_action(m, ACT_DIVE_SLIDE, 0)
    end

    if m.marioObj.header.gfx.animInfo.animFrame == 20 then
        return set_mario_action(m, ACT_FLYING, 1)
    end

    if m.intendedMag > 0 then
        mario_set_forward_vel(m, math.max(math.min(m.forwardVel + (math.abs(yawDiff) > 0x4000 and -2 or 0.5), 80), 0))
    end

    m.faceAngle.y = m.faceAngle.y + math.max(-0x150, math.min(yawDiff / 3, 0x150))
    m.marioObj.header.gfx.angle.x = -m.faceAngle.x
    m.marioObj.header.gfx.angle.z = m.faceAngle.z
    set_mario_particle_flags(m, (m.actionTimer < flyLength and PARTICLE_SPARKLES or 0) | PARTICLE_DUST, 0)
    update_flying(m)
    play_sound(SOUND_MOVING_FLYING, m.marioObj.header.gfx.cameraToObject)
    adjust_sound_for_speed(m);

    m.actionTimer = m.actionTimer + 1
end

local function isAnalogSpin(m)
    local e = gMarioStateExtras[m.playerIndex]
    local spin = (m.intendedYaw - e.twirlYaw) / 0x80

    if spin < -0x80 then spin = -0x80 end
    if spin > 0x80 then spin = 0x80 end

    e.twirlYaw = m.intendedYaw
    e.twirlSpeed = e.twirlSpeed + spin * s.whirlStrength

    e.twirlSpeed = e.twirlSpeed * 0.8
    if (e.twirlSpeed > 0x1000) then e.twirlSpeed = 0x1000 end
    if (e.twirlSpeed < -0x1000) then e.twirlSpeed = -0x1000 end

    if math.abs(e.twirlSpeed) >= 1000 and m.controller.stickMag > 20 then
        e.twirlTimer = e.twirlTimer + math.sign(e.twirlTimer)
        if math.abs(e.twirlTimer) > 5 then
            return true
        else
            return false
        end
    else
        e.twirlTimer = math.max(0, e.twirlTimer - 1)
        return false
    end
end

local function act_whirlwind_gravity(m)
    local wingCap = (m.flags & MARIO_WING_CAP) ~= 0
    local holdA = (m.controller.buttonDown & A_BUTTON) ~= 0
    m.vel.y = m.vel.y - (m.vel.y > 0 and 4 or 1)
    m.vel.y = math.max(m.vel.y, (m.actionTimer >= 80 and -45 or -23) + (wingCap and holdA and 9 or 0))
end

local function act_whirlwind_ground(m)--[7] (1) WHIRLWIND / TWIRL N SPIN / SUNSHINE SPIN on ground
    local stepResult = perform_ground_step(m)
    local e = gMarioStateExtras[m.playerIndex]
    local onSlope = (m.input & INPUT_ABOVE_SLIDE) ~= 0
    local isSpin = isAnalogSpin(m)
    local isMove = (m.input & INPUT_NONZERO_ANALOG) ~= 0
    local metalCap = (m.flags & MARIO_METAL_CAP) ~= 0

    if m.quicksandDepth > 30.0 then
        return set_mario_action(m, ACT_IN_QUICKSAND, 0)
    end 
    
    if m.actionTimer == 0 then
        e.spinAngle = 0
        e.spinSpeed = 10
    end

    if e.twirlCon > 0 then
        set_mario_animation(m, CHAR_ANIM_BREAKDANCE) 
        smlua_anim_util_set_animation(m.marioObj, "whirlwind_ground")
    end
    m.marioBodyState.handState = MARIO_HAND_OPEN
    m.marioBodyState.eyeState = (m.marioObj.header.gfx.animInfo.animID ~= CHAR_ANIM_TWIRL_LAND and MARIO_EYES_LOOK_UP or MARIO_EYES_BLINK)
    update_mario_control_speed(m, 8, 0.6, true, nil, nil, 0, 0)
    play_sound(SOUND_MOVING_TERRAIN_SLIDE + m.terrainSoundAddend, m.marioObj.header.gfx.cameraToObject)
    adjust_sound_for_speed(m)
    if m.marioObj.header.gfx.animInfo.animID ~= CHAR_ANIM_TWIRL_LAND and (m.actionTimer % 6 == 0) then
        queue_rumble_data_mario(m, 0.5, 8)
    end

    if stepResult == GROUND_STEP_NONE then
        if (m.floor.type == SURFACE_INSTANT_QUICKSAND) or (m.floor.type == SURFACE_INSTANT_MOVING_QUICKSAND) then
            set_mario_action(m, ACT_QUICKSAND_DEATH, 0)
            return
        elseif m.floor.type == SURFACE_BURNING then
            hurt_and_set_mario_action(m, ACT_LAVA_BOOST, 0, 12)
            return
        elseif onSlope then
            return set_mario_action(m, ACT_BEGIN_SLIDING, 0)
        end
    end

    if (m.input & INPUT_A_PRESSED) ~= 0 or stepResult == GROUND_STEP_LEFT_GROUND then
        if stepResult ~= GROUND_STEP_LEFT_GROUND and m.marioObj.header.gfx.animInfo.animID ~= CHAR_ANIM_TWIRL_LAND then
            play_sound((metalCap and SOUND_ACTION_METAL_JUMP or SOUND_ACTION_TERRAIN_JUMP + m.terrainSoundAddend), m.marioObj.header.gfx.cameraToObject);
            set_mario_particle_flags(m,((m.pos.y <= m.waterLevel) and PARTICLE_SHALLOW_WATER_SPLASH or 0) | (m.area.terrainType == TERRAIN_SNOW and PARTICLE_SNOW or 0), 0)
            queue_rumble_data_mario(m, 8, 40)
        end
        
        if (m.controller.buttonDown & B_BUTTON) ~= 0 then
            m.faceAngle.y = m.intendedYaw
            m.vel.y = 80
            mario_set_forward_vel(m, math.max(math.min(m.forwardVel + 20), 64))
            return set_mario_action(m, ACT_DIVE, 0)
        end
        return set_mario_action(m, (m.marioObj.header.gfx.animInfo.animID == CHAR_ANIM_TWIRL_LAND and ACT_JUMP or ACT_WHIRLWIND_AIR), (stepResult == GROUND_STEP_LEFT_GROUND and 1 or 0))
    end

    if isSpin and m.actionTimer >= 2 then
        e.twirlCon = 20
    end

    if e.twirlCon <= 0 then
        if isMove then
            return set_mario_action(m, ACT_WALKING, 0)
        else
            landing_step(m, CHAR_ANIM_TWIRL_LAND, ACT_IDLE)
        end
    else
        set_mario_particle_flags(m, ((m.actionTimer % 2 == 0) and PARTICLE_DUST | PARTICLE_BREATH or 0), 0)
        if (m.actionTimer % 3) == 0 then 
            play_sound_with_freq_scale(SOUND_ACTION_TWIRL, m.marioObj.header.gfx.cameraToObject, random_float(1, 1.45)) 
        end

        e.spinAngle = e.spinAngle + (0x10000 * e.spinSpeed / 70)
        m.marioObj.header.gfx.angle.y = e.spinAngle
    end
    
    m.actionTimer = m.actionTimer + 1
end

local function act_whirlwind_air(m)--[7] (2) WHIRLWIND / TWIRL N SPIN / SUNSHINE SPIN on air
    local stepResult = perform_air_step(m, AIR_STEP_CHECK_LEDGE_GRAB)
    local e = gMarioStateExtras[m.playerIndex]
    local onSlope = (m.input & INPUT_ABOVE_SLIDE) ~= 0
    local isSpin = isAnalogSpin(m)
    local isMove = (m.input & INPUT_NONZERO_ANALOG) ~= 0
    local wingCap = (m.flags & MARIO_WING_CAP) ~= 0
    local metalCap = (m.flags & MARIO_METAL_CAP) ~= 0
    m.peakHeight = m.pos.y--No scream

    if m.actionTimer == 0 then
        e.spinAngle = 0
        e.spinSpeed = 10
        e.twirlSFX = 0
        if m.actionArg == 0 then
            m.vel.y = 80
            play_character_sound_offset(m, CHAR_SOUND_YAHOO_WAHA_YIPPEE, math.random(0, 4) << 16)
        end
    end

    update_mario_control_speed(m, 32, 1.1, true, nil, nil, 0, 0)
    set_mario_animation(m, CHAR_ANIM_BREAKDANCE)
    smlua_anim_util_set_animation(m.marioObj, "whirlwind_air")
    m.marioBodyState.handState = MARIO_HAND_OPEN
    set_mario_particle_flags(m, ((m.actionTimer % 2 == 0) and PARTICLE_DUST or 0) | (m.actionArg == 0 and m.actionTimer < 5 and PARTICLE_BREATH or 0) | (e.twirlWalls <= 0 and m.wall ~= nil and PARTICLE_TRIANGLE or 0), 0)

    if (m.actionTimer == 3 or m.actionTimer == 6 or m.actionTimer == 9 or (m.actionArg == 0 and m.actionTimer == 11)) then
        play_sound_with_freq_scale(SOUND_ACTION_TWIRL, m.marioObj.header.gfx.cameraToObject, (m.actionTimer == 3 and 0.8 or m.actionTimer == 6 and 1 or m.actionTimer == 9 and 1.8 or m.actionArg == 0 and m.actionTimer == 11 and 2.5))
    end

    if e.twirlSFX >= (m.vel.y < -23 and 1 or 0.65) then
        e.twirlSFX = (m.vel.y < -23 and 0.5 or 0)
    end

    if m.actionTimer > 14 and m.actionTimer % 4 == 0 then
        e.twirlSFX = e.twirlSFX + 0.1
        play_sound_with_freq_scale(SOUND_ENV_WIND2, m.marioObj.header.gfx.cameraToObject, e.twirlSFX + 0.75)
    end

    if (isSpin and m.actionTimer >= 2) or m.actionTimer == 0 then
        e.twirlCon = (m.actionTimer == 0 and 5 or 20)
    end

    if wingCap then
        m.marioBodyState.wingFlutter = (m.controller.buttonDown & A_BUTTON) ~= 0
    end

    if stepResult == AIR_STEP_HIT_LAVA_WALL then
        lava_boost_on_wall(m)
        return
    end

    if stepResult == AIR_STEP_GRABBED_LEDGE then
        set_mario_action(m, ACT_LEDGE_GRAB, 0)
    end

    if stepResult == AIR_STEP_HIT_WALL then
        if e.twirlWalls > 0 then
            e.fromWall = true
            return set_mario_action(m, ACT_AIR_HIT_WALL, 0)
        else
            mario_bonk_reflection(m, true)
            play_sound(SOUND_ACTION_BONK, m.marioObj.header.gfx.cameraToObject)
        end
    end

    if (m.input & INPUT_Z_DOWN) ~= 0 then
        return set_mario_action(m, ACT_DRILL_DOWN, 0)
    end

    if stepResult == AIR_STEP_LANDED and m.actionTimer > 2 then
        if (m.floor.type == SURFACE_INSTANT_QUICKSAND) or (m.floor.type == SURFACE_INSTANT_MOVING_QUICKSAND) then
            set_mario_action(m, ACT_QUICKSAND_DEATH, 0)
            return
        elseif m.floor.type == SURFACE_BURNING then
            hurt_and_set_mario_action(m, ACT_LAVA_BOOST, 0, 12)
            return
        elseif onSlope then
            return set_mario_action(m, ACT_BEGIN_SLIDING, 0)
        end
        
        play_mario_landing_sound(m, (metalCap and SOUND_ACTION_METAL_LANDING or SOUND_ACTION_TERRAIN_LANDING))
        if not isMove then
            return set_mario_action(m, ACT_TRIPLE_JUMP_LAND, 0)
        else
            return set_mario_action(m, (e.twirlCon >= 0 and ACT_WHIRLWIND_GROUND or ACT_WALKING), 1)
        end
    end
    
    e.spinAngle = e.spinAngle + (0x10000 * e.spinSpeed / (m.vel.y < -23 and 62 or 70))
    m.marioObj.header.gfx.angle.y = e.spinAngle
    m.actionTimer = m.actionTimer + 1
end

function roll_states(m)
    local e = gMarioStateExtras[m.playerIndex]
    local animWard = 0
    local onGround = (m.floorHeight == m.pos.y)
    local soundSpeed = math.max(2, math.floor((onGround and 240 or 480) / math.max(math.abs(m.forwardVel), 1)))
    local upHill = math.abs((m.floorAngle - m.slideYaw + 0x8000) % 0x10000 - 0x8000) > 0x4000
    local onSlope = (m.floor.type == SURFACE_CLASS_VERY_SLIPPERY or m.area.terrainType == TERRAIN_SLIDE)
    local startSlide = should_begin_sliding(m) ~= 0

    update_mario_control_speed(m, (onSlope and upHill and startSlide and 30 or (onSlope and 104 or 60)), (onSlope and upHill and startSlide and 3 or 2), true, 1108, -32, true, 1, 0.01)

    if m.forwardVel < 0 then
        animWard = 1
    else
        animWard = 0
    end

    if m.actionTimer > 10 or m.action == ACT_ROLL then
        set_mario_animation(m, (animWard == 1 and CHAR_ANIM_BACKWARD_SPINNING or CHAR_ANIM_FORWARD_SPINNING))
        smlua_anim_util_set_animation(m.marioObj, (animWard == 1 and "roll_backward" or "roll_forward"))
    end

    if m.marioObj.header.gfx.animInfo.animID == CHAR_ANIM_FORWARD_SPINNING or m.marioObj.header.gfx.animInfo.animID == CHAR_ANIM_BACKWARD_SPINNING then
        set_mario_anim_with_accel(m, (animWard == 1 and CHAR_ANIM_BACKWARD_SPINNING or CHAR_ANIM_FORWARD_SPINNING), math.max(0x8550, math.min(m.forwardVel * 0x757, 0x10000)))
        smlua_anim_util_set_animation(m.marioObj, (animWard == 1 and "roll_backward" or "roll_forward"))
    elseif m.marioObj.header.gfx.animInfo.animID == CHAR_ANIM_DIVE then
        set_mario_anim_with_accel(m, CHAR_ANIM_DIVE, 0.35)
        smlua_anim_util_set_animation(m.marioObj, "roll_start")
        m.marioBodyState.handState = MARIO_HAND_OPEN
    end

    if m.actionTimer % soundSpeed == 0 then
        play_sound_with_freq_scale(onGround and ((m.forwardVel >= 10 and SOUND_ACTION_TERRAIN_STEP or SOUND_ACTION_TERRAIN_STEP_TIPTOE) + m.terrainSoundAddend) or (m.actionTimer > 8.5 and SOUND_ACTION_SPIN), m.marioObj.header.gfx.cameraToObject, onGround and random_float(0.68, 2.13) or 1)
    end
    set_mario_particle_flags(m, (not onGround and m.actionTimer > 8.5 and PARTICLE_DUST or 0), 0)

    if m.actionArg ~= 2 then
        if m.forwardVel >= 24 and m.actionTimer <= 2.23 then--Roll transition to an Long Jump trick.
            e.didRoLoTrick = true
        else
            e.didRoLoTrick = false
        end
    end

    if (m.input & INPUT_A_PRESSED) ~= 0 and onGround then
        m.vel.y = 80
        stop_sounds_from_source(m.marioObj.header.gfx.cameraToObject)
        set_mario_action(m, (animWard == 1 and ACT_BACKWARD_ROLLOUT or (m.forwardVel >= 24 and ACT_LONG_JUMP or ACT_FORWARD_ROLLOUT)), 0)
        if e.didRoLoTrick then
            m.forwardVel = m.forwardVel + 25
        end
    end
end

function act_crouch_slide(m)--[8D] CROUCH SLIDE
    local s = gPlayerSyncTable[m.playerIndex]
    local cancel

    if (m.input & INPUT_ABOVE_SLIDE) ~= 0 then
        return set_mario_action(m, ACT_BUTT_SLIDE, 0)
    end

    if (m.actionTimer < 30) then
        m.actionTimer = m.actionTimer + 1
        if (m.input & INPUT_A_PRESSED) ~= 0 then
            if (m.forwardVel > 10) then
                return set_jumping_action(m, ACT_LONG_JUMP, 0)
            end
        end
    end

    if m.controller.buttonPressed & X_BUTTON ~= 0 and (m.forwardVel >= 10) and s.usingHybird then
        return set_mario_action(m, ACT_SLIDE_KICK, 0)
    end

    if (m.input & INPUT_B_PRESSED) ~= 0 then
        if (m.forwardVel >= 10) then
            return set_mario_action(m, (s.usingHybird and ACT_ROLL_AIR or ACT_SLIDE_KICK), 0)
        else
            return set_mario_action(m, ACT_MOVE_PUNCHING, 0x0009)
        end
    end

    if (m.input & INPUT_A_PRESSED) ~= 0 then
        return set_jumping_action(m, ACT_JUMP, 0)
    end

    if (m.input & INPUT_FIRST_PERSON) ~= 0 then
        return set_mario_action(m, ACT_BRAKING, 0)
    end

    cancel = common_slide_action_with_jump(m, ACT_CROUCHING, ACT_JUMP, ACT_FREEFALL, CHAR_ANIM_START_CROUCHING)
    return cancel
end

local function act_roll_air(m)--[8] (1) ODYSSEY ROLL AIR
    local e = gMarioStateExtras[m.playerIndex]
    local metalCap = (m.flags & MARIO_METAL_CAP) ~= 0
    m.peakHeight = m.pos.y--No scream

    roll_states(m)
    
    if m.actionTimer == 0 or m.actionArg == 1 then
        e.flashTint = 2
        m.vel.y = 20
        set_mario_animation(m, CHAR_ANIM_DIVE)
        set_mario_particle_flags(m, PARTICLE_HORIZONTAL_STAR | (m.forwardVel > 76 and PARTICLE_TRIANGLE or 0), 0)
        play_sound_with_freq_scale((metalCap and SOUND_ACTION_METAL_JUMP or SOUND_ACTION_TERRAIN_JUMP + m.terrainSoundAddend), m.marioObj.header.gfx.cameraToObject, random_float(0.73, 1.5))
        play_sound_with_freq_scale(SOUND_ACTION_TWIRL, m.marioObj.header.gfx.cameraToObject, random_float(1, 1.5))
        play_sound_with_freq_scale(SOUND_OBJ2_MRI_SPINNING, m.marioObj.header.gfx.cameraToObject, random_float(1.15, 1.7))
        if e.voiceCooldown <= 0 then
            m.flags = m.flags & ~MARIO_MARIO_SOUND_PLAYED
            play_character_sound_offset(m, CHAR_SOUND_YAH_WAH_HOO, math.random(0, 2) << 16)
            e.voiceCooldown = 25
        end
        mario_set_forward_vel(m, math.max(30, m.forwardVel + 20)) 
        e.ssCooldown = 6
        m.actionArg = 0
    elseif m.actionTimer > 40 or (m.input & INPUT_Z_DOWN) == 0 then
        set_mario_action(m, ACT_FREEFALL, 1)
        set_mario_animation(m, MARIO_ANIM_FALL_FROM_SLIDE)
        smlua_anim_util_set_animation(m.marioObj, "roll_fall")
    end
    
    local stepResult = perform_air_step(m, 0)

    if stepResult == AIR_STEP_HIT_WALL then
        set_mario_particle_flags(m, PARTICLE_VERTICAL_STAR, 0)--bonk
        mario_set_forward_vel(m, -16)
        play_sound((metalCap and SOUND_ACTION_METAL_BONK or SOUND_ACTION_HIT), m.marioObj.header.gfx.cameraToObject)
        return set_mario_action(m, ACT_BACKWARD_AIR_KB, 0)
    elseif stepResult == AIR_STEP_LANDED then
        set_mario_action(m, ACT_ROLL, 0)
    end
    
    m.actionTimer = m.actionTimer + 1
end

function act_roll(m)--[8] (2) ODYSSEY ROLL
    local e = gMarioStateExtras[m.playerIndex]
    local stepResult = perform_ground_step(m)
    local metalCap = (m.flags & MARIO_METAL_CAP) ~= 0
    local slopeSteep = math.sqrt(m.floor.normal.x * m.floor.normal.x + m.floor.normal.z * m.floor.normal.z)
    local isMove = (m.input & INPUT_NONZERO_ANALOG) ~= 0

    if m.actionTimer == 0 and m.actionArg == 2 then
        mario_set_forward_vel(m, 90)
        play_sound_with_freq_scale(SOUND_OBJ2_MRI_SPINNING, m.marioObj.header.gfx.cameraToObject, 1.8)
        e.didRoLoTrick = false
    end

    roll_states(m)
    queue_rumble_data_mario(m, 5, 80)

    if (m.input & INPUT_UNKNOWN_10) ~= 0 then
        return drop_and_set_mario_action(m, ACT_SHOCKWAVE_BOUNCE, 0)
    end

    if m.forwardVel < 0 then
        m.forwardVel = m.forwardVel + 1
    else
        m.forwardVel = m.forwardVel - 1
    end
    
    e.ssCooldown = detect_slope_cooldown(m, true, true, e.ssCooldown, 20)

    if ((m.input & INPUT_B_PRESSED) ~= 0 and e.ssCooldown == 0) then
        set_mario_action(m, ACT_ROLL_AIR, 1)
    end

    if (m.controller.buttonPressed & X_BUTTON) ~= 0 then
        return set_mario_action(m, ACT_SLIDE_KICK, 0)
    end

    if (m.input & INPUT_Z_DOWN) == 0 then
        return set_mario_action(m, (isMove and ACT_WALKING or ACT_IDLE), 0)
    end

    if stepResult == GROUND_STEP_HIT_WALL then
        if m.forwardVel >= 24 then--bonk
            set_mario_particle_flags(m, PARTICLE_VERTICAL_STAR, 0)
            mario_set_forward_vel(m, -16)
            play_sound((metalCap and SOUND_ACTION_METAL_BONK or SOUND_ACTION_HIT), m.marioObj.header.gfx.cameraToObject)
            return set_mario_action(m, ACT_BACKWARD_GROUND_KB, 0)
        else
            set_mario_particle_flags(m, PARTICLE_TRIANGLE, 0)
            play_sound((metalCap and SOUND_ACTION_METAL_BONK or SOUND_ACTION_BONK), m.marioObj.header.gfx.cameraToObject)
            return set_mario_action(m, ACT_STOP_CROUCHING, 0)
        end
    elseif stepResult == GROUND_STEP_LEFT_GROUND then
        set_mario_action(m, ACT_ROLL_AIR, 0)
    elseif stepResult == GROUND_STEP_NONE then
        if math.abs(m.forwardVel) < 10 and slopeSteep < 0.4 then
            return set_mario_action(m, ACT_CROUCH_SLIDE, 0)
        end
        set_mario_particle_flags(m, PARTICLE_DUST | ((m.pos.y <= m.waterLevel) and (PARTICLE_SHALLOW_WATER_WAVE | PARTICLE_WAVE_TRAIL) or 0) | ((m.actionTimer % 4 == 0) and m.area.terrainType == TERRAIN_SNOW and PARTICLE_SNOW or 0) | ((m.prevAction == ACT_GROUND_POUND_LAND or m.prevAction == ACT_DRILL_DOWN_LAND) and m.actionTimer <= 5 and PARTICLE_SPARKLES or 0), 0)
        play_sound(SOUND_MOVING_TERRAIN_SLIDE + m.terrainSoundAddend, m.marioObj.header.gfx.cameraToObject)
        adjust_sound_for_speed(m)
    end
    
    m.actionTimer = m.actionTimer + 1
end

local function act_drill_down(m)--[9] (1) DRILLING DOWN
    local e = gMarioStateExtras[m.playerIndex]
    m.peakHeight = m.pos.y--No scream

    m.forwardVel = math.min(m.forwardVel, 20)
    m.vel.y = math.max(m.vel.y - 8, -200)
    m.marioBodyState.handState = MARIO_HAND_OPEN
    m.marioBodyState.eyeState = MARIO_EYES_LOOK_DOWN
    set_mario_particle_flags(m, PARTICLE_BREATH | PARTICLE_DUST, 0)

    local stepResult = perform_air_step(m, 0)
    update_lava_boost_or_twirling(m)
    update_air_without_turn(m);

    if stepResult == AIR_STEP_HIT_LAVA_WALL then
        lava_boost_on_wall(m)
        return
    end

    if m.actionTimer == 0 then
        play_sound_with_freq_scale(SOUND_ACTION_FLYING_FAST, m.marioObj.header.gfx.cameraToObject, 1.5)
        --play_character_sound(m, CHAR_SOUND_GROUND_POUND_WAH);
        set_mario_animation(m, CHAR_ANIM_BREAKDANCE)
        smlua_anim_util_set_animation(m.marioObj, "drill_down")
    end

    if stepResult == AIR_STEP_LANDED then
        return set_mario_action(m, ACT_DRILL_DOWN_LAND, 0)
    else
        play_sound_with_freq_scale(SOUND_AIR_HEAVEHO_MOVE, m.marioObj.header.gfx.cameraToObject, 2)
    end

    e.spinAngle = e.spinAngle + (0x2500)
    m.marioObj.header.gfx.angle.y = e.spinAngle

    m.actionTimer = m.actionTimer + 1
end

local function act_drill_down_land(m)--[9] (2) DRILLING DOWN LAND
    local zHeld = (m.controller.buttonDown & Z_TRIG) ~= 0
    local metalCap = (m.flags & MARIO_METAL_CAP) ~= 0

    if (m.input & INPUT_OFF_FLOOR) ~= 0 then
        return set_mario_action(m, zHeld and ACT_DRILL_DOWN or ACT_FREEFALL, 0);
    end

    if (m.input & INPUT_UNKNOWN_10) ~= 0 then
        return drop_and_set_mario_action(m, ACT_SHOCKWAVE_BOUNCE, 0);
    end

    if (m.input & INPUT_ABOVE_SLIDE) ~= 0 then
        return set_mario_action(m, ACT_BUTT_SLIDE, 0);
    end

    if (m.floor.type == SURFACE_INSTANT_QUICKSAND) or (m.floor.type == SURFACE_INSTANT_MOVING_QUICKSAND) then
        set_mario_action(m, ACT_QUICKSAND_DEATH, 0)
        return
    elseif m.floor.type == SURFACE_BURNING then
        hurt_and_set_mario_action(m, ACT_LAVA_BOOST, 0, (metalCap and 0 or 12))
        return
    end

    if m.actionState ~= 1 then
        m.forwardVel = 0
        set_mario_animation(m, CHAR_ANIM_TWIRL)
        play_mario_heavy_landing_sound(m, SOUND_ACTION_TERRAIN_HEAVY_LANDING)
        set_mario_particle_flags(m, PARTICLE_MIST_CIRCLE | PARTICLE_HORIZONTAL_STAR | ((m.pos.y <= m.waterLevel) and (m.floorHeight == m.pos.y) and PARTICLE_WATER_SPLASH or 0), 0);
        if (m.pos.y <= m.waterLevel) and (m.floorHeight == m.pos.y) then
            play_sound(SOUND_OBJ_DIVING_INTO_WATER, m.marioObj.header.gfx.cameraToObject)
        end
        m.faceAngle.y = m.intendedYaw
        m.squishTimer = 5

        if (m.playerIndex == 0) then 
            set_camera_shake_from_hit(SHAKE_GROUND_POUND) 
        end

        m.actionState = 1
    end

    landing_step(m, CHAR_ANIM_TWIRL_LAND, ACT_IDLE)
end

local function slide_bounce(m)
    local e = gMarioStateExtras[m.playerIndex]

    if e.voiceCooldown <= 0 then
        m.flags = m.flags & ~MARIO_MARIO_SOUND_PLAYED
        play_character_sound_offset(m, CHAR_SOUND_YAH_WAH_HOO, math.random(0, 2) << 16)
        e.voiceCooldown = 25
    end

    set_mario_particle_flags(m, PARTICLE_MIST_CIRCLE | PARTICLE_HORIZONTAL_STAR, 0)
    play_sound_with_freq_scale(SOUND_GENERAL_BOING1, m.marioObj.header.gfx.cameraToObject, random_float(0.93, 1.37))
    set_anim_to_frame(m, 3)
    queue_rumble_data_mario(m, 0.38, 0.5)
    mario_set_forward_vel(m, m.forwardVel + 6)
    e.slideBounce = false
end

function act_slide_kick(m)--[10] REWORK SLIDE KICK
    local stepResult = perform_air_step(m, 0)
    local e = gMarioStateExtras[m.playerIndex]
    local s = gPlayerSyncTable[m.playerIndex]
    
    if m.actionTimer == 0 then
        if m.actionArg == 1 and e.slBoCooldown <= 0 then
            slide_bounce(m)
            m.vel.y = 20
            m.actionState = 0
        else
            play_mario_sound(m, SOUND_ACTION_TERRAIN_JUMP, CHAR_SOUND_HOOHOO)
        end
        set_character_animation(m, CHAR_ANIM_SLIDE_KICK)
    end

    if (m.actionTimer > 30 and m.pos.y - m.floorHeight > 500) then
        return set_mario_action(m, ACT_FREEFALL, 2)
    end

    
    if s.usingHybird then
        if (m.input & INPUT_B_PRESSED) ~= 0 and m.pos.y - m.floorHeight <= 115 and m.forwardVel >= 5 and m.actionTimer >= 5 and e.slBoCooldown <= 0 then
            e.slideBounce = true
            m.actionState = 0
        end

        if (m.input & INPUT_A_PRESSED) ~= 0 and m.pos.y - m.floorHeight <= 40 then
            return set_mario_action(m, ACT_FORWARD_ROLLOUT, 0)
        end

        update_mario_control_speed(m, 36, 1, true, 735, 0, false, 0, 0)
    else
        update_air_without_turn(m);
    end

    if stepResult == AIR_STEP_NONE then
        if m.actionState == 0 then
            m.marioObj.header.gfx.angle.x = atan2s(m.forwardVel, -m.vel.y);
            if m.marioObj.header.gfx.angle.x > 0x1800 then
                m.marioObj.header.gfx.angle.x = 0x1800
            end
        end
    end

    if stepResult == AIR_STEP_LANDED then
        e.slBoCooldown = detect_slope_cooldown(m, true, true, e.slBoCooldown, 20)

        if (m.floor.type == SURFACE_INSTANT_QUICKSAND) or (m.floor.type == SURFACE_INSTANT_MOVING_QUICKSAND) then--Why didn't the original had this? xd
            set_mario_action(m, ACT_QUICKSAND_DEATH, 0)
            return
        elseif m.floor.type == SURFACE_BURNING then
            hurt_and_set_mario_action(m, ACT_LAVA_BOOST, 0, 12)
            return
        end

        if (m.actionState == 0 and m.vel.y < 0) or (s.usingHybird and e.slideBounce and e.slBoCooldown <= 0) then--PERFORMING AN SLIDE KICK BOUNCE
            m.vel.y = (e.slideBounce and 20 or -m.vel.y / 2)
            if e.slideBounce then
                slide_bounce(m)
                e.slideBounce = false
            else
                m.actionState = 1
            end
        else
            set_mario_action(m, ACT_SLIDE_KICK_SLIDE, 0)
        end
        play_mario_landing_sound(m, SOUND_ACTION_TERRAIN_LANDING)
    elseif stepResult == AIR_STEP_HIT_WALL then
        if (m.wall == nil and gServerSettings.bouncyLevelBounds ~= BOUNCY_LEVEL_BOUNDS_OFF) then
            return
        end

        if m.vel.y > 0 then
            m.vel.y = 0
        end

        set_mario_particle_flags(m, PARTICLE_VERTICAL_STAR, 0)
        set_mario_action(m, ACT_BACKWARD_AIR_KB, 0)
        return
    elseif stepResult == AIR_STEP_HIT_LAVA_WALL then
        lava_boost_on_wall(m)
        return
    end

    m.actionTimer = m.actionTimer + 1
end

local function act_ledge_jump(m)--[L1] LEDGE JUMP
    local e = gMarioStateExtras[m.playerIndex]
    local animFrame = m.marioObj.header.gfx.animInfo.animFrame
    local stepResult = perform_air_step(m, 0)
    local animE = is_anim_past_end(m) ~= 0

    if m.actionTimer <= 1 then
        m.forwardVel = 0
    end

    if m.actionTimer == 0 then
        e.modelPos = -200
        e.spinAngle = 0x8000
        m.vel.y = 80
        set_mario_animation(m, CHAR_ANIM_HANDSTAND_JUMP)
        play_sound_with_freq_scale(SOUND_ACTION_UNSTUCK_FROM_GROUND, m.marioObj.header.gfx.cameraToObject, 1.4)
        play_character_sound(m, CHAR_SOUND_HERE_WE_GO)
    else
        if e.spinAngle > 0 then
            e.spinAngle = e.spinAngle - (animFrame >= 10 and 0x500 or 0x100)
        end
        if not animE then
            e.modelPos = e.modelPos + (m.actionTimer >= 30 and -10 or animFrame >= 10 and 15 or 1)
        end
    end

    if m.actionTimer > 3 then
        play_flip_sounds(m, 2, 8, 20);
    end

    update_mario_control_speed(m, 36, 1, true, 1650, 0, false, 0, 0)
    set_mario_particle_flags(m, (m.actionTimer == 0 and PARTICLE_MIST_CIRCLE or 0) | (m.actionTimer < 3 and PARTICLE_SPARKLES or 0) | (m.actionTimer < 9 and PARTICLE_DUST or 0), 0)
    if m.actionTimer >= 30 then
        act_star_spin_end(m)--Reusing action moment.

        if stepResult == AIR_STEP_HIT_WALL then
            set_mario_action(m, ACT_AIR_HIT_WALL, 0)
        end
    end

    if stepResult == AIR_STEP_LANDED then
        check_fallHeight(m, nil, nil, ACT_TRIPLE_JUMP_LAND, 0)
    end

    m.marioObj.header.gfx.pos.y = m.marioObj.header.gfx.pos.y - e.modelPos
    m.marioObj.header.gfx.angle.x = e.spinAngle
    m.actionTimer = m.actionTimer + 1
end

local function act_star_swim(m)--[11] GALAXY SWIM / STAR SWIM / SPIN SWIM 
    local e = gMarioStateExtras[m.playerIndex]
    local s = gPlayerSyncTable[m.playerIndex]
    local waterPhysics = update_mario_water_physics(m, true, 30, math.max(-m.forwardVel, -20), 320, 15, 0x90, 15, true, nil, nil, nil, true, nil, nil)
    local aHeld = (m.controller.buttonDown & A_BUTTON) ~= 0

    if m.actionTimer == 0 then
        play_sound_with_freq_scale(SOUND_ACTION_SWIM_FAST, m.marioObj.header.gfx.cameraToObject, random_float(1.42, 2)) 
        mario_set_forward_vel(m, math.max(math.min(m.forwardVel + 30, 88), 40))
        set_mario_animation(m, CHAR_ANIM_BREAKDANCE)
        set_anim_to_frame(m, 0)
        smlua_anim_util_set_animation(m.marioObj, "star_swim")
        if (m.pos.y >= m.waterLevel - 130) then
            play_sound_with_freq_scale(SOUND_OBJ_DIVING_INTO_WATER, m.marioObj.header.gfx.cameraToObject, random_float(0.945, 1.875)) 
        end
    end

    m.marioBodyState.handState = MARIO_HAND_OPEN
    play_sound_with_freq_scale(SOUND_ENV_WATER, m.marioObj.header.gfx.cameraToObject, 1.35)
    set_mario_particle_flags(m, (m.actionTimer <= 13 and PARTICLE_SPARKLES or 0) | (m.actionTimer <= 15 and m.actionTimer % 2 == 0 and PARTICLE_PLUNGE_BUBBLE or 0) | (m.actionTimer <= 15 and m.forwardVel >= 55 and PARTICLE_DUST or 0), 0)
    set_swimming_at_surface_particles(m, PARTICLE_WAVE_TRAIL | (m.actionTimer == 0 and PARTICLE_WATER_SPLASH or 0))
    if waterPhysics then
        return
    end

    if (m.marioObj.collidedObjInteractTypes & INTERACT_GRABBABLE) ~= 0 then
        local mColObj = mario_get_collided_object(m, INTERACT_GRABBABLE)

        local dx = mColObj.oPosX - m.pos.x
        local dz = mColObj.oPosZ - m.pos.z
        local dAngObj = atan2s(dz, dx) - m.faceAngle.y

        if dAngObj >= -0x4000 and dAngObj <= 0x4000 then
            m.usedObj = mColObj
            mario_grab_used_object(m)

            if m.heldObj ~= nil then
                m.marioBodyState.grabPos = GRAB_POS_LIGHT_OBJ
            end
        end
    end
    
    e.spinBufferTimer = math.max(0, e.spinBufferTimer - 1)
    if (not s.swapWaterSet and (m.input & INPUT_B_PRESSED) ~= 0 or m.controller.buttonPressed & X_BUTTON ~= 0) and not e.hObj then
        e.spinBufferTimer = 5
    end
    
    if m.actionTimer > 20 then
        if e.spinBufferTimer > 0 then
            m.actionTimer = -1
        else
            return set_mario_action(m, (m.heldObj ~= nil and (get_id_from_behavior(m.heldObj.behavior) == id_bhvKoopaShellUnderwater and ACT_WATER_SHELL_SWIMMING or (aHeld and ACT_HOLD_FLUTTER_KICK or ACT_HOLD_WATER_ACTION_END)) or (aHeld and ACT_FLUTTER_KICK or ACT_WATER_ACTION_END)), (aHeld and 3 or 0))
        end
    end

    mario_set_forward_vel(m, m.forwardVel - 1)
    m.actionTimer = m.actionTimer + 1
end

local function act_dolphin_dive(m)--[12] DOLPHIN DIVE
    local stepResult = perform_air_step(m, AIR_STEP_CHECK_LEDGE_GRAB)
    local e = gMarioStateExtras[m.playerIndex]
    local diveSpeed = m.forwardVel / 1.2 + 50

    if m.actionTimer == 0 then
        e.spinAngle = 0
        m.vel.y = diveSpeed * sins(m.faceAngle.x)
        set_mario_animation(m, CHAR_ANIM_DIVE)
        mario_set_forward_vel(m, diveSpeed * coss(m.faceAngle.x))
        play_sound_with_freq_scale(SOUND_OBJ_DIVING_INTO_WATER, m.marioObj.header.gfx.cameraToObject, 0.8)
        play_sound(SOUND_ACTION_SWIM_FAST, m.marioObj.header.gfx.cameraToObject)
        voiceSpeed = m.forwardVel >= 40
        play_character_sound_offset(m, (voiceSpeed and CHAR_SOUND_YAHOO_WAHA_YIPPEE or CHAR_SOUND_HOOHOO), (voiceSpeed and math.random(0, 4) << 16 or 0))
    end

    m.marioObj.header.gfx.angle.x = (m.vel.y * -0x100)
    local curAngle = m.marioObj.header.gfx.angle.x / 100

    update_mario_control_speed(m, 57, 1.25, false, nil, -20, false, 0, 0)
    set_mario_particle_flags(m, (m.actionTimer == 0 and PARTICLE_WATER_SPLASH or 0) | (m.actionTimer <= 10 and PARTICLE_SPARKLES or 0) | (m.actionTimer <= 13 and PARTICLE_SNOW or 0), 0)

    if stepResult == AIR_STEP_GRABBED_LEDGE then
        set_mario_action(m, ACT_LEDGE_GRAB, 0)
    end

    if stepResult == AIR_STEP_HIT_WALL then
        if curAngle >= -64 and curAngle <= 76 then
            return set_mario_action(m, ACT_AIR_HIT_WALL, 0)
        else
            mario_bonk_reflection(m, true)
            m.vel.y = 0
            set_mario_animation(m, CHAR_ANIM_BACKWARD_AIR_KB)
            stop_sounds_from_source(m.marioObj.header.gfx.cameraToObject)
            m.flags = m.flags & ~MARIO_MARIO_SOUND_PLAYED
            set_mario_particle_flags(m, PARTICLE_VERTICAL_STAR, 0)
            play_mario_sound(m, 0, CHAR_SOUND_UH)
            play_sound(SOUND_ACTION_HIT, m.marioObj.header.gfx.cameraToObject)
        end
    end

    if stepResult == AIR_STEP_LANDED then
        check_fallHeight(m, ACT_HEAD_STUCK_IN_GROUND, nil, m.marioObj.header.gfx.animInfo.animID == CHAR_ANIM_BACKWARD_AIR_KB and ACT_FORWARD_GROUND_KB or (e.hObj and ACT_HOLD_STOMACH_SLIDE or ACT_DIVE_SLIDE), 0)
    end

    if (m.pos.y < m.waterLevel - 100) then
        m.faceAngle.x = m.vel.y * 0x100
        m.flags = m.flags & ~MARIO_ACTION_SOUND_PLAYED
        set_mario_particle_flags(m, PARTICLE_WATER_SPLASH, 0)
        play_sound(SOUND_ACTION_UNKNOWN432, m.marioObj.header.gfx.cameraToObject)
        set_mario_action(m, (e.hObj and ACT_HOLD_SWIMMING_END or ACT_SWIMMING_END), 0)
        return
    end

    m.actionTimer = m.actionTimer + 1
end

function act_flutter_kick(m)--[13] REWORK FLUTTER KICK / WATER DIVE
    local waterPhysics;
    local Lheld = (m.controller.buttonDown & L_TRIG) ~= 0
    local soundSpeed = math.max(2, math.floor(300 / math.max(math.abs(m.forwardVel), 1)))
    local animE = is_anim_past_end(m) ~= 0

    if m.actionTimer > 1 then
        waterPhysics = update_mario_water_physics(m, true, 50, math.max(-m.forwardVel, -37), 400, 30, 0x100, 15, true, nil, nil, nil, true, nil, 0x980)

        if waterPhysics then
            return
        end
    end

    if m.actionTimer == 1 and m.actionArg ~= 3 then
        if m.actionArg == 1 then
            stop_sounds_from_source(m.marioObj.header.gfx.cameraToObject)
            play_sound(SOUND_GENERAL_SWISH_WATER, m.marioObj.header.gfx.cameraToObject)
            m.faceAngle.y = m.intendedYaw
        elseif m.actionArg == 2 then
            play_sound_with_freq_scale(SOUND_OBJ_DIVING_INTO_WATER, m.marioObj.header.gfx.cameraToObject, 0.73)
        end
        mario_set_forward_vel(m, (m.actionArg >= 1 and math.max(m.forwardVel, 50) or 15))
    end

    m.marioBodyState.handState = MARIO_HAND_OPEN
    set_mario_particle_flags(m, (m.actionTimer == 0 and (m.actionArg == 1 or m.actionArg == 2) and (m.actionArg == 1 and PARTICLE_MIST_CIRCLE or PARTICLE_WATER_SPLASH) or 0) | (m.actionTimer <= 7 and m.forwardVel >= 43 and PARTICLE_DUST or 0) | (m.actionTimer % (soundSpeed + 1) == 0 and m.forwardVel >= 35 and PARTICLE_PLUNGE_BUBBLE or 0), 0)
    set_swimming_at_surface_particles(m, PARTICLE_WAVE_TRAIL)

    if m.actionTimer >= 1 and m.actionArg ~= 3 or animE and m.marioObj.header.gfx.animInfo.animID == CHAR_ANIM_SWIM_PART2 or m.actionState == 1 then
        if m.actionArg == 1 and m.actionTimer < 4 then
            play_sound_with_freq_scale(SOUND_GENERAL_MOVING_WATER, m.marioObj.header.gfx.cameraToObject, random_float(4.5, 5.37))
        end

        set_mario_anim_with_accel(m, CHAR_ANIM_FLUTTERKICK, math.max(0x7530, math.min(m.forwardVel * 0x950, 0x30000)))
        if m.actionTimer % soundSpeed == 0 then
            play_sound_with_freq_scale((m.forwardVel >= 43 and SOUND_ACTION_SWIM or SOUND_ACTION_UNKNOWN434), m.marioObj.header.gfx.cameraToObject, math.max(random_float(0.835, 0.927), math.min(math.abs(m.forwardVel) / 25, random_float(1.75, 2))))
        end
    elseif m.actionArg == 3 then
        if m.actionTimer == 0 then
            play_sound(SOUND_ACTION_SWIM_FAST, m.marioObj.header.gfx.cameraToObject)
        end

        if animE and m.marioObj.header.gfx.animInfo.animID == CHAR_ANIM_SWIM_PART1 then
            m.actionState = 1
        end

        set_mario_animation(m, (m.actionState == 1 and CHAR_ANIM_SWIM_PART2 or CHAR_ANIM_SWIM_PART1))
    end

    if Lheld then
        mario_set_forward_vel(m, math.max(12, m.forwardVel - 1))
    end

    if (m.controller.buttonDown & (m.actionArg >= 1 and m.actionArg ~= 3 and B_BUTTON or A_BUTTON)) == 0 then
        set_mario_action(m, ACT_SWIMMING_END, 0)
    elseif not Lheld then
        mario_set_forward_vel(m, math.min(m.forwardVel + 0.07, 64))
    end

    m.actionTimer = m.actionTimer + 1
end

local function act_water_ground_pound(m)--[14] (1) WATER GROUND POUND
    local waterResult = perform_water_step(m)
    local e = gMarioStateExtras[m.playerIndex]
    local s = gPlayerSyncTable[m.playerIndex]
    local bodyTilt = math.sin(m.actionTimer * 0.164) * 0x650
    local soundSpeed = math.min(3, math.max(0.1, math.abs(m.vel.y) / 30))
    local zHeld = (m.input & INPUT_Z_DOWN) ~= 0
    local animE = is_anim_past_end(m) ~= 0

    m.forwardVel = 0
    m.faceAngle.z = 0
    m.vel.x = 0
    m.vel.z = 0

    if m.actionTimer == 0 then    
        if m.actionArg == 1 then
            e.spinSpeed = 1
            play_sound_with_freq_scale(SOUND_OBJ_DIVING_INTO_WATER, m.marioObj.header.gfx.cameraToObject, 0.73)
            m.actionState = 1
        else
            m.actionState = 0
            m.faceAngle.x = 0 
            m.vel.y = 0
            set_mario_animation(m, CHAR_ANIM_START_GROUND_POUND)
            set_anim_to_frame(m, 0)
            play_sound(SOUND_GENERAL_SWISH_WATER, m.marioObj.header.gfx.cameraToObject)
        end
        m.marioBodyState.allowPartRotation = 1  
        e.animTimer = 0
        e.velSpeed = 50 + (m.actionArg == 1 and 10 or 0) 
        e.WGPTimer = 15
    end

    if m.actionState == 0 then
        m.vel.y = math.max(m.vel.y + 0.75, 3.5)
    end

    if m.actionArg == 1 and e.driWater then
        if m.actionState == 3 then
            e.spinSpeed = e.spinSpeed * 0.78
            e.spinAngle = e.spinAngle * 0.74
        else
            e.spinAngle = e.spinAngle + 0x2500
            m.marioBodyState.handState = MARIO_HAND_OPEN
            m.marioBodyState.eyeState = MARIO_EYES_LOOK_DOWN
            play_sound_with_freq_scale(SOUND_AIR_HEAVEHO_MOVE, m.marioObj.header.gfx.cameraToObject, soundSpeed)
        end

        m.marioObj.header.gfx.angle.y = limit_angle(m.faceAngle.y + e.spinAngle)
    else
        if m.marioObj.header.gfx.animInfo.animID ~= CHAR_ANIM_BREAKDANCE then
            m.marioBodyState.torsoAngle.x = bodyTilt
            m.marioBodyState.torsoAngle.z = bodyTilt - 0x200
            m.marioBodyState.headAngle.x = -bodyTilt
        end
    end

    if m.actionArg ~= 1 and animE and m.marioObj.header.gfx.animInfo.animID == CHAR_ANIM_START_GROUND_POUND and m.actionTimer >= 1 then
        m.actionState = 1
    end

    if m.actionState == 1 then
        e.spinSpeed = 1
        set_mario_animation(m, CHAR_ANIM_GROUND_POUND)
        if e.driWater then
            smlua_anim_util_set_animation(m.marioObj, "drill_down")
        end

        if m.actionArg ~= 1 then
            play_mario_sound(m, 0, CHAR_SOUND_GROUND_POUND_WAH)
        end
        play_sound_with_freq_scale(SOUND_GENERAL_MOVING_WATER, m.marioObj.header.gfx.cameraToObject, 2)
        m.actionState = 2
    end

    if (m.input & INPUT_B_PRESSED) ~= 0 then--WATER DIVE
        if m.actionState ~= 3 then
            e.spinCooldown = 5
        end
        e.driWater = false
        return set_mario_action(m, (m.actionState == 3 and ACT_STAR_SWIM or ACT_FLUTTER_KICK), (m.actionState == 3 and 0 or 1))
    end

    if s.swapWaterSet and m.controller.buttonPressed & X_BUTTON ~= 0 and m.actionState == 3 then
        e.driWater = false
        return set_mario_action(m, ACT_STAR_SWIM, 0)
    end

    if m.actionState == 2 then  
        if e.WGPTimer > 0 or zHeld then
            if zHeld then
                e.WGPTimer = 5
                e.velSpeed = math.min(e.velSpeed + 0.08, 70)
            end
            m.vel.y = -e.velSpeed
        else
            set_mario_animation(m, CHAR_ANIM_BREAKDANCE)
            smlua_anim_util_set_animation(m.marioObj, "water_pound_hover")
            m.actionState = 3
        end     

        if not zHeld then
            e.WGPTimer = math.max(0, e.WGPTimer - 1)
        end
        e.animTimer = e.animTimer + 1
    elseif m.actionState == 3 then
        m.vel.y = math.min(m.vel.y + 5, 0)
        m.marioBodyState.handState = MARIO_HAND_OPEN

        if (m.input & INPUT_A_PRESSED) ~= 0 then
            e.driWater = false
            return set_mario_action(m, ACT_BREASTSTROKE, 0)
        end

        if m.marioObj.header.gfx.animInfo.animFrame == 20 then
            e.driWater = false
            return set_mario_action(m, ACT_WATER_IDLE, 0)
        end  
    end

    if waterResult == WATER_STEP_HIT_FLOOR and m.actionState >= 2 then
        return set_mario_action(m, ACT_WATER_GROUND_POUND_LAND, 0)
    end

    if m.actionState >= 2 then
        play_sound_with_freq_scale(SOUND_ENV_WATER, m.marioObj.header.gfx.cameraToObject, soundSpeed)
    end

    set_mario_particle_flags(m, (m.actionTimer == 0 and m.actionArg == 1 and PARTICLE_WATER_SPLASH or 0) | (m.vel.y <= -5 and m.actionTimer % 4 == 0 and PARTICLE_PLUNGE_BUBBLE or 0) | ((m.actionState == 2 and e.animTimer < 10 or m.vel.y >= 57) and PARTICLE_DUST or 0), 0)
    set_swimming_at_surface_particles(m, PARTICLE_IDLE_WATER_WAVE | (m.actionTimer % 2 == 0 and PARTICLE_SHALLOW_WATER_WAVE or 0))
    m.actionTimer = m.actionTimer + 1
end

local function act_water_ground_pound_land(m)--[14] (2) WATER GROUND POUND LAND
    local e = gMarioStateExtras[m.playerIndex]
    local s = gPlayerSyncTable[m.playerIndex]
    local zHeld = (m.input & INPUT_Z_DOWN) ~= 0
    local waterStep = perform_water_step(m)
    local spInput = s.swapWaterSet and (m.controller.buttonPressed & X_BUTTON) ~= 0 or not s.swapWaterSet and (m.input & INPUT_B_PRESSED) ~= 0
    local puInput = s.swapWaterSet and (m.input & INPUT_B_PRESSED) ~= 0 or not s.swapWaterSet and (m.controller.buttonPressed & X_BUTTON) ~= 0

    if m.actionTimer == 0 then
        play_sound(SOUND_ACTION_TERRAIN_HEAVY_LANDING, m.marioObj.header.gfx.cameraToObject)
        set_mario_animation(m, CHAR_ANIM_GROUND_POUND_LANDING)
        smlua_anim_util_set_animation(m.marioObj, e.driWater and "drill_down_to_pound" or "water_pound_land")
        set_mario_particle_flags(m, PARTICLE_HORIZONTAL_STAR | PARTICLE_MIST_CIRCLE, 0)
        if (m.playerIndex == 0) then 
            set_camera_shake_from_hit(SHAKE_GROUND_POUND)
        end
        e.driWater = false
    end

    if waterStep ~= WATER_STEP_HIT_FLOOR and zHeld then
        return set_mario_action(m, ACT_WATER_GROUND_POUND, 1)
    end

    if (m.input & INPUT_A_PRESSED) ~= 0 then
        return set_mario_action(m, (m.actionTimer < 8 and ACT_WATER_POUND_JUMP or ACT_BREASTSTROKE), 0)--WATER POUND JUMP
    end

    if m.actionTimer >= 10 then
        m.marioBodyState.handState = MARIO_HAND_OPEN

        if spInput then
            return set_mario_action(m, ACT_STAR_SWIM, 0)
        end

        if puInput then
            return set_mario_action(m, ACT_WATER_PUNCH, 0)
        end

        if m.actionTimer >= 19 then
            return set_mario_action(m, ACT_WATER_IDLE, 0)
        end
    end

    m.actionTimer = m.actionTimer + 1
end
    
local function act_water_pound_jump(m)--[15] WATER POUND JUMP
    local waterStep = perform_water_step(m)
    local waterSurface = (m.pos.y + 1.5 >= m.waterLevel - 80) 
    local soundSpeed = math.max(2, math.floor(300 / math.max(math.abs(m.vel.y), 1)))
    local s = gPlayerSyncTable[m.playerIndex]
    local spInput = s.swapWaterSet and (m.controller.buttonPressed & X_BUTTON) ~= 0 or not s.swapWaterSet and (m.input & INPUT_B_PRESSED) ~= 0
    local puInput = s.swapWaterSet and (m.input & INPUT_B_PRESSED) ~= 0 or not s.swapWaterSet and (m.controller.buttonPressed & X_BUTTON) ~= 0
    local animE = is_anim_at_end(m) ~= 0

    if m.actionTimer == 0 then
        m.faceAngle.y = m.intendedYaw
        m.vel.y = 100
        play_sound(SOUND_GENERAL_BOING2, m.marioObj.header.gfx.cameraToObject)
        set_mario_animation(m, CHAR_ANIM_FORWARD_SPINNING)
    elseif m.actionTimer == 8 then
        stop_sounds_from_source(m.marioObj.header.gfx.cameraToObject)
    end
    
    if m.actionState == 0 then
        m.vel.y = math.max(0, m.vel.y - 2.38)
        m.faceAngle.x = 0x2500

        if m.actionTimer % 8 == 0 and m.marioObj.header.gfx.animInfo.animID ~= CHAR_ANIM_TRIPLE_JUMP_FLY then
            play_sound_with_freq_scale(SOUND_GENERAL_SWISH_WATER, m.marioObj.header.gfx.cameraToObject, random_float(0.988, 1.45))
        end
        play_sound_with_freq_scale(SOUND_ENV_WATER, m.marioObj.header.gfx.cameraToObject, soundSpeed)

        if m.vel.y < 30 or waterStep == WATER_STEP_HIT_CEILING then
            set_mario_animation(m, CHAR_ANIM_TRIPLE_JUMP_FLY)
            smlua_anim_util_set_animation(m.marioObj, "water_jump_end")
        end
    elseif m.actionState == 1 then
        m.vel.y = math.min(m.vel.y + 1, 0)
        m.faceAngle.x = 0
    end

    if waterStep == WATER_STEP_HIT_CEILING then
        m.vel.y = math.max(-m.vel.y, -20)
        play_sound(SOUND_ACTION_BONK, m.marioObj.header.gfx.cameraToObject)
        m.actionState = 1
    end

    if waterSurface then--Reaches the water surface.
        m.vel.y = 64--Will be putting this into Special Triple Jump action later.
        play_sound_with_freq_scale(SOUND_OBJ_DIVING_INTO_WATER, m.marioObj.header.gfx.cameraToObject, 1.38)
        return set_mario_action(m, ACT_SPECIAL_TRIPLE_JUMP, 1)
    end
        
    if m.marioObj.header.gfx.animInfo.animID == CHAR_ANIM_TRIPLE_JUMP_FLY then
        m.marioBodyState.handState = MARIO_HAND_OPEN

        if spInput then
            return set_mario_action(m, ACT_STAR_SWIM, 0)
        end

        if puInput then
            return set_mario_action(m, ACT_WATER_PUNCH, 0)
        end

        if m.vel.y >= 0 then
            if (m.controller.buttonDown & A_BUTTON) ~= 0 then
                return set_mario_action(m, ACT_FLUTTER_KICK, 3)
            end

            if animE then
                return set_mario_action(m, ACT_WATER_IDLE, 0)
            end
        end
    end

    update_mario_control_speed(m, 32, 0.78, true, 1275, -8, false, 0, 0)
    set_swimming_at_surface_particles(m, (m.forwardVel == 0 and PARTICLE_IDLE_WATER_WAVE or PARTICLE_WAVE_TRAIL))
    set_mario_particle_flags(m, (waterStep == WATER_STEP_HIT_CEILING and PARTICLE_HORIZONTAL_STAR or 0) | (m.actionTimer % 8 == 0 and m.marioObj.header.gfx.animInfo.animID ~= CHAR_ANIM_TRIPLE_JUMP_FLY and PARTICLE_MIST_CIRCLE or 0) | (m.vel.y >= 20 and PARTICLE_DUST or 0) | (m.vel.y >= 10 and m.actionTimer % 2 == 0 and PARTICLE_PLUNGE_BUBBLE or 0) , 0)

    if (m.input & INPUT_Z_PRESSED) ~= 0 then
        return set_mario_action(m, ACT_WATER_GROUND_POUND, 0)
    end

    m.actionTimer = m.actionTimer + 1
end

function act_dive_slide(m)--SUNSHINE DIVE SLIDE / BODY SLAM
    common_slide_action(m, ACT_STOMACH_SLIDE_STOP , ACT_FREEFALL, CHAR_ANIM_DIVE);
    local e = gMarioStateExtras[m.playerIndex]
    local s = gPlayerSyncTable[m.playerIndex]
    
    local flatSurface = math.abs(m.floorAngle) < 0x1000
    local flaSurDX = m.floor.normal.y >= 0.99985
    local steepness = math.sqrt(m.floor.normal.x * m.floor.normal.x + m.floor.normal.z * m.floor.normal.z)
    local upHill = math.abs((m.floorAngle - m.slideYaw + 0x8000) % 0x10000 - 0x8000) > 0x4000

    if (m.marioObj.collidedObjInteractTypes & INTERACT_GRABBABLE) ~= 0 and mario_check_object_grab(m) then
        local mColObj = mario_get_collided_object(m, INTERACT_GRABBABLE)
        local Browser = obj_get_first_with_behavior_id(id_bhvBowser)

        local dx = mColObj.oPosX - m.pos.x
        local dz = mColObj.oPosZ - m.pos.z
        local dAngObj = atan2s(dz, dx) - m.faceAngle.y

        if dAngObj >= -0x2AAA and dAngObj <= 0x2AAA then
            m.usedObj = mColObj
            if (m.usedObj.oInteractionSubtype & INT_SUBTYPE_GRABS_MARIO) == 0 and not obj_check_hitbox_overlap(m.marioObj, Browser) then
                mario_grab_used_object(m)

                if m.heldObj ~= nil then
                    m.marioBodyState.grabPos = GRAB_POS_LIGHT_OBJ
                end
            end
        end
    end

    if m.forwardVel <= 13 and m.wall ~= nil then--bonk
        e.ssWaterSpeed = 0
        e.isWaterSliding = false
        mario_set_forward_vel(m, -10)
        set_mario_particle_flags(m, PARTICLE_VERTICAL_STAR, 0)
        play_sound(((m.flags & MARIO_METAL_CAP) ~= 0 and SOUND_ACTION_METAL_BONK or SOUND_ACTION_BONK), m.marioObj.header.gfx.cameraToObject)
        set_mario_action(m, ACT_BACKWARD_GROUND_KB, 0)
        return
    end

    e.ssCooldown = detect_slope_cooldown(m, true, true, e.ssCooldown, 30)

    if (m.input & (INPUT_A_PRESSED)) ~= 0 or not s.usingHybird and (m.input & (INPUT_B_PRESSED)) ~= 0 then
        e.ssWaterSpeed = 0
        e.isWaterSliding = false
        queue_rumble_data_mario(m, 5, 80)
        set_mario_action(m, (m.forwardVel > 0.0) and ACT_FORWARD_ROLLOUT or ACT_BACKWARD_ROLLOUT, 0)
        return
    elseif (m.input & INPUT_B_PRESSED) ~= 0 and e.ssCooldown == 0 and s.usingHybird then--constant diving
        local storeVel = m.forwardVel
        local diveSpeed = upHill and (m.floor.type == SURFACE_CLASS_VERY_SLIPPERY or m.area.terrainType == TERRAIN_SLIDE) and not flatSurface and 8 or 20
        m.vel.y = diveSpeed
        set_anim_to_frame(m, 8)
        set_mario_action(m, ACT_DIVE, 1)
        mario_set_forward_vel(m, math.min((e.isWaterSliding and e.ssWaterSpeed or m.area.terrainType == TERRAIN_SLIDE and not flaSurDX and not upHill and math.max(storeVel, 80) or 50), storeVel + diveSpeed / (1 + steepness * 2)))
        return
    elseif (m.input & INPUT_Z_DOWN) ~= 0 and m.forwardVel >= 20 then--transition to an roll if you have enough speed.
        return set_mario_action(m, ACT_ROLL, 0)
    end

    play_mario_landing_sound_once(m, SOUND_ACTION_TERRAIN_BODY_HIT_GROUND)

    if (m.floor.type ~= SURFACE_WATER and m.floor.type ~= SURFACE_FLOWING_WATER) then
        e.ssWaterSpeed = 0
        e.isWaterSliding = false
    end

    if (m.pos.y <= m.waterLevel) and m.forwardVel >= 0 and s.usingHybird then--Sliding on water
        local yawDiff = ((m.intendedYaw - m.faceAngle.y + 0x8000) & 0xFFFF) - 0x8000
        m.forwardVel = math.min(m.forwardVel + (math.abs(yawDiff) > 0x4000 and -1 or 0.5), 80)
        e.ssWaterSpeed = m.forwardVel
        e.isWaterSliding = true
        m.faceAngle.y = m.faceAngle.y + math.max(-0x350, math.min(yawDiff / 3, 0x350))
        set_mario_particle_flags(m, PARTICLE_SHALLOW_WATER_WAVE | PARTICLE_WAVE_TRAIL, 0)

        mario_set_forward_vel(m, m.forwardVel)
    elseif (update_sliding(m, 1) and m.forwardVel <= 4.0) then
        e.ssWaterSpeed = 0
        e.isWaterSliding = false
        mario_set_forward_vel(m, 0.0)
        set_mario_action(m, ACT_STOMACH_SLIDE_STOP, 0)
    end

    m.actionTimer = m.actionTimer + 1
end

--figure out on how to gain speed off slopes but also not too crazy neither off very steep, flatish slopes, slippery, and terrain slopes.
function act_special_triple_jump(m)--REWORK SPECIAL TRIPLE JUMP
    local e = gMarioStateExtras[m.playerIndex]
    local stepResult = perform_air_step(m, 0)
    local fromPound = (m.prevAction == ACT_SPECIAL_GROUND_POUND_LAND and true or false)
    m.peakHeight = m.pos.y--No scream

    if m.actionTimer == 0 and not fromPound then
        set_character_animation(m, CHAR_ANIM_FORWARD_SPINNING)
        if not e.fromSTJ then
            e.touchGround = 0
            if e.twirlSFX ~= 1 then
                play_character_sound_offset(m, CHAR_SOUND_YAHOO_WAHA_YIPPEE, math.random(0, 4) << 16)
            end
        end
        play_sound_with_freq_scale(SOUND_GENERAL_ENEMY_ALERT1, m.marioObj.header.gfx.cameraToObject, 1.3)
        m.actionState = 0
        e.fromSTJ = false
        e.poundTimer = 5
    elseif m.actionTimer == 1 then
        e.twirlSFX = 0
    end

    if (m.input & INPUT_B_PRESSED) ~= 0 then
        return set_mario_action(m, ACT_DIVE, 0);
    end

    if (m.input & INPUT_Z_PRESSED) ~= 0 then
        return set_mario_action(m, ((m.actionArg == 1 or e.SRollTimer == 0) and ACT_GROUND_POUND or ACT_SPECIAL_GROUND_POUND), 0);
    end
    
    if (m.input & INPUT_A_DOWN) ~= 0 and m.actionArg ~= 1 and m.marioObj.header.gfx.animInfo.animID ~= CHAR_ANIM_TRIPLE_JUMP then
        e.SRollTimer = 30
        if e.SRollJump < 30 then
            e.SRollJump = e.SRollJump + 1
        end
    end

    update_air_without_turn(m);

    if stepResult == AIR_STEP_LANDED then
        if (m.floor.type == SURFACE_INSTANT_QUICKSAND) or (m.floor.type == SURFACE_INSTANT_MOVING_QUICKSAND) then
            set_mario_action(m, ACT_QUICKSAND_DEATH, 0)
            return
        elseif m.floor.type == SURFACE_BURNING then
            hurt_and_set_mario_action(m, ACT_LAVA_BOOST, 0, 12)
            return
        end
        
        m.vel.y = 42 + (e.SRollTimer > 0 and e.SRollJump or 0)

        if e.touchGround < 2 then
            e.touchGround = e.touchGround + 1
        end
        
        if e.SRollTimer ~= 0 then
            play_sound_with_freq_scale((e.SRollJump > 25 or e.poundTimer > 4) and SOUND_GENERAL_BOING2 or SOUND_GENERAL_BOING1, m.marioObj.header.gfx.cameraToObject, random_float(0.99, 1.2))
            play_sound(SOUND_ACTION_PAT_BACK, m.marioObj.header.gfx.cameraToObject)
            e.SRollJump = 0
        end
        play_mario_landing_sound(m, SOUND_ACTION_TERRAIN_LANDING)

        if m.vel.y >= 0 and e.SRollTimer == 0 then
            set_mario_action(m, ACT_TRIPLE_JUMP_LAND, 0)
        else
            m.squishTimer = 3
        end
    end

    if fromPound and e.poundTimer < 4 then
        m.vel.y = m.vel.y + 5
        e.SRollTimer = 30
    end

    e.poundTimer = e.poundTimer + 1
    
    if stepResult == AIR_STEP_HIT_WALL then--SPECIAL WALL JUMP
        if e.touchGround < 1 and m.actionArg ~= 1 then
            e.fromSTJ = true
            return set_mario_action(m, ACT_AIR_HIT_WALL, 0)
        else
            mario_bonk_reflection(m, false)
        end
    end

    if m.vel.y > 0 or e.SRollTimer > 0 then
        play_flip_sounds(m, 2, 3, 17)
    else
        e.SRollJump = 0
        set_character_animation(m, CHAR_ANIM_TRIPLE_JUMP)
        if m.actionState ~= 3 then
            set_anim_to_frame(m, 10)
            m.actionState = 3
        end
    end

    local yawDiff = ((m.intendedYaw - m.faceAngle.y + 0x8000) & 0xFFFF) - 0x8000
    m.faceAngle.y = m.faceAngle.y + math.max(-0x300, math.min(yawDiff / 3, 0x300))
    if m.intendedMag > 0 then
        local speedYaw = (m.intendedYaw - m.faceAngle.y)
        mario_set_forward_vel(m, math.max(math.min(m.forwardVel + (math.abs(speedYaw) > 0x4000 and -0.7 or 0.1), 140), -20))
    end
    set_mario_particle_flags(m, (m.actionArg == 1 and m.actionTimer == 0 and PARTICLE_WATER_SPLASH or 0) | (m.actionArg ~= 1 and PARTICLE_SPARKLES or 0) | (m.vel.y > 0 and PARTICLE_DUST or 0), 0)

    m.actionTimer = m.actionTimer + 1
end

local function act_special_ground_pound(m)--SPECIAL GROUND POUND
    local e = gMarioStateExtras[m.playerIndex]
    local stepResult = perform_air_step(m, 0)
    local yawDiff = ((m.intendedYaw - m.faceAngle.y + 0x8000) & 0xFFFF) - 0x8000

    m.faceAngle.y = m.faceAngle.y + math.max(-0x300, math.min(yawDiff / 3, 0x300))
    play_flip_sounds(m, 2, 3, 17)

    if m.actionTimer == 0 then
        play_mario_sound(m, SOUND_GENERAL_SWISH_AIR, CHAR_SOUND_GROUND_POUND_WAH)
        e.poundTimer = 0
    end
    m.vel.y = -100
    set_mario_particle_flags(m, PARTICLE_DUST | PARTICLE_BREATH, 0)

    if stepResult == AIR_STEP_LANDED then
        set_mario_action(m, ACT_SPECIAL_GROUND_POUND_LAND, 0)
    end
    
    m.actionTimer = m.actionTimer + 1
end

local function act_special_ground_pound_land(m)--SPECIAL GROUND POUND LAND
    local stepResult = perform_ground_step(m)

    if stepResult == GROUND_STEP_NONE then
        m.squishTimer = 5
        poundSFXs = {SOUND_GENERAL_SHORT_POUND1, SOUND_GENERAL_SHORT_POUND2, SOUND_GENERAL_SHORT_POUND3, SOUND_GENERAL_SHORT_POUND4, SOUND_GENERAL_SHORT_POUND5, SOUND_GENERAL_SHORT_POUND6}
        play_sound(poundSFXs[math.random(1, #poundSFXs)], m.marioObj.header.gfx.cameraToObject)
        set_mario_particle_flags(m, PARTICLE_HORIZONTAL_STAR | PARTICLE_MIST_CIRCLE, 0)
    end

    set_mario_action(m, ACT_SPECIAL_TRIPLE_JUMP, 1)
end

function act_grabbed(m)--ESCAPE OUT OF AN GRAB
    local e = gMarioStateExtras[m.playerIndex]
    local anaDir = 0

    if (m.marioObj.oInteractStatus & INT_STATUS_MARIO_UNK2) == 0 then--perform to escape
        if m.actionTimer == 0 then
            m.actionArg = 0--remove vanilla niche escape grab
            set_character_animation(m, CHAR_ANIM_BEING_GRABBED)
        end

        if m.heldObj ~= 0 then
            mario_drop_held_object(m)
        end

        if m.usedObj ~= nil then
            m.heldByObj = m.usedObj
        end

        if m.heldByObj ~= nil then
            m.marioObj.header.gfx.pos.x = m.heldByObj.oPosX + 100 * sins(m.heldByObj.oMoveAngleYaw) + 1 * coss(m.heldByObj.oMoveAngleYaw)
            m.marioObj.header.gfx.pos.z = m.heldByObj.oPosZ + 100 * coss(m.heldByObj.oMoveAngleYaw) - 1 * sins(m.heldByObj.oMoveAngleYaw)
            m.marioObj.header.gfx.pos.y = m.heldByObj.oPosY + 50
            m.marioObj.header.gfx.angle.y = m.heldByObj.oMoveAngleYaw
            m.faceAngle.y = m.heldByObj.oMoveAngleYaw

            vec3f_copy(m.pos, m.marioObj.header.gfx.pos)
        end

        if math.abs(m.controller.stickX) > math.abs(m.controller.stickY) then
            if m.controller.stickX > 30 then
                anaDir = 1
            elseif m.controller.stickX < -30 then
                anaDir = 2
            end
        else
            if m.controller.stickY > 30 then
                anaDir = 3
            elseif m.controller.stickY < -30 then
                anaDir = 4
            end
        end

        if anaDir ~= 0 and anaDir ~= e.lastAnaDir then
            e.grabStruggle = true
            e.lastAnaDir = anaDir
        elseif e.lastAnaDir == anaDir then
            e.grabStruggle = false
        elseif anaDir == 0 then
            e.lastAnaDir = 0
        end

        if e.animTimer == 8 and e.grabEscape >= 1 then
            set_character_animation(m, CHAR_ANIM_BEING_GRABBED)
        end

        if (m.input & INPUT_A_PRESSED) ~= 0 or (m.input & INPUT_B_PRESSED) ~= 0 or e.grabStruggle then
            if e.grabEscape <= 33 then
                e.animTimer = 0
                e.grabEscape = e.grabEscape + 1

                if e.nexAnim >= 3 then
                    e.nexAnim = 1
                else
                    e.nexAnim = e.nexAnim + 1
                end

                poundSFXs = {SOUND_GENERAL_SHORT_POUND1, SOUND_GENERAL_SHORT_POUND2, SOUND_GENERAL_SHORT_POUND3, SOUND_GENERAL_SHORT_POUND4, SOUND_GENERAL_SHORT_POUND5, SOUND_GENERAL_SHORT_POUND6}
                play_sound_with_freq_scale(poundSFXs[math.random(1, #poundSFXs)], m.marioObj.header.gfx.cameraToObject, random_float(0.63, 1.33))

                strugAnim_v = {CHAR_ANIM_FIRST_PUNCH, CHAR_ANIM_SECOND_PUNCH, CHAR_ANIM_AIR_KICK}
                strugAnim = {"struggle1", "struggle2", "struggle3"}
                m.marioObj.header.gfx.animInfo.animFrame = 0
                set_character_animation(m, strugAnim_v[e.nexAnim])
                smlua_anim_util_set_animation(m.marioObj, strugAnim[e.nexAnim])

                if e.grabEscape > 1 and m.playerIndex == 0 then
                    play_sound_with_freq_scale(SOUND_MENU_YOSHI_GAIN_LIVES, m.marioObj.header.gfx.cameraToObject, (e.grabEscape / 100) + 0.98)
                    queue_rumble_data_mario(m, 1, 30)
                    set_camera_shake_from_hit(SHAKE_SHOCK)
                end

                if e.grabEscape > 0 and e.grabEscape % 8 == 0 then
                    strugVoices = {CHAR_SOUND_EEUH, CHAR_SOUND_UH, CHAR_SOUND_HRMM}
                    selVoice = math.random(1, #strugVoices)
                    m.flags = m.flags & ~MARIO_MARIO_SOUND_PLAYED
                    play_mario_sound(m, 0, strugVoices[selVoice])
                end
            else
                play_sound_with_freq_scale(SOUND_GENERAL_RACE_GUN_SHOT, m.marioObj.header.gfx.cameraToObject, 2)
                queue_rumble_data_mario(m, 5, 10)
                e.grabEscape = 0
                e.grabStruggle = false
                e.lastAnaDir = 0
                m.pos.x = m.heldByObj.oPosX + 215 * sins(m.heldByObj.oMoveAngleYaw) + 1 * coss(m.heldByObj.oMoveAngleYaw)
                m.pos.z = m.heldByObj.oPosZ + 215 * coss(m.heldByObj.oMoveAngleYaw) - 1 * sins(m.heldByObj.oMoveAngleYaw)
                m.pos.y = m.heldByObj.oPosY + 120
                m.vel.y = 50
                m.forwardVel = 8
                m.heldByObj = nil
                m.usedObj = nil
                m.flags = m.flags & ~MARIO_MARIO_SOUND_PLAYED
                play_mario_sound(m, SOUND_ACTION_UNSTUCK_FROM_GROUND, CHAR_SOUND_HAHA)
                set_mario_particle_flags(m, PARTICLE_HORIZONTAL_STAR | PARTICLE_MIST_CIRCLE, 0)
                set_mario_action(m, ACT_GRABBED_JUMP, 0)

                return
            end
        end
    else--failed to escape
        if m.usedObj ~= nil then
            m.faceAngle.y = m.usedObj.oMoveAngleYaw
        end
        m.heldByObj = nil
        m.usedObj = nil

        set_mario_action(m, (m.forwardVel >= 0 and ACT_THROWN_FORWARD or ACT_THROWN_BACKWARD), 0)
        return 0
    end

    e.animTimer = e.animTimer + 1
    m.actionTimer = m.actionTimer + 1
end

local function act_grabbed_jump(m)
    stepResult = common_air_action_step(m, ACT_FORWARD_AIR_KB, CHAR_ANIM_SINGLE_JUMP, AIR_STEP_CHECK_LEDGE_GRAB | AIR_STEP_CHECK_HANG)

    if stepResult == AIR_STEP_LANDED then
        check_fallHeight(m, nil, nil, ACT_JUMP_LAND, 0)
    end
end

function check_hold_conditions(m)
    if (m.input & INPUT_UNKNOWN_10) ~= 0 then
        return drop_and_set_mario_action(m, ACT_SHOCKWAVE_BOUNCE, 0)
    end

    if (m.input & INPUT_OFF_FLOOR) ~= 0 then
        return drop_and_set_mario_action(m, ACT_FREEFALL, 0)
    end

    if m.quicksandDepth > 30.0 then
        return drop_and_set_mario_action(m, ACT_IN_QUICKSAND, 0)
    end
end

function do_up_action(m)
    local e = gMarioStateExtras[m.playerIndex]
    m.marioBodyState.allowPartRotation = 1

    if (m.controller.buttonDown & L_TRIG) ~= 0 then
        m.marioBodyState.eyeState = MARIO_EYES_LOOK_UP
        e.syncedHeadAngle.x = math.max(e.syncedHeadAngle.x - 0x0150, -0x1800)
    else
        e.syncedHeadAngle.x = e.syncedHeadAngle.x + (0 - e.syncedHeadAngle.x) * 0.15
    end

    if m.action ~= ACT_HOLD_WALKING then
        m.marioBodyState.headAngle.x = e.syncedHeadAngle.x
    end
end

function act_hold_idle(m)--IDLE WHILE HOLDING AN OBJECT
    if m.heldObj == nil then
        return set_mario_action(m, ACT_IDLE, 0)
    elseif m.actionTimer == 0 then
        set_character_animation(m, CHAR_ANIM_IDLE_WITH_LIGHT_OBJ)
    end
    
    if get_id_from_behavior(m.heldObj.behavior) == id_bhvJumpingBox then
        return set_mario_action(m, ACT_CRAZY_BOX_BOUNCE, 0)
    end

    if (m.input & INPUT_NONZERO_ANALOG) ~= 0 then
        m.faceAngle.y = m.intendedYaw
        return set_mario_action(m, ACT_HOLD_WALKING, 0)
    end

    if (m.input & INPUT_A_PRESSED) ~= 0 then
        return set_mario_action(m, ACT_HOLD_JUMP, 0)
    end

    if (m.input & INPUT_Z_PRESSED) ~= 0 then
        return set_mario_action(m, ACT_HOLD_CROUCH, 0)
    end

    if (m.input & INPUT_B_PRESSED) ~= 0 then
        return set_mario_action(m, ((m.controller.buttonDown & L_TRIG) ~= 0 and ACT_UP_THROW or ACT_THROWING), 0)
    end

    check_hold_conditions(m)
    do_up_action(m)
    stationary_ground_step(m)

    m.actionTimer = m.actionTimer + 1
end

function act_hold_jump(m)--JUMP WHILE HOLDING AN OBJECT
    local e = gMarioStateExtras[m.playerIndex]
    e.hObjJumps = 1
    
    if (m.marioObj.oInteractStatus & INT_STATUS_MARIO_DROP_OBJECT) ~= 0 then
        return drop_and_set_mario_action(m, ACT_FREEFALL, 0);
    end

    if (m.input & INPUT_Z_PRESSED) ~= 0 then
        return drop_and_set_mario_action(m, ACT_GROUND_POUND, 0)
    end

    if (m.input & INPUT_B_PRESSED) ~= 0 then
        return set_mario_action(m, ((m.controller.buttonDown & L_TRIG) ~= 0 and ACT_AIR_UP_THROW or ACT_AIR_THROW), 0)
    end

    do_up_action(m)
    play_mario_sound(m, SOUND_ACTION_TERRAIN_JUMP, 0);
    common_air_action_step(m, ACT_HOLD_JUMP_LAND, CHAR_ANIM_JUMP_WITH_LIGHT_OBJ, AIR_STEP_CHECK_LEDGE_GRAB);
end

function act_hold_jump_land(m)
    local e = gMarioStateExtras[m.playerIndex]

    m.doubleJumpTimer = 4
    do_up_action(m)
    play_mario_landing_sound_once(m, SOUND_ACTION_TERRAIN_LANDING)

    if (m.marioObj.oInteractStatus & INT_STATUS_MARIO_DROP_OBJECT) ~= 0 then
        return drop_and_set_mario_action(m, ACT_HOLD_JUMP_LAND_STOP, 0);
    end

    if (m.input & INPUT_Z_PRESSED) ~= 0 then
        return set_mario_action(m, ACT_HOLD_CROUCH, 0)
    end

    if (m.input & INPUT_B_PRESSED) ~= 0 then
        return set_mario_action(m, ((m.controller.buttonDown & L_TRIG) ~= 0 and ACT_UP_THROW or ACT_THROWING), 0)
    end

    if (m.input & INPUT_A_PRESSED) ~= 0 then
        return set_mario_action(m, (m.doubleJumpTimer ~= 0 and m.squishTimer == 0 and (m.forwardVel > 20.0 and e.hObjJumps == 2 and ACT_HOLD_TRIPLE_JUMP or e.hObjJumps == 1 and ACT_HOLD_DOUBLE_JUMP) or ACT_HOLD_JUMP), 0);
    end

    if (m.input & INPUT_OFF_FLOOR) ~= 0 then
        return set_mario_action(m, ACT_HOLD_FREEFALL, 0);
    end

    if (m.input & INPUT_ABOVE_SLIDE) ~= 0 then
        return set_mario_action(m, ACT_HOLD_BEGIN_SLIDING, 0);
    end

    if (m.input & INPUT_NONZERO_ANALOG) ~= 0 then
        return set_mario_action(m, ACT_HOLD_WALKING, 0);
    end

    landing_step(m, CHAR_ANIM_JUMP_LAND_WITH_LIGHT_OBJ, ACT_HOLD_IDLE) 
end

function act_hold_jump_land_stop(m)
    do_up_action(m)

    if (m.marioObj.oInteractStatus & INT_STATUS_MARIO_DROP_OBJECT) ~= 0 then
        return drop_and_set_mario_action(m, ACT_IDLE, 0)
    end

    if (m.input & INPUT_UNKNOWN_10) ~= 0 then
        return drop_and_set_mario_action(m, ACT_SHOCKWAVE_BOUNCE, 0)
    end

    if (m.input & (INPUT_NONZERO_ANALOG | INPUT_A_PRESSED | INPUT_OFF_FLOOR | INPUT_ABOVE_SLIDE)) ~= 0 then
        return check_common_hold_action_exits(m)
    end

    if (m.input & INPUT_Z_PRESSED) ~= 0 then
        return set_mario_action(m, ACT_HOLD_CROUCH, 0)
    end

    if (m.input & INPUT_B_PRESSED) ~= 0 then
        return set_mario_action(m, ((m.controller.buttonDown & L_TRIG) ~= 0 and ACT_UP_THROW or ACT_THROWING), 0)
    end

    landing_step(m, CHAR_ANIM_JUMP_LAND_WITH_LIGHT_OBJ, ACT_HOLD_IDLE);
end

function act_hold_double_jump(m)--DOUBLE JUMP WHILE HOLDING AN OBJECT
    local e = gMarioStateExtras[m.playerIndex]
    local stepResult = perform_air_step(m, AIR_STEP_CHECK_LEDGE_GRAB)

    if m.actionTimer == 0 then
        set_mario_y_vel_based_on_fspeed(m, 52, 0.25);
        play_mario_sound(m, SOUND_ACTION_TERRAIN_JUMP, CHAR_SOUND_HOOHOO);
        play_mario_landing_sound_once(m, SOUND_ACTION_TERRAIN_LANDING)
        set_mario_animation(m, CHAR_ANIM_DOUBLE_JUMP_RISE)
        smlua_anim_util_set_animation(m.marioObj, "double_jump_holding")
    elseif m.actionTimer == 1 then
        e.hObjJumps = 2
    end

    if stepResult == AIR_STEP_LANDED then
        return set_mario_action(m, ACT_HOLD_JUMP_LAND, 0)
    end

    if (m.marioObj.oInteractStatus & INT_STATUS_MARIO_DROP_OBJECT) ~= 0 then
        return drop_and_set_mario_action(m, ACT_DOUBLE_JUMP, 0);
    end

    if (m.input & INPUT_Z_PRESSED) ~= 0 then
        return drop_and_set_mario_action(m, ACT_GROUND_POUND, 0)
    end

    if (m.input & INPUT_B_PRESSED) ~= 0 then
        return set_mario_action(m, ((m.controller.buttonDown & L_TRIG) ~= 0 and ACT_AIR_UP_THROW or ACT_AIR_THROW), 0)
    end

    do_up_action(m)
    update_air_without_turn(m)

    m.actionTimer = m.actionTimer + 1
end

function act_hold_triple_jump(m)--TRIPLE JUMP WHILE HOLDING AN OBJECT
    local e = gMarioStateExtras[m.playerIndex]
    local stepResult = perform_air_step(m, AIR_STEP_CHECK_LEDGE_GRAB)

    if m.actionTimer == 0 then
        set_mario_y_vel_based_on_fspeed(m, 69, 0);
        play_character_sound_offset(m, CHAR_SOUND_YAHOO_WAHA_YIPPEE, math.random(0, 4) << 16)
        play_mario_landing_sound_once(m, SOUND_ACTION_TERRAIN_LANDING)
        set_mario_animation(m, CHAR_ANIM_TRIPLE_JUMP)
        smlua_anim_util_set_animation(m.marioObj, "triple_jump_holding")
    elseif m.actionTimer == 1 then
        e.hObjJumps = 0
    end

    if stepResult == AIR_STEP_LANDED then
        return set_mario_action(m, ACT_HOLD_JUMP_LAND, 0)
    end

    if (m.marioObj.oInteractStatus & INT_STATUS_MARIO_DROP_OBJECT) ~= 0 then
        return drop_and_set_mario_action(m, ACT_HOLD_JUMP_LAND_STOP, 0);
    end

    if (m.input & INPUT_Z_PRESSED) ~= 0 then
        return drop_and_set_mario_action(m, ACT_GROUND_POUND, 0)
    end

    if (m.input & INPUT_B_PRESSED) ~= 0 then
        return set_mario_action(m, ((m.controller.buttonDown & L_TRIG) ~= 0 and ACT_AIR_UP_THROW or ACT_AIR_THROW), 0)
    end

    do_up_action(m)
    update_air_without_turn(m)
    
    m.actionTimer = m.actionTimer + 1
end

local function tilt_body_holding(m, startYaw)
    local e = gMarioStateExtras[m.playerIndex]
    local dYaw = m.faceAngle.y - startYaw
    local sideRotate = -(dYaw * m.forwardVel / 12)
    local wardRotate = m.forwardVel * 170

    sideRotate = math.max(-0x1555, math.min(sideRotate, 0x1555))
    wardRotate = math.max(0, math.min(wardRotate, 0x1555))

    if m.marioObj.header.gfx.animInfo.animID == CHAR_ANIM_WALK_WITH_LIGHT_OBJ or m.marioObj.header.gfx.animInfo.animID == CHAR_ANIM_RUN_WITH_LIGHT_OBJ then
        m.marioBodyState.torsoAngle.z = approach_s32(m.marioBodyState.torsoAngle.z, sideRotate, 0x400, 0x400)
        m.marioBodyState.torsoAngle.x = approach_s32(m.marioBodyState.torsoAngle.x, wardRotate, 0x400, 0x400)
    else
        m.marioBodyState.torsoAngle.z = 0
        m.marioBodyState.torsoAngle.x = 0
    end

    m.marioBodyState.headAngle.x = approach_s32(m.marioBodyState.headAngle.x, math.max(-0x3800, math.min(-wardRotate + e.syncedHeadAngle.x, 0x3800)), 0x400, 0x400)
end

local function anim_and_audio_for_hold_running(m)
    local curSpeed = 0
    local magVel = math.max(m.intendedMag, m.forwardVel) / 1.5

    if curSpeed < 0x1000 then
        curSpeed = 0x1000
    end
    curSpeed = magVel * 0x10000

    if magVel < 6 then
        set_character_anim_with_accel(m, CHAR_ANIM_SLOW_WALK_WITH_LIGHT_OBJ, curSpeed)
        play_step_sound(m, 12, 62)
    elseif magVel < 10 then
        set_character_anim_with_accel(m, CHAR_ANIM_WALK_WITH_LIGHT_OBJ, curSpeed)
        play_step_sound(m, 12, 62)
    else
        set_character_anim_with_accel(m, CHAR_ANIM_RUN_WITH_LIGHT_OBJ, curSpeed / 2.5)
        play_step_sound(m, 10, 49)
    end
end

function act_hold_walking(m)--HOLDING AN OBJECT WHILE WALKING OR RUNNING
    local e = gMarioStateExtras[m.playerIndex]
    local stepResult = perform_ground_step(m)

    if m.heldObj == nil then
        return set_mario_action(m, ACT_IDLE, 0)
    elseif m.actionTimer == 0 then
        set_character_animation(m, CHAR_ANIM_IDLE_WITH_LIGHT_OBJ)
    end
    
    if get_id_from_behavior(m.heldObj.behavior) == id_bhvJumpingBox then
        return set_mario_action(m, ACT_CRAZY_BOX_BOUNCE, 0)
    end

    anim_and_audio_for_hold_running(m)
    tilt_body_holding(m, m.faceAngle.y)
    do_up_action(m)

    if (m.input & INPUT_A_PRESSED) ~= 0 then
        return set_mario_action(m, (m.doubleJumpTimer ~= 0 and m.squishTimer == 0 and (m.forwardVel > 20.0 and e.hObjJumps == 2 and ACT_HOLD_TRIPLE_JUMP or e.hObjJumps == 1 and ACT_HOLD_DOUBLE_JUMP) or ACT_HOLD_JUMP), 0);
    end

    if (m.input & INPUT_Z_PRESSED) ~= 0 then
        return set_mario_action(m, ACT_HOLD_CROUCH, 0)
    end

    if (m.input & INPUT_B_PRESSED) ~= 0 then
        return set_mario_action(m, ((m.controller.buttonDown & L_TRIG) ~= 0 and ACT_UP_THROW or ACT_THROWING), 0)
    end

    if (m.input & INPUT_ZERO_MOVEMENT) ~= 0 and (m.forwardVel <= 3) then
        return set_mario_action(m, ACT_HOLD_IDLE, 0);
    end

    if should_begin_sliding(m) ~= 0 then
        return set_mario_action(m, ACT_HOLD_BEGIN_SLIDING, 0);
    end

    update_walking_speed(m)

    if stepResult == GROUND_STEP_LEFT_GROUND then
        set_mario_action(m, ACT_HOLD_FREEFALL, 0)
    elseif stepResult == GROUND_STEP_HIT_WALL then
        if m.forwardVel > 16 then
            mario_set_forward_vel(m, 16)
        end
    end

    if m.intendedMag - m.forwardVel > 16 then
        set_mario_particle_flags(m, PARTICLE_DUST, 0)
    end

    m.actionTimer = m.actionTimer + 1
end

local function mario_throw_up_object(m)
    local e = gMarioStateExtras[m.playerIndex]

    if m.heldObj ~= nil then
        e.hObjTimer = 0
        obj_set_held_state(m.heldObj, get_behavior_from_id(id_bhvCarrySomething4))
        
        if m.marioBodyState then
            m.heldObj.oPosX = m.marioBodyState.heldObjLastPosition.x + 100 * sins(m.faceAngle.y)
            m.heldObj.oPosY = m.marioBodyState.heldObjLastPosition.y + 50
            m.heldObj.oPosZ = m.marioBodyState.heldObjLastPosition.z + 100 * coss(m.faceAngle.y)
            m.heldObj.oInteractStatus = INT_STATUS_MARIO_DROP_OBJECT
            m.marioBodyState.allowPartRotation = 0
            e.syncedHeadAngle.x = 0
        end

        m.heldObj.oMoveAngleYaw = m.faceAngle.y

        if m.heldObj.oSyncID ~= 0 then
            network_send_object(m.heldObj, true)
        end

        m.heldObj = nil
    end

    e.hObjTimer = e.hObjTimer + 1

    if e.curObj ~= nil then
        if e.hObjTimer <= 8 then
            e.curObj.oVelY = 48
            e.curObj.oForwardVel = m.forwardVel
            e.curObj.oMoveAngleYaw = m.faceAngle.y
            local objID = get_id_from_behavior(e.curObj.behavior)
            if objID == id_bhvBobomb then
                e.curObj.oAction = BOBOMB_ACT_LAUNCHED
            elseif objID == id_bhvMips then
                e.curObj.oHeldState = HELD_THROWN
                e.curObj.oGravity = 0.8
            end

            if e.curObj.oSyncID ~= 0 then
                if e.hObjTimer < 3 then
                    particle = {id_bhvMistCircParticleSpawner, id_bhvHorStarParticleSpawner}
                    for icle = 1, #particle do
                        spawn_sync_object(particle[icle], 0, e.curObj.oPosX, e.curObj.oPosY + 100, e.curObj.oPosZ, nil)
                    end
                end
                network_send_object(e.curObj, true)
            end
        end
    end
end

local function act_up_throw(m)--THROWING OBJECTS UP / UP THROW (GROUND)
    local e = gMarioStateExtras[m.playerIndex]

    if m.actionTimer == 0 then
        e.curObj = m.heldObj
        m.marioBodyState.allowPartRotation = 1
        set_character_animation(m, CHAR_ANIM_GROUND_KICK)
        play_mario_sound(m, SOUND_ACTION_THROW, CHAR_SOUND_WAH2)
    end

    m.marioBodyState.eyeState = MARIO_EYES_LOOK_UP
    e.syncedHeadAngle.x = e.syncedHeadAngle.x + (0 - e.syncedHeadAngle.x) * 0.15
    m.marioBodyState.headAngle.x = e.syncedHeadAngle.x

    if (m.input & INPUT_UNKNOWN_10) ~= 0 then
        return drop_and_set_mario_action(m, ACT_SHOCKWAVE_BOUNCE, 0)
    end

    if (m.input & INPUT_OFF_FLOOR) ~= 0 then
        return drop_and_set_mario_action(m, ACT_FREEFALL, 0)
    end

    if m.actionTimer == 6 then
        m.marioBodyState.allowPartRotation = 0
        e.syncedHeadAngle.x = 0
        play_sound(SOUND_ACTION_HIT, m.marioObj.header.gfx.cameraToObject)
        play_sound_with_freq_scale(SOUND_GENERAL_ENEMY_ALERT1, m.marioObj.header.gfx.cameraToObject, 1.5)
        queue_rumble_data_mario(m, 8, 100)
    elseif m.actionTimer > 6 then
        mario_throw_up_object(m)
    end
    
    animated_stationary_ground_step(m, CHAR_ANIM_GROUND_KICK, ACT_IDLE)

    m.actionTimer = m.actionTimer + 1
end

local function act_air_up_throw(m)
    local e = gMarioStateExtras[m.playerIndex]
    local stepResult = perform_air_step(m, AIR_STEP_CHECK_LEDGE_GRAB)

    update_air_without_turn(m)

    if m.actionTimer == 0 then
        e.curObj = m.heldObj
        m.marioBodyState.allowPartRotation = 1
        set_character_animation(m, CHAR_ANIM_AIR_KICK)
        play_mario_sound(m, SOUND_ACTION_THROW, CHAR_SOUND_WAH2)
    end

    m.marioBodyState.eyeState = MARIO_EYES_LOOK_UP
    e.syncedHeadAngle.x = e.syncedHeadAngle.x + (0 - e.syncedHeadAngle.x) * 0.15
    m.marioBodyState.headAngle.x = e.syncedHeadAngle.x

    if m.actionTimer == 6 then
        m.marioBodyState.allowPartRotation = 0
        e.syncedHeadAngle.x = 0
        play_sound(SOUND_ACTION_HIT, m.marioObj.header.gfx.cameraToObject)
        play_sound_with_freq_scale(SOUND_GENERAL_ENEMY_ALERT1, m.marioObj.header.gfx.cameraToObject, 1.5)
        queue_rumble_data_mario(m, 8, 100)
    elseif m.actionTimer > 6 then
        mario_throw_up_object(m)
        if stepResult == AIR_STEP_LANDED then
            set_mario_action(m, ACT_FREEFALL_LAND, 0)
        end
    end

    m.actionTimer = m.actionTimer + 1
end

local function act_hold_crouch(m)--CROUCHING HOLDING
    if m.actionTimer == 0 then
        set_character_animation(m, CHAR_ANIM_START_CROUCHING)
    end

    if (m.input & INPUT_Z_DOWN) ~= 0 then
        if (m.input & INPUT_B_PRESSED) ~= 0 then
            set_mario_action(m, ACT_PLACING_DOWN, 0)
        end
    else
        set_character_animation(m, CHAR_ANIM_STOP_CROUCHING)
    end

    if m.marioObj.header.gfx.animInfo.animID == CHAR_ANIM_START_CROUCHING and m.marioObj.header.gfx.animInfo.animFrame == 5 then
        set_character_animation(m, CHAR_ANIM_CROUCHING)
    elseif m.marioObj.header.gfx.animInfo.animID == CHAR_ANIM_STOP_CROUCHING and m.marioObj.header.gfx.animInfo.animFrame == 8 then
        return set_mario_action(m, ACT_HOLD_IDLE, 0)
    end

    mario_is_crouching(m)
    stationary_ground_step(m) 

    m.actionTimer = m.actionTimer + 1
end

function act_throwing(m)--THROWING AN OBJECT
    if m.actionTimer == 0 then
        thrObj = m.heldObj
    end
    
    if (m.input & INPUT_UNKNOWN_10) ~= 0 then
        return drop_and_set_mario_action(m, ACT_SHOCKWAVE_BOUNCE, 0)
    end

    if (m.input & INPUT_OFF_FLOOR) ~= 0 then
        return drop_and_set_mario_action(m, ACT_FREEFALL, 0)
    end

    if m.actionTimer == 7 then
        if (m.heldObj.oInteractionSubtype & INT_SUBTYPE_HOLDABLE_NPC) ~= 0 then
            thrObj.oPosY = thrObj.oPosY + 100--Can't get NPCs to be thrown since their oForwardVel gets reset.
        end
        mario_throw_held_object(m)
        play_character_sound_if_no_flag(m, CHAR_SOUND_WAH2, MARIO_MARIO_SOUND_PLAYED)
        play_sound_if_no_flag(m, SOUND_ACTION_THROW, MARIO_ACTION_SOUND_PLAYED)
        queue_rumble_data_mario(m, 3, 50)
    end

    animated_stationary_ground_step(m, CHAR_ANIM_GROUND_THROW, ACT_IDLE)

    m.actionTimer = m.actionTimer + 1
end

local function act_emote_sit(m)--EMOTE SIT
    local e = gMarioStateExtras[m.playerIndex]
    local s = gPlayerSyncTable[m.playerIndex]
    local step = perform_ground_step(m);

    --PANTING / LOW HEALTH VERSION
    if m.health < 0x300 or (m.input & INPUT_IN_POISON_GAS) ~= 0 then
        if e.isCoughing then
            m.marioBodyState.eyeState = MARIO_EYES_CLOSED
        else
            m.marioBodyState.eyeState = MARIO_EYES_HALF_CLOSED
        end
        s.coughTimer = s.coughTimer + 1
    end

    if m.actionTimer == 0 then
        e.isLaying = false
        m.actionState = 0
        if (m.input & INPUT_IN_POISON_GAS) ~= 0 then
            s.painFelt = 2
            e.coughMoments = {
            [25] = true,
            [35] = true,
            [50] = true,
            [58] = true,
            [71] = true,
            [80] = true
            }
        else
            e.coughMoments = {
            [225] = true,
            [235] = true,
            [250] = true,
            [258] = true,
            [271] = true,
            [280] = true
            }
        end
    end

    if s.coughTimer == 220 and (m.input & INPUT_IN_POISON_GAS) == 0 then
        s.painFelt = math.random(1, 2)
    end

    if e.coughMoments[s.coughTimer] then
        if s.coughTimer == 225 and s.painFelt == 1 then--PANTING
            play_character_sound_offset(m, CHAR_SOUND_PANTING, 1)
            set_mario_particle_flags(m, PARTICLE_BREATH, 0)
            e.isCoughing = true
        elseif s.painFelt == 2 then--COUGHING
            coughVoices = {CHAR_SOUND_COUGHING1, CHAR_SOUND_COUGHING2, CHAR_SOUND_COUGHING3}
            selVoice = math.random(1, #coughVoices)
            play_character_sound_offset(m, coughVoices[selVoice], 1)
            set_mario_particle_flags(m, PARTICLE_BREATH, 0)
            e.isCoughing = true
        end
    end

    if (s.coughTimer == 270 and s.painFelt == 1) or (s.coughTimer == ((m.input & INPUT_IN_POISON_GAS) ~= 0 and 100 or 300) and s.painFelt == 2) then
        e.isCoughing = false
    elseif s.coughTimer == ((m.input & INPUT_IN_POISON_GAS) ~= 0 and 130 or 800) then
        s.coughTimer = 0
    end

    if step == GROUND_STEP_LEFT_GROUND then
        return set_mario_action(m, ACT_FREEFALL, 0)
    else
        if (m.input & INPUT_ABOVE_SLIDE) ~= 0 then
            return set_mario_action(m, ACT_BEGIN_SLIDING, 0);
        end
    end

    if (m.quicksandDepth > 30.0) then
        return set_mario_action(m, ACT_IN_QUICKSAND, 0);
    end

    if ((m.input & INPUT_A_PRESSED) ~= 0 or (m.input & INPUT_B_PRESSED) ~= 0) or m.actionState > 2 then
        m.marioBodyState.allowPartRotation = 0
        m.marioBodyState.headAngle.x = 0
        m.marioBodyState.headAngle.y = 0
        m.marioBodyState.torsoAngle.x = 0
        m.marioBodyState.torsoAngle.y = 0
        e.syncedHeadAngle.x = 0
        e.syncedHeadAngle.y = 0
        landing_step(m, e.isLaying and CHAR_ANIM_WAKE_FROM_LYING or CHAR_ANIM_WAKE_FROM_SLEEP, ACT_IDLE)
        m.actionState = -1--We don't want Mario to instantly sleep after getting up.
        return
    end

    if m.actionState == 0 then
        if m.marioObj.header.gfx.animInfo.animFrame > 21 then
            set_mario_anim_with_accel(m, CHAR_ANIM_START_SLEEP_SITTING, -1)
            m.marioBodyState.allowPartRotation = 1
        else
            set_mario_animation(m, CHAR_ANIM_START_SLEEP_SITTING)
            if m.marioObj.header.gfx.animInfo.animFrame == 20 then
                play_sound_with_freq_scale(((m.flags & MARIO_METAL_CAP) ~= 0 and SOUND_ACTION_METAL_HEAVY_LANDING or SOUND_ACTION_TERRAIN_BODY_HIT_GROUND + m.terrainSoundAddend), m.marioObj.header.gfx.cameraToObject, random_float(1.22, 1.73))
            end
        end
    else
        if m.marioObj.header.gfx.animInfo.animFrame == 27 and m.marioObj.header.gfx.animInfo.animID == 134 then
            play_sound_with_freq_scale(((m.flags & MARIO_METAL_CAP) ~= 0 and SOUND_ACTION_METAL_HEAVY_LANDING or SOUND_ACTION_TERRAIN_BODY_HIT_GROUND + m.terrainSoundAddend), m.marioObj.header.gfx.cameraToObject, random_float(0.8, 1))
        elseif m.marioObj.header.gfx.animInfo.animFrame == 37 and e.isLaying then
            set_mario_animation(m, CHAR_ANIM_SLEEP_LYING)
        elseif m.marioObj.header.gfx.animInfo.animID ~= CHAR_ANIM_SLEEP_LYING then
            set_mario_animation(m, CHAR_ANIM_SLEEP_START_LYING)
        end
    end

    if e.isLaying and m.actionState ~= 1 then
        m.actionState = 1
    end

    if (m.controller.buttonPressed & X_BUTTON) ~= 0 and not e.isLaying and m.actionTimer >= 35 then
        e.isLaying = true
    end

    local headRotLimit = 0x3F00

    if m.actionTimer < 21 then
        m.controller.stickX = m.controller.stickX * 0
        m.controller.stickY = m.controller.stickY * 0
    else
        if (m.input & INPUT_NONZERO_ANALOG) ~= 0 then
            if (m.controller.stickX > 0) then
                e.syncedHeadAngle.y = approach_yaw(e.syncedHeadAngle.y,-headRotLimit, math.abs(m.controller.stickX * 20))
            else
                e.syncedHeadAngle.y = approach_yaw(e.syncedHeadAngle.y,headRotLimit, math.abs(m.controller.stickX * 20))
            end

            if (m.controller.stickY > 0) then
                e.syncedHeadAngle.x = approach_yaw(e.syncedHeadAngle.x,-headRotLimit/2, math.abs(m.controller.stickY * 20))
            else
                e.syncedHeadAngle.x = approach_yaw(e.syncedHeadAngle.x,headRotLimit/2, math.abs(m.controller.stickY * 20))
            end
        end

        local torsoTilt = math.sin(m.actionTimer * 0.043) * 0x300
        if m.actionState == 0 then
            m.marioBodyState.torsoAngle.x = limit_angle(torsoTilt)
        end

        m.marioBodyState.headAngle.x = e.syncedHeadAngle.x - torsoTilt
        m.marioBodyState.headAngle.y = e.syncedHeadAngle.y
    end

    m.actionTimer = m.actionTimer + 1
end

local function before_set_mario_action(m, action)
    local s = gPlayerSyncTable[m.playerIndex]
    local e = gMarioStateExtras[m.playerIndex]
    if not s.usingHybird then
        return action
    end

    return convert_actions[action] ~= nil and convert_actions[action] or action
end

local function mario_on_set_action(m)
    local s = gPlayerSyncTable[m.playerIndex]
    local e = gMarioStateExtras[m.playerIndex]
    local onSlope = should_begin_sliding(m)

    if not s.usingHybird then 
        return 
    end

    --CHEESE PREVENTION
    if onSlope ~= 0 then
        e.spinCooldown = 10
    end

    if (m.floorHeight == m.pos.y) or (m.action & ACT_FLAG_SWIMMING) ~= 0 or (m.action & ACT_FLAG_ON_POLE) ~= 0 then
        e.didSpin = false
        e.didAirDash = false
        e.dashPress = 0
        e.twirlWalls = 2
        e.fromWall = false
        e.inTwiAir = false
        e.fromSTJ = false
        e.fromGPJ = false
    end

    if m.prevAction ~= ACT_GROUND_POUND and m.prevAction ~= ACT_FREEFALL and m.action ~= ACT_GROUND_POUND and m.action ~= ACT_FREEFALL then
        e.didGPCancel = false
    end
    
    if (m.prevAction == ACT_GROUND_POUND or m.prevAction == ACT_DRILL_DOWN or m.prevAction == ACT_SPECIAL_GROUND_POUND) and (m.action & ACT_FLAG_SWIMMING) ~= 0 then
        if m.prevAction == ACT_DRILL_DOWN then
            e.driWater = true
        end
        set_mario_action(m, ACT_WATER_GROUND_POUND, 1)
    end

    if (m.prevAction == ACT_DIVE or m.prevAction == ACT_DOLPHIN_DIVE) and (m.action & ACT_FLAG_SWIMMING) ~= 0 and (m.controller.buttonDown & B_BUTTON) ~= 0 then
        set_mario_action(m, ACT_FLUTTER_KICK, 2)
    end

    if m.action == ACT_WALL_SLIDE then
        m.vel.y = 0
    elseif m.action == ACT_GROUND_POUND and m.prevAction == ACT_SIDE_FLIP then
        m.marioObj.header.gfx.angle.y = limit_angle(m.marioObj.header.gfx.angle.y - 0x8000)
    elseif m.action == ACT_WATER_JUMP or m.action == ACT_HOLD_WATER_JUMP then
        set_mario_particle_flags(m, PARTICLE_SHALLOW_WATER_SPLASH, 0)
    elseif m.action ~= ACT_GRABBED then
        e.grabEscape = 0
        e.grabStruggle = false
        e.lastAnaDir = 0
        e.nexAnim = 1
    end
end

local function before_mario_update(m)
    local s = gPlayerSyncTable[m.playerIndex]
    if not m or m.playerIndex == nil or not gMarioStateExtras[m.playerIndex] then 
        return 
    end
    if not s.usingHybird then 
        return 
    end
    local e = gMarioStateExtras[m.playerIndex]

    if e.fakeSaved == true then
        if m.action == e.fakeWroteAction and m.prevAction == e.fakeSavedPrevAction and m.actionTimer == e.fakeSavedActionTimer then
            m.action = e.fakeSavedAction
        end
        e.fakeSaved = false
    end
end

local function mario_update(m)
    local s = gPlayerSyncTable[m.playerIndex]
    local e = gMarioStateExtras[m.playerIndex]

    if not s.usingHybird then 
        if m.action == ACT_STAR_SPIN or m.action == ACT_WALL_SLIDE then
            set_mario_action(m, ACT_FREEFALL, 0)
        end
        return 
    end

    e.spinCooldown = math.max(0, e.spinCooldown - 1)
    e.SRollTimer = math.max(0, e.SRollTimer - 1)
    e.voiceCooldown = math.max(0, e.voiceCooldown - 1)
    e.slBoCooldown = math.max(0, e.slBoCooldown - 1)
    e.ssCooldown = math.max(0, e.ssCooldown - 1)
    e.twirlCon = math.max(0, e.twirlCon - 1)

    if m.wall == nil then
        e.stored_velocity = m.vel.y
    end

    if (m.floorHeight == m.pos.y) and (m.pos.y > m.waterLevel) then
        e.lastTerrain = m.terrainSoundAddend
    end

    if not ROTATIONACTIONS[m.action] and not HOLDACTIONS[m.action] then
        m.marioBodyState.allowPartRotation = 0
        m.marioBodyState.headAngle.x = 0
        m.marioBodyState.headAngle.y = 0
        m.marioBodyState.headAngle.z = 0
        m.marioBodyState.torsoAngle.x = 0
        m.marioBodyState.torsoAngle.y = 0
        m.marioBodyState.torsoAngle.z = 0
        e.syncedHeadAngle.x = 0
        e.syncedHeadAngle.y = 0
    end

    --LANDING FROM AN WALL KICK OR STAR SPIN
    if (m.prevAction == ACT_WALL_KICK_AIR or m.prevAction == ACT_STAR_SPIN or m.prevAction == ACT_STAR_SPIN_END) and m.action == ACT_DOUBLE_JUMP_LAND_STOP then
        play_mario_landing_sound_once(m, SOUND_ACTION_TERRAIN_LANDING)
    end

    if m.action == ACT_STOMACH_SLIDE or m.action == ACT_STOMACH_SLIDE_STOP then--Getting up from an stomach slide, happens when fully sliding backwards, an forward slide that didn't start from an stomach slide is an dive slide.
        local yawDiff = ((m.intendedYaw - m.faceAngle.y + 0x8000) & 0xFFFF) - 0x8000
        if (m.input & INPUT_A_PRESSED) ~= 0 and e.ssCooldown == 0 then--If facing backwards while aimming forward on an slide, then you'll turn around.
            if m.marioObj.header.gfx.animInfo.animFrame < 20 then
                queue_rumble_data_mario(m, 5, 80)
            end
            
            if m.action ~= ACT_STOMACH_SLIDE_STOP and (yawDiff > 0x6080 or yawDiff < -0x6080) then
                m.faceAngle.y = m.intendedYaw
                m.forwardVel = -m.forwardVel
            end
            e.ssCooldown = detect_slope_cooldown(m, true, true, e.ssCooldown, 60)--Don't want you to constantly spam it going upwards.
            set_mario_action(m, (m.action == ACT_STOMACH_SLIDE_STOP and m.marioObj.header.gfx.animInfo.animFrame >= 20 and ACT_JUMP or ACT_FORWARD_ROLLOUT) or ((yawDiff > 0x6080 or yawDiff < -0x6080) and ACT_FORWARD_ROLLOUT or ACT_BACKWARD_ROLLOUT), 0)
        end
    end

    if m.action == ACT_LONG_JUMP and m.prevAction == ACT_ROLL and e.didRoLoTrick then--Roll to Long Jump boost trick.
        if m.marioObj.header.gfx.animInfo.animFrame == 0 then
            stop_sounds_from_source(m.marioObj.header.gfx.cameraToObject)
            play_character_sound_offset(m, CHAR_SOUND_YAHOO_WAHA_YIPPEE, math.random(3, 4) << 16)
            play_sound_with_freq_scale(SOUND_ACTION_FLYING_FAST, m.marioObj.header.gfx.cameraToObject, 2)
        end
        set_mario_particle_flags(m, (m.marioObj.header.gfx.animInfo.animFrame < 3 and PARTICLE_SPARKLES or 0) | (m.marioObj.header.gfx.animInfo.animFrame < 10 and PARTICLE_DUST or 0), 0)
    end

    if m.action == ACT_DIVE and m.prevAction == ACT_DIVE_SLIDE and (e.isWaterSliding or m.area.terrainType == TERRAIN_SLIDE) and m.forwardVel >= 64 then--Fast dive slide jump.
        m.actionTimer = m.actionTimer + 1
        if m.actionTimer == 2 then
            stop_sounds_from_source(m.marioObj.header.gfx.cameraToObject)
            play_sound_with_freq_scale(SOUND_ACTION_THROW, m.marioObj.header.gfx.cameraToObject, random_float(0.93, 1.5))
            play_character_sound_offset(m, CHAR_SOUND_YAHOO_WAHA_YIPPEE, math.random(3, 4) << 16)
        end
        set_mario_particle_flags(m, (m.actionTimer < 3 and (PARTICLE_BREATH | PARTICLE_DUST) or 0), 0)
    end

    if m.action ~= ACT_SLIDE_KICK then
        e.slideBounce = false
    end

    if m.action == ACT_SLIDE_KICK_SLIDE then
        e.slBoCooldown = detect_slope_cooldown(m, true, true, e.slBoCooldown, 20)
        if (m.input & INPUT_Z_DOWN) ~= 0 then
            set_mario_action(m, ACT_ROLL, 0)
        elseif (m.input & INPUT_B_PRESSED) ~= 0 and e.slBoCooldown <= 0 and m.forwardVel >= 5 then
            set_mario_action(m, ACT_SLIDE_KICK, 1)
        end
    end

    e.hObj = (m.heldObj ~= nil and true or false)

    --FASTER MONKEY BARS
    if m.action == ACT_HANG_MOVING then
        local mag = math.sqrt(m.controller.stickX * m.controller.stickX + m.controller.stickY * m.controller.stickY)
        if mag > 5 then
            local stickStrength = math.min(mag / 64, 1)
            m.faceAngle.y = approach_yaw(m.faceAngle.y, m.intendedYaw, 0x800)
            e.hangSpeed = math.min(e.hangSpeed + (0.5 * stickStrength), 10)

            m.pos.x = m.pos.x + stickStrength * e.hangSpeed * sins(m.faceAngle.y)
            m.pos.z = m.pos.z + stickStrength * e.hangSpeed * coss(m.faceAngle.y)
        else
            e.hangSpeed = math.max(e.hangSpeed - 0.8, 0)
        end
    end

    --ACTIONS TRANSITION TO GROUND POUND
    if ALLOWPOUND[m.action] and (m.input & INPUT_Z_PRESSED) ~= 0 then
        set_mario_action(m, ACT_GROUND_POUND, (m.action == ACT_FLYING_AIR_DASH and 1 or 0))
    end

    --GROUND POUND JUMP
    if (m.action == ACT_GROUND_POUND_LAND or m.action == ACT_DRILL_DOWN_LAND) and (m.input & INPUT_A_PRESSED) ~= 0 and m.floor.type ~= SURFACE_BURNING then
        set_mario_action(m, ACT_TRIPLE_JUMP, 0)
        m.flags = m.flags & ~MARIO_MARIO_SOUND_PLAYED
        play_mario_sound(m, SOUND_GENERAL_BOING2, CHAR_SOUND_TWIRL_BOUNCE)
        m.faceAngle.y = m.intendedYaw
        m.vel.y = 70.0
    end

    --PERFORMING AN GALAXY SPIN / STAR SPIN / SPIN JUMP [5]
    if (SPINACTIONS[m.action] or GROUNDACTIONS[m.action]) and ((m.controller.buttonPressed & X_BUTTON) ~= 0) and e.spinCooldown <= 0 and m.quicksandDepth < 30.0 then
        if not e.didSpin then
            e.spinCooldown = 30
            m.vel.y = (GROUNDACTIONS[m.action] and 25 or 50)
            set_mario_action(m, ACT_STAR_SPIN, (GROUNDACTIONS[m.action] and 1 or 0))
            e.didSpin = true
        end
    end

    --PERFORMING AN AIR DASH [6]
    if AIRDASHACTIONS[m.action] and not e.didAirDash and (m.input & INPUT_A_PRESSED) ~= 0 and not e.fromSTJ and s.allowAiDa then
        if e.dashPress < s.dashPresses then
            if m.action & ACT_FLAG_AIR ~= 0 then
                e.dashPress = e.dashPress + 1
            end
        elseif m.forwardVel > 35 and m.vel.y <= 10 then
            set_mario_action(m, ACT_AIR_DASH, 0)
            e.didAirDash = true
        end
    end

    --PERFORMING AN WHIRLWIND / TWIRL N SPIN / SUNSHINE SPIN [7]
    if m.quicksandDepth < 30.0 and s.allowWhirl then
        local isSpin = isAnalogSpin(m)
        local inAir = (m.action & ACT_GROUP_AIRBORNE) ~= 0

        if SHINESPINACTIONS[m.action] and isSpin then
            e.twirlCon = 10
            set_mario_action(m, inAir and ACT_WHIRLWIND_AIR or ACT_WHIRLWIND_GROUND, (inAir and 1 or 0))
        end
    end

    --DRILLING for Vanilla Twirling
    if m.action == ACT_TWIRLING and (m.input & INPUT_Z_PRESSED) ~= 0 then
        set_mario_action(m, ACT_DRILL_DOWN, 0)
    end

    --CONTINUING AN GROUND POUND
    if m.action ~= ACT_TRIPLE_JUMP and m.action ~= ACT_LAVA_BOOST and m.prevAction == ACT_GROUND_POUND_LAND and (m.action & ACT_FLAG_AIR) ~= 0 and (m.input & INPUT_Z_DOWN) ~= 0 then
        e.GPcontinue = true
        set_mario_action(m, ACT_GROUND_POUND, 0)
    end

    if m.action == ACT_GROUND_POUND_LAND and (m.input & INPUT_Z_DOWN) == 0 or (m.action & ACT_FLAG_AIR) == 0 then
        e.GPcontinue = false
    end

    --TRANSITION FROM AN DRILL / GROUND POUND TO ROLL [8]        
    if (m.action == ACT_GROUND_POUND_LAND or m.action == ACT_DRILL_DOWN_LAND) and (m.input & INPUT_B_PRESSED) ~= 0 and (m.input & INPUT_Z_DOWN) ~= 0 then
        m.squishTimer = 0
        set_mario_action(m, ACT_ROLL, 2)
    end

    if WATERACTIONS[m.action] then
        if (m.input & INPUT_Z_PRESSED) ~= 0 and (m.pos.y - m.floorHeight) >= 36 then--WATER GROUND POUND
            set_mario_action(m, ACT_WATER_GROUND_POUND, 0)
            return
        end

        local spInput = s.swapWaterSet and (m.controller.buttonPressed & X_BUTTON) ~= 0 or not s.swapWaterSet and (m.input & INPUT_B_PRESSED) ~= 0
        local puInput = s.swapWaterSet and (m.input & INPUT_B_PRESSED) ~= 0 or not s.swapWaterSet and (m.controller.buttonPressed & X_BUTTON) ~= 0

        if spInput and m.action ~= ACT_STAR_SWIM and e.spinCooldown <= 0 then
            set_mario_action(m, ACT_STAR_SWIM, 0)
            return
        end

        if puInput and m.action ~= ACT_WATER_PUNCH and e.spinCooldown <= 0 then
            set_mario_action(m, ACT_WATER_PUNCH, 0)
            return
        end
    end

    --[1S] AIR METER FUNCTION
    if (m.health >= 0x100) and s.allowOxygen then
        local inToxic = (m.input & INPUT_IN_POISON_GAS) ~= 0
        local isSwimming = (m.action & ACT_FLAG_SWIMMING) ~= 0
        local terrainIsSnow = (m.area.terrainType & TERRAIN_MASK) == TERRAIN_SNOW
        local toxicFactor = (e.wasinToxic or terrainIsSnow) and 2 or 0
        local isMetal = (m.flags & MARIO_METAL_CAP) ~= 0
        local gotStar = GOALACTIONS[m.action]
        local freezeSpeed = math.max(2, 10 - math.floor(e.freezeTimer / 20))

        if (inToxic or isSwimming) then
            if m.healCounter == 0 and m.hurtCounter == 0 and not e.oxyDrainHealth then
                m.health = e.lastHealth + (not e.oxyDrainHealth and m.health >= 0x800 and 10 or m.pos.y >= (m.waterLevel - 140) and -10 or 0)--Weird issue where doing any water action makes you lose or gain health when you're not supposed to.
            else
                e.lastHealth = m.health
            end

            e.oxygenCooldown = ((isMetal or gotStar or isSwimming) and 0 or 80)
            e.wasinToxic = (inToxic and true or false)

            if not gotStar and not isMetal then
                e.oxygenAmount = e.oxygenAmount - (2 + toxicFactor)
            end

            if isSwimming and terrainIsSnow and not isMetal and not gotStar then--STARTING TO FREEZE
                if e.freezeTimer >= 1000 then
                    e.freezeTimer = 999
                else
                    e.freezeTimer = e.freezeTimer + 1
                end
                e.freezeCooldown = 100
                if e.freezeTimer % freezeSpeed == 0 then
                    m.marioObj.header.gfx.pos.x = m.marioObj.header.gfx.pos.x + math.min(0.01 + e.freezeTimer / 300, 4)
                    m.marioObj.header.gfx.pos.z = m.marioObj.header.gfx.pos.z + math.min(0.01 + e.freezeTimer / 300, 4)
                    if m.playerIndex == 0 then
                        play_sound_with_freq_scale(SOUND_ACTION_TERRAIN_STEP_TIPTOE + 393216, gGlobalSoundSource, math.min(1 + e.freezeTimer / 300, random_float(2.33, 2.57)))
                        queue_rumble_data_mario(m, 0.2, 0.05)
                    end
                end

                if e.freezeTimer >= FREEZE_LIMIT then
                    e.freezeDrain = true
                    e.oxyDrainHealth = true
                end
            end
        else
            if e.oxygenCooldown == 0 then
                e.oxyDrainHealth = false
            end
            e.freezeDrain = false
            e.lastHealth = m.health
        end

        if m.playerIndex == 0 then
            audio_stream_set_volume(stream.freeze, e.freezeTimer / 2000)
        end
        
        if e.freezeCooldown == 0 then
            e.freezeTimer = math.max(0, e.freezeTimer - 3)
        end

        if m.pos.y >= (m.waterLevel - 140) and not inToxic and e.oxygenCooldown == 0 or isMetal then--If above on water surface or not in toxic gas, then you'll gain your oxygen back.
            e.oxygenAmount = math.min(e.oxygenAmount + 0x15, MAX_OXYGEN)
            if e.freezeTimer < FREEZE_LIMIT then
                e.oxyDrainHealth = false
            end
        end

        if m.playerIndex == 0 then
            if e.oxygenAmount <= 0x300 then
                play_sound_with_freq_scale(e.oxygenAmount <= 0x100 and SOUND_ARG_LOAD(SOUND_BANK_MOVING, 0x18, 0xFF, SOUND_NO_PRIORITY_LOSS) or SOUND_MOVING_ALMOST_DROWNING, gGlobalSoundSource, (e.oxygenAmount <= 0x100 and 0.55 or 1))
            end
        end

        if (e.oxygenAmount <= 0x099 and e.oxygenHeal == 0 or e.freezeDrain) and not isMetal and not gotStar and m.healCounter == 0 then--About to drown or die from toxic gas.
            m.health = m.health - (inToxic and 0x13 or 0x09)
            if e.oxygenAmount <= 0x099 then
                e.oxygenAmount = 0x099
            end
            e.oxyDrainHealth = true
        end

        e.freezeTint = e.freezeTint + (math.min(e.freezeTimer / FREEZE_LIMIT, 0.64) - e.freezeTint) * 0.02
    else
        e.lastHealth = m.health
        if not s.allowOxygen then
            e.freezeTimer = 0
            e.freezeTint = 0
        end
    end

    update_white_palette(m, math.max(e.freezeTint, e.flashTint), e.flashTint)

    if m.action == ACT_STANDING_DEATH and e.oxygenCooldown ~= 0 then
        return set_mario_action(m, ACT_SUFFOCATION, 0)
    end

    e.oxygenCooldown = math.max(0, e.oxygenCooldown - 1)
    e.freezeCooldown = math.max(0, e.freezeCooldown - 1)
    e.flashTint = math.max(0, e.flashTint - 1)

    if e.oxygenHeal > 0 then
        e.oxygenAmount = math.min(e.oxygenAmount + e.oxygenGiven, MAX_OXYGEN)
        e.oxygenHeal = e.oxygenHeal - 1
    end

    if gLevelValues.mushroom1UpHeal ~= 0 then
        if m.numLives > e.lastLives then
            e.oxygenGiven = 0x20
            e.oxygenHeal = 80
        end
        e.lastLives = m.numLives
    end

    --EMOTE SIT
    if (m.action == ACT_CROUCHING) and (m.controller.buttonPressed & X_BUTTON) ~= 0 and m.quicksandDepth < 30.0 then
        m.marioBodyState.allowPartRotation = 1
        m.actionState = 0
        e.isLaying = false
        s.coughTimer = 0
        e.isCoughing = false
        set_mario_action(m, ACT_EMOTE_SIT, 0)
    end

    m.specialTripleJump = s.allowSTJ

    --DEBUG FUNCTION [0D]
    if (m.controller.buttonPressed & Y_BUTTON) ~= 0 then
        --m.flags = m.flags | MARIO_METAL_CAP
        --m.health = 0x0800
        --e.oxygenAmount = 0x200
        --m.vel.y = 100
        --spawn_sync_object(id_bhvBobomb, E_MODEL_BOBOMB_BUDDY, m.pos.x, m.pos.y, m.pos.z - 100, nil)
        --spawn_sync_object(id_bhvBreakableBoxSmall, E_MODEL_BREAKABLE_BOX_SMALL, m.pos.x, m.pos.y, m.pos.z - 100, nil)
        --spawn_sync_object(id_bhvBreakableBox, E_MODEL_BREAKABLE_BOX, m.pos.x, m.pos.y, m.pos.z - 500, nil)
        --spawn_sync_object(id_bhvChuckya, E_MODEL_CHUCKYA, m.pos.x, m.pos.y, m.pos.z - 500, nil)
        --spawn_sync_object(id_bhvBlueCoinSliding, E_MODEL_BLUE_COIN, m.pos.x, m.pos.y + 30, m.pos.z - 300, nil)
        --set_water_level(0, 3000, true)
    end

    if m.pos then
        e.lastPos.x = m.pos.x
        e.lastPos.y = m.pos.y
        e.lastPos.z = m.pos.z
    end
end

local function lerp(a, b, t)
	return (t == 1) and b or a + (b - a) * t
end

-- HUD Render
local airMeter = get_texture_info("air_meter")
local airRing = get_texture_info("air_ring")
local airRings = {
    get_texture_info("air_ring_0"),
    get_texture_info("air_ring_1"),
    get_texture_info("air_ring_2"),
    get_texture_info("air_ring_3"),
    get_texture_info("air_ring_4"),
    get_texture_info("air_ring_5"),
    get_texture_info("air_ring_6"),
    get_texture_info("air_ring_7"),
    get_texture_info("air_ring_8")
}
local airMeterpos = { x = 0, y = 0, z = 0 }
local airSize = 0.0
local lastMeterCondition = "air"

local function hud_render()
    local m = gMarioStates[0]
    local e = gMarioStateExtras[m.playerIndex]
    local s = gPlayerSyncTable[m.playerIndex]

    local prevPos = { x = airMeterpos.x, y = airMeterpos.y, z = airMeterpos.z}
    local prevSize = airSize
    local targetPos = { x = 0, y = 0, z = 0}
    djui_hud_world_pos_to_screen_pos(m.marioObj.header.gfx.pos, targetPos)

    airMeterpos = {x = lerp(airMeterpos.x, targetPos.x, 0.5), y = lerp(airMeterpos.y, targetPos.y, 0.5), z = lerp(airMeterpos.z, targetPos.z, 0.5)}

    airSize = lerp(airSize, ((s.allowOxygen and e.oxygenAmount < MAX_OXYGEN) or m.action == ACT_GRABBED) and 2 or 0, 0.3)
    if m.action == ACT_GRABBED then
        lastMeterCondition = "struggle"
    elseif (s.allowOxygen and e.oxygenAmount < MAX_OXYGEN) then
        lastMeterCondition = "air"
    end

    if airSize > 0.1 then
        djui_hud_set_font(2)
        djui_hud_print_text_interpolated((lastMeterCondition == "air") and "AIR" or "STRUGGLE",prevPos.x+65 - airMeter.width/2*prevSize, prevPos.y-220 - airMeter.height/2*prevSize - 20*prevSize, prevSize,prevSize, airMeterpos.x+65 - airMeter.width/2*airSize, airMeterpos.y-220 - airMeter.height/2*airSize - 20*airSize, airSize,airSize)
        if (lastMeterCondition == "air") then
            if e.wasinToxic then
                djui_hud_set_color(46, 171, 0, 255)
            else
                djui_hud_set_color(23, 143, 173, 255)
            end
        else
            djui_hud_set_color(227, 51, 16, 255)
        end

        djui_hud_render_texture_interpolated(airMeter, prevPos.x+70 - airMeter.width/2*prevSize, prevPos.y-220 - airMeter.height/2*prevSize, prevSize,prevSize, airMeterpos.x+70 - airMeter.width/2*airSize, airMeterpos.y-220 - airMeter.height/2*airSize, airSize,airSize)
        
        -- djui_hud_set_scissor(airMeterpos.x+70 - airMeter.width/2*airSize, airMeterpos.y-220 - airMeter.height/2*airSize,airMeter.width*airSize*(e.oxygenAmount/0x880),airMeter.height * airSize)
        -- djui_hud_set_scissor(0.5,20,100,100)
        oxygenIndex = (lastMeterCondition == "air") and math.max(1, math.min((e.oxygenAmount >> 8) + 1, #airRings)) or math.floor(math.max(1, math.min(#airRings, e.grabEscape/33*8+1)))
        if (e.oxygenAmount <= MAX_OXYGEN) and lastMeterCondition == "air" then
            if e.oxygenAmount <= 0x301 then
                djui_hud_set_color(227, 57, 57, 255)--red
            elseif e.oxygenAmount <= 0x500 then
                djui_hud_set_color(255, 227, 13, 255)--yellow
            elseif e.oxygenAmount <= 0x700 then
                djui_hud_set_color(70, 217, 22, 255)--green
            else
                djui_hud_set_color(52, 149, 235, 255)--blue
            end
        else
            if oxygenIndex <= 3 then
                djui_hud_set_color(138, 0, 0, 255)--red
            elseif oxygenIndex <= 5 then
                djui_hud_set_color(255, 230, 0, 255)--yellow
            elseif oxygenIndex <= 7 then
                djui_hud_set_color(221, 255, 0, 255)--lime
            else
                djui_hud_set_color(47, 255, 0, 255)--green
            end
        end
        if lastMeterCondition == "air" and m.playerIndex == 0 then
            if e.lastOxygen == nil then
                e.lastOxygen = oxygenIndex
            elseif oxygenIndex > e.lastOxygen then
                play_sound_with_freq_scale(SOUND_MENU_POWER_METER, gGlobalSoundSource, 2)
            end

            e.lastOxygen = oxygenIndex
        end
        djui_hud_render_texture_interpolated(airRings[oxygenIndex], prevPos.x+70 - airMeter.width/2*prevSize, prevPos.y-220 - airMeter.height/2*prevSize, prevSize,prevSize, airMeterpos.x+70 - airMeter.width/2*airSize, airMeterpos.y-220 - airMeter.height/2*airSize, airSize,airSize)
        -- djui_hud_render_rect(0,0,1920,1080)
    end

    --djui_hud_print_text(tostring(e.freezeTimer), 200, 300 , 2.5, 2.5)--[0D]
end

local function bhv_recovery_heart_loop(o)
    if (o.oAngleVelYaw) <= 400 then
        o.oUnkBC = 0
    end

    o.oUnkBC = o.oUnkBC + o.oAngleVelYaw
    if (o.oUnkBC >= 0x10000) then

        local nearestInteractingState = nearest_interacting_mario_state_to_object(o);
        for i = 0, #gMarioStates do
            if gMarioStates[i].visibleToObjects then
                if (gMarioStates[i] == nearestInteractingState) then
                    local e = gMarioStateExtras[gMarioStates[i].playerIndex]
                    e.oxygenAmount = e.oxygenAmount + 0x880/4
                end
            end
        end
        o.oUnkBC = o.oUnkBC - 0x10000;
    end
end

--COMMANDS

local function movesetError(msg)
    local s = gPlayerSyncTable[0]
    if not s.usingHybird then
        djui_chat_message_create([[
\#ff7a7a\(!) - You're currently not using the moveset in order to perform these actions.
\#ffdd00\(?) - If you wish to use them, please go into Pause/Mod Menu to enable them.]])
    play_sound(SOUND_MENU_LET_GO_MARIO_FACE, gGlobalSoundSource)
    else
        play_sound(SOUND_MENU_MESSAGE_APPEAR, gGlobalSoundSource)
    end
    return true-- = not an global message
end

local function inputs_g_command(msg)
    djui_chat_message_create([[
\#b7ffa1\Ground Moveset:
\#ffbb80\(X)\#ffffff\ - Star Spin | \#ff7a7a\(A)\#d1e3ff\ in mid-air\#ffffff\ - Air Dash
\#c0abff\(Z)\#ffdd00\ + \#7591ff\(B)\#ffffff\ - Roll | \#c0abff\(Z)\#ffdd00\ + \#7591ff\(B)\#d1e3ff\ in mid-air\#ffffff\ - Air Dive
\#c0abff\(Z)\#ffdd00\ + \#ff7a7a\(A)\#ffffff\ - Ground Pound Jump
\#83e6cb\(Joystick)\#ffffff\ - Whirlwind | \#7591ff\(B)\#d1e3ff\ during a dive\#ffffff\ - Body Slam
\#ffbb80\(X)\#d1e3ff\ during an crouch slide\#ffffff\ - Slide Kick]])
    movesetError()
    return true
end

local function inputs_w_command(msg)
    djui_chat_message_create([[
\#b5edff\Water Moveset:
\#7591ff\(B)\#ffffff\ - Star Swim | \#7591ff\(B)\#d1e3ff\ on water surface\#ffffff\ - Dolphin Dive
\#c0abff\(Z)\#ffffff\ - Water Pound | \#c0abff\(Z)\#ffdd00\ + \#7591ff\(B)\#ffffff\ - Dive
\#c0abff\(Z)\#ffdd00\ + \#ff7a7a\(A)\#ffffff\ - Water Pound Jump
\#6bdb5e\(L)\#d1e3ff\ during an flutterkick\#ffffff\ - Slow Down]])
    movesetError()
    return true
end


--[POP UP]

local shownOnce = false

hook_event(HOOK_ON_PLAYER_CONNECTED, function(p)
    if shownOnce then return end
    shownOnce = true
    djui_popup_create("\n\\#ffdd00\\Hybrid \\#ffa600\\Moveset\n\\#ffffff\\created by:\n\\#46ff40\\MrCloxia\\#ffffff\\ and \\#ff91ca\\Sibottle\n\n\\#ffffff\\Type \\#ffc75e\\'/\\#b7ffa1\\inputs-g\\#ffc75e\\'\\#ffffff\\ or \\#ffc75e\\'/\\#b5edff\\inputs-w\\#ffc75e\\'\n\\#ffffff\\ to know more about the moveset.", 5)
end)

--[HOOKS]

hook_mod_menu_text("\\#ffdd00\\==-[\\#de1212\\ General \\#3c99d6\\Settings \\#ffa600\\]-==")
hook_mod_menu_checkbox("Enable Moveset:", gPlayerSyncTable[0].usingHybird, hybird_cmd)
hook_mod_menu_checkbox("Enable Fall Damage:", gPlayerSyncTable[0].allowfaDa, allowFall_cmd)
hook_mod_menu_checkbox("Enable Modern Oxygen System:", gPlayerSyncTable[0].allowOxygen, allowOxygen_cmd)
hook_mod_menu_checkbox("Enable Floor Indicator:", gPlayerSyncTable[0].allowFIndi, allowFIndi_cmd)
hook_mod_menu_checkbox("Enable Special Triple Jump:", gPlayerSyncTable[0].allowSTJ, allowSTJ_cmd)
hook_mod_menu_checkbox("Swap Water Punch & Spin:", gPlayerSyncTable[0].swapWaterSet, swapWabind_cmd)
hook_mod_menu_text("\\#ffdd00\\==-[\\#9cf5ff\\ Air Dash \\#ffa600\\]-==")
hook_mod_menu_checkbox("Enable Air Dash:", gPlayerSyncTable[0].allowAiDa, allowAirDash_cmd)
hook_mod_menu_slider("Presses to activate:", mod_storage_load_number("dashPresses", 1), 1, 3, aida_Presses_cmd)
hook_mod_menu_text("\\#ffdd00\\==-[\\#ffd69c\\ Whirlwind \\#ffa600\\]-==")
hook_mod_menu_checkbox("Enable Whirlwind:", gPlayerSyncTable[0].allowWhirl, allowWhirl_cmd)
hook_mod_menu_slider("Analog strength to activate:", mod_storage_load_number("whirlStrength", 13), 10, 20, whirl_Strength_cmd)
hook_chat_command("inputs-g", "- \\#b7ffa1\\Ground Moveset\\#ffffff\\ info", inputs_g_command)
hook_chat_command("inputs-w", "- \\#b5edff\\Water Moveset\\#ffffff\\ info", inputs_w_command)

hook_event(HOOK_BEFORE_MARIO_UPDATE, before_mario_update)
hook_event(HOOK_MARIO_UPDATE, mario_update)
hook_event(HOOK_MARIO_UPDATE, no_fall_damage)
hook_event(HOOK_ON_SET_MARIO_ACTION, mario_on_set_action)
hook_event(HOOK_BEFORE_SET_MARIO_ACTION, before_set_mario_action)
hook_event(HOOK_ON_HUD_RENDER_BEHIND, hud_render)
hook_event(HOOK_ON_PLAY_SOUND, function (soundID, pos)
    local m = gMarioStates[0]
    local e = gMarioStateExtras[m.playerIndex]
    local s = gPlayerSyncTable[m.playerIndex]

    if s.allowOxygen and (m.pos.y >= (m.waterLevel - 140) or e.oxygenAmount >= 0x300) and not e.wasinToxic and soundID == SOUND_MOVING_ALMOST_DROWNING then
        return NO_SOUND
    end

    if soundID == SOUND_GENERAL_BOING2 and (m.prevAction == ACT_GROUND_POUND_LAND or m.prevAction == ACT_DRILL_DOWN_LAND) then
        e.twirlSFX = 1
    end
end)
hook_behavior(id_bhvRecoveryHeart, OBJ_LIST_LEVEL, false, nil, bhv_recovery_heart_loop)
hook_event(HOOK_ON_INTERACT, function (m, o, type, value)
    local e = gMarioStateExtras[m.playerIndex]
    local s = gPlayerSyncTable[m.playerIndex]
    if s.allowOxygen then
        if type == INTERACT_COIN then
            e.oxygenHeal = o.oDamageOrCoinValue * 10
            e.oxygenGiven = 0x25
        elseif type == INTERACT_WATER_RING then
            m.healCounter = m.healCounter - 4 * o.oDamageOrCoinValue;
            e.oxygenHeal = o.oDamageOrCoinValue * 20
            e.oxygenGiven = 0x25
        elseif type == INTERACT_STAR_OR_KEY then
            for mod in pairs(gActiveMods) do
                if gActiveMods[mod].name == "Star Heal \\#0FFF3F\\1.0" then
                    e.oxygenHeal = 80
                    e.oxygenGiven = 0x20
                end
            end
        end
    end
end)

--REPLACED ACTIONS

hook_mario_action(ACT_REWORK_AIR_HIT_WALL, { every_frame = act_air_hit_wall })
hook_mario_action(ACT_GROUND_POUND, { every_frame = act_ground_pound }, INT_GROUND_POUND)
hook_mario_action(ACT_CROUCH_SLIDE, { every_frame = act_crouch_slide })
hook_mario_action(ACT_SLIDE_KICK, { every_frame = act_slide_kick }, INT_SLIDE_KICK)
hook_mario_action(ACT_DIVE_SLIDE, { every_frame = act_dive_slide})
hook_mario_action(ACT_WALL_KICK_AIR, { every_frame = act_wall_kick_air })
hook_mario_action(ACT_FLUTTER_KICK, { every_frame = act_flutter_kick})
hook_mario_action(ACT_HOLD_IDLE, { every_frame = act_hold_idle})
hook_mario_action(ACT_HOLD_JUMP, { every_frame = act_hold_jump})
hook_mario_action(ACT_HOLD_WALKING, { every_frame = act_hold_walking})
hook_mario_action(ACT_THROWING, { every_frame = act_throwing})
hook_mario_action(ACT_SPECIAL_TRIPLE_JUMP, { every_frame = act_special_triple_jump })
hook_mario_action(ACT_GRABBED, { every_frame = act_grabbed })

--NEW GROUND / AIR ACTIONS

hook_mario_action(ACT_FAKE_FREEFALL, { every_frame = act_fake_freefall })
hook_mario_action(ACT_WALL_SLIDE, { every_frame = act_wall_slide, gravity = act_wall_slide_gravity })
hook_mario_action(ACT_STAR_SPIN, { every_frame = act_star_spin }, INT_KICK)
hook_mario_action(ACT_STAR_SPIN_END, { every_frame = act_star_spin_end })
hook_mario_action(ACT_AIR_DASH, { every_frame = act_air_dash}, INT_SLIDE_KICK)
hook_mario_action(ACT_FLYING_AIR_DASH, { every_frame = act_flying_air_dash})
hook_mario_action(ACT_WHIRLWIND_GROUND, { every_frame = act_whirlwind_ground })
hook_mario_action(ACT_WHIRLWIND_AIR, { every_frame = act_whirlwind_air, gravity = act_whirlwind_gravity})
hook_mario_action(ACT_ROLL, { every_frame = act_roll})
hook_mario_action(ACT_ROLL_AIR, { every_frame = act_roll_air})
hook_mario_action(ACT_DRILL_DOWN, { every_frame = act_drill_down}, INT_GROUND_POUND)
hook_mario_action(ACT_DRILL_DOWN_LAND, { every_frame = act_drill_down_land}, INT_GROUND_POUND)
hook_mario_action(ACT_LEDGE_JUMP, { every_frame = act_ledge_jump})
hook_mario_action(ACT_GRABBED_JUMP, { every_frame = act_grabbed_jump })
hook_mario_action(ACT_SPECIAL_GROUND_POUND, { every_frame = act_special_ground_pound}, INT_GROUND_POUND)
hook_mario_action(ACT_SPECIAL_GROUND_POUND_LAND, { every_frame = act_special_ground_pound_land}, INT_GROUND_POUND)

--NEW WATER ACTIONS

hook_mario_action(ACT_STAR_SWIM, { every_frame = act_star_swim}, INT_FAST_ATTACK_OR_SHELL)
hook_mario_action(ACT_DOLPHIN_DIVE, { every_frame = act_dolphin_dive}, INT_SLIDE_KICK)
hook_mario_action(ACT_WATER_GROUND_POUND, { every_frame = act_water_ground_pound }, INT_GROUND_POUND)
hook_mario_action(ACT_WATER_GROUND_POUND_LAND, { every_frame = act_water_ground_pound_land }, INT_GROUND_POUND)
hook_mario_action(ACT_WATER_POUND_JUMP, { every_frame = act_water_pound_jump})

--HOLD ACTIONS
hook_mario_action(ACT_UP_THROW, { every_frame = act_up_throw})
hook_mario_action(ACT_AIR_UP_THROW, { every_frame = act_air_up_throw})
hook_mario_action(ACT_HOLD_CROUCH, { every_frame = act_hold_crouch})
hook_mario_action(ACT_HOLD_JUMP_LAND, { every_frame = act_hold_jump_land})
hook_mario_action(ACT_HOLD_JUMP_LAND_STOP, { every_frame = act_hold_jump_land_stop})
hook_mario_action(ACT_HOLD_DOUBLE_JUMP, { every_frame = act_hold_double_jump})
hook_mario_action(ACT_HOLD_TRIPLE_JUMP, { every_frame = act_hold_triple_jump})

--EMOTE
hook_mario_action(ACT_EMOTE_SIT, { every_frame = act_emote_sit })