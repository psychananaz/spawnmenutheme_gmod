SMT.Settings = SMT.Settings or {}

---@class SMT.Option
---@field id string
---@field label string
---@field controls (fun(panel: ControlPanel))[]
---@field defaults table<string, string> Default value by convar name.
---@field onChange? fun()
local Option = {}
Option.__index = Option

---@class SMT.Category
---@field id string
---@field label string
---@field options SMT.Option[]
local Category = {}
Category.__index = Category

---@class SMT.Tab
---@field id string
---@field label string
---@field icon? string
---@field categories SMT.Category[]
local Tab = {}
Tab.__index = Tab

---@param parentId string
---@param label string
---@return string
local function makeId(parentId, label)
    local slug = label:lower():gsub("[^%w]+", "_"):gsub("^_+", ""):gsub("_+$", "")
    if slug == "" then
        error(("SMT.Settings: cannot derive an id from label %q, pass one explicitly"):format(label), 3)
    end

    return parentId .. "_" .. slug
end

---@param option SMT.Option
---@param name string
---@param default string
---@param help? string
---@param min? number
---@param max? number
local function addConVar(option, name, default, help, min, max)
    CreateClientConVar(name, default, true, false, help, min, max)
    option.defaults[name] = default

    cvars.AddChangeCallback(name, function()
        if not option.onChange then return end
        -- A color changes four convars at once.
        timer.Create("SMT_OnChange_" .. option.id, 0, 1, function() option.onChange() end)
    end, "SMT_Settings")
end

---Called when any setting on the page changes.
---@param callback fun()
---@return SMT.Option
function Option:OnChange(callback)
    self.onChange = callback
    return self
end

---@param build fun(panel: ControlPanel)
---@return SMT.Option
function Option:Custom(build)
    table.insert(self.controls, build)
    return self
end

---@param text string
---@return SMT.Option
function Option:Help(text)
    return self:Custom(function(panel) panel:Help(text) end)
end

---@param label string
---@param convar string
---@param default? boolean
---@param help? string
---@return SMT.Option
function Option:Toggle(label, convar, default, help)
    addConVar(self, convar, default and "1" or "0", help)

    return self:Custom(function(panel)
        panel:CheckBox(label, convar)
        if help then panel:ControlHelp(help) end
    end)
end

---@param label string
---@param convar string
---@param default number
---@param min number
---@param max number
---@param decimals? number Defaults to 0.
---@param help? string
---@return SMT.Option
function Option:Slider(label, convar, default, min, max, decimals, help)
    addConVar(self, convar, tostring(default), help, min, max)

    return self:Custom(function(panel)
        panel:NumSlider(label, convar, min, max, decimals or 0)
        if help then panel:ControlHelp(help) end
    end)
end

---@param label string
---@param convar string
---@param default? string
---@param help? string
---@return SMT.Option
function Option:Text(label, convar, default, help)
    addConVar(self, convar, default or "", help)

    return self:Custom(function(panel)
        panel:TextEntry(label, convar)
        if help then panel:ControlHelp(help) end
    end)
end

---@param label string
---@param convar string
---@param default string
---@param choices (string|{ [1]: string, [2]: string })[] Values or { label, value } pairs.
---@param help? string
---@return SMT.Option
function Option:Choice(label, convar, default, choices, help)
    addConVar(self, convar, default, help)

    return self:Custom(function(panel)
        local combo = panel:ComboBox(label, convar)
        combo:SetSortItems(false)

        for _, choice in ipairs(choices) do
            if type(choice) == "table" then
                combo:AddChoice(choice[1], choice[2])
            else
                combo:AddChoice(choice, choice)
            end
        end

        if help then panel:ControlHelp(help) end
    end)
end

---@param label string
---@param convar string Creates <convar>_r, _g, _b and _a.
---@param default Color
---@param onCreate? fun(row: SMT.ColorRow)
---@return SMT.Option
function Option:Color(label, convar, default, onCreate)
    for _, channel in ipairs({ "r", "g", "b", "a" }) do
        addConVar(self, convar .. "_" .. channel, tostring(default[channel]), nil, 0, 255)
    end

    return self:Custom(function(panel)
        ---@class SMT.ColorRow
        local row = vgui.Create("SMT_ColorRow", panel)
        row:Setup(panel, label, convar, default)
        panel:AddItem(row)
        if onCreate then onCreate(row) end
    end)
end

---@param label string
---@param onClick fun()
---@return SMT.Option
function Option:Button(label, onClick)
    return self:Custom(function(panel)
        ---@class SMT.Button : DButton
        local button = panel:Button(label)
        function button:DoClick() onClick() end
    end)
end

---@param convar string
---@return Color
function SMT.Settings.GetColor(convar)
    local function channel(name) return GetConVar(convar .. "_" .. name):GetInt() end
    return Color(channel("r"), channel("g"), channel("b"), channel("a"))
end

---Resets every setting on the page.
---@param label string
---@return SMT.Option
function Option:ResetButton(label)
    return self:Button(label, function()
        for name, default in pairs(self.defaults) do RunConsoleCommand(name, default) end
    end)
end

---@param label string
---@param id? string Defaults to the label.
---@return SMT.Option
function Category:Option(label, id)
    local option = setmetatable({
        id = id or makeId(self.id, label),
        label = label,
        controls = {},
        defaults = {},
    }, Option)

    table.insert(self.options, option)
    return option
end

---@param label string
---@param id? string Defaults to the label.
---@return SMT.Category
function Tab:Category(label, id)
    local category = setmetatable({
        id = id or makeId(self.id, label),
        label = label,
        options = {},
    }, Category)

    table.insert(self.categories, category)
    return category
end

---Has to be called before the spawnmenu is created.
---@param id string Prefix for the category and option ids.
---@param label string
---@param icon? string
---@return SMT.Tab
function SMT.Settings.Tab(id, label, icon)
    local tab = setmetatable({ id = id, label = label, icon = icon, categories = {} }, Tab)
    local hookId = "SMT_Settings_" .. id

    hook.Add("AddToolMenuTabs", hookId, function()
        spawnmenu.AddToolTab(tab.id, tab.label, tab.icon)
    end)

    hook.Add("AddToolMenuCategories", hookId, function()
        for _, category in ipairs(tab.categories) do
            spawnmenu.AddToolCategory(tab.id, category.id, category.label)
        end
    end)

    hook.Add("PopulateToolMenu", hookId, function()
        for _, category in ipairs(tab.categories) do
            for _, option in ipairs(category.options) do
                -- Only the config argument is deprecated.
                ---@diagnostic disable-next-line: deprecated
                spawnmenu.AddToolMenuOption(tab.id, category.id, option.id, option.label, "", nil, function(panel)
                    for _, build in ipairs(option.controls) do build(panel) end
                end)
            end
        end
    end)

    return tab
end
