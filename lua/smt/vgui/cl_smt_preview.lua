---A small set of real controls that shows what a group of theme colours affects.
---Highlighting a colour makes the parts using it flash, and clicking a part reports its colour.
---@class SMT.Preview : Panel
---@field Highlighted? string
local PANEL = {}

---@param class string
---@param key string Palette colour to report when this is clicked.
---@param x number Left edge as a fraction of the width.
---@param y number
---@param w number Width as a fraction of the width.
---@param h number
---@return any
function PANEL:AddSample(class, key, x, y, w, h)
    local sample = self:Add(class)
    table.insert(self.Samples, { panel = sample, x = x, y = y, w = w, h = h })
    self:Tag(sample, key)

    self.ContentHeight = math.max(self.ContentHeight, y + h)
    return sample
end

---Reports a colour for a part inside a sample. Later tags win where they overlap.
---@param panel Panel
---@param key string
function PANEL:Tag(panel, key)
    table.insert(self.Tags, { panel = panel, key = key })
end

---Adds a sample that only draws one thing the skin knows how to paint.
---@param hook string
function PANEL:AddPainted(hook, key, x, y, w, h)
    local sample = self:AddSample("Panel", key, x, y, w, h)
    function sample:Paint(width, height) derma.SkinHook("Paint", hook, self, width, height) end
    return sample
end

---@param parent Panel
---@param text string
---@param key string
---@param pickColor fun(colours: table): Color
local function addLabel(preview, parent, text, key, pickColor)
    local label = parent:Add("DLabel")
    label:SetText(text)
    label:SetContentAlignment(5)
    label:Dock(FILL)
    function label:UpdateColours(skin) self:SetTextStyleColor(pickColor(skin.Colours)) end
    preview:Tag(label, key)
    return label
end

---@type table<string, fun(preview: SMT.Preview)>
local builders = {}

builders["Windows"] = function(preview)
    for i, title in ipairs({ "Unfocused window", "Focused window" }) do
        local isFocused = i == 2
        local titleKey = isFocused and "title_text" or "title_text_inactive"

        local frame = preview:AddSample("DFrame", "window", isFocused and 0.15 or 0, isFocused and 40 or 0, 0.85, 90)
        frame:SetTitle(title)
        frame:SetDraggable(false)
        frame:SetPaintShadow(false)
        function frame:IsActive() return isFocused end

        local titleBar = frame:Add("Panel")
        titleBar:Dock(TOP)
        titleBar:DockMargin(-5, -29, -5, 0)
        titleBar:SetTall(24)
        preview:Tag(titleBar, "title_bar")
        preview:Tag(frame.btnClose, "button")
        preview:Tag(frame.btnMaxim, "button")
        preview:Tag(frame.btnMinim, "button")

        local setSize = frame.lblTitle.SetSize
        function frame.lblTitle:SetSize(_, h) setSize(self, self:GetContentSize() + 4, h) end
        preview:Tag(frame.lblTitle, titleKey)
    end
end

builders["Tabs"] = function(preview)
    local sheet = preview:AddSample("DPropertySheet", "sheet", 0, 0, 1, 90)

    for i, name in ipairs({ "Active", "Inactive", "Inactive" }) do
        local tab = sheet:AddSheet(name, vgui.Create("Panel"), "icon16/page.png").Tab
        preview:Tag(tab, i == 1 and "tab_active" or "tab_inactive")
    end
end

builders["Panels and lists"] = function(preview)
    local panel = preview:AddSample("DPanel", "panel", 0, 0, 0.3, 120)
    addLabel(preview, panel, "Panel", "panel", function(colours) return colours.Label.Dark end)

    local tree = preview:AddSample("DTree", "tree", 0.32, 0, 0.32, 120)
    local node = tree:AddNode("Tree")
    node:AddNode("One")
    node:AddNode("Two")
    node:SetExpanded(true, true)
    preview:Tag(node.Expander, "tree_lines")

    local list = preview:AddSample("DListView", "list", 0.66, 0, 0.34, 120)
    list:AddColumn("List")

    for i, name in ipairs({ "Row", "Alternate", "Hovered", "Alternate" }) do
        local line = list:AddLine(name)
        line.Hovered = i == 3
        preview:Tag(line, i == 3 and "list_hover" or i % 2 == 0 and "list_alt" or "list")
    end
