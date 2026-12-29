SMT = SMT or {}
SMT.Debug = SMT.Debug or false

if SMT.Debug then print("SMT (Spawnmenu Theme) loaded...") end

include "smt/settings/cl_smt_settings_api.lua"
include "smt/cl_smt_colors.lua"
include "smt/cl_smt_theme.lua"
include "smt/cl_smt_presets.lua"
include "smt/cl_smt_storage.lua"
include "smt/vgui/cl_smt_color_row.lua"
include "smt/vgui/cl_smt_preview.lua"
include "smt/vgui/cl_smt_theme_card.lua"
include "smt/settings/cl_smt_theme_tab.lua"

local function loadSkin()
    include "smt/cl_smt_skin.lua"
end

-- Autorun runs before the game creates the default skin and most panels, which our skin builds on.
-- They already exist when this file is reloaded mid-game.
if derma.GetNamedSkin("Default") then
    loadSkin()
else
    hook.Add("Initialize", "SMT_LoadSkin", loadSkin)
end
