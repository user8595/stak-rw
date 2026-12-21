local effect   = {}
local settings = require "lua.default.settings"
local gfx      = require "lua.game.gfx"
local lerp     = require "lua.lerp"
local lg, lmth = love.graphics, love.math

---creates new lock effect to table
---@param tab table
---@param blk string | integer | 0
---@param x integer -- depandant on object width
---@param y integer -- depandant on object height
---@param w integer
---@param h integer
---@param ftime integer | nil -- duration before fade out
---@param a integer -- statring alpha value
---@param aspd integer -- alpha fade speed
---@param col table | nil
---@param usetex boolean | nil -- use current block skin textures
function effect.newlock(tab, blk, x, y, w, h, ftime, a, aspd, col, usetex)
    tab[#tab + 1] = {
        blk = blk,
        x = x,
        y = y,
        w = w,
        h = h,
        ftime = ftime,
        t = 0,
        a = a,
        amax = a,
        aspd = aspd,
        col = (type(col) == "table") and col or { 1, 1, 1, 1 },
        usetex = usetex,
    }
end

function effect.updatelock(tab, dt)
    for i = #tab, 1, -1 do
        local lock = tab[i]
        if lock.ftime > 0 then
            if lock.t < lock.ftime then
                lock.t = lock.t + dt
            else
                if lock.a > 0 then
                    lock.a = lock.a - dt * lock.aspd
                else
                    table.remove(tab, i)
                end
            end
        else
            if lock.a > 0 then
                lock.a = lock.a - dt * lock.aspd
            else
                table.remove(tab, i)
            end
        end
    end
end

function effect.removelockefct(tab, y, x, shift, sinv)
    for i = #tab, 1, -1 do
        local lock = tab[i]
        if not shift then
            if x then
                local xpos = x
                if lock.x == xpos and lock.y == y then
                    print(lock.x .. lock.y)
                    table.remove(tab, i)
                end
            else
                if lock.y == y then
                    table.remove(tab, i)
                end
            end
        else
            if lock.y <= y then
                lock.y = lock.y + ((sinv) and -1 or 1)
            end
        end
    end
end

function effect.drawlock(tab, nosettings, tex, bright)
    for i = 1, #tab do
        local lock = tab[i]
        local b = (bright) and bright or 0
        local col = (type(lock.col) == "table") and { lock.col[1] + b, lock.col[2] + b, lock.col[3] + b } or { 1, 1, 1 }
        local function blk(clr, a)
            gfx.dblocks(lock.blk, lock.x, lock.y, lock.w, lock.h, a, (clr) and clr or { 1, 1, 1 }, (tex) and tex)
        end
        if not nosettings then
            if settings.locktype == 1 then
                blk(col, lock.a)
            elseif settings.locktype == 2 then
                local t = lerp.linear(1, -1, lock.a / lock.amax)
                blk(col, lerp.linear(0, lock.amax - (lock.amax / 2), lock.a / lock.amax))
                lg.stencil(function()
                    blk()
                end, "replace", 1)
                lg.setStencilTest("equal", 1)
                lg.setColor(col[1], col[2], col[3], lock.a)
                lg.polygon("fill",
                    lock.w * (lock.x - 1), lock.h * (lock.y - 1),
                    lock.w * (lock.x + t), lock.h * (lock.y - 1),
                    lock.w * (lock.x - 1), lock.h * (lock.y + t))
                lg.setStencilTest()
            elseif settings.locktype == 3 then
                -- thats an accident
                lg.setColor(col[1], col[2], col[3], lock.a)
                lg.rectangle("fill", lock.w * (lock.x), lock.h * (lock.y - 1), (-lock.w * (lock.a / lock.amax)), lock.h)
                lg.rectangle("fill", lock.w * (lock.x - 1), lock.h * (lock.y - 1), (lock.w * (lock.a / lock.amax)) / 2,
                    lock.h)
            end
        else
            blk(col, lock.a)
        end
    end
