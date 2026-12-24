-- MERGE THIS TOGETHER TO main.lua LATER.

require("main")

ACT_RIDING_SHELL_GRIND = allocate_mario_action(ACT_GROUP_MOVING | ACT_FLAG_PAUSE_EXIT | ACT_FLAG_RIDING_SHELL)
ACT_RIDING_SHELL_TRICK = allocate_mario_action(ACT_GROUP_AIRBORNE | ACT_FLAG_ALLOW_VERTICAL_WIND_ACTION | ACT_FLAG_RIDING_SHELL)

local quality = 720

local gMarioStateExtras = {}


for i = 0, (MAX_PLAYERS - 1) do
    gMarioStateExtras[i] = {}
    local e = gMarioStateExtras[i]
    e.flipStack = 0
end

local function limit_angle(a)
    return (a + 0x8000) % 0x10000 - 0x8000
end

function detect_grind(m, width)
    if width == nil then width = 60 end

    local refPos = {x=0,y=0,z=0}
    vec3f_copy(refPos, m.pos)

    local rightVector = {x=sins(m.faceAngle.y+0x10000/4)*width,y=0,z=coss(m.faceAngle.y+0x10000/4)*width}
    local leftVector = {x=sins(m.faceAngle.y-0x10000/4)*width,y=0,z=coss(m.faceAngle.y-0x10000/4)*width}
    
    local rightFloor = find_floor(refPos.x + rightVector.x, refPos.y, refPos.z + rightVector.z)
    local leftFloor = find_floor(refPos.x + leftVector.x, refPos.y, refPos.z + leftVector.z)

    if math.abs(refPos.y - rightFloor) > 50 and math.abs(refPos.y - leftFloor) > 10 then return 0
    elseif math.abs(refPos.y - rightFloor) > 50 then return 2
    elseif math.abs(refPos.y - leftFloor) > 50 then return 1 end

    return 0
end

function align_grind(m, direction, width)
    if width == nil then width = 60 end

    local posA = {x=0,y=0,z=0}
    local posB = {x=0,y=0,z=0}
    local refPos = {x=0,y=0,z=0}
    vec3f_copy(refPos, m.pos)

    local detectAngle = limit_angle(m.faceAngle.y + 0x10000/((direction==2) and -4 or 4))
    local detectVector = {x=refPos.x + sins(detectAngle)*width,y=refPos.y,z=refPos.z + coss(detectAngle)*width}
    local detectedFloor = math.abs(refPos.y - find_floor(detectVector.x, detectVector.y, detectVector.z)) > 50

    local rightVector = {x=sins(m.faceAngle.y+0x10000/4)*width/2,y=0,z=coss(m.faceAngle.y+0x10000/4)*width/2}
    local leftVector = {x=sins(m.faceAngle.y-0x10000/4)*width/2,y=0,z=coss(m.faceAngle.y-0x10000/4)*width/2}

    for i = 0,0x10000,0x10000/quality do
        detectVector = {x=refPos.x + sins(limit_angle(detectAngle)+i)*width,y=refPos.y,z=refPos.z + coss(limit_angle(detectAngle)+i)*width}
        local curFloor = math.abs(refPos.y - find_floor(detectVector.x, detectVector.y, detectVector.z)) > 50
        if curFloor and not detectedFloor then vec3f_copy(posA, detectVector) end
        if not curFloor and detectedFloor then vec3f_copy(posB, detectVector) end
        detectedFloor = curFloor
    end

    if posA ~= {x=0,y=0,z=0} and posB ~= {x=0,y=0,z=0} then
        local sum = {x=0,y=0,z=0}
        vec3f_set(sum, (posA.x+posB.x) / 2, (posA.y+posB.y) / 2, (posA.z+posB.z) / 2)
        vec3f_set(m.pos, sum.x,sum.y,sum.z)
        vec3f_add(m.pos, (direction==2) and leftVector or rightVector)
        local diff = {x=posA.x-posB.x,y=posA.y-posB.y,z=posA.z-posB.z}
        local targetAngle = atan2s(diff.z, diff.x)
        m.faceAngle.y = targetAngle + ((abs_angle_diff(m.faceAngle.y, targetAngle) > 0x4000) and 0x8000 or 0)
    end
end

