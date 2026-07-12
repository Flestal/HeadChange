local Screen = require("widgets/screen")
local Widget = require("widgets/widget")
local Text = require("widgets/text")
local Image = require("widgets/image")
local ItemImage = require("widgets/redux/itemimage")
local Puppet = require("widgets/skinspuppet")
local CharacterButton = require("widgets/redux/characterbutton")
local TEMPLATES = require("widgets/redux/templates")

local CHARACTER_COLUMNS = 6
local CHARACTER_ROWS = 2
local SKIN_COLUMNS = 6
local SKIN_ROWS = 2

local CHARACTER_PAGE_SIZE = CHARACTER_COLUMNS * CHARACTER_ROWS
local SKIN_PAGE_SIZE = SKIN_COLUMNS * SKIN_ROWS

local HeadChangeScreen = Class(Screen, function(self, target, owner_player)
    Screen._ctor(self, "HeadChangeScreen")

    self.target = target
    self.owner_player = owner_player
    self.characters = {}
    self.skins = {}
    self.character_page = 1
    self.skin_page = 1
    self.selected_character = nil
    self.selected_skin = nil

    self.root = self:AddChild(TEMPLATES.ScreenRoot())
    self.bg = self.root:AddChild(TEMPLATES.BrightMenuBackground())
    self.title = self.root:AddChild(
        TEMPLATES.ScreenTitle(
            HEADCHANGE_STRINGS.TITLE,
            HEADCHANGE_STRINGS.OWNED_FILTER
        )
    )

    self.preview_root = self.root:AddChild(Widget("preview_root"))
    self.preview_root:SetPosition(-430, -25)

    self.glow = self.preview_root:AddChild(
        Image("images/lobbyscreen.xml", "glow.tex")
    )
    self.glow:SetScale(1.8)
    self.glow:SetTint(1, 1, 1, 0.45)
    self.glow:SetClickable(false)

    self.puppet = self.preview_root:AddChild(Puppet())
    self.puppet:AddShadow()
    self.puppet:SetScale(3)
    self.puppet:SetClickable(false)

    self.selection_text = self.preview_root:AddChild(Text(BODYTEXTFONT, 28))
    self.selection_text:SetPosition(0, -235)
    self.selection_text:SetRegionSize(360, 90)
    self.selection_text:EnableWordWrap(true)

    self.character_root = self.root:AddChild(Widget("character_root"))
    self.character_root:SetPosition(175, 195)

    self.skin_root = self.root:AddChild(Widget("skin_root"))
    self.skin_root:SetPosition(175, -80)

    self.character_label = self.root:AddChild(
        Text(HEADERFONT, 32, HEADCHANGE_STRINGS.CHARACTER_SELECT)
    )
    self.character_label:SetPosition(175, 300)

    self.skin_label = self.root:AddChild(
        Text(HEADERFONT, 32, HEADCHANGE_STRINGS.SKIN_SELECT)
    )
    self.skin_label:SetPosition(175, -5)

    self.character_prev = self.root:AddChild(TEMPLATES.StandardButton(
        function() self:ChangeCharacterPage(-1) end,
        "<",
        { 46, 42 }
    ))
    self.character_prev:SetPosition(485, 300)

    self.character_page_text = self.root:AddChild(Text(BODYTEXTFONT, 23, ""))
    self.character_page_text:SetPosition(535, 300)

    self.character_next = self.root:AddChild(TEMPLATES.StandardButton(
        function() self:ChangeCharacterPage(1) end,
        ">",
        { 46, 42 }
    ))
    self.character_next:SetPosition(585, 300)

    self.skin_prev = self.root:AddChild(TEMPLATES.StandardButton(
        function() self:ChangeSkinPage(-1) end,
        "<",
        { 46, 42 }
    ))
    self.skin_prev:SetPosition(485, -5)

    self.skin_page_text = self.root:AddChild(Text(BODYTEXTFONT, 23, ""))
    self.skin_page_text:SetPosition(535, -5)

    self.skin_next = self.root:AddChild(TEMPLATES.StandardButton(
        function() self:ChangeSkinPage(1) end,
        ">",
        { 46, 42 }
    ))
    self.skin_next:SetPosition(585, -5)

    self.apply_button = self.root:AddChild(TEMPLATES.StandardButton(
        function() self:ApplySelection() end,
        HEADCHANGE_STRINGS.APPLY,
        { 180, 50 }
    ))
    self.apply_button:SetPosition(285, -310)
    self.apply_button:Disable()

    local owned_only_text = HEADCHANGE_SUPPORT_MOD_CHARACTERS
        and HEADCHANGE_STRINGS.OWNED_AND_MODS
        or HEADCHANGE_STRINGS.OWNED_ONLY

    self.owned_only_label = self.root:AddChild(Text(
        BODYTEXTFONT,
        22,
        owned_only_text
    ))
    self.owned_only_label:SetRegionSize(620, 50)
    self.owned_only_label:SetHAlign(ANCHOR_RIGHT)
    self.owned_only_label:SetPosition(-125, -310)

    self.cancel_button = self.root:AddChild(TEMPLATES.StandardButton(
        function() self:Cancel() end,
        HEADCHANGE_STRINGS.CANCEL,
        { 180, 50 }
    ))
    self.cancel_button:SetPosition(485, -310)

    self:BuildOwnedCharacterList()
    self:RefreshCharacterButtons()

    if self.characters[1] ~= nil then
        self:SelectCharacter(self.characters[1])
    end
end)

