-- game related variables, leave unchanged
local settings = require "lua.default.settings"
local tools = require "lua.tools"
local lfs = love.filesystem

local game = {
    scene = "game",
    isPaused = false,
    isPauseDelay = false,
    showFailColors = false,
    -- ghost
    gfade = 0,
    ginv = true,
    -- pause
    palp = 0,
    pcount = 0,
    ptimer = 0,
    pdlytmr = 0,
    pdlyalp = 0,
    skinList = {},
    scale = 1, -- for ui element scaling
}

if settings.blkTheme ~= "flat" then
    ---@return table
    game.tex = tools.loadfile("lua/game/skins/" .. settings.blkTheme .. ".lua")
end

for _, v in ipairs(lfs.getDirectoryItems("lua/game/skins")) do
    game.skinList[#game.skinList+1] = v
    print(v)
end

return game