function act_riding_shell_ground(m)
    if (gLevelValues.fixInvalidShellRides and (m.riddenObj == nil or m.riddenObj.oInteractType ~= INTERACT_KOOPA_SHELL)) then
        return set_mario_action(m, ACT_IDLE, 0);
    end

    if (m.input & INPUT_A_PRESSED) ~= 0 then
        return set_mario_action(m, ACT_RIDING_SHELL_JUMP, 1);
    end

    if (m.input & INPUT_Z_PRESSED) ~= 0 then
        mario_stop_riding_object(m);
        if (m.forwardVel < 24.0) then
            mario_set_forward_vel(m, 24.0);
        end
        return set_mario_action(m, ACT_CROUCH_SLIDE, 0);
    end

    if (m.input & INPUT_B_PRESSED) ~= 0 then
        if m.actionTimer < 4 then
            if m.actionTimer ~= 0 then
                m.forwardVel = m.forwardVel + 10
                play_sound_with_freq_scale(SOUND_GENERAL_COIN_DROP,m.marioObj.header.gfx.cameraToObject,0.5 + math.max(0, m.forwardVel) / 120)
            end
            m.actionTimer = 15
            set_anim_to_frame(m,0)
        end
    end

    if m.actionTimer > 0 then
        set_character_animation(m, CHAR_ANIM_GROUND_KICK);
        if 4 < m.actionTimer and m.actionTimer < 10 then
            m.forwardVel = m.forwardVel + 3
            play_sound(SOUND_ACTION_METAL_STEP, m.marioObj.header.gfx.cameraToObject);
        end
    else
        set_character_animation(m, ((m.actionArg == 0) and CHAR_ANIM_START_RIDING_SHELL or CHAR_ANIM_RIDING_SHELL));
    end

    local startYaw = m.faceAngle.y;

    -- update_shell_speed(m);
    m.faceAngle.y = m.faceAngle.y + sins(m.intendedYaw - m.faceAngle.y) * m.intendedMag / 32 * math.min(m.forwardVel * 0x30, 0x500)
    if m.forwardVel > 90 then
        m.forwardVel = m.forwardVel - 2
    end
    if m.forwardVel > 5 then
        m.forwardVel = m.forwardVel - 1
    end


    local step = (perform_ground_step(m))
    apply_slope_accel(m)
    
    local grind = detect_grind(m)
    if grind ~= 0 then
        set_mario_action(m, ACT_RIDING_SHELL_GRIND, 0);
        return
    end
    
    if step == GROUND_STEP_LEFT_GROUND then
        set_mario_action(m, ACT_RIDING_SHELL_FALL, 0);
    elseif step == GROUND_STEP_HIT_WALL then
        mario_stop_riding_object(m);
        play_sound((m.flags & MARIO_METAL_CAP) and SOUND_ACTION_METAL_BONK or SOUND_ACTION_BONK, m.marioObj.header.gfx.cameraToObject);
        set_mario_particle_flags(m, PARTICLE_VERTICAL_STAR, 0);
        set_mario_action(m, ACT_BACKWARD_GROUND_KB, 0);
    end

    tilt_body_ground_shell(m, startYaw);

    if (m.floor and m.floor.type == SURFACE_BURNING) then
        play_sound(SOUND_MOVING_RIDING_SHELL_LAVA, m.marioObj.header.gfx.cameraToObject);
    else
        play_sound(SOUND_MOVING_TERRAIN_RIDING_SHELL + m.terrainSoundAddend, m.marioObj.header.gfx.cameraToObject);
    end

    adjust_sound_for_speed(m);

    reset_rumble_timers(m);

    m.actionTimer = math.max(0,m.actionTimer - 1)
end

function act_riding_shell_air(m)
    local e = gMarioStateExtras[m.playerIndex]

    set_character_animation(m, CHAR_ANIM_JUMP_RIDING_SHELL);

    if m.actionTimer == 0 and m.actionArg == 1 then
        m.faceAngle.y = m.faceAngle.y + sins(m.intendedYaw - m.faceAngle.y) * m.intendedMag / 32 * (0x10000/8)
        update_air_without_turn(m);
        play_mario_sound(m, SOUND_ACTION_TERRAIN_JUMP, 0);
    end

    if (m.controller.buttonDown & L_TRIG) ~= 0 and (m.input & INPUT_NONZERO_ANALOG) ~= 0 then
        return set_mario_action(m, ACT_RIDING_SHELL_TRICK, atan2s(m.controller.stickY, m.controller.stickX))
    end

    local airStep = perform_air_step(m, 0)

    if airStep == AIR_STEP_LANDED then
        if e.flipStack > 0 then
            m.forwardVel = m.forwardVel + 20 * e.flipStack
            e.flipStack = 0
            play_sound_with_freq_scale(SOUND_OBJ2_MRI_SPINNING, m.marioObj.header.gfx.cameraToObject, 1.2 + e.flipStack / 12)
        end
        return set_mario_action(m, ACT_RIDING_SHELL_GROUND, 1)
    elseif airStep == AIR_STEP_HIT_WALL then
        return mario_set_forward_vel(m, 0.0)
    elseif airStep == AIR_STEP_HIT_LAVA_WALL then
        return lava_boost_on_wall(m);
    end


    m.marioObj.header.gfx.pos.y = m.marioObj.header.gfx.pos.y + 42.0;

    m.actionTimer = m.actionTimer + 1
