local Theme = SMT.Theme

---A button showing a theme as a miniature window.
---@class SMT.ThemeCard : DButton
local PANEL = {}

function PANEL:Init()
    self:SetSize(100, 88)
    self:SetText("")
end

---@param name string
---@param data SMT.ThemeData
function PANEL:Setup(name, data)
    self.Name = name
    self.Data = data
    self.Colors = {}
    self:SetTooltip(name)

    for _, group in ipairs(Theme.Groups) do
        for _, entry in ipairs(group.colors) do self.Colors[entry[1]] = Theme.ColorOf(data, entry) end
    end
end

---Adds a delete button in the corner.
---@param onDelete fun()
function PANEL:SetDeletable(onDelete)
    ---@class SMT.DeleteButton : DImageButton
    local button = self:Add("DImageButton")
    button:SetSize(16, 16)
    button:SetPos(self:GetWide() - 20, 4)
    button:SetImage("icon16/cross.png")
    button:SetTooltip("Delete this theme")
    function button:DoClick() onDelete() end
end

function PANEL:DoClick()
    Theme.Load(self.Data)
    surface.PlaySound("ui/buttonclick.wav")
end

function PANEL:Think()
    -- Comparing every colour is too much to do on every frame.
    if (self.NextCheck or 0) > RealTime() then return end
    self.NextCheck = RealTime() + 0.25
    self.IsCurrent = Theme.IsCurrent(self.Data)
end

function PANEL:Paint(w, h)
    local colors = self.Colors
    local imageHeight = h - 20

    local function rect(key, x, y, width, height, alpha)
        local color = colors[key]
        surface.SetDrawColor(color.r, color.g, color.b, alpha or 255)
        surface.DrawRect(x, y, width, height)
    end

    rect("window", 2, 2, w - 4, imageHeight - 4)
    rect("title_bar", 2, 2, w - 4, 11)
    rect("title_text", 7, 6, 26, 3)

    rect("category_header", 7, 18, 34, 8)
    rect("category_header_text", 10, 21, 18, 2)
    rect("list", 7, 26, 34, imageHeight - 33)
    rect("text", 10, 31, 20, 2)
    rect("accent", 7, 37, 34, 8)
    rect("selected_text", 10, 40, 22, 2)
    rect("text", 10, 50, 16, 2)

    rect("field_border", 47, 18, w - 54, 11)
    rect("field", 48, 19, w - 56, 9)
    rect("field_text", 51, 23, 18, 2)
    rect("button_border", 47, 34, w - 54, 13)
    rect("button", 48, 35, w - 56, 11)
    rect("button_text", 61, 40, w - 82, 2)
    rect("progress", 47, 53, (w - 54) * 0.6, 5)

    if self.IsCurrent or self:IsHovered() then
        local outline = self:GetSkin().Colours.Label.Dark
        surface.SetDrawColor(outline.r, outline.g, outline.b, self.IsCurrent and 255 or 110)
        surface.DrawOutlinedRect(0, 0, w, imageHeight, 2)
    end

    local font = self.IsCurrent and "DermaDefaultBold" or "DermaDefault"
    draw.SimpleText(self.Name, font, w / 2, h - 10, self:GetSkin().Colours.Label.Dark, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    return true
end

vgui.Register("SMT_ThemeCard", PANEL, "DButton")
