local debug = {}
local fonts = require "lua.default.fonts"
local lg, lt = love.graphics, love.timer

---draws player stats & other info
---@param ply table
---@param reset number
function debug.gameinfo(ply, reset)
    local x, y = ply:getPos()
    local _, yinv = ply:getPos(false, true)
    local cb, cbstr, ch = ply:getBlk()
    local ltxt
    local rtxt = string.format("x: %g\ny: %g/%g\ncblk: %g/%s\nhold: %g\ngrav: %g", x, y, yinv, cb, cbstr, ch, ply.grav)

    lg.setColor(1, 1, 1, 1)
    if arg[2] == "debug" then
        ltxt = string.format("%g FPS / %gs dt\n%gx%g\navg: %gs\nseed: %s\n%s resets", lt.getFPS(), lt.getDelta(), lg.getWidth(), lg.getHeight(), lt.getAverageDelta(), love.math.getRandomSeed(), reset)
        lg.printf(rtxt, fonts.othr, 0, 10, lg.getWidth() - 10, "right")
    else
        ltxt = string.format("%g FPS\n%gx%g", lt.getFPS(), lg.getWidth(), lg.getHeight())
    end
    lg.printf(ltxt, fonts.othr, 10, 10, lg.getWidth(), "left")
end

return debug
