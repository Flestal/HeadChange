local STRINGS_BY_LANGUAGE = {
    ko = {
        TITLE = "머리 교체 옷장",
        OWNED_FILTER = "소유 필터: 켜짐 (고정)",
        CHARACTER_SELECT = "1. 캐릭터 선택",
        SKIN_SELECT = "2. 머리 스킨 선택",
        APPLY = "적용",
        CANCEL = "취소",
        OWNED_ONLY = "보유한 캐릭터와 머리 스킨만 표시됩니다",
        OWNED_AND_MODS =
            "보유한 캐릭터/서버에서 활성화된 모드 캐릭터와 머리 스킨만 표시됩니다",
        DEFAULT_HEAD = " 기본 머리",
        NO_OWNED_SKINS = "보유한 머리 스킨 없음",
        RECIPE_DESC = "머리와 목소리를 다른 생존자로 바꿉니다.",
        DESCRIBE = "얼굴만 빌리는 건 과학적으로 괜찮겠지.",
    },
    en = {
        TITLE = "Head Change Wardrobe",
        OWNED_FILTER = "Ownership Filter: On (Locked)",
        CHARACTER_SELECT = "1. Select Character",
        SKIN_SELECT = "2. Select Head Skin",
        APPLY = "Apply",
        CANCEL = "Cancel",
        OWNED_ONLY = "Only owned characters and head skins are shown",
        OWNED_AND_MODS =
            "Only owned characters, enabled mod characters, and head skins are shown",
        DEFAULT_HEAD = " Default Head",
        NO_OWNED_SKINS = "No owned head skins",
        RECIPE_DESC = "Change your head and voice to another survivor.",
        DESCRIBE = "Borrowing a face should be scientifically acceptable.",
    },
    zh = {
        TITLE = "头部更换衣柜",
        OWNED_FILTER = "所有权筛选：开启（固定）",
        CHARACTER_SELECT = "1. 选择角色",
        SKIN_SELECT = "2. 选择头部皮肤",
        APPLY = "应用",
        CANCEL = "取消",
        OWNED_ONLY = "仅显示已拥有的角色和头部皮肤",
        OWNED_AND_MODS =
            "仅显示已拥有的角色、服务器启用的模组角色及头部皮肤",
        DEFAULT_HEAD = " 默认头部",
        NO_OWNED_SKINS = "没有已拥有的头部皮肤",
        RECIPE_DESC = "将头部和声音更换为另一名幸存者。",
        DESCRIBE = "借一张脸应该不违背科学吧。",
    },
}

local function ResolveLanguage(configured_language)
    if configured_language == "ko" or
        configured_language == "en" or
        configured_language == "zh" then
        return configured_language
    end

    local code = LOC ~= nil and LOC.GetLocaleCode ~= nil
        and LOC.GetLocaleCode()
        or "en"

    if code == "ko" then
        return "ko"
    elseif code == "zh" or code == "zhr" then
        return "zh"
    end
    return "en"
end

return function(configured_language)
    return STRINGS_BY_LANGUAGE[ResolveLanguage(configured_language)]
end
