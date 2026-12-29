SMT.Theme = SMT.Theme or {}

local Theme = SMT.Theme

Theme.SkinName = "smt_skin"

---Set by the skin file. Rebuilds the skin from the current palette.
---@type fun()?
Theme.ApplySkin = Theme.ApplySkin

---The live palette, keyed as in Theme.Groups. Refresh() updates these colours in place, so references never go stale.
---@type table<string, Color>
Theme.Colors = Theme.Colors or {}

for _, group in ipairs(Theme.Groups) do
    for _, entry in ipairs(group.colors) do
        Theme.Colors[entry[1]] = Theme.Colors[entry[1]] or Color(0, 0, 0)
    end
end

---Palette colours the user changed from their default.
---@type table<Color, boolean>
Theme.Customized = Theme.Customized or {}

---Materials whose texture is turned off.
---@type table<string, boolean>
Theme.IsFlat = Theme.IsFlat or {}

---Writes a mix of two colours into target.
---@param target Color
---@param from Color
---@param to Color
---@param amount number
---@param alpha number
function Theme.Blend(target, from, to, amount, alpha)
    target.r = math.Round(Lerp(amount, from.r, to.r))
    target.g = math.Round(Lerp(amount, from.g, to.g))
    target.b = math.Round(Lerp(amount, from.b, to.b))
    target.a = alpha
end

function Theme.IsEnabled()
    return GetConVar("smt_enabled"):GetBool()
end

---Reads the palette from the settings and makes every open panel pick it up.
function Theme.Refresh()
    for _, group in ipairs(Theme.Groups) do
        for _, entry in ipairs(group.colors) do
            local color = SMT.Settings.GetColor(Theme.ConVarOf(entry))
            local live, default = Theme.Colors[entry[1]], entry[3]
            live:SetUnpacked(color.r, color.g, color.b, color.a)
            Theme.Customized[live] = color.r ~= default.r or color.g ~= default.g
                or color.b ~= default.b or color.a ~= default.a
        end
    end

    for _, group in ipairs(Theme.Groups) do
        for _, material in ipairs(group.materials) do
            Theme.IsFlat[material[1]] = not GetConVar(Theme.TextureConVarOf(material[1])):GetBool()
        end
    end

    if Theme.ApplySkin then Theme.ApplySkin() end
    derma.RefreshSkins()

    -- Labels only read their colour during layout, so they would keep the old one until then.
    for _, panel in pairs(vgui.GetAll()) do
        ---@cast panel DLabel
        if panel.UpdateColours then panel:InvalidateLayout() end
    end
end

-- ForceDermaSkin hooks run in no defined order, so another skin addon can win over ours.
-- Overriding the lookup they feed into makes the result predictable.
Theme.GetFallbackSkin = Theme.GetFallbackSkin or derma.GetDefaultSkin

---@diagnostic disable-next-line: duplicate-set-field
function derma.GetDefaultSkin()
    local skin = Theme.IsEnabled() and derma.GetNamedSkin(Theme.SkinName)
    return skin or Theme.GetFallbackSkin()
end
