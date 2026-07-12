local lang = locale == "ko" and "ko"
    or (locale == "zh" or locale == "zhr") and "zh"
    or "en"

local TEXT = {
    ko = {
        description = [[
모드 옷장에서 보유한 캐릭터와 보유한 머리 스킨을 골라
현재 캐릭터의 머리를 바꿉니다.

보유하지 않은 공식 캐릭터, 스킨은 표시되거나 적용되지 않습니다.
적용 전 서버에서 소유 여부를 다시 확인합니다.

모드 캐릭터는 서버에 활성화된 경우에만 표시됩니다.
이 모드는 Klei 또는 다른 모드 제작자의 에셋을 포함하거나 재배포하지 않습니다.
]],
        language = "언어",
        language_hover = "모드에서 사용할 언어를 선택합니다.",
        auto = "자동",
        auto_hover = "게임 언어를 자동으로 따릅니다.",
        korean = "한국어",
        english = "English",
        chinese = "简体中文",
        mod_support = "모드 캐릭터 지원",
        mod_support_hover =
            "서버에서 활성화된 모드 캐릭터를 머리 교체 목록에 표시합니다.",
        enabled = "켜짐",
        enabled_hover = "모드 캐릭터와 해당 캐릭터의 머리를 표시합니다.",
        disabled = "꺼짐",
        disabled_hover = "기본 DST 캐릭터만 표시합니다.",
    },
    en = {
        description = [[
Choose an owned character and head skin at the mod wardrobe
to change your current character's head.

Official characters and skins you do not own are not shown or applied.
Ownership is verified again by the server before applying a selection.

Mod characters are shown only when enabled on the server.
This mod does not include or redistribute assets from Klei or other mod creators.
]],
        language = "Language",
        language_hover = "Choose the language used by this mod.",
        auto = "Automatic",
        auto_hover = "Automatically follow the game language.",
        korean = "한국어",
        english = "English",
        chinese = "简体中文",
        mod_support = "Mod Character Support",
        mod_support_hover =
            "Show mod characters enabled on the server in the head selection list.",
        enabled = "Enabled",
        enabled_hover = "Show mod characters and their available heads.",
        disabled = "Disabled",
        disabled_hover = "Show only official DST characters.",
    },
    zh = {
        description = [[
在模组衣柜中选择已拥有的角色和头部皮肤，
更换当前角色的头部外观。

未拥有的官方角色和皮肤不会显示或应用。
应用前，服务器会再次验证所有权。

模组角色仅在服务器启用时显示。
本模组不包含或重新分发 Klei 或其他模组作者的资源。
]],
        language = "语言",
        language_hover = "选择本模组使用的语言。",
        auto = "自动",
        auto_hover = "自动跟随游戏语言。",
        korean = "한국어",
        english = "English",
        chinese = "简体中文",
        mod_support = "支持模组角色",
        mod_support_hover =
            "在头部选择列表中显示服务器已启用的模组角色。",
        enabled = "开启",
        enabled_hover = "显示模组角色及其可用头部。",
        disabled = "关闭",
        disabled_hover = "仅显示 DST 官方角色。",
    },
}

local T = TEXT[lang]

name = "Head Change Wardrobe"
description = T.description
author = "Flestal"
version = "1.0.2"

dst_compatible = true
client_only_mod = false
all_clients_require_mod = true

api_version = 10

icon_atlas = "modicon.xml"
icon = "modicon.tex"

server_filter_tags = {
    "head",
    "skin",
    "wardrobe",
}

configuration_options = {
    {
        name = "language",
        label = T.language,
        hover = T.language_hover,
        options = {
            {
                description = T.auto,
                data = "auto",
                hover = T.auto_hover,
            },
            {
                description = T.korean,
                data = "ko",
            },
            {
                description = T.english,
                data = "en",
            },
            {
                description = T.chinese,
                data = "zh",
            },
        },
        default = "auto",
    },
    {
        name = "support_mod_characters",
        label = T.mod_support,
        hover = T.mod_support_hover,
        options = {
            {
                description = T.enabled,
                data = true,
                hover = T.enabled_hover,
            },
            {
                description = T.disabled,
                data = false,
                hover = T.disabled_hover,
            },
        },
        default = true,
    },
}
