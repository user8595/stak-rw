local defvals = {}
local settings = require "lua.default.settings"
local lg = love.graphics

---@param invis number -- 0: none, 1: pure invis, 2: visible outline, 3: fading blocks
---@return table
function defvals.newply(hold, flip, irs, ihs, sonic, yrec, invis, fadedur, fadespd, initpiece)
    local ply = require("lua.game.ply"):extend()
    ply:new((settings.boardW / 2) - 2, (settings.hmult) and -2 or -1, 0, 0,
        settings.boardW,
        settings.boardH, settings.hmult, settings.das, settings.dcd, settings.arr, settings.sdf, settings.ldly,
        settings.endly,
        settings.lndly, settings.ln_endly, settings.ndisp, settings.rotsys, settings.bagtype,
        (settings.ghosttype > 0) and true or false, settings.target)
    local bwd, bhg = ply:getBoardSize()
    ply:setBrdPos((lg.getWidth() / 2) - ((settings.blkW * bwd) / 2), (lg.getHeight() / 2) - ((settings.blkH * bhg) / 2))
    ply:settings("yrec", yrec)
    ply:settings("invis", invis)
    ply:settings("fadedur", fadedur)
    ply:settings("fadespeed", fadespd)
    ply:settings("usehold", hold)
    ply:settings("useflip", flip)
    ply:settings("useirs", irs)
    ply:settings("useihs", ihs)
    ply:settings("forcesonic", sonic)
    if initpiece then
        ply:initPiece()
    end
    return ply
end

return defvals
