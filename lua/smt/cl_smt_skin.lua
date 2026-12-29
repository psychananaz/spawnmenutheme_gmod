-- Derma's default skin paints every panel through the drawing functions in SKIN.tex and
-- the text colours in SKIN.Colours. The tables below say which palette colour each of them uses.
-- An entry replaces the default one only once a colour it uses has been customised,
-- so an untouched theme is the default Derma skin.

local C = SMT.Theme.Colors
local Customized = SMT.Theme.Customized

local SKIN = {
    PrintName = "SMT Skin",
    Author = "SMT",
    DermaVersion = 1,
}

---@alias SMT.Draw fun(x: number, y: number, w: number, h: number, tint?: Color)

-- The default skin's texture split into white layers, so its shapes keep their corners and shading in any colour.
-- They share the original's layout. The shade layer holds the highlights and shadows and is never coloured.
local layers = {
    fill = Material("smt/fill.png"),
    shade = Material("smt/shade.png"),
    border = Material("smt/border.png"),
    mark = Material("smt/mark.png"),
}

---The palette colours for a piece of the default skin's artwork.
---@class SMT.Paint
---@field fill? Color
---@field border? Color
---@field mark? Color The symbol on top, such as a check mark or an arrow. The title bar for windows.
local Paint = {}

---@param fill? Color
---@param border? Color
---@param mark? Color
---@return SMT.Paint
local function paint(fill, border, mark)
    return setmetatable({ fill = fill, border = border, mark = mark }, Paint)
end

local setMaterial = surface.SetMaterial
local tinted = Color(255, 255, 255)

---Runs a default drawing function with one of our layers in place of its texture. The function keeps
---its texture and region to itself, so swapping the texture as it is set is what lets us reuse it.
---@param original SMT.Draw
---@param layer IMaterial
---@param color Color
---@param tint? Color Multiplied in, which is how the default skin treats a panel's own background colour.
local function drawLayer(original, layer, color, x, y, w, h, tint)
    if tint then
        tinted:SetUnpacked(color.r * tint.r / 255, color.g * tint.g / 255, color.b * tint.b / 255, color.a * tint.a / 255)
    else
        tinted:SetUnpacked(color.r, color.g, color.b, color.a)
    end

    ---@diagnostic disable-next-line: duplicate-set-field
    surface.SetMaterial = function() setMaterial(layer) end
    original(x, y, w, h, tinted)
    surface.SetMaterial = setMaterial
end

local shadeColor = Color(255, 255, 255)

---@param colors SMT.Paint
---@param original SMT.Draw
---@return SMT.Draw
local function recolor(colors, original)
    local fill, border, mark = colors.fill, colors.border, colors.mark

    return function(x, y, w, h, tint)
        if fill then
            shadeColor.a = fill.a
            drawLayer(original, layers.fill, fill, x, y, w, h, tint)
            drawLayer(original, layers.shade, shadeColor, x, y, w, h)
        end

        if border then drawLayer(original, layers.border, border, x, y, w, h) end
        if mark then drawLayer(original, layers.mark, mark, x, y, w, h) end
    end
end

local button = paint(C.button, C.button_border)
local buttonHover = paint(C.button_hover, C.button_border)
local buttonDown = paint(C.button_down, C.button_border)
local buttonDisabled = paint(C.button_disabled, C.button_border)
local field = paint(C.field, C.field_border)
local fieldFocus = paint(C.field, C.field_focus)
local fieldDisabled = paint(C.field_disabled, C.field_border)
local window = paint(C.window, C.window_border, C.title_bar)
local selection = paint(C.accent)
local tab = paint(C.tab_active)
local tabInactive = paint(C.tab_inactive)