end

--TODO: Finish line clear effects
---creates new line clear object
---@param tab any
---@param y any
function effect.newlclear(tab, y, a, typ)
    tab[#tab + 1] = {
        y = (y) and y or 1,
        a = (a) and a or 1,
        typ = (typ) and typ or 1
    }
end

function effect.updatelclear(tab, lndly, lndlytmr, dt)
    for i = #tab, 1, -1 do
        local lclr = tab[i]
        if lclr.a > 0 then
            lclr.a = lndlytmr / lndly
        else
            table.remove(tab, i)
        end
    end
end

function effect.drawlclear(tab)
    for i = #tab, 1, -1 do
        local lclr = tab[i]
    end
end

---creates new line particle object
---@param tab table
---@param blk string | number
---@param x integer
---@param y integer
---@param w integer
---@param h integer
---@param bwd integer
---@param col table
---@param a integer
---@param aspd integer
---@param vx integer
---@param vy integer
---@param vxaccel integer
---@param vyaccel integer
function effect.newlpart(tab, blk, x, y, w, h, bwd, col, a, aspd, vx, vy, vxaccel, vyaccel)
    local velx = (vx) and
        ((x < bwd / 2) and lmth.random(-vx, (-vx < 1) and -1 or -0.1) or ((x == bwd / 2) and lmth.random(-vx / 2, vx / 2) or lmth.random((vx > 1) and 1 or 0.1, vx))) or
        1
    local vely = (vy) and lmth.random(-vy, (-vy < -1) and -1 or -0.1) or -1
    local vxa = (vxaccel) and ((velx > 0) and vxaccel or -vxaccel)

    tab[#tab + 1] = {
        blk = blk or "g", -- g
        x = x or 0,
        y = y or 0,
        w = w or 30,
        h = h or 30,
        a = a or 1,
        aspd = aspd or 1,
        col = (type(col) == "table") and col or { 1, 1, 1, 1 },
        vx = velx,
        vy = vely,
        vxaccel = (vxaccel) and vxa or 0,
        vyaccel = vyaccel or 0
    }
    -- print(x .. ", " .. y .. ", " .. velx .. ", " .. vely)
end

function effect.updatelpart(tab, dt)
    for i = #tab, 1, -1 do
        local lpart = tab[i]
        if lpart.a > 0 then
            lpart.a = lpart.a - dt * lpart.aspd
        else
            table.remove(tab, i)
        end
        lpart.vx = lpart.vx + dt * lpart.vxaccel
        lpart.vy = lpart.vy + dt * lpart.vyaccel
        lpart.x = lpart.x + dt * lpart.vx
        lpart.y = lpart.y + dt * lpart.vy
    end
end

function effect.drawlpart(tab, tex)
    for i = #tab, 1, -1 do
        local lpart = tab[i]
        gfx.dblocks(lpart.blk, lpart.x, lpart.y, lpart.w, lpart.h, lpart.a, lpart.col, (tex) and tex or nil)
    end
end

---creates new harddrop effect
---@param tab table
---@param x integer
---@param y integer
---@param w integer
---@param h integer
---@param lowy integer
---@param col table
---@param aspd integer
function effect.newhde(tab, x, y, w, h, lowy, col, aspd)
    local c = (type(col) == "table") and col or { 1, 1, 1, 1 }
    tab[#tab + 1] = {
        x = x or 0,
        y = y or 0,
        w = w or 0,
        h = h or 0,
        lowy = lowy or 0,
        col = c,
        a = c[4] or 1,
        aspd = aspd or 0
    }
end

function effect.updatehde(tab, dt)
    for i = #tab, 1, -1 do
        local hde = tab[i]
        if hde.a > 0 then
            hde.a = hde.a - dt * hde.aspd
        else
            table.remove(tab, i)
        end
    end
end

