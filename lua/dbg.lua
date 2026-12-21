local dbg              = {}
local fonts            = require "lua.default.fonts"
local tools            = require "lua.tools"
local rand             = require "lua.game.rand"
local settings         = require "lua.default.settings"
local states           = require "lua.game.states"

local tClear           = require "lua.tClear"

local lg, lk, lt, lmth = love.graphics, love.keyboard, love.timer, love.math

local dbgkeys          = {
    clr = 0, pos = 0, bag = 0
}

---draws player stats & other info
---@param ply table
---@param reset number
function dbg.stsinfo(ply, reset)
    local x, y = ply:getPos()
    local _, yinv = ply:getPos(false, true)
    local cb, cbstr, ch = ply:getBlk()
    local ltxt
    local rtxt = string.format("x: %g\ny: %g/%g\ncblk: %g/%s\nhold: %g\ngrav: %g", x, y, yinv, cb, cbstr, ch, ply.grav)

    lg.setColor(1, 1, 1, 1)
    if arg[2] == "debug" then
        ltxt = string.format("%g FPS / %gs dt\n%gx%g\navg: %gs\nseed: %s\n%s resets", lt.getFPS(), lt.getDelta(),
            lg.getWidth(), lg.getHeight(), lt.getAverageDelta(), lmth.getRandomSeed(), reset)
        lg.printf(rtxt, fonts.othr, 0, 10, lg.getWidth() - 10, "right")
    else
        ltxt = string.format("%g FPS\n%gx%g", lt.getFPS(), lg.getWidth(), lg.getHeight())
    end
    lg.printf(ltxt, fonts.othr, 10, 10, lg.getWidth(), "left")
end

function dbg.keys(ply, k)
    if arg[2] == "debug" then
        if k == "e" then
            ply:clrBrd()
            tClear(ply.fadeBlks)
            ply:initPos()
            dbgkeys.clr = dbgkeys.clr + 1
        end
        if k == "t" then
            ply:initPos()
            ply.cblk = 0
            ply.hold = 0
            tClear(ply.next)
            if #ply.next < ply.ndisp or ply.ndisp then
                tools.concatTab(ply.next, rand[ply.bagtype](true, ply.ndisp, ply.next, ply.rotsys))
            end
            ply:initPiece()
            dbgkeys.bag = dbgkeys.bag + 1
        end
        if k == "r" then
            ply:initPos()
            dbgkeys.pos = dbgkeys.pos + 1
        end

        if k == "backspace" then
            if not lk.isDown("lctrl", "rctrl") then
                ply:addRows(math.random(1, settings.boardW), 1, lmth.random(1, 4), "g")
            else
                ply:addRows(4, 4, 1, "g")
            end
        end
    end
end

function dbg.gameinfo(ply, bhg)
    local blkH = settings.blkH
    if arg[2] == "debug" then
        local tempY, recvs = ply.initY, 0
        for _ = 1, ply.yrec, 1 do
            if not ply.hmult then break end
            if not states.bMove(ply.cblks[1], ply.brd, ply.initX, tempY) then
                tempY = tempY - 1
                recvs = recvs + 1
            else
                break
            end
        end
        lg.setColor(1, 1, 1, 1)
        lg.print(
            ply:getDanger(bhg) .. "[" .. recvs .. "/" .. ply.yrec .. "] " .. "(" .. ply.prevgravy .. ") | " ..
            #ply.next ..
            " " ..
            ply.brot ..
            ", " ..
            ply.d .. ", [" .. ply.prevspin ..
            "] (" ..
            ply.lastkick ..
            ") \n" .. ply.val .. "/" .. ply.max .. " " .. tostring(ply.isfail) .. " " .. ply
            .dastimer .. "/" .. ply.arrtimer ..
            "\n" ..
            dbgkeys.pos ..
            "/" ..
            dbgkeys.clr ..
            "/" ..
            dbgkeys.bag ..
            "\nstrk: " ..
            ply:getStrk() ..
            "[" .. ply.strk .. "] (" .. ply.sts.max.strk .. ")\ncomb: " .. ply:getComb() .. "[" .. ply.comb ..
            "] (" .. ply.sts.max.comb .. ")\n" .. ply.time .. "\n" .. ply.ldlytimer .. "/" .. ply
            .ldly ..
            "\n#" ..
            ply.pieces .. "\n" .. ply.mr .. "/" .. ply.rr .. " [" .. ply.resetmode .. "]" ..
            "\n" ..
            string.format("%.2f\n%g/%.2f\n%s/%s\n%s/%s\n%s\n%s/%s\n%s/%s/%s/%s [%s]\n", ply.pieces / ply.time,
                ply.keys, ply.keys / ply.pieces,
                ply.endlytimer,
                ply.endly,
                ply.lndlytimer, ply.lndly, ply.prevlns, ply.lv, ply.mlv, ply.sts.sg, ply.sts.db, ply.sts.trp,
                ply.sts.qd, ply.sts.ac) ..
            table.concat(ply.clrYPos, ", "), 0,
            (ply.hmult) and blkH * bhg or 0)
        for i = 1, #ply.sts.spin, 1 do
            lg.printf("[" .. table.concat(ply.sts.spin[i], ", ") .. "]", -2000 - 8,
                ((ply.hmult) and blkH * bhg or 0) + (lg.getFont():getHeight() * i),
                2000, "right")
        end
        lg.printf("[" .. table.concat(ply.sts.spin[0], ", ") .. "]", -2000 - 8,
            ((ply.hmult) and blkH * bhg or 0) + (lg.getFont():getHeight() * 0),
            2000, "right")
    end
end

return dbg