end

builders["Categories"] = function(preview)
    local list = preview:AddSample("DCategoryList", "category_list", 0, 0, 1, 124)

    local open = list:Add("Category")
    local body = vgui.Create("Panel")
    local text = body:Add("DLabel")
    text:Dock(TOP)
    text:SetTall(40)
    text:SetText("Controls go here")
    text:SetDark(true)
    text:SetContentAlignment(5)
    open:SetContents(body)
    preview:Tag(open, "category_body")
    preview:Tag(open.Header, "category_header")

    local closed = list:Add("Closed category")
    closed:SetExpanded(false)
    closed:DockMargin(0, 4, 0, 0)
    preview:Tag(closed.Header, "category_header")
end

builders["Buttons"] = function(preview)
    local states = {
        { "Normal", "button" },
        { "Hovered", "button_hover", Hovered = true },
        { "Pressed", "button_down", Depressed = true },
        { "Disabled", "button_disabled" },
    }

    for i, state in ipairs(states) do
        local x, y = (i - 1) % 2 * 0.51, math.floor((i - 1) / 2) * 32
        local button = preview:AddSample("DButton", state[2], x, y, 0.49, 26)
        button:SetText(state[1])
        button.Hovered = state.Hovered
        button.Depressed = state.Depressed
        button:SetEnabled(state[2] ~= "button_disabled")
    end
end

builders["Inputs"] = function(preview)
    local normal = preview:AddSample("DTextEntry", "field", 0, 0, 0.49, 22)
    normal:SetText("Input")

    local focused = preview:AddSample("DTextEntry", "field_focus", 0.51, 0, 0.49, 22)
    focused:SetText("Focused")
    function focused:HasFocus() return true end

    local placeholder = preview:AddSample("DTextEntry", "field_placeholder", 0, 28, 0.49, 22)
    placeholder:SetPlaceholderText("Placeholder")

    local disabled = preview:AddSample("DTextEntry", "field_disabled", 0.51, 28, 0.49, 22)
    disabled:SetText("Disabled")
    disabled:SetEnabled(false)

    local combo = preview:AddSample("DComboBox", "field", 0, 56, 0.49, 22)
    combo:SetText("Dropdown")
    function combo:UpdateColours(skin) self:SetTextStyleColor(skin.Colours.Button.Normal) end

    local checked = preview:AddSample("DCheckBoxLabel", "check", 0.51, 59, 0.24, 16)
    checked:SetText("On")
    checked:SetDark(true)
    checked:SetChecked(true)

    local unchecked = preview:AddSample("DCheckBoxLabel", "field_border", 0.76, 59, 0.24, 16)
    unchecked:SetText("Off")
    unchecked:SetDark(true)
end

builders["Menus and tooltips"] = function(preview)
    local bar = preview:AddPainted("MenuBar", "menu_bar", 0, 0, 1, 22)
    addLabel(preview, bar, "Menu bar", "menu_bar", function(colours) return colours.Button.Normal end)

    local menu = preview:AddPainted("Menu", "menu", 0, 28, 0.55, 74)
    function menu:GetDrawColumn() return true end
    menu:DockPadding(3, 4, 3, 4)

    for _, state in ipairs({ "Normal", "Hovered", "Checked" }) do
        local option = menu:Add("DMenuOption")
        option:Dock(TOP)
        option:SetText(state)
        option.Hovered = state == "Hovered"
        option:SetChecked(state == "Checked")
        -- The original grows to its text and menu, but here the menu is already as wide as it should be.
        function option:PerformLayout()
            self:SetTall(22)
            baseclass.Get("DButton").PerformLayout(self)
        end
        preview:Tag(option, option.Hovered and "menu_hover" or "menu")
    end

    local tooltip = preview:AddPainted("Tooltip", "tooltip", 0.6, 50, 0.4, 28)
    addLabel(preview, tooltip, "Tooltip", "tooltip_text", function(colours) return colours.TooltipText end)
end

