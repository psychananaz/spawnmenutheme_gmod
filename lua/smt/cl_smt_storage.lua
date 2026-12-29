local Theme = SMT.Theme

local DIRECTORY = "smt_themes"

---@param name string
---@return string
local function pathOf(name)
    -- The checksum keeps names apart that only differ in characters a file name can't have.
    return ("%s/%s_%s.json"):format(DIRECTORY, name:lower():gsub("[^%w]+", "_"), util.CRC(name:lower()))
end

---@param stored any
---@return number[]?
local function readColor(stored)
    if not istable(stored) then return end

    local color = {}
    for i = 1, 4 do color[i] = math.Clamp(math.floor(tonumber(stored[i]) or 255), 0, 255) end
    return color
end

---The current theme. Holds only what differs from the default.
---@return SMT.ThemeData
function Theme.Export()
    local data = { colors = {}, flat = {} }

    for _, group in ipairs(Theme.Groups) do
        for _, entry in ipairs(group.colors) do
            local color, default = SMT.Settings.GetColor(Theme.ConVarOf(entry)), entry[3]
            if color ~= default then data.colors[entry[1]] = { color.r, color.g, color.b, color.a } end
        end

        for _, material in ipairs(group.materials) do
            if not GetConVar(Theme.TextureConVarOf(material[1])):GetBool() then data.flat[material[1]] = true end
        end
    end

    return data
end

---A theme's colour for a palette key, falling back to the default.
---@param data SMT.ThemeData
---@param entry SMT.ThemeColor
---@return Color
function Theme.ColorOf(data, entry)
    local stored = readColor(data.colors and data.colors[entry[1]])
    return stored and Color(stored[1], stored[2], stored[3], stored[4]) or entry[3]
end

---@param data SMT.ThemeData
---@return boolean
function Theme.IsCurrent(data)
    for _, group in ipairs(Theme.Groups) do
        for _, entry in ipairs(group.colors) do
            if SMT.Settings.GetColor(Theme.ConVarOf(entry)) ~= Theme.ColorOf(data, entry) then return false end
        end

        for _, material in ipairs(group.materials) do
            local isTextured = GetConVar(Theme.TextureConVarOf(material[1])):GetBool()
            if isTextured == tobool(data.flat and data.flat[material[1]]) then return false end
        end
    end

    return true
end

---Switches to a theme. Theme.Undo() goes back to the one before.
---@param data SMT.ThemeData
function Theme.Load(data)
    Theme.Previous = Theme.Export()

    for _, group in ipairs(Theme.Groups) do
        for _, entry in ipairs(group.colors) do
            local convar, color = Theme.ConVarOf(entry), Theme.ColorOf(data, entry)
            for _, channel in ipairs({ "r", "g", "b", "a" }) do
                RunConsoleCommand(convar .. "_" .. channel, tostring(color[channel]))
            end
        end

        for _, material in ipairs(group.materials) do
            local isFlat = data.flat and data.flat[material[1]]
            RunConsoleCommand(Theme.TextureConVarOf(material[1]), isFlat and "0" or "1")
        end
    end
end

function Theme.Undo()
    if Theme.Previous then Theme.Load(Theme.Previous) end
end

---@param name string
---@return boolean
function Theme.IsSaved(name)
    return file.Exists(pathOf(name), "DATA")
end

---Saves the current theme, replacing one with the same name.
---@param name string
function Theme.Save(name)
    local data = Theme.Export()
    file.CreateDir(DIRECTORY)
    file.Write(pathOf(name), util.TableToJSON({ name = name, colors = data.colors, flat = data.flat }, true))
end

---@param name string
function Theme.Delete(name)
    file.Delete(pathOf(name))
end

---@return { name: string, data: SMT.ThemeData }[]
function Theme.GetSaved()
    local themes = {}

    for _, fileName in ipairs(file.Find(DIRECTORY .. "/*.json", "DATA")) do
        local stored = util.JSONToTable(file.Read(DIRECTORY .. "/" .. fileName, "DATA") or "")

        if stored and isstring(stored.name) then
            table.insert(themes, {
                name = stored.name,
                data = {
                    colors = istable(stored.colors) and stored.colors or {},
                    flat = istable(stored.flat) and stored.flat or {},
                },
            })
        end
    end

    table.SortByMember(themes, "name", true)
    return themes
end
