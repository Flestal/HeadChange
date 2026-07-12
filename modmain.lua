PrefabFiles = {
    "headchanger",
}

local _G = GLOBAL
local STRINGS = _G.STRINGS
local GetSkinData = _G.GetSkinData
local Ingredient = _G.Ingredient
local TECH = _G.TECH
local net_string = _G.net_string

local GetHeadChangeStrings = require("headchange_strings")
_G.HEADCHANGE_STRINGS =
    GetHeadChangeStrings(GetModConfigData("language"))

_G.HEADCHANGE_SUPPORT_MOD_CHARACTERS =
    GetModConfigData("support_mod_characters") ~= false

_G.HEADCHANGE_MOD_CHARACTER_OPTOUT =
    _G.rawget(_G, "HEADCHANGE_MOD_CHARACTER_OPTOUT") or {}

_G.AddHeadChangeModCharacterOptOut = function(character)
    if type(character) == "string" and character ~= "" then
        _G.HEADCHANGE_MOD_CHARACTER_OPTOUT[character] = true
    end
end

_G.RemoveHeadChangeModCharacterOptOut = function(character)
    if type(character) == "string" and character ~= "" then
        _G.HEADCHANGE_MOD_CHARACTER_OPTOUT[character] = nil
    end
end

local HEAD_SYMBOLS = {
    "headbase",
    "headbase_hat",
    "face",
    "swap_face",
    "face_sleep",
    "face_sailor",
    "hair",
    "hairfront",
    "hairpigtails",
    "cheeks",
    "jowls",
    "eyes",
    "mouth",
}

local VOICE_PATHS = {
    wathgrithr = "dontstarve_DLC001/characters/",
    webber = "dontstarve_DLC001/characters/",
    wanda = "wanda2/characters/",
}

local function GetHeadBuild(character, skin)
    if _G.HEADCHANGE_SUPPORT_MOD_CHARACTERS and
        skin == character and
        _G.table.contains(_G.MODCHARACTERLIST, character) then
        return character
    end

    local prefab = skin ~= nil and _G.Prefabs[skin] or nil
    local skins = prefab ~= nil and prefab.skins or nil
    return skins ~= nil and skins.normal_skin or nil
end

local function ClearHeadSymbols(inst)
    for _, symbol in ipairs(HEAD_SYMBOLS) do
        inst.AnimState:ClearOverrideSymbol(symbol)
    end
end

local function RestoreOriginalVoice(inst)
    local original = inst._headchange_voice_original
    if original == nil then
        return
    end

    inst.soundsname = original.soundsname
    inst.talker_path_override = original.talker_path_override
    inst.talksoundoverride = original.talksoundoverride
    inst.hurtsoundoverride = original.hurtsoundoverride
    inst.deathsoundoverride = original.deathsoundoverride
    inst.endtalksound = original.endtalksound
    inst.endghosttalksound = original.endghosttalksound
end

local function ApplyVoice(inst, character)
    RestoreOriginalVoice(inst)

    if character == nil or character == "" then
        return
    end

    inst.soundsname = character == "waxwell" and "maxwell" or character
    inst.talker_path_override = VOICE_PATHS[character]
        or "dontstarve/characters/"

    if character == "wanda" then
        inst.talksoundoverride = "wanda2/characters/wanda/talk_young_LP"
    else
        inst.talksoundoverride = nil
    end

    if character == "wormwood" then
        inst.endtalksound = "dontstarve/characters/wormwood/end"
    else
        inst.endtalksound = nil
    end
end

local function ApplyHeadChange(inst)
    if inst._headchange_character == nil or inst._headchange_skin == nil then
        return
    end

    local character = inst._headchange_character:value()
    local skin = inst._headchange_skin:value()

    if character == "" or skin == "" then
        ClearHeadSymbols(inst)
        RestoreOriginalVoice(inst)
        return
    end

    local build = GetHeadBuild(character, skin)
    if build == nil then
        ClearHeadSymbols(inst)
        RestoreOriginalVoice(inst)
        return
    end

    ApplyVoice(inst, character)

    for _, symbol in ipairs(HEAD_SYMBOLS) do
        inst.AnimState:OverrideSkinSymbol(symbol, build, symbol)
    end
end