local function GetCharacterName(character)
    return STRINGS.CHARACTER_NAMES[string.upper(character)] or character
end

local function GetSkinDisplayName(skin)
    if table.contains(MODCHARACTERLIST, skin) then
        return GetCharacterName(skin) .. HEADCHANGE_STRINGS.DEFAULT_HEAD
    end
    return STRINGS.SKIN_NAMES[skin] or skin
end

local function SetPagerState(previous, nextbutton, page, page_count)
    if page <= 1 then
        previous:Disable()
    else
        previous:Enable()
    end

    if page >= page_count then
        nextbutton:Disable()
    else
        nextbutton:Enable()
    end
end

function HeadChangeScreen:BuildOwnedCharacterList()
    local added = {}

    for _, character in ipairs(DST_CHARACTERLIST) do
        if IsCharacterOwned(character) then
            table.insert(self.characters, character)
            added[character] = true
        end
    end

    if HEADCHANGE_SUPPORT_MOD_CHARACTERS then
        for _, character in ipairs(MODCHARACTERLIST) do
            if not added[character] and
                not HEADCHANGE_MOD_CHARACTER_OPTOUT[character] then
                table.insert(self.characters, character)
                added[character] = true
            end
        end
    end
end

function HeadChangeScreen:ClearButtons(buttons)
    if buttons ~= nil then
        for _, button in ipairs(buttons) do
            button:Kill()
        end
    end
    return {}
end

function HeadChangeScreen:MakeCharacterButton(character)
    local button = CharacterButton(
        character,
        nil,
        function() self:SelectCharacter(character) end
    )
    button:SetHoverText(GetCharacterName(character), {
        font = NEWFONT_OUTLINE,
        offset_y = 58,
        colour = UICOLOURS.WHITE,
    })
    return button
end

