-- Derma's default skin paints every panel through the drawing functions in SKIN.tex and
-- the text colours in SKIN.Colours. The tables below say which palette colour each of them uses.
-- An entry replaces the default one only once a colour it uses has been customised,
-- or its texture has been turned off, so an untouched theme is the default Derma skin.

local C = SMT.Theme.Colors
local Customized = SMT.Theme.Customized
local IsFlat = SMT.Theme.IsFlat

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
---@field material? string Whose texture setting it follows, see the materials in SMT.Theme.Groups.
---@field fill? Color
---@field border? Color
---@field mark? Color The symbol on top, such as a check mark or an arrow. The title bar for windows.
---@field beside? Color A neighbour's colour. Changing that one replaces the default artwork here too.
local Paint = {}

---@param material? string
---@param fill? Color
---@param border? Color
---@param mark? Color
---@return SMT.Paint
local function paint(material, fill, border, mark)
    return setmetatable({ material = material, fill = fill, border = border, mark = mark }, Paint)
end

---@param color? Color
---@return SMT.Paint
local function symbol(color)
    return paint(nil, nil, nil, color)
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

---@param color Color
---@param tint? Color
local function setDrawColor(color, tint)
    tint = tint or color_white
    surface.SetDrawColor(color.r * tint.r / 255, color.g * tint.g / 255, color.b * tint.b / 255, color.a * tint.a / 255)
end

---The version without texture: plain rectangles, keeping only the symbols from the artwork.
---@param colors SMT.Paint
---@param original SMT.Draw
---@return SMT.Draw
local function flatten(colors, original)
    local fill, border, mark = colors.fill, colors.border, colors.mark

    return function(x, y, w, h, tint)
        if fill then
            setDrawColor(fill, tint)
            surface.DrawRect(x, y, w, h)
        end

        if mark and colors.material == "window" then
            setDrawColor(mark)
            surface.DrawRect(x, y, w, 24)
        elseif mark then
            drawLayer(original, layers.mark, mark, x, y, w, h)
        end

        if border then
            setDrawColor(border)
            surface.DrawOutlinedRect(x, y, w, h)
        end
    end
end

local button = paint("button", C.button, C.button_border)
local buttonHover = paint("button", C.button_hover, C.button_border)
local buttonDown = paint("button", C.button_down, C.button_border)
local buttonDisabled = paint("button", C.button_disabled, C.button_border)
local field = paint("field", C.field, C.field_border)
local fieldFocus = paint("field", C.field, C.field_focus)
local fieldDisabled = paint("field", C.field_disabled, C.field_border)
local checkbox = paint("checkbox", C.field, C.field_border)
local checkboxChecked = paint("checkbox", C.field, C.field_border, C.check)
local checkboxDisabled = paint("checkbox", C.field_disabled, C.field_border)
local checkboxDisabledChecked = paint("checkbox", C.field_disabled, C.field_border, C.button_text_disabled)
local window = paint("window", C.window, C.window_border, C.title_bar)
local selection = paint("selection", C.accent)
local expander = paint("tree", C.field, C.field_border, C.field_text)

local activeTab = paint("tab", C.tab_active)
activeTab.beside = C.sheet

local shapes = {
    Selection = selection,

    Panels = {
        Normal = paint("panel", C.panel),
        Bright = paint("panel", C.button),
        Dark = paint("panel", C.window),
        Highlight = selection,
    },

    Button = button,
    Button_Hovered = buttonHover,
    Button_Down = buttonDown,
    Button_Dead = buttonDisabled,

    Tree = paint("tree", C.tree),
    TreePlus = expander,
    TreeMinus = expander,

    Checkbox = checkbox,
    Checkbox_Checked = checkboxChecked,
    CheckboxD = checkboxDisabled,
    CheckboxD_Checked = checkboxDisabledChecked,
    RadioButton = checkbox,
    RadioButton_Checked = checkboxChecked,
    RadioButtonD = checkboxDisabled,
    RadioButtonD_Checked = checkboxDisabledChecked,

    TextBox = field,
    TextBox_Focus = fieldFocus,
    TextBox_Disabled = fieldDisabled,

    MenuBG = paint("menu", C.menu, C.menu_border),
    MenuBG_Column = paint("menu", C.menu, C.menu_border),
    MenuBG_Hover = paint("menu", C.menu_hover),
    Menu_Strip = paint("menu", C.menu_bar),
    Menu_Check = symbol(C.check),
    Menu = { RightArrow = symbol(C.button_text) },

    Tab_Control = paint("sheet", C.sheet),
    TabT_Active = activeTab,
    TabT_Inactive = paint("tab", C.tab_inactive),

    Window = {
        Normal = window,
        Inactive = window,
    },

    Scroller = {
        TrackV = paint("scrollbar", C.scroll_track),
        TrackH = paint("scrollbar", C.scroll_track),
    },

    Input = {
        ComboBox = {
            Normal = field,
            Hover = fieldFocus,
            Down = fieldFocus,
            Disabled = fieldDisabled,
            Button = {
                Normal = symbol(C.field_text),
                Hover = symbol(C.field_text),
                -- Collapsed categories use this one for the arrow in their header.
                Down = symbol(C.category_header_text),
                Disabled = symbol(C.field_placeholder),
            },
        },
        UpDown = {},
        Slider = {},
        ListBox = {
            Background = paint("list", C.list, C.field_border),
            Hovered = paint("list", C.list_hover),
            EvenLine = paint("list", C.list_alt),
            EvenLineSelected = selection,
            OddLineSelected = selection,
        },
    },

    ProgressBar = {
        Back = paint("progress", C.field, C.field_border),
        Front = paint("progress", C.progress),
    },

    CategoryList = {
        Outer = paint("category", C.category_list),
        Header = paint("category", C.category_header),
        InnerH = paint("category", C.category_header),
        Inner = paint("category", C.category_body),
    },

    Tooltip = paint("tooltip", C.tooltip, C.menu_border),
}

