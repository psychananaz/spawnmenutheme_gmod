local tab = SMT.Settings.Tab("smt_theme", "Theme", "icon16/color_wheel.png")

local function refresh() SMT.Theme.Refresh() end

tab:Category("General")
    :Option("General")
    :Toggle("Enable theme", "smt_enabled", true)
    :OnChange(refresh)

local colors = tab:Category("Colors")

for _, group in ipairs(SMT.Theme.Groups) do
    local page = colors:Option(group.name):OnChange(refresh)

    for _, entry in ipairs(group.colors) do
        page:Color(entry[2], SMT.Theme.ConVarOf(entry), entry[3])
    end

    for _, material in ipairs(group.materials) do
        page:Toggle("Texture: " .. material[2], SMT.Theme.TextureConVarOf(material[1]), true)
    end

    page:ResetButton("Reset this page")
end

tab:Category("Fonts")
    :Option("Fonts")
    :Help("Font settings")

tab:Category("Misc")
    :Option("Misc")
    :Help("Misc settings")