local shapes = {
    Selection = selection,

    Panels = {
        Normal = paint(C.panel),
        Bright = paint(C.button),
        Dark = paint(C.window),
        Highlight = selection,
    },

    Button = button,
    Button_Hovered = buttonHover,
    Button_Down = buttonDown,
    Button_Dead = buttonDisabled,

    Tree = paint(C.tree),
    TreePlus = paint(C.field, C.field_border, C.field_text),
    TreeMinus = paint(C.field, C.field_border, C.field_text),

    Checkbox = field,
    Checkbox_Checked = paint(C.field, C.field_border, C.check),
    CheckboxD = fieldDisabled,
    CheckboxD_Checked = paint(C.field_disabled, C.field_border, C.button_text_disabled),
    RadioButton = field,
    RadioButton_Checked = paint(C.field, C.field_border, C.check),
    RadioButtonD = fieldDisabled,
    RadioButtonD_Checked = paint(C.field_disabled, C.field_border, C.button_text_disabled),

    TextBox = field,
    TextBox_Focus = fieldFocus,
    TextBox_Disabled = fieldDisabled,

    MenuBG = paint(C.menu, C.menu_border),
    MenuBG_Column = paint(C.menu, C.menu_border),
    MenuBG_Hover = paint(C.menu_hover),
    Menu_Strip = paint(C.menu_bar),
    Menu_Check = paint(nil, nil, C.check),
    Menu = { RightArrow = paint(nil, nil, C.button_text) },

    Tab_Control = paint(C.sheet),
    TabT_Active = tab,
    TabT_Inactive = tabInactive,

    Window = {
        Normal = window,
        Inactive = window,
    },

    Scroller = {
        TrackV = paint(C.scroll_track),
        TrackH = paint(C.scroll_track),
    },

    Input = {
        ComboBox = {
            Normal = field,
            Hover = fieldFocus,
            Down = fieldFocus,
            Disabled = fieldDisabled,
            Button = {
                Normal = paint(nil, nil, C.field_text),
                Hover = paint(nil, nil, C.field_text),
                -- Collapsed categories use this one for the arrow in their header.
                Down = paint(nil, nil, C.category_header_text),
                Disabled = paint(nil, nil, C.field_placeholder),
            },
        },
        UpDown = {},
        Slider = {},
        ListBox = {
            Background = paint(C.list, C.field_border),
            Hovered = paint(C.list_hover),
            EvenLine = paint(C.list_alt),
            EvenLineSelected = selection,
            OddLineSelected = selection,
        },
    },

    ProgressBar = {
        Back = field,
        Front = paint(C.progress),
    },

    CategoryList = {
        Outer = paint(C.category_list),
        Header = paint(C.category_header),
        InnerH = paint(C.category_header),
        Inner = paint(C.category_body),
    },

    Tooltip = paint(C.tooltip, C.menu_border),
}

for _, name in ipairs({ "Close", "Maxi", "Restore", "Mini" }) do
    shapes.Window[name] = paint(C.button, nil, C.title_text)
    shapes.Window[name .. "_Hover"] = paint(C.button_hover, nil, C.title_text)
    shapes.Window[name .. "_Down"] = paint(C.button_down, nil, C.title_text)
end

for _, axis in ipairs({ "H", "V" }) do
    shapes.Scroller["Button" .. axis .. "_Normal"] = paint(C.scroll_grip, C.button_border)
    shapes.Scroller["Button" .. axis .. "_Hover"] = paint(C.scroll_grip_hover, C.button_border)
    shapes.Scroller["Button" .. axis .. "_Down"] = paint(C.scroll_grip_down, C.button_border)
    shapes.Scroller["Button" .. axis .. "_Disabled"] = paint(C.scroll_track, C.button_border)

    shapes.Input.Slider[axis] = {
        Normal = paint(C.slider_knob, C.button_border),
        Hover = buttonHover,
        Down = buttonDown,
        Disabled = buttonDisabled,
    }
end

for _, side in ipairs({ "Up", "Down", "Left", "Right" }) do
    shapes.Scroller[side .. "Button_Normal"] = paint(C.button, C.button_border, C.button_text)
    shapes.Scroller[side .. "Button_Hover"] = paint(C.button_hover, C.button_border, C.button_text)
    shapes.Scroller[side .. "Button_Down"] = paint(C.button_down, C.button_border, C.button_text)
end

for _, side in ipairs({ "Up", "Down" }) do
    shapes.Input.UpDown[side] = {
        Normal = paint(nil, nil, C.field_text),
        Hover = paint(nil, nil, C.field_text),
        Down = paint(nil, nil, C.field_focus),
        Disabled = paint(nil, nil, C.field_placeholder),
    }
end

local buttonText = {
    Normal = C.button_text,
    Hover = C.button_text,
    Down = C.button_text,
    Disabled = C.button_text_disabled,
}

local function categoryLine(background)
    return {
        Text = C.text,
        Text_Hover = C.text,
        Text_Selected = C.selected_text,
        Text_Disabled = C.button_text_disabled,
        Button = background,
        Button_Hover = C.list_hover,
        Button_Selected = C.accent,
        Button_Disabled = C.button_disabled,
    }
end