for _, name in ipairs({ "Close", "Maxi", "Restore", "Mini" }) do
    shapes.Window[name] = paint("window_button", C.button, nil, C.button_text)
    shapes.Window[name .. "_Hover"] = paint("window_button", C.button_hover, nil, C.button_text)
    shapes.Window[name .. "_Down"] = paint("window_button", C.button_down, nil, C.button_text)
end

for _, axis in ipairs({ "H", "V" }) do
    shapes.Scroller["Button" .. axis .. "_Normal"] = paint("scrollbar", C.scroll_grip, C.button_border)
    shapes.Scroller["Button" .. axis .. "_Hover"] = paint("scrollbar", C.scroll_grip_hover, C.button_border)
    shapes.Scroller["Button" .. axis .. "_Down"] = paint("scrollbar", C.scroll_grip_down, C.button_border)
    shapes.Scroller["Button" .. axis .. "_Disabled"] = paint("scrollbar", C.scroll_track, C.button_border)

    shapes.Input.Slider[axis] = {
        Normal = paint("slider", C.slider_knob, C.button_border),
        Hover = paint("slider", C.button_hover, C.button_border),
        Down = paint("slider", C.button_down, C.button_border),
        Disabled = paint("slider", C.button_disabled, C.button_border),
    }
end

for _, side in ipairs({ "Up", "Down", "Left", "Right" }) do
    shapes.Scroller[side .. "Button_Normal"] = paint("scrollbar", C.button, C.button_border, C.button_text)
    shapes.Scroller[side .. "Button_Hover"] = paint("scrollbar", C.button_hover, C.button_border, C.button_text)
    shapes.Scroller[side .. "Button_Down"] = paint("scrollbar", C.button_down, C.button_border, C.button_text)
end

for _, side in ipairs({ "Up", "Down" }) do
    shapes.Input.UpDown[side] = {
        Normal = symbol(C.field_text),
        Hover = symbol(C.field_text),
        Down = symbol(C.field_focus),
        Disabled = symbol(C.field_placeholder),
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

    if IsFlat[value.material] then return true end

    for _, part in pairs(value) do
        if Customized[part] then return true end
    end

    return false
end

---@param value SMT.Paint
---@param original SMT.Draw
---@return SMT.Draw
local function build(value, original)
    local isFlat = IsFlat[value.material]
    local draw = (isFlat and flatten or recolor)(value, original)
    if value ~= activeTab then return draw end

    -- The active tab reaches 8px into the page, so it has to stop at the page's edge to not cover it.
    -- With textures it goes on for the 2px of the page's rim, which joins the two.
    local overlap = isFlat and 8 or 6
    return function(x, y, w, h, tint) draw(x, y, w, h - overlap, tint) end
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
            result[key] = isPaint and build(value, base[key]) or value
        end
    end

    return result
end

local default = derma.GetNamedSkin("Default")
local highlightColor = Color(255, 0, 200)

---Builds everything in the skin that depends on the palette.
---@return table<string, any>
local function buildFields()
    local fields = {
        tex = combine(shapes, default.tex),
        Colours = combine(textColors, default.Colours),
    }

    for key, color in pairs(looseColors) do
        fields[key] = isCustomized(color) and color or default[key]
    end

    -- The default skin's paint functions ask for a "Dead" state that it never defines.
    local scroller = fields.tex.Scroller
    for _, side in ipairs({ "Up", "Down", "Left", "Right" }) do
        scroller[side .. "Button_Dead"] = build(
            paint("scrollbar", C.button_disabled, C.button_border, C.button_text_disabled),
            default.tex.Scroller[side .. "Button_Normal"]
        )
    end

    return fields
end

---@type table<string, any>
local current
---@type { key: string, fields: table<string, any> }?
local highlighted

function SMT.Theme.ApplySkin()
    current = buildFields()
    highlighted = nil
    table.Merge(SKIN, current, true)
end

---Makes everything that uses a palette colour flash, until the returned function is called.
---Meant to wrap the painting of a single panel, so only that panel shows it.
---@param key string
---@return fun() stop
function SMT.Theme.StartHighlight(key)
    local color = C[key]
    local r, g, b, a = color:Unpack()
    local wasCustomized = Customized[color]

    Customized[color] = true
    if not highlighted or highlighted.key ~= key then highlighted = { key = key, fields = buildFields() } end
    table.Merge(SKIN, highlighted.fields, true)

    local strength = 0.5 + 0.5 * math.sin(RealTime() * 6)
    SMT.Theme.Blend(color, color, highlightColor, strength, math.max(a, 255 * strength))

    return function()
        color:SetUnpacked(r, g, b, a)
        Customized[color] = wasCustomized
        table.Merge(SKIN, current, true)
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