function HeadChangeScreen:RefreshCharacterButtons()
    self.character_buttons = self:ClearButtons(self.character_buttons)

    local page_count = math.max(
        1,
        math.ceil(#self.characters / CHARACTER_PAGE_SIZE)
    )
    self.character_page = math.clamp(self.character_page, 1, page_count)
    local first = (self.character_page - 1) * CHARACTER_PAGE_SIZE + 1
    local last = math.min(first + CHARACTER_PAGE_SIZE - 1, #self.characters)

    for index = first, last do
        local character = self.characters[index]
        local local_index = index - first
        local column = local_index % CHARACTER_COLUMNS
        local row = math.floor(local_index / CHARACTER_COLUMNS)
        local button = self.character_root:AddChild(
            self:MakeCharacterButton(character)
        )
        button:SetPosition(
            (column - (CHARACTER_COLUMNS - 1) / 2) * 112,
            -row * 112
        )
        if character == self.selected_character then
            button:Select()
        end
        table.insert(self.character_buttons, button)
    end

    self.character_page_text:SetString(
        string.format("%d/%d", self.character_page, page_count)
    )
    SetPagerState(
        self.character_prev,
        self.character_next,
        self.character_page,
        page_count
    )
end

function HeadChangeScreen:ChangeCharacterPage(delta)
    self.character_page = self.character_page + delta
    self:RefreshCharacterButtons()
end

function HeadChangeScreen:SelectCharacter(character)
    self.selected_character = character
    self.selected_skin = nil
    self.skin_page = 1
    self.skins = {}

    local bases = GetCharacterSkinBases(character) or {}
    local is_mod_character = table.contains(MODCHARACTERLIST, character)

    if is_mod_character then
        table.insert(self.skins, character)
    end

    for skin in pairs(bases) do
        if IsDefaultSkinOwned(skin) or
            TheInventory:CheckOwnership(skin) then
            table.insert(self.skins, skin)
        end
    end

    table.sort(self.skins, function(a, b)
        if a == character or a == character .. "_none" then
            return true
        elseif b == character or b == character .. "_none" then
            return false
        end
        return GetSkinDisplayName(a) < GetSkinDisplayName(b)
    end)

    self:RefreshCharacterButtons()
    self:RefreshSkinButtons()

    if self.skins[1] ~= nil then
        self:SelectSkin(self.skins[1])
    else
        self.selection_text:SetString(
            GetCharacterName(character)
                .. "\n"
                .. HEADCHANGE_STRINGS.NO_OWNED_SKINS
        )
        self.apply_button:Disable()
    end
end

function HeadChangeScreen:MakeSkinButton(skin)
    if table.contains(MODCHARACTERLIST, self.selected_character) and
        skin == self.selected_character then
        local button = CharacterButton(
            self.selected_character,
            nil,
            function() self:SelectSkin(skin) end
        )
        button:SetHoverText(
            GetCharacterName(self.selected_character)
                .. HEADCHANGE_STRINGS.DEFAULT_HEAD,
            {
                font = NEWFONT_OUTLINE,
                offset_y = 62,
                colour = UICOLOURS.WHITE,
            }
        )
        return button
    end

    local button = ItemImage(Profile, self)
    button:ScaleToSize(96)
    button:SetItem("base", skin, 0)
    button:SetInteractionState(
        skin == self.selected_skin,
        true,
        skin == self.selected_skin,
        false,
        true
    )
    button:SetOnClick(function() self:SelectSkin(skin) end)
    button:SetHoverText(GetSkinDisplayName(skin), {
        font = NEWFONT_OUTLINE,
        offset_y = 62,
        colour = UICOLOURS.WHITE,
    })
    return button
end

function HeadChangeScreen:RefreshSkinButtons()
    self.skin_buttons = self:ClearButtons(self.skin_buttons)

    local page_count = math.max(1, math.ceil(#self.skins / SKIN_PAGE_SIZE))
    self.skin_page = math.clamp(self.skin_page, 1, page_count)
    local first = (self.skin_page - 1) * SKIN_PAGE_SIZE + 1
    local last = math.min(first + SKIN_PAGE_SIZE - 1, #self.skins)

    for index = first, last do
        local skin = self.skins[index]
        local local_index = index - first
        local column = local_index % SKIN_COLUMNS
        local row = math.floor(local_index / SKIN_COLUMNS)
        local button = self.skin_root:AddChild(self:MakeSkinButton(skin))
        button:SetPosition(
            (column - (SKIN_COLUMNS - 1) / 2) * 112,
            -row * 112
        )
        table.insert(self.skin_buttons, button)
    end

    self.skin_page_text:SetString(
        string.format("%d/%d", self.skin_page, page_count)
    )
    SetPagerState(
        self.skin_prev,
        self.skin_next,
        self.skin_page,
        page_count
    )
end

function HeadChangeScreen:ChangeSkinPage(delta)
    self.skin_page = self.skin_page + delta
    self:RefreshSkinButtons()
end

function HeadChangeScreen:SelectSkin(skin)
    self.selected_skin = skin
    self.puppet:SetSkins(
        self.selected_character,
        skin,
        { body = "", hand = "", legs = "", feet = "" }
    )
    self.selection_text:SetString(
        GetCharacterName(self.selected_character)
            .. "\n"
            .. GetSkinDisplayName(skin)
    )
    self.apply_button:Enable()
    self:RefreshSkinButtons()
end

function HeadChangeScreen:ApplySelection()
    if self.selected_character == nil or self.selected_skin == nil then
        return
    end

    POPUPS.WARDROBE:Close(
        self.owner_player,
        self.selected_skin,
        self.selected_character,
        "",
        "",
        ""
    )
end

function HeadChangeScreen:Cancel()
    POPUPS.WARDROBE:Close(self.owner_player, "", "", "", "", "")
end

function HeadChangeScreen:OnControl(control, down)
    if HeadChangeScreen._base.OnControl(self, control, down) then
        return true
    elseif not down and control == CONTROL_CANCEL then
        self:Cancel()
        return true
    end
end

function HeadChangeScreen:GetHelpText()
    local controller_id = TheInput:GetControllerID()
    return TheInput:GetLocalizedControl(
        controller_id,
        CONTROL_CANCEL
    ) .. " " .. HEADCHANGE_STRINGS.CANCEL
end

return HeadChangeScreen
