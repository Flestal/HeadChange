local assets = {
    Asset("ANIM", "anim/wardrobe.zip"),
}

local prefabs = {
    "collapse_small",
}

local function OnOpen(inst)
    if not inst.AnimState:IsCurrentAnimation("open") then
        inst.AnimState:PlayAnimation("open")
        inst.SoundEmitter:PlaySound("dontstarve/common/wardrobe_open")
    end
end

local function OnClose(inst)
    if not inst:HasTag("burnt") and
        inst.AnimState:IsCurrentAnimation("open") then
        inst.AnimState:PlayAnimation("cancel")
        inst.SoundEmitter:PlaySound("dontstarve/common/wardrobe_close")
    end
end

local function OnHammered(inst, worker)
    inst.components.lootdropper:DropLoot()
    local fx = SpawnPrefab("collapse_small")
    fx.Transform:SetPosition(inst.Transform:GetWorldPosition())
    fx:SetMaterial("wood")
    inst:Remove()
end

local function OnHit(inst)
    if not inst:HasTag("burnt") then
        inst.AnimState:PlayAnimation("hit")
        inst.AnimState:PushAnimation("closed", false)
        inst.SoundEmitter:PlaySound("dontstarve/common/wardrobe_hit")
    end
    if inst.components.wardrobe ~= nil then
        inst.components.wardrobe:EndAllChanging()
    end
end

local function ApplySelection(inst, doer, skins)
    if doer.sg == nil or doer.sg.currentstate.name ~= "openwardrobe" then
        return false
    end

    local skin = skins ~= nil and skins.base or nil
    local character = skins ~= nil and skins.body or nil

    if skin ~= nil and skin ~= "" and
        character ~= nil and character ~= "" and
        doer.components.headchangeable ~= nil then
        if doer.components.headchangeable:SetSelection(character, skin) then
            doer.sg.statemem.ischanging = true
            doer.sg:GoToState("changeinwardrobe", 12 * FRAMES)
            inst.SoundEmitter:PlaySound(
                "dontstarve/common/together/skin_change"
            )
            return true
        end
    end

    return false
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddMiniMapEntity()
    inst.entity:AddNetwork()

    MakeObstaclePhysics(inst, 0.5)

    inst:AddTag("structure")
    inst:AddTag("wardrobe")

    inst.AnimState:SetBank("wardrobe")
    inst.AnimState:SetBuild("wardrobe")
    inst.AnimState:PlayAnimation("closed")

    inst.MiniMapEntity:SetIcon("wardrobe.png")

    MakeSnowCoveredPristine(inst)
    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")

    inst:AddComponent("lootdropper")

    inst:AddComponent("workable")
    inst.components.workable:SetWorkAction(ACTIONS.HAMMER)
    inst.components.workable:SetWorkLeft(4)
    inst.components.workable:SetOnFinishCallback(OnHammered)
    inst.components.workable:SetOnWorkCallback(OnHit)

    inst:AddComponent("wardrobe")
    -- Keep the target available to our custom HUD, but do not mark this
    -- structure as a dressable scarecrow. That path can hide the target.
    inst.components.wardrobe:SetCanBeDressed(false)
    local old_begin_changing = inst.components.wardrobe.BeginChanging
    inst.components.wardrobe.BeginChanging = function(wardrobe, doer)
        local old_canbedressed = wardrobe.canbedressed
        wardrobe.canbedressed = true
        local result = old_begin_changing(wardrobe, doer)
        wardrobe.canbedressed = old_canbedressed
        return result
    end
    inst.components.wardrobe.ActivateChanging = function(wardrobe, doer, skins)
        return ApplySelection(inst, doer, skins)
    end
    inst.components.wardrobe:SetChangeInDelay(12 * FRAMES)
    inst.components.wardrobe.onopenfn = OnOpen
    inst.components.wardrobe.onclosefn = OnClose

    MakeMediumBurnable(inst, nil, nil, true)
    MakeLargePropagator(inst)
    MakeSnowCovered(inst)
    MakeHauntableWork(inst)

    return inst
end

return Prefab("headchanger", fn, assets, prefabs),
    MakePlacer("headchanger_placer", "wardrobe", "wardrobe", "closed")