local textColors = {
    Window = { TitleActive = C.title_text, TitleInactive = C.title_text_inactive },
    Button = buttonText,
    Tab = {
        Active = {
            Normal = C.tab_active_text,
            Hover = C.tab_active_text,
            Down = C.tab_active_text,
            Disabled = C.tab_inactive_text,
        },
        Inactive = {
            Normal = C.tab_inactive_text,
            Hover = C.tab_active_text,
            Down = C.tab_active_text,
            Disabled = C.tab_inactive_text,
        },
    },
    Label = { Default = C.text, Bright = C.text, Dark = C.text, Highlight = C.text_highlight },
    Tree = { Lines = C.tree_lines, Normal = C.text, Hover = C.text, Selected = C.selected_text },
    Properties = {
        Line_Normal = C.list,
        Line_Selected = C.accent,
        Line_Hover = C.list_hover,
        Title = C.text,
        Column_Normal = C.list,
        Column_Selected = C.accent,
        Column_Hover = C.list_hover,
        Column_Disabled = C.list_alt,
        Border = C.field_border,
        Label_Normal = C.text,
        Label_Selected = C.text,
        Label_Hover = C.text,
        Label_Disabled = C.button_text_disabled,
    },
    Category = {
        Header = C.category_header_text,
        Header_Closed = C.category_header_text,
        Line = categoryLine(C.list),
        LineAlt = categoryLine(C.list_alt),
    },
    TooltipText = C.tooltip_text,
}

local looseColors = {
    colTextEntryText = C.field_text,
    colTextEntryTextHighlight = C.accent,
    colTextEntryTextCursor = C.field_text,
    colTextEntryTextPlaceholder = C.field_placeholder,
    colNumSliderNotch = C.slider_line,
}

---@param value Color|SMT.Paint
---@return boolean
local function isCustomized(value)
    if getmetatable(value) ~= Paint then return Customized[value] or false end

    for _, color in pairs(value) do
        if Customized[color] then return true end
    end

    return false
end

---Combines our entries with the default skin's, preferring ours where a colour was customised.
---@param ours table
---@param base table
---@return table
local function combine(ours, base)
    local result = setmetatable({}, { __index = base })

    for key, value in pairs(ours) do
        local isPaint = getmetatable(value) == Paint

        if not isPaint and not IsColor(value) then
            result[key] = combine(value, base[key])
        elseif isCustomized(value) then
            result[key] = isPaint and recolor(value, base[key]) or value
        end
    end

    return result
end

local default = derma.GetNamedSkin("Default")

function SMT.Theme.ApplySkin()
    SKIN.tex = combine(shapes, default.tex)
    SKIN.Colours = combine(textColors, default.Colours)

    -- The default skin's paint functions ask for a "Dead" state that it never defines.
    local scroller = SKIN.tex.Scroller
    for _, side in ipairs({ "Up", "Down", "Left", "Right" }) do
        scroller[side .. "Button_Dead"] = recolor(
            paint(C.button_disabled, C.button_border, C.button_text_disabled),
            default.tex.Scroller[side .. "Button_Normal"]
        )
    end

    for key, color in pairs(looseColors) do
        SKIN[key] = isCustomized(color) and color or default[key]
    end
end

local entryText = Color(0, 0, 0)

-- Some panels, like the colour mixer, set dark text meant for a white field.
-- Mixing it with the theme's text colour keeps the hue but makes it readable.
function SKIN:PaintTextEntry(panel, w, h)
    local own = panel.m_colText
    if own and (Customized[C.field] or Customized[C.field_text]) then
        SMT.Theme.Blend(entryText, own, C.field_text, 0.5, own.a)
        panel.m_colText = entryText
    end

    default.PaintTextEntry(self, panel, w, h)
    panel.m_colText = own
end

derma.DefineSkin(SMT.Theme.SkinName, "SMT Skin", SKIN)

-- DProperties paints its rows white without asking the skin.
-- This wraps CreateRow because other skin addons replace the same paint function inside GetCategory, which runs first.
local properties = vgui.GetControlTable("DProperties")

if properties then
    properties.SMT_CreateRow = properties.SMT_CreateRow or properties.CreateRow

    function properties:CreateRow(category, name)
        local row = self:SMT_CreateRow(category, name)
        local container = row:GetParent()
        local paintRows = container.Paint

        if paintRows ~= container.SMT_Paint then
            container.SMT_Paint = function(panel, w, h)
                local themed = panel:GetSkin().Name == SMT.Theme.SkinName and Customized[C.list]
                if not themed then return paintRows(panel, w, h) end

                surface.SetDrawColor(C.list.r, C.list.g, C.list.b, C.list.a)
                surface.DrawRect(0, 0, w, h)
            end
            container.Paint = container.SMT_Paint
        end

        return row
    end
end

SMT.Theme.Refresh()
