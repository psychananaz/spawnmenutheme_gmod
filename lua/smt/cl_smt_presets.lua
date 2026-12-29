local Theme = SMT.Theme

---@class SMT.ThemeData
---@field colors? table<string, number[]> Changed colours only, as { r, g, b, a } by palette key.
---@field flat? table<string, boolean> Materials with their texture turned off.

---@param from Color
---@param to Color
---@param amount number
---@return Color
local function mix(from, to, amount)
    local result = Color(0, 0, 0)
    Theme.Blend(result, from, to, amount, 255)
    return result
end

---Black or white, whichever is readable on the given colour.
---@param color Color
---@return Color
local function readableOn(color)
    local brightness = color.r * 0.3 + color.g * 0.59 + color.b * 0.11
    return brightness > 150 and Color(20, 20, 20) or Color(255, 255, 255)
end

---Works out a whole theme from three colours.
---@param background Color
---@param text Color
---@param accent Color
---@param isFlat? boolean Turns all textures off.
---@return SMT.ThemeData
function Theme.Generate(background, text, accent, isFlat)
    local function shade(amount) return mix(background, text, amount) end

    local muted = mix(text, background, 0.4)
    local border = shade(0.3)
    local header = mix(background, accent, 0.55)
    -- Inputs go the other way from the text, so they look sunken in dark themes and bright in light ones.
    local input = mix(background, readableOn(text), 0.35)

    local palette = {
        window = background,
        title_bar = shade(0.1),
        title_text = text,
        title_text_inactive = muted,
        window_border = border,

        sheet = background,
        tab_active = background,
        tab_active_text = text,
        tab_inactive = shade(0.12),
        tab_inactive_text = muted,

        panel = shade(0.05),
        tree = shade(0.04),
        tree_lines = border,
        list = shade(0.04),
        list_alt = shade(0.08),
        list_hover = shade(0.18),

        category_list = shade(0.04),
        category_header = header,
        category_header_text = readableOn(header),
        category_body = shade(0.04),

        button = shade(0.14),
        button_hover = shade(0.22),
        button_down = mix(background, accent, 0.7),
        button_disabled = shade(0.07),
        button_border = border,
        button_text = text,
        button_text_disabled = mix(text, background, 0.55),

        field = input,
        field_disabled = shade(0.07),
        field_border = border,
        field_focus = accent,
        field_text = text,
        field_placeholder = muted,
        check = accent,

        menu = shade(0.06),
        menu_hover = mix(background, accent, 0.6),
        menu_border = border,
        menu_bar = shade(0.08),
        tooltip = shade(0.12),
        tooltip_text = text,

        scroll_track = shade(0.03),
        scroll_grip = shade(0.25),
        scroll_grip_hover = shade(0.35),
        scroll_grip_down = accent,
        slider_line = border,
        slider_knob = accent,
        progress = accent,

        text = text,
        text_highlight = mix(accent, text, 0.3),
        accent = accent,
        selected_text = readableOn(accent),
    }

    local data = { colors = {}, flat = {} }
    for key, color in pairs(palette) do data.colors[key] = { color.r, color.g, color.b, color.a } end

    if isFlat then
        for _, group in ipairs(Theme.Groups) do
            for _, material in ipairs(group.materials) do data.flat[material[1]] = true end
        end
    end

    return data
end

---@type { name: string, data: SMT.ThemeData }[]
Theme.Presets = {
    { name = "Default Derma", data = {} },
    { name = "Dark", data = Theme.Generate(Color(38, 39, 43), Color(232, 232, 235), Color(66, 133, 244)) },
    { name = "Midnight", data = Theme.Generate(Color(20, 24, 42), Color(214, 222, 244), Color(118, 120, 255)) },
    { name = "Forest", data = Theme.Generate(Color(28, 36, 31), Color(224, 233, 222), Color(92, 172, 92)) },
    { name = "Rose", data = Theme.Generate(Color(46, 29, 39), Color(246, 226, 236), Color(226, 86, 142)) },
    { name = "Light", data = Theme.Generate(Color(238, 239, 242), Color(36, 38, 45), Color(40, 112, 230)) },
    { name = "Flat dark", data = Theme.Generate(Color(30, 31, 34), Color(230, 230, 232), Color(80, 150, 250), true) },
    { name = "High contrast", data = Theme.Generate(Color(0, 0, 0), Color(255, 255, 255), Color(255, 210, 0), true) },
}