builders["Scrollbars and sliders"] = function(preview)
    local states = { { "scroll_grip" }, { "scroll_grip_hover", "Hovered" }, { "scroll_grip_down", "Depressed" } }

    for i, state in ipairs(states) do
        local bar = preview:AddSample("DVScrollBar", "scroll_track", (i - 1) * 0.09, 0, 0.07, 90)
        function bar:SetEnabled() self.Enabled = true end
        bar:SetUp(90, 160)
        if state[2] then bar.btnGrip[state[2]] = true end
        preview:Tag(bar.btnGrip, state[1])
    end

    local slider = preview:AddSample("DNumSlider", "slider_line", 0.3, 0, 0.7, 32)
    slider:SetText("Slider")
    slider:SetDark(true)
    slider:SetMinMax(0, 10)
    slider:SetValue(4)
    preview:Tag(slider.Slider.Knob, "slider_knob")

    local progress = preview:AddSample("DProgress", "progress", 0.32, 50, 0.68, 22)
    progress:SetFraction(0.6)
end

builders["Text and selection"] = function(preview)
    local normal = preview:AddSample("DLabel", "text", 0, 0, 1, 18)
    normal:SetText("Normal text")
    normal:SetDark(true)

    local highlighted = preview:AddSample("DLabel", "text_highlight", 0, 20, 1, 18)
    highlighted:SetText("Highlighted text")
    highlighted:SetHighlight(true)

    local selected = preview:AddPainted("Selection", "accent", 0, 44, 0.6, 22)
    addLabel(preview, selected, "Selected", "selected_text", function(colours) return colours.Tree.Selected end)
end

function PANEL:Init()
    self.Samples = {}
    self.Tags = {}
    self.ContentHeight = 0
    -- Shows the theme even while it is turned off.
    self:SetSkin(SMT.Theme.SkinName)
    self:SetCursor("hand")
end

---@param panel Panel
---@param callback fun(panel: any)
local function forEachChild(panel, callback)
    for _, child in ipairs(panel:GetChildren()) do
        callback(child)
        forEachChild(child, callback)
    end
end

---@param groupName string
function PANEL:Setup(groupName)
    local build = builders[groupName]
    if build then build(self) end

    self:Dock(TOP)
    self:SetTall(self.ContentHeight)

    self.Labels = {}
    forEachChild(self, function(child)
        child:SetMouseInputEnabled(false)
        child:SetKeyboardInputEnabled(false)
        if child.UpdateColours and child.UpdateFGColor then table.insert(self.Labels, child) end
    end)
end

function PANEL:PerformLayout(w)
    for _, sample in ipairs(self.Samples) do
        sample.panel:SetPos(math.Round(sample.x * w), sample.y)
        sample.panel:SetSize(math.Round(sample.w * w), sample.h)
    end
end

---@param key? string
function PANEL:Highlight(key)
    self.Highlighted = key
end

function PANEL:UpdateLabels()
    for _, label in ipairs(self.Labels) do
        if IsValid(label) then
            label:UpdateColours(label:GetSkin())
            label:UpdateFGColor()
        end
    end
end

-- Children paint between Paint and PaintOver, so the highlight only exists while they do.
function PANEL:Paint()
    if self.Highlighted then
        self.StopHighlight = SMT.Theme.StartHighlight(self.Highlighted)
        self:UpdateLabels()
        self.LabelsChanged = true
    elseif self.LabelsChanged then
        self:UpdateLabels()
        self.LabelsChanged = false
    end
end

function PANEL:PaintOver()
    if not self.StopHighlight then return end
    self.StopHighlight()
    self.StopHighlight = nil
end

---@return string?
function PANEL:GetKeyUnderCursor()
    for i = #self.Tags, 1, -1 do
        local tag = self.Tags[i]

        if IsValid(tag.panel) and tag.panel:IsVisible() then
            local x, y = tag.panel:ScreenToLocal(gui.MouseX(), gui.MouseY())
            if x >= 0 and y >= 0 and x < tag.panel:GetWide() and y < tag.panel:GetTall() then return tag.key end
        end
    end
end

function PANEL:OnMousePressed()
    local key = self:GetKeyUnderCursor()
    if key then self:OnPick(key) end
end

---For override. Called when a part of the preview is clicked.
---@param key string
function PANEL:OnPick(key) end

vgui.Register("SMT_Preview", PANEL, "Panel")
