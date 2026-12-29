local CHANNELS = { "r", "g", "b", "a" }
local grid = Material("gui/alpha_grid.png", "nocull")

---@class SMT.ColorRow : DSizeToContents
---@field Header table
---@field ResetButton table
---@field Picker? table
---@field Owner table
local PANEL = {}

function PANEL:Init()
    self:SetSizeX(false)
    self:Dock(TOP)

    local row = self

    self.Header = self:Add("DButton")
    self.Header:Dock(TOP)
    self.Header:SetTall(24)
    self.Header:SetContentAlignment(4)
    self.Header:SetTextInset(44, 0)

    function self.Header:DoClick() row:Toggle() end

    function self.Header:OnCursorEntered()
        baseclass.Get("DButton").OnCursorEntered(self)
        row:OnHover(true)
    end

    function self.Header:OnCursorExited()
        baseclass.Get("DButton").OnCursorExited(self)
        row:OnHover(false)
    end

    function self.Header:UpdateColours(skin) self:SetTextStyleColor(skin.Colours.Label.Dark) end

    function self.Header:Paint(w, h) row:PaintHeader(w, h) end

    self.ResetButton = self.Header:Add("DImageButton")
    self.ResetButton:Dock(RIGHT)
    self.ResetButton:DockMargin(4, 4, 4, 4)
    self.ResetButton:SetWide(16)
    self.ResetButton:SetImage("icon16/arrow_undo.png")
    self.ResetButton:SetTooltip("Back to default")

    function self.ResetButton:DoClick() row:Reset() end
end

---@param owner table The page. Only one row of an owner is open at a time.
---@param label string
---@param convar string
---@param default Color
function PANEL:Setup(owner, label, convar, default)
    self.Owner = owner
    self.ConVar = convar
    self.Default = default
    self.Header:SetText(label)
end

---For override. Called when the cursor enters or leaves the row.
---@param isHovered boolean
function PANEL:OnHover(isHovered) end

function PANEL:Reset()
    for _, channel in ipairs(CHANNELS) do
        RunConsoleCommand(self.ConVar .. "_" .. channel, tostring(self.Default[channel]))
    end
end

function PANEL:Toggle()
    if IsValid(self.Picker) then
        self.Picker:Remove()
        self.Picker = nil
        self.Owner.SMT_OpenRow = nil
    else
        local open = self.Owner.SMT_OpenRow
        if IsValid(open) then open:Toggle() end
        self.Owner.SMT_OpenRow = self

        self.Picker = self:Add("CtrlColor")
        self.Picker:Dock(TOP)
        self.Picker:DockMargin(0, 4, 0, 0)
        self.Picker:SetConVarR(self.ConVar .. "_r")
        self.Picker:SetConVarG(self.ConVar .. "_g")
        self.Picker:SetConVarB(self.ConVar .. "_b")
        self.Picker:SetConVarA(self.ConVar .. "_a")
    end

    surface.PlaySound("ui/buttonclick.wav")
    self:InvalidateLayout()
    -- The rows below only move once the whole page is laid out again.
    self:InvalidateParent()
    self.Owner:InvalidateLayout()
end

function PANEL:Think()
    self.Color = SMT.Settings.GetColor(self.ConVar)
    self.ResetButton:SetVisible(self.Color ~= self.Default)
end

function PANEL:PaintHeader(w, h)
    local skin = self:GetSkin()

    if self.Header:IsHovered() or IsValid(self.Picker) then
        local hover = skin.Colours.Label.Dark
        surface.SetDrawColor(hover.r, hover.g, hover.b, 25)
        surface.DrawRect(0, 0, w, h)
    end

    local color = self.Color or self.Default
    surface.SetDrawColor(255, 255, 255, 255)
    surface.SetMaterial(grid)
    surface.DrawTexturedRectUV(4, 4, 32, h - 8, 0, 0, 32 / 128, (h - 8) / 128)
    surface.SetDrawColor(color.r, color.g, color.b, color.a)
    surface.DrawRect(4, 4, 32, h - 8)
    surface.SetDrawColor(0, 0, 0, 200)
    surface.DrawOutlinedRect(4, 4, 32, h - 8)
    surface.SetDrawColor(255, 255, 255, 60)
    surface.DrawOutlinedRect(5, 5, 30, h - 10)
end

vgui.Register("SMT_ColorRow", PANEL, "DSizeToContents")
