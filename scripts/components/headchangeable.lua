local HeadChangeable = Class(function(self, inst)
    self.inst = inst
    self.character = ""
    self.skin = ""
end)

local function LogOwnershipRejection(inst, character, skin, reason)
    print(string.format(
        "[HeadChange] Ownership rejected: userid=%s character=%s skin=%s reason=%s",
        tostring(inst.userid or "?"),
        tostring(character or "?"),
        tostring(skin or "?"),
        tostring(reason or "unknown")
    ))
end

local function HasCharacterOwnership(inst, character, is_mod_character)
    if is_mod_character then
        return HEADCHANGE_SUPPORT_MOD_CHARACTERS
    end

    if not IsRestrictedCharacter(character) then
        return true
    end

    return inst.userid ~= nil and
        TheInventory:CheckClientOwnership(
            inst.userid,
            character .. "_none"
        )
end

local function HasSkinOwnership(inst, character, skin, is_mod_character)
    if is_mod_character and skin == character then
        return true
    end

    if skin == character .. "_none" then
        return true
    end

    return inst.userid ~= nil and
        TheInventory:CheckClientOwnership(inst.userid, skin)
end

local function IsValidSelection(inst, character, skin)
    local is_mod_character = table.contains(MODCHARACTERLIST, character)

    if character == nil or character == "" or
        skin == nil or skin == "" or
        (not table.contains(DST_CHARACTERLIST, character) and
        not is_mod_character) or
        (is_mod_character and not HEADCHANGE_SUPPORT_MOD_CHARACTERS) then
        return false
    end

    if is_mod_character and
        HEADCHANGE_MOD_CHARACTER_OPTOUT[character] then
        print(string.format(
            "[HeadChange] Selection rejected: userid=%s character=%s skin=%s reason=mod_character_opted_out",
            tostring(inst.userid or "?"),
            tostring(character or "?"),
            tostring(skin or "?")
        ))
        return false
    end

    local owns_character =
        HasCharacterOwnership(inst, character, is_mod_character)
    if not owns_character then
        LogOwnershipRejection(
            inst,
            character,
            skin,
            "character_not_owned"
        )
        return false
    end

    local owns_skin =
        HasSkinOwnership(inst, character, skin, is_mod_character)
    if not owns_skin then
        LogOwnershipRejection(
            inst,
            character,
            skin,
            "skin_not_owned"
        )
        return false
    end

    if is_mod_character and skin == character then
        return Prefabs[character] ~= nil
    end

    local bases = GetCharacterSkinBases(character) or {}
    local prefab = Prefabs[skin]
    return bases[skin] ~= nil and
        prefab ~= nil and
        prefab.skins ~= nil and
        prefab.skins.normal_skin ~= nil
end

function HeadChangeable:SetSelection(character, skin)
    if not IsValidSelection(self.inst, character, skin) then
        return false
    end

    self.character = character
    self.skin = skin
    self.inst._headchange_character:set(character)
    self.inst._headchange_skin:set(skin)
    if self.inst._headchange_apply ~= nil then
        self.inst:_headchange_apply()
    end
    return true
end

function HeadChangeable:ClearSelection()
    self.character = ""
    self.skin = ""
    self.inst._headchange_character:set("")
    self.inst._headchange_skin:set("")
    if self.inst._headchange_apply ~= nil then
        self.inst:_headchange_apply()
    end
end

function HeadChangeable:OnSave()
    if self.character == "" or self.skin == "" then
        return nil
    end

    return {
        character = self.character,
        skin = self.skin,
    }
end

function HeadChangeable:OnLoad(data)
    if data == nil or
        not self:SetSelection(data.character, data.skin) then
        self:ClearSelection()
    end
end

return HeadChangeable
