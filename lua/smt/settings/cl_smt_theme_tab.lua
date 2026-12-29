local Theme = SMT.Theme
local tab = SMT.Settings.Tab("smt_theme", "Theme", "icon16/color_wheel.png")

local function refresh() Theme.Refresh() end

---@param panel ControlPanel
---@return DIconLayout
local function addCardGrid(panel)
    local grid = vgui.Create("DIconLayout", panel)
    grid:Dock(TOP)
    grid:SetSpaceX(6)
    grid:SetSpaceY(6)
    panel:AddItem(grid)
    return grid
end

---@param grid DIconLayout
---@param name string
---@param data SMT.ThemeData
---@return SMT.ThemeCard
local function addCard(grid, name, data)
    local card = grid:Add("SMT_ThemeCard") --[[@as SMT.ThemeCard]]
    card:Setup(name, data)
    return card
end

---@param panel ControlPanel
local function buildPresets(panel)
    local grid = addCardGrid(panel)
    for _, preset in ipairs(Theme.Presets) do addCard(grid, preset.name, preset.data) end

    ---@class SMT.UndoButton : DButton
    local undo = panel:Button("Undo last theme change")
    function undo:DoClick() Theme.Undo() end
    function undo:Think() self:SetEnabled(Theme.Previous ~= nil) end
end

---@param panel ControlPanel
local function buildSavedThemes(panel)
    panel:Help("Your themes")
    local grid = addCardGrid(panel)
    local empty = panel:ControlHelp("Nothing saved yet. Name the current theme below to keep it.")

    local function refill()
        grid:Clear()
        local saved = Theme.GetSaved()
        empty:SetVisible(#saved == 0)
        empty:GetParent():InvalidateLayout()

        for _, theme in ipairs(saved) do
            addCard(grid, theme.name, theme.data):SetDeletable(function()
                Derma_Query(("Delete the theme \"%s\"?"):format(theme.name), "Delete theme", "Delete", function()
                    Theme.Delete(theme.name)
                    if IsValid(grid) then refill() end
                end, "Cancel")
            end)
        end

        grid:Layout()
    end

    ---@class SMT.ThemeNameEntry : DTextEntry
    local name = vgui.Create("DTextEntry", panel)
    name:SetPlaceholderText("Theme name")
    panel:AddItem(name)

    ---@class SMT.SaveButton : DButton
    local save = panel:Button("Save current theme")
    function save:Think() self:SetEnabled(name:GetValue():Trim() ~= "") end

    local function saveCurrent()
        local themeName = name:GetValue():Trim()
        if themeName == "" then return end

        local function write()
            Theme.Save(themeName)
            if not IsValid(grid) then return end
            name:SetText("")
            refill()
        end

        if Theme.IsSaved(themeName) then
            Derma_Query(("Replace the saved theme \"%s\"?"):format(themeName), "Save theme", "Replace", write, "Cancel")
        else
            write()
        end
    end

    function save:DoClick() saveCurrent() end
    function name:OnEnter() saveCurrent() end

    refill()
end

local themes = tab:Category("Themes")

themes:Option("Themes")
    :Toggle("Enable theme", "smt_enabled", true)
    :Help("Pick a theme to start from, then fine-tune it under Colors.")
    :Custom(buildPresets)
    :Custom(buildSavedThemes)
    :OnChange(refresh)

themes:Option("Quick theme")
    :Help("Choose three colors and the rest of the theme is worked out from them.")
    :Color("Background", "smt_quick_background", Color(38, 39, 43))
    :Color("Text", "smt_quick_text", Color(232, 232, 235))
    :Color("Accent", "smt_quick_accent", Color(66, 133, 244))
    :Toggle("Use textures", "smt_quick_textures", true)
    :Button("Create theme", function()
        Theme.Load(Theme.Generate(
            SMT.Settings.GetColor("smt_quick_background"),
            SMT.Settings.GetColor("smt_quick_text"),
            SMT.Settings.GetColor("smt_quick_accent"),
            not GetConVar("smt_quick_textures"):GetBool()
        ))
    end)

local colors = tab:Category("Colors")

for _, group in ipairs(Theme.Groups) do
    local page = colors:Option(group.name):OnChange(refresh)
    ---@type SMT.Preview
    local preview
    ---@type table<string, SMT.ColorRow>
    local rows = {}

    page:Custom(function(panel)
        preview = vgui.Create("SMT_Preview", panel) --[[@as SMT.Preview]]
        preview:Setup(group.name)
        panel:AddItem(preview)

        function preview:OnPick(key)
            if IsValid(rows[key]) then rows[key]:Toggle() end
        end
    end)

    page:Help("Point at a color to see what it changes. Click it, or a part of the preview, to edit it.")

    for _, entry in ipairs(group.colors) do
        page:Color(entry[2], Theme.ConVarOf(entry), entry[3], function(row)
            rows[entry[1]] = row
            function row:OnHover(isHovered)
                if IsValid(preview) then preview:Highlight(isHovered and entry[1] or nil) end
            end
        end)
    end

    for _, material in ipairs(group.materials) do
        page:Toggle("Texture: " .. material[2], Theme.TextureConVarOf(material[1]), true)
    end

    page:ResetButton("Reset this page")
end

tab:Category("Fonts")
    :Option("Fonts")
    :Help("Font settings")

tab:Category("Misc")
    :Option("Misc")
    :Help("Misc settings")