local function OnHeadEquipmentChanged(inst, data)
    if data ~= nil and data.eslot == _G.EQUIPSLOTS.HEAD then
        -- Hats replace or clear headbase_hat during their equip callbacks.
        -- Reapply the selected head after that callback has completed.
        ApplyHeadChange(inst)
    end
end

AddPlayerPostInit(function(inst)
    inst._headchange_voice_original = {
        soundsname = inst.soundsname,
        talker_path_override = inst.talker_path_override,
        talksoundoverride = inst.talksoundoverride,
        hurtsoundoverride = inst.hurtsoundoverride,
        deathsoundoverride = inst.deathsoundoverride,
        endtalksound = inst.endtalksound,
        endghosttalksound = inst.endghosttalksound,
    }

    inst._headchange_character = net_string(
        inst.GUID,
        "headchange.character",
        "headchange_dirty"
    )
    inst._headchange_skin = net_string(
        inst.GUID,
        "headchange.skin",
        "headchange_dirty"
    )

    inst:ListenForEvent("headchange_dirty", ApplyHeadChange)
    inst:ListenForEvent("equip", OnHeadEquipmentChanged)
    inst:ListenForEvent("unequip", OnHeadEquipmentChanged)
    inst._headchange_apply = ApplyHeadChange

    if not _G.TheWorld.ismastersim then
        return
    end

    inst:AddComponent("headchangeable")
end)

AddComponentPostInit("skinner", function(self)
    local old_set_skin_mode = self.SetSkinMode
    self.SetSkinMode = function(skinner, ...)
        old_set_skin_mode(skinner, ...)
        ApplyHeadChange(skinner.inst)
    end
end)

AddClassPostConstruct("screens/playerhud", function(self)
    local old_open_wardrobe = self.OpenWardrobeScreen

    self.OpenWardrobeScreen = function(hud, target)
        if target == nil or target.prefab ~= "headchanger" then
            return old_open_wardrobe(hud, target)
        end

        local HeadChangeScreen = require("screens/headchangescreen")

        _G.TheCamera:PopScreenHOffset(hud)

        if hud.wardrobepopup ~= nil and hud.wardrobepopup.inst:IsValid() then
            _G.TheFrontEnd:PopScreen(hud.wardrobepopup)
        end

        hud.wardrobepopup = HeadChangeScreen(target, hud.owner)

        if not _G.TheWorld.ismastersim then
            local map = _G.TheFrontEnd:GetOpenScreenOfType("MapScreen")
            if map ~= nil and hud.controls ~= nil then
                hud.controls:HideMap()
            end
        end

        hud:ClearRecentGifts()
        hud:OpenScreenUnderPause(hud.wardrobepopup)
        return true
    end
end)

STRINGS.NAMES.HEADCHANGER = _G.HEADCHANGE_STRINGS.TITLE
STRINGS.RECIPE_DESC.HEADCHANGER = _G.HEADCHANGE_STRINGS.RECIPE_DESC
STRINGS.CHARACTERS.GENERIC.DESCRIBE.HEADCHANGER =
    _G.HEADCHANGE_STRINGS.DESCRIBE

AddRecipe2(
    "headchanger",
    {
        Ingredient("boards", 4),
        Ingredient("cutgrass", 3),
    },
    TECH.SCIENCE_TWO,
    {
        placer = "headchanger_placer",
        min_spacing = 2.5,
        image = "wardrobe.tex",
        atlas = "images/inventoryimages.xml",
    },
    { "STRUCTURES", "MAGIC" }
)

-- Reuse wardrobe construction skins for this structure.
if _G.PREFAB_SKINS ~= nil and _G.PREFAB_SKINS.wardrobe ~= nil then
    _G.PREFAB_SKINS.headchanger = _G.PREFAB_SKINS.wardrobe
    if _G.PREFAB_SKINS_IDS ~= nil and
        _G.PREFAB_SKINS_IDS.wardrobe ~= nil then
        _G.PREFAB_SKINS_IDS.headchanger = _G.PREFAB_SKINS_IDS.wardrobe
    end
end

-- Mod characters that do not support head swapping may opt out:
-- if GLOBAL.AddHeadChangeModCharacterOptOut ~= nil then
--     GLOBAL.AddHeadChangeModCharacterOptOut("character_prefab")
-- end
