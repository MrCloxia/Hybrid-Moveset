--[FLOOR INDICATOR] [SCRIPTED BY: Sibottle]
local offset = 0

local ignoreSurface = {
    [SURFACE_DEATH_PLANE] = true,
    [SURFACE_BURNING] = true,
    [SURFACE_INSTANT_QUICKSAND] = true,
    [SURFACE_DEEP_MOVING_QUICKSAND] = true,
    [SURFACE_INSTANT_MOVING_QUICKSAND] = true
}

local id_bhvIndicator = hook_behavior(nil, OBJ_LIST_DEFAULT, true,
function(o)
    local m = gMarioStates[0]
    o.oPosX = m.pos.x
    o.oPosZ = m.pos.z
    -- o.parentObj = m.marioObj
    o.oTimer = 0
end,
function(o)
    local m = gMarioStates[0]
    if o.oTimer >= 2 then
        obj_mark_for_deletion(o)
    else
        if o.oTimer >= 1 then
            o.oFlags = OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE
            obj_set_billboard(o)
            obj_set_model_extended(o, E_MODEL_WHITE_PARTICLE_SMALL)
        end
        o.oPosX = m.pos.x
        o.oPosY = o.oPosY-4 + m.vel.y
        o.oPosZ = m.pos.z
        o.oTimer = o.oTimer + 1
    end
end,
"FloorIndicator")

function update(m)
    if (m.action & ACT_GROUP_CUTSCENE) == 0 and gPlayerSyncTable[0].allowFIndi then
        if m.playerIndex == 0 and m.floorHeight and (m.action & ACT_FLAG_SWIMMING) == 0 then
            local distance = m.pos.y - m.floorHeight
            local floor = collision_find_floor(m.pos.x,m.floorHeight,m.pos.z)
            if floor and (not ignoreSurface[floor.type] and (distance < 5000) and (distance > 300)) then
                for i = m.pos.y - offset%80, m.floorHeight, -80 do
                    spawn_non_sync_object(id_bhvIndicator, 0, m.pos.x, i, m.pos.z, function()end)
                end
            end
            offset = offset + 4
        end
    end
end

hook_event(HOOK_MARIO_UPDATE, update)