end

function act_riding_shell_trick(m)
    local e = gMarioStateExtras[m.playerIndex]

    if m.actionTimer > 8 then
        e.flipStack = e.flipStack + 1
        play_sound_with_freq_scale(SOUND_MENU_POWER_METER, m.marioObj.header.gfx.cameraToObject,1 + e.flipStack / 12);

        return set_mario_action(m, ACT_RIDING_SHELL_FALL, 0)
    else
        set_character_animation(m, CHAR_ANIM_FORWARD_SPINNING_FLIP);
    end

    local airStep = perform_air_step(m, 0)

    if airStep == AIR_STEP_LANDED then
        mario_stop_riding_object(m)
        e.flipStack = 0
        spawn_sync_object(id_bhvKoopaShell, E_MODEL_KOOPA_SHELL, m.pos.x, m.pos.y, m.pos.z, nil)
        return set_mario_action(m, ACT_GROUND_BONK, 1)
    elseif airStep == AIR_STEP_HIT_WALL then
        return mario_set_forward_vel(m, 0.0)
    elseif airStep == AIR_STEP_HIT_LAVA_WALL then
        return lava_boost_on_wall(m);
    end

    m.marioObj.header.gfx.pos.y = m.marioObj.header.gfx.pos.y + 42.0;

    m.actionTimer = m.actionTimer + 1
end

function act_riding_shell_grind(m)
    local grind = detect_grind(m)

    if grind == 0 then
        set_mario_action(m, ACT_RIDING_SHELL_FALL, 0);
    else
        play_sound(SOUND_GENERAL_ELEVATOR_MOVE, m.marioObj.header.gfx.cameraToObject);
        align_grind(m, grind)

        if (m.input & INPUT_A_PRESSED) ~= 0 then
            return set_mario_action(m, ACT_RIDING_SHELL_JUMP, 1);
        end
    end

    if (m.input & INPUT_B_PRESSED) ~= 0 then
        if m.actionTimer < 4 then
            if m.actionTimer ~= 0 then
                m.forwardVel = m.forwardVel + 10
                play_sound_with_freq_scale(SOUND_GENERAL_COIN_DROP,m.marioObj.header.gfx.cameraToObject,0.5 + math.max(0, m.forwardVel) / 120)
            end
            m.actionTimer = 15
            set_anim_to_frame(m,0)
        end
    end

    if m.actionTimer > 0 then
        set_character_animation(m, CHAR_ANIM_GROUND_KICK);
        if 4 < m.actionTimer and m.actionTimer < 10 then
            m.forwardVel = m.forwardVel + 3
            play_sound(SOUND_ACTION_METAL_STEP, m.marioObj.header.gfx.cameraToObject);
        end
    else
        set_character_animation(m, ((m.actionArg == 0) and CHAR_ANIM_START_RIDING_SHELL or CHAR_ANIM_RIDING_SHELL));
    end

    local step = perform_ground_step(m)
    apply_slope_accel(m)

    m.actionTimer = math.max(0,m.actionTimer - 1)
end

local function mario_update(m)
    local s = gPlayerSyncTable[m.playerIndex]

    -- if (m.controller.buttonPressed & Y_BUTTON) ~= 0 then
    --     spawn_sync_object(id_bhvKoopaShell, E_MODEL_KOOPA_SHELL, m.pos.x, m.pos.y, m.pos.z - 100, nil)
    -- end
end

hook_event(HOOK_MARIO_UPDATE, mario_update)
hook_mario_action(ACT_RIDING_SHELL_GROUND, { every_frame = act_riding_shell_ground })
hook_mario_action(ACT_RIDING_SHELL_JUMP, { every_frame = act_riding_shell_air })
hook_mario_action(ACT_RIDING_SHELL_FALL, { every_frame = act_riding_shell_air })
hook_mario_action(ACT_RIDING_SHELL_GRIND, { every_frame = act_riding_shell_grind })
hook_mario_action(ACT_RIDING_SHELL_TRICK, { every_frame = act_riding_shell_trick })