function effect.drawhde(tab)
    for i = #tab, 1, -1 do
        local hde = tab[i]
        lg.setColor(hde.col[1], hde.col[2], hde.col[3], hde.a)
        lg.rectangle("fill", hde.w * hde.x, hde.h * hde.y, hde.w, hde.h + (hde.h * (hde.lowy - hde.y)))
    end
end

---draw text aligned from center point
---@param tab table
---@param str string | table
---@param font love.Font
---@param x integer
---@param y integer
---@param align love.AlignMode
---@param col table | string | integer
---@param r integer
---@param t integer
---@param a integer
---@param fspd integer
---@param vfade boolean | nil -- trigger movement events during fade
---@param sx integer | nil
---@param sy integer | nil
---@param vsx integer | nil
---@param vsy integer | nil
---@param vx integer | nil
---@param vy integer | nil
---@param vaccel integer | nil
---@param vsaccel integer | nil
function effect.newtextf(tab, str, font, x, y, align, col, r, t, a, fspd, vfade, sx, sy, vsx, vsy, vx, vy, vaccel,
                         vsaccel)
    local f = (font) and font or lg.getFont()
    local strtab, stridx = {}, 0
    if type(str) == "table" then
        for i = #str, 1, -1 do
            if i % 2 == 0 then
                stridx = stridx + 1
                strtab[stridx] = (str[2 * stridx]) and str[2 * stridx] or ""
            end
        end
    end

    tab[#tab + 1] = {
        str = str,
        font = f,
        x = (x) and x or 0,
        y = (y) and y or 0,
        col = (col) and col or { 0, 0, 0, 1 },
        align = (align) and align or "center",
        limit = (type(str) ~= "table") and f:getWidth(str) or f:getWidth(table.concat(strtab, "")),
        r = (r) and r or 0,
        tmr = 0,
        t = (t) and t or 1,
        a = (a) and a or 1,
        fspd = (fspd) and fspd or 1,
        vfade = (vfade) and vfade or false,
        sx = (sx) and sx or 1,
        sy = (sy) and sy or 1,
        vsx = (vsx) and vsx or 0,
        vsy = (vsy) and vsy or 0,
        vx = (vx) and vx or 0,
        vy = (vy) and vy or 0,
        vaccel = (vaccel) and vaccel or 0,
        vsaccel = (vsaccel) and vsaccel or 0
    }
end

function effect.updtextf(tab, dt)
    for i = #tab, 1, -1 do
        local text = tab[i]
        if text.tmr < text.t then
            text.tmr = text.tmr + dt
        else
            if text.a > 0 then
                text.a = text.a - dt * text.fspd
                if text.vfade then
                    -- waah
                    text.vx, text.vy = text.vx + dt * text.vaccel, text.vy + dt * text.vaccel
                    text.vsx, text.vsy = text.vsx + dt * text.vsaccel, text.vsy + dt * text.vsaccel

                    text.x, text.y = text.x + dt * text.vx, text.y + dt * text.vy
                    text.sx, text.sy = text.sx + dt * text.vsx, text.sy + dt * text.vsy
                end
            else
                table.remove(tab, i)
            end
        end
        if not text.vfade then
            text.vx, text.vy = text.vx + dt * text.vaccel, text.vy + dt * text.vaccel
            text.vsx, text.vsy = text.vsx + dt * text.vsaccel, text.vsy + dt * text.vsaccel

            text.x, text.y = text.x + dt * text.vx, text.y + dt * text.vy
            text.sx, text.sy = text.sx + dt * text.vsx, text.sy + dt * text.vsy
        end
    end
end

function effect.drawtextf(tab)
    for i = #tab, 1, -1 do
        local text = tab[i]
        if type(text.str) == "table" then
            lg.setColor(1, 1, 1, text.a)
        else
            lg.setColor(text.col[1], text.col[2], text.col[3], text.a)
        end
        gfx.ctrTxtf(text.str, text.font, text.x, text.y, text.limit, text.align, text.r, text.sx, text.sy)
    end
end

return effect
