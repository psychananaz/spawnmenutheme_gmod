-- Only autorun files are sent to clients automatically.
local function sendLua(dir)
    local files, folders = file.Find(dir .. "/*", "LUA")
    for _, name in ipairs(files) do
        if name:EndsWith(".lua") then AddCSLuaFile(dir .. "/" .. name) end
    end
    for _, name in ipairs(folders) do sendLua(dir .. "/" .. name) end
end
sendLua("smt")

for _, name in ipairs(file.Find("materials/smt/*.png", "GAME")) do
    resource.AddFile("materials/smt/" .. name)
end
