local effect   = {}
local settings = require "lua.default.settings"
local gfx      = require "lua.game.gfx"
local gCol     = require "lua.gCol"
local lerp     = require "lua.lerp"
local lg       = love.graphics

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
        col = (type(col) == "table") and col or nil,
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

function effect.removelockefct(tab, y, x, shift)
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
                lock.y = lock.y + 1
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

---creates new line clear object
---@param tab any
---@param y any
function effect.newlclear(tab, y)
    table.insert(tab, {
        y = y,
    })
end

function effect.updatelclear(tab, lndly, dt)
    for i = #tab, 1, -1 do
        local lclr = tab[i]
    end
end

function effect.drawlclear(tab, lndly)
    for i = #tab, 1, -1 do
        local lclr = tab[i]
    end
end

---creates new line particle object
---@param tab table
---@param blk string | number
---@param x integer
---@param y integer
function effect.newlpart(tab, blk, x, y)

end

function effect.updatelpart(tab, dt)
    for i = #tab, 1, -1 do
        local lpart = tab[i]
    end
end

function effect.drawlpart(tab)
    for i = #tab, 1, -1 do
        local lpart = tab[i]
    end
end

return effect
