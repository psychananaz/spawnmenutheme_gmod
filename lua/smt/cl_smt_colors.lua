SMT.Theme = SMT.Theme or {}

---@class SMT.ThemeColor
---@field [1] string Key in SMT.Theme.Colors.
---@field [2] string Label on the settings page.
---@field [3] Color Default.
---@field convar? string Defaults to smt_<key>.

---@class SMT.ThemeGroup
---@field name string
---@field materials { [1]: string, [2]: string }[] Id and label.
---@field colors SMT.ThemeColor[]

-- Each group is a settings page. The defaults are sampled from the default Derma skin,
-- and anything still at its default is drawn by that skin.
---@type SMT.ThemeGroup[]
SMT.Theme.Groups = {
    {
        name = "Windows",
        materials = {
            { "window", "Window texture" },
            { "window_button", "Window button texture" },
        },
        colors = {
            { "window",              "Window background",      Color(108, 111, 114), convar = "smt_bg" },
            { "title_bar",           "Title bar",              Color(120, 123, 125) },
            { "title_text",          "Title text",             Color(255, 255, 255, 204) },
            { "title_text_inactive", "Unfocused title text",   Color(162, 163, 165) },
            { "window_border",       "Window border",          Color(75, 75, 75) },
        },
    },
    {
        name = "Tabs",
        materials = {
            { "tab", "Tab texture" },
            { "sheet", "Page texture" },
        },
        colors = {
            { "sheet",             "Page background",   Color(157, 161, 165, 153) },
            { "tab_active",        "Active tab",        Color(157, 161, 165) },
            { "tab_active_text",   "Active tab text",   Color(255, 255, 255) },
            { "tab_inactive",      "Inactive tab",      Color(120, 122, 124) },
            { "tab_inactive_text", "Inactive tab text", Color(174, 175, 176) },
        },
    },
    {
        name = "Panels and lists",
        materials = {
            { "panel", "Panel texture" },
            { "tree", "Tree texture" },
            { "list", "List texture" },
        },
        colors = {
            { "panel",      "Panel background", Color(234, 234, 234) },
            { "tree",       "Tree background",  Color(255, 255, 255) },
            { "tree_lines", "Tree lines",       Color(202, 209, 215) },
            { "list",       "List background",  Color(253, 253, 253) },
            { "list_alt",   "Alternate rows",   Color(243, 243, 243) },
            { "list_hover", "Hovered row",      Color(188, 208, 251) },
        },
    },
    {
        name = "Categories",
        materials = {
            { "category", "Category texture" },
        },
        colors = {
            { "category_list",        "Category list",        Color(255, 255, 255) },
            { "category_header",      "Category header",      Color(0, 168, 255, 204) },
            { "category_header_text", "Category header text", Color(255, 255, 255, 230) },
            { "category_body",        "Category background",  Color(255, 255, 255) },
        },
    },
    {
        name = "Buttons",
        materials = {
            { "button", "Button texture" },
        },
        colors = {
            { "button",               "Button",               Color(227, 227, 227) },
            { "button_hover",         "Hovered button",       Color(240, 240, 240) },
            { "button_down",          "Pressed button",       Color(84, 178, 245) },
            { "button_disabled",      "Disabled button",      Color(195, 195, 195) },
            { "button_border",        "Button border",        Color(82, 82, 82) },
            { "button_text",          "Button and menu text", Color(82, 82, 82) },
            { "button_text_disabled", "Disabled text",        Color(116, 116, 116) },
        },
    },
    {
        name = "Inputs",
        materials = {
            { "field", "Input texture" },
            { "checkbox", "Checkbox texture" },
        },
        colors = {
            { "field",             "Input background",     Color(255, 255, 255) },
            { "field_disabled",    "Disabled input",       Color(192, 192, 192) },
            { "field_border",      "Input border",         Color(62, 62, 62) },
            { "field_focus",       "Focused input border", Color(97, 100, 102) },
            { "field_text",        "Input text",           Color(20, 20, 20) },
            { "field_placeholder", "Placeholder text",     Color(128, 128, 128) },
            { "check",             "Check mark",           Color(118, 189, 118) },
        },
    },
    {
        name = "Menus and tooltips",
        materials = {
            { "menu", "Menu texture" },
            { "tooltip", "Tooltip texture" },
        },
        colors = {
            { "menu",         "Menu background",    Color(250, 250, 250) },
            { "menu_hover",   "Hovered menu entry", Color(188, 214, 245) },
            { "menu_border",  "Menu border",        Color(96, 96, 96) },
            { "menu_bar",     "Menu bar",           Color(236, 236, 236) },
            { "tooltip",      "Tooltip background", Color(249, 238, 181) },
            { "tooltip_text", "Tooltip text",       Color(110, 102, 60) },
        },
    },
    {
        name = "Scrollbars and sliders",
        materials = {
            { "scrollbar", "Scrollbar texture" },
            { "slider", "Slider texture" },
            { "progress", "Progress bar texture" },
        },
        colors = {
            { "scroll_track",      "Scrollbar track", Color(184, 184, 184, 230) },
            { "scroll_grip",       "Scrollbar grip",  Color(220, 220, 220) },
            { "scroll_grip_hover", "Hovered grip",    Color(235, 235, 235) },
            { "scroll_grip_down",  "Dragged grip",    Color(99, 202, 255) },
            { "slider_line",       "Slider line",     Color(0, 0, 0, 100) },
            { "slider_knob",       "Slider knob",     Color(210, 210, 210) },
            { "progress",          "Progress bar",    Color(25, 239, 61) },
        },
    },
    {
        name = "Text and selection",
        materials = {
            { "selection", "Selection texture" },
        },
        colors = {
            { "text",           "Text",             Color(10, 10, 10), convar = "smt_text" },
            { "text_highlight", "Highlighted text", Color(255, 0, 0) },
            { "accent",         "Selection",        Color(91, 140, 248),  convar = "smt_accent" },
            { "selected_text",  "Selected text",    Color(255, 255, 255) },
        },
    },
}

---@param entry SMT.ThemeColor
---@return string
function SMT.Theme.ConVarOf(entry)
    return entry.convar or ("smt_" .. entry[1])
end

---@param material string
---@return string
function SMT.Theme.TextureConVarOf(material)
    return "smt_texture_" .. material
end
