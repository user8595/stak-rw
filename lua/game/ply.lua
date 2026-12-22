local ply      = require "libs.classic":extend()

local settings = require "lua.default.settings"
local gCol     = require "lua.gCol"
local states   = require "lua.game.states"
local rot      = require "lua.game.rotsys"
local tables   = require "lua.game.tables"
local rand     = require "lua.game.rand"
local gfx      = require "lua.game.gfx"
local game     = require "lua.default.game"
local effect   = require "lua.game.effect"
local lerp     = require "lua.lerp"
local tClear   = require "lua.tClear"
local tools    = require "lua.tools"
local dbg      = require "lua.dbg"

local lg, lk   = love.graphics, love.keyboard

local c        = gCol[settings.colorscheme]

local cust_f   = {
    time = lg.newFont("assets/fonts/Picopixel.ttf", 24, "mono"),
    -- placeholder, will be replaced with icons soon
    over = lg.newFont("assets/fonts/Picopixel.ttf", 16, "normal")
}
for _, v in pairs(cust_f) do
    v:setFilter("nearest", "nearest")
end

-- temporary
local clr = {
    forty = false,
    mara = false
}

---creates new player object
---@param initX number -- initial x postion
---@param initY number -- initial y position
---@param brdX number -- board x position
---@param brdY number -- board y position
---@param w number -- board width
---@param h number -- board height
---@param hmult boolean -- multiply board height
---@param das number -- shift delay
---@param dcd number -- delay before shift delay
---@param arr number -- shift rate
---@param sdf number -- piece drop rate
---@param ldly number -- lock delay
---@param endly number -- entry delay (are)
---@param lndly number -- line delay
---@param ln_endly number -- entry delay after line clear (line ARE)
---@param ndisp number -- next display count
---@param rotsys string -- rotation system
---@param bagtype string -- randomizer type
---@param useghost boolean -- show piece placement preview
---@param target number -- lines target
function ply:new(initX, initY, brdX, brdY, w, h, hmult, das, dcd, arr, sdf, ldly, endly, lndly, ln_endly, ndisp, rotsys,
                 bagtype, useghost, target)
    ---@format disable
    -- piece positions
    self.x = 0
    self.y = 0
    self.prevgravy = 0
    self.initX = initX
    self.initY = (hmult) and initY + h or initY
    self.yrec = 2
    -- board position
    self.brdX = brdX
    self.brdY = brdY
    self.brd = {}
    self.next = {}
    self.ndisp = ndisp
    self.cblk = 0
    self.cblks = {} -- struct: self.cblks[self.brot]
    self.brot = 1
    self.hold = 0
    self.d = 1 -- 1: ccw, 2: cw
    self.lastkick = 0
    self.prevspin = 0
    self.mr = 0
    self.rr = 0
    self.resetmode = 0 -- 1: m. reset if rot. reset is empty, 2: vice versa, 0: normal
    self.rotsys = rotsys
    self.bagtype = bagtype
    -- TODO: Make vanish zone adjustable instead of only doubling height
    self.hmult = hmult
    -- handling
    self.das = das
    self.dcd = dcd
    self.arr = arr
    self.sdf = sdf
    self.ldly = ldly
    self.endly = endly
    self.lndly = lndly
    self.ln_endly = ln_endly
    -- timers
    self.dastimer = 0
    self.arrtimer = 0 -- well
    self.dcdtimer = 0
    self.ldlytimer = 0
    self.endlytimer = 0
    self.lndlytimer = 0
    -- activators
    self.isdcd = false
    self.isendly = false
    self.islndly = false
    -- options
    self.useghost = useghost
    self.usehold = true
    self.useflip = true
    self.forcesonic = false
    self.gravinc = true
    self.useirs = false
    self.useihs = false
    self.invis = 0
    --TODO: Make side bars customizeable (?)
    -- maybe it already is i think
    self.p_normal = true
    self.p_vs = false
    -- states
    self.isfail = false
    self.iscountdown = false
    self.cdown = 0
    self.ctarget = 3
    -- for per-level handling
    -- self.handleidx = 1
    self.grav = 1 / 60 -- 0 - 20+
    self.spinReward = 0 -- 0: none, 1: mini, 2: normal
    self.alreadyHold = false
    self.alreadyRot = false
    self.pieces = 0
    self.finesse = 0
    self.keys = 0
    self.time = 0
    self.lines = 0
    self.nextlines = 10
    self.prevlns = 0
    self.sts = {
        sg = 0,
        db = 0,
        trp = 0,
        qd = 0,
        ac = 0,
        max = {
            comb = 0,
            strk = 0
        },
        spin = {
            [0] = {0, 0},
            { 0, 0 },
            { 0, 0 },
            { 0, 0 },
            { 0, 0 } -- i spin quad :oyes:
        }
    }
    self.comb = 0
    self.strk = 0
    self.sentLines = 0
    self.score = 0
    self.lv = 0
    self.mlv = 0
    -- side bar meter values
    self.val = 0
    self.max = target
    self.fadedur = 3
    self.fadespeed = 3
    self.lnfuncs = {} -- line clear functions
    -- TODO: Finish garbage queue handling
    self.gQueue = {}  -- garbage queue
    self.clrYPos = {} -- for lndly. function
    self.lineEfct = {}
    self.lockEfct = {}
    self.lPartEfct = {}
    self.hDropEfct = {}
    self.textEfct = {}
    self.fadeBlks = {}
    --TODO: Improve shake handling?
    self.sX = false
    self.sY = false
    self.sR = false
    self.sXinv = false
    self.sYinv = false
    self.sRinv = false
    self.sXval = 0
    self.sYval = 0
    self.sRval = 0

    self.x, self.y = self.initX, self.initY
    local hs = (hmult) and h * 2 or h
    for hg = 1, hs do
        self.brd[#self.brd + 1] = {}
        for wd = 1, w do
            self.brd[hg][wd] = 0
        end
    end

    local _, _, _, _, _, rot_usesonic, mr, rr = rot[rotsys](self, self.cblks, self.brd, self.x, self.y, false, self.brot, self.d, self.cblk)
    -- keybind functionality
    -- might be suitable for a replay system soon
    self.keyfunc = {
        [settings.keys.left] = function()
            self:move(-1)
        end,
        [settings.keys.right] = function()
            self:move(1)
        end,
        [settings.keys.cw] = function()
            if self.dcd > 0 then
                self.isdcd = true
            end
            self:rot(1)

        end,
        [settings.keys.ccw] = function()
            if self.dcd > 0 then
                self.isdcd = true
            end
            self:rot(-1)
        end,
        [settings.keys.flip] = function()
            if self.useflip then
                if self.dcd > 0 then
                    self.isdcd = true
                end
                self:rot(2)
            end
        end,
        [settings.keys.hdrop] = function()
            self:hDrop()
        end,
        [settings.keys.sdrop] = function()
            if self.forcesonic or rot_usesonic then
                local lowestY = states.lowestCells(self.cblks[self.brot], self.brd, self.x, self.y)
                if self.y >= lowestY then
                    self:lock()
                end
            end
        end,
        [settings.keys.hold] = function()
            if self.usehold then
                self:holdfunc()
            end
        end
    }
    ---@format enable

    self.mr, self.rr = (type(mr) ~= "nil") and mr or 0, (type(rr) ~= "nil") and rr or 0
    if self.mr > 0 and self.rr <= 0 then
        self.resetmode = 1
    elseif self.mr <= 0 and self.rr > 0 then
        self.resetmode = 2
    elseif self.mr <= 0 and self.rr <= 0 then
        self.resetmode = 3 -- disable resets
    end
    tools.concatTab(self.next, rand[self.bagtype](true, self.ndisp, self.next, self.rotsys))

    -- tempoary
    for k, _ in pairs(clr) do
        clr[k] = false
    end
end

function ply:focus(f)
    if not f and not self.isfail then
        if not game.isPaused then
            game.pcount = game.pcount + 1
            game.pdlytmr = 0
        end
        game.isPaused = true
    end
end

---returns the player's board size
---@return integer
---@return integer
function ply:getBoardSize()
    return #self.brd[#self.brd], (self.hmult) and #self.brd / 2 or #self.brd
end

---returns player position
---@param floor boolean | nil
---@param isInverse boolean | nil
---@return integer
---@return integer
function ply:getPos(floor, isInverse)
    local yP = (isInverse) and #self.brd - self.y or self.y
    local x, y = (floor) and math.floor(self.x) or self.x, (floor) and math.floor(yP) or yP
    return x, y
end

---returns current block
---@return number
---@return string
---@return number
function ply:getBlk()
    local cB = (self.cblk > 0) and tables.str[self.cblk] or "none"
    return self.cblk, cB, self.hold
end

function ply:getComb()
    return (self.comb > 0) and self.comb - 1 or 0
end

function ply:getStrk()
    return (self.strk > 0) and self.strk - 1 or 0
end

---adjusts player board position
---@param x integer
---@param y integer
function ply:setBrdPos(x, y)
    self.brdX, self.brdY = x, y
end

---adjusts player settings via string
---@param str string
---@param val any
function ply:settings(str, val)
    for k, _ in pairs(self) do
        if k == str then
            self[str] = val
            break
        end
    end
end

function ply:initPos(norotreset)
    local tempY = self.initY
    self.x = self.initX
    self.prevgravy = 0
    if not states.bMove(self.cblks[1], self.brd, self.initX, tempY) then
        for _ = 1, self.yrec, 1 do
            if not self.hmult then break end
            if not states.bMove(self.cblks[1], self.brd, self.initX, tempY) then
                tempY = tempY - 1
            else
                break
            end
        end
        self.y = tempY
    else
        self.y = self.initY
    end
    if not norotreset then
        self.brot = 1
    end
end

function ply:irsfunc()
    if self.useirs then
        if lk.isDown(settings.keys.ccw) and states.bMove(self.cblks[4], self.brd, self.x, self.y) then
            self.brot = 4
        end
        if lk.isDown(settings.keys.cw) and states.bMove(self.cblks[2], self.brd, self.x, self.y) then
            self.brot = 2
        end
        if lk.isDown(settings.keys.flip) and states.bMove(self.cblks[3], self.brd, self.x, self.y) then
            self.brot = 3
        end
    end
end

function ply:ihsfunc()
    if self.useihs and self.usehold then
        if lk.isDown(settings.keys.hold) then
            self:holdfunc(true)
        end
    end
end

function ply:initPiece()
    local _, _, _, _, _, _, mr, rr = rot[self.rotsys](self, self.cblks, self.brd, self.x, self.y, false,
        self.brot, self.d, self.cblk)
    if self.next then
        if self.next[1] then
            self.cblk = self.next[1]
        end
        table.remove(self.next, 1)
        if #self.next < self.ndisp then
            tools.concatTab(self.next, rand[self.bagtype](false, self.ndisp, self.next, self.rotsys))
        end
    end
    self:setblk(self.cblk)
    self.mr, self.rr = (type(mr) ~= "nil") and mr or 0, (type(rr) ~= "nil") and rr or 0
    self.prevlns, self.prevspin = 0, 0
    self.lastkick = 0
    self.prevgravy = 0
    self.pieces = self.pieces + 1
    if self.dcd > 0 then
        self.isdcd = true
    end
end

function ply:setblk(id)
    if id > 0 and id <= #tables.blk[self.rotsys] then
        self.cblks = tables.blk[self.rotsys][id]
    end
end

function ply:clrBrd()
    for y = 1, #self.brd do
        for x = 1, #self.brd[y] do
            self.brd[y][x] = 0
        end
    end
end

function ply:setTarget(val, max)
    self.val, self.max = val, max
end

function ply:addRows(x, w, h, str)
    local wd, hg = self:getBoardSize()

    for y = 1, h do
        self.brd[#self.brd + 1] = {}
        for xw = 1, wd do
            if xw >= x and xw < x + w then
                self.brd[#self.brd][xw] = 0
            else
                self.brd[#self.brd][xw] = str
            end
        end
        effect.removelockefct(self.fadeBlks, #self.brd, 0, true, true)
        effect.removelockefct(self.lockEfct, #self.brd, 0, true, true)
        table.remove(self.brd, 1)
    end

    for _ = 1, hg * 2 do
        if not states.bMove(self.cblks[self.brot], self.brd, self.x, self.y) then
            self.y = self.y - 1
        else
            break
        end
    end
end

function ply:getDanger(hOff)
    local w, _ = self:getBoardSize()
    local dgY = 8 + hOff
    for y = 1, #self.brd do
        for x = 1, w do
            if x > math.floor(w / 8) and x < w - math.floor(w / 8) then
                if y < dgY and y > dgY - 2 then
                    if self.brd[y][x] ~= 0 then
                        return 1
                    end
                elseif y < dgY - 2 then
                    if self.brd[y][x] ~= 0 then
                        return 2
                    end
                end
            end
        end
    end
    return 0
end

function ply:getFail()
    if not states.bMove(self.cblks[self.brot], self.brd, self.x, self.y) then
        return true
    end
    return false
end

function ply:getClear()
    for y = 1, #self.brd do
        for x = 1, #self.brd[y] do
            if self.brd[y][x] ~= 0 then
                return false
            end
        end
    end
    return true
end

function ply:getSpin()
    local spin = tables.spin[self.rotsys][self.brot]
    -- speen
    local function s(offset)
        return not states.bMove({ { "S" } }, self.brd, self.x + ((spin) and spin[offset][1] or 0),
            self.y + ((spin) and spin[offset][2] or 0))
    end
    local function imb()
        return not states.bMove(self.cblks[self.brot], self.brd, self.x - 1, self.y) and
            not states.bMove(self.cblks[self.brot], self.brd, self.x, self.y - 1) and
            not states.bMove(self.cblks[self.brot], self.brd, self.x + 1, self.y) and
            not states.bMove(self.cblks[self.brot], self.brd, self.x, self.y + 1)
    end

    if self.cblk == 6 then
        if self.lastkick == 5 then
            return 2
        end
        if s(1) and s(2) and (s(3) or s(4)) then
            return 2 -- full
        elseif ((s(1) or s(2)) and s(3) and s(4)) or imb() then
            return 1 -- mini
        end
    else
        if self.lastkick == 5 then
            return 2
        end
        --TODO: Add proper full All-Spin detection
        return (imb() and 1 or 0)
    end
    return 0
    -- return {s(1), s(2), s(3), s(4)}
end

function ply:endlyfunc()
    self.endlytimer = 0
    if not self.islndly then
        self:initPiece()
    end
    self:initPos()
    self.alreadyHold = false
    self.prevlns = 0
    self.isendly = false
end

function ply:lndlyfunc(y)
    for x = 1, #self.brd[y] do
        for ydel = y, 2, -1 do
            self.brd[ydel][x] = self.brd[ydel - 1][x]
        end
        self.brd[1][x] = 0
    end

    effect.removelockefct(self.fadeBlks, y, nil, true)
    effect.removelockefct(self.lockEfct, y, nil, true)
    self.lndlytimer = 0
    self.islndly = false
end

---adds blocks to board table
---@param blk table
---@param mtrx table
---@param x integer
---@param y integer
function ply:bAdd(blk, mtrx, x, y)
    local bwd, _ = self:getBoardSize()
    if blk then
        for my = 1, #blk do
            for mx = 1, #blk[my] do
                local b = blk[my][mx]
                if b ~= 0 then
                    if y + my > 0 and y + my <= #mtrx then
                        mtrx[math.floor(y + my)][math.floor(x + mx)] = b
                    end
                end
            end
        end
    end

    for y = 1, #mtrx do
        local clr = true
        for x = 1, #mtrx do
            if mtrx[y][x] == 0 then
                clr = false
                break
            end
        end
        if clr then
            self.lines = self.lines + 1
            self.prevlns = self.prevlns + 1
            for x = 1, #mtrx[y] do
                if settings.lparteffect then
                    effect.newlpart(self.lPartEfct, mtrx[y][x], x, y, settings.blkW, settings.blkH, bwd,
                        c[tables.col[self.rotsys][mtrx[y][x]]], 0.6, 1.85, 3.5, 7, 2, 45)
                end
                mtrx[y][x] = 0
                effect.removelockefct(self.fadeBlks, y, x)
            end
            if self.lndly > 0 then
                self.clrYPos[#self.clrYPos + 1] = y
                self.islndly = true
            end

            effect.removelockefct(self.lockEfct, y)

            if self.lndly <= 0 then
                self:lndlyfunc(y)
                if self.ln_endly > 0 then
                    self.isendly = true
                end
            end
        end
    end
    -- always executed regardless of lines
    self:lineClear()
    if self.prevlns <= 0 then
        if self.endly <= 0 then
            self:endlyfunc()
            self.isfail = self:getFail()
        else
            self.isendly = true
        end
    else
        if self.ln_endly <= 0 then
            self:endlyfunc()
        end
    end
end

function ply:movefunc(d)
    local _, _, _, _, movereset = rot[self.rotsys](self, self.cblks, self.brd, self.x, self.y, false,
        self.brot, self.d, self.cblk)
    local lastX, lastY          = self.x, self.y
    self.x                      = self.x + d
    self.prevgravy              = math.floor(self.y)
    if self.y >= states.lowestCells(self.cblks[self.brot], self.brd, self.x, self.y) or
        self.y >= states.lowestCells(self.cblks[self.brot], self.brd, lastX, lastY) then
        if self.resetmode == 2 and not self.resetmode == 3 then
            self.rr = (self.rr > 0) and self.rr - 1 or self.rr
        else
            self.mr = (self.mr > 0) and self.mr - 1 or self.mr
        end
    end
    if movereset then
        self.ldlytimer = 0
    end
    local reset = (self.resetmode == 2) and self.rr or self.mr
    if reset <= 0 and self.y >= states.lowestCells(self.cblks[self.brot], self.brd, self.x, self.y) and not self.resetmode == 3 then
        self:lock()
    end
end

function ply:move(d)
    -- 20g is impossible with this
    -- self.dastimer = 0
    if states.bMove(self.cblks[self.brot], self.brd, self.x + d, self.y) then
        self:movefunc(d)
    end
end

function ply:rot(d)
    local tr = (self.brot + d <= 0) and #self.cblks or (self.brot + d > #self.cblks) and 1 or self.brot + d
    if d == 2 and #tables.blk[self.rotsys][self.cblk] >= 4 then
        if self.brot == 1 then
            tr = (#self.cblks > 2) and 3 or 1
        elseif self.brot == 2 then
            tr = (#self.cblks > 2) and 4 or 1
        elseif self.brot == 3 then
            tr = 1
        elseif self.brot == 4 then
            tr = 2
        end
    end
    self.d = (d >= 1) and 2 or 1

    local isrot, x, y, kick, movereset = rot[self.rotsys](self, self.cblks, self.brd, self.x, self.y,
        (d >= 2) and true or false, tr, self.d, self.cblk)
    if (self.resetmode == 3) and isrot or (isrot and (self.resetmode == 1 and self.mr or self.rr) > 0) then
        local lastX, lastY, lastR = self.x, self.y, self.brot
        self.x, self.y, self.brot, self.lastkick = x, y, tr, kick
        self.prevspin = self:getSpin()
        self.prevgravy = math.floor(self.y)
        -- rotation reset
        if self.y >= states.lowestCells(self.cblks[self.brot], self.brd, self.x, self.y) or
            self.y >= states.lowestCells(self.cblks[lastR], self.brd, lastX, lastY) then
            if self.resetmode == 1 then
                self.mr = (self.mr > 0) and self.mr - 1 or self.mr
            else
                self.rr = (self.rr > 0) and self.rr - 1 or self.rr
            end
        end
        -- move reset locking
        local reset = (self.resetmode == 2) and self.rr or self.mr
        if reset <= 0 and self.y >= states.lowestCells(self.cblks[self.brot], self.brd, self.x, self.y) and self.resetmode ~= 3 then
            self:lock()
        end
        if movereset then
            self.ldlytimer = 0
        end
    end
end

function ply:shiftBlk(d, lowy, dt)
    if self.cblks and not self.isfail then
        local _, h = self:getBoardSize()
        if self.dastimer < self.das - dt then
            self.dastimer = self.dastimer + dt
        else
            if self.arrtimer < self.arr - dt then
                self.arrtimer = self.arrtimer + dt
            else
                if not self.isendly and not self.islndly and not self.isdcd then
                    local _, lowXy, shft = states.lowestShift(self.cblks[self.brot], self.brd, self.x, self.y, d,
                        (self.grav >= h) and true or lowy)
                    if self.arr ~= 0 then
                        if states.bMove(self.cblks[self.brot], self.brd, self.x + d, self.y) then
                            self:movefunc(d)
                        end
                        if self.grav > h or lowy and self.grav > h then
                            for _ = 1, #self.brd do
                                if states.bMove(self.cblks[self.brot], self.brd, self.x, self.y + 1) then
                                    self.y = self.y + 1
                                else
                                    break
                                end
                            end
                        end
                    else
                        self.x, self.y = self.x, lowXy
                        for _ = 1, shft, 1 do
                            self:movefunc(d)
                            if ((self.resetmode == 2) and self.rr or self.mr <= 0) and self.resetmode ~= 3 and self.y >= states.lowestCells(self.cblks[self.brot], self.brd, self.x, self.y) then
                                break
                            end
                        end
                    end
                end
                self.arrtimer = 0
            end
        end
    end
end

function ply:drop(dt)
    local _, _, _, _, _, rot_usesonic = rot[self.rotsys](self, self.cblks, self.brd, self.x, self.y, false,
        self.brot, self.d, self.cblk)
    if self.cblks and not self.isfail and not self.isendly and not self.islndly then
        local lowestY = states.lowestCells(self.cblks[self.brot], self.brd, self.x, self.y)
        if self.sdf > 0 then
            local gUpd = dt * states.frameStep(settings.framestep, self.sdf)
            if lowestY - self.y >= gUpd then
                self.y = self.y + gUpd
            else
                self.y = lowestY
                if self.forcesonic or rot_usesonic then
                    if not self.sdlock then
                        self:lock()
                    end
                end
                local reset = (self.resetmode == 2) and self.rr or self.mr
                if reset <= 0 and self.y >= states.lowestCells(self.cblks[self.brot], self.brd, self.x, self.y) and self.resetmode ~= 3 then
                    self:lock()
                end
                self.sdlock = true
            end
        else
            self.y = lowestY
        end
        self.prevgravy = math.floor(self.y)
    end
end

function ply:lock(noprogress)
    for y = 1, #self.cblks[self.brot] do
        for x = 1, #self.cblks[self.brot][y] do
            local blk = self.cblks[self.brot][y][x]
            if blk ~= 0 then
                if self.invis ~= 1 then
                    effect.newlock(self.lockEfct, blk, math.floor(x + self.x), math.floor(y + self.y), settings.blkW,
                        settings.blkH, 0, 1, 2.85,
                        c.white)
                end
                if self.invis == 3 then
                    effect.newlock(self.fadeBlks, blk, math.floor(x + self.x), math.floor(y + self.y), settings.blkW,
                        settings.blkH,
                        self.fadedur - 1, 1, self.fadespeed,
                        c[tables.col[self.rotsys][blk]])
                end
            end
        end
    end

    self:bAdd(self.cblks[self.brot], self.brd, self.x, self.y)
    -- hardcoded
    if not noprogress then
        self.val = self.lines
    end
    if self.lndly <= 0 or (self.prevlns > 0) and self.ln_endly <= 0 or self.endly <= 0 then
        self.dastimer = 0
    end
    self.ldlytimer = 0
    self.brot = 1
end

function ply:lineClear()
    self.lnfuncs = {
        function()
            self.sts.sg = self.sts.sg + 1
        end,
        function()
            self.sts.db = self.sts.db + 1
        end,
        function()
            self.sts.trp = self.sts.trp + 1
        end,
        function()
            self.sts.qd = self.sts.qd + 1
        end,
    }

    local _, cblkstr = self:getBlk()

    -- if arg[2] == "debug" then
    --     print("prevspin: " .. self.prevspin .. " [" .. cblkstr .. ", #" .. self.pieces .. "/" .. self.prevlns .. "]")
    --     if self:getClear() then
    --         print("all clear [" .. tostring(self:getClear()) .. ", " .. self.prevlns .. "]")
    --     end
    -- end

    if self.prevlns > 0 and self.prevlns <= #self.lnfuncs then
        if self.lnfuncs[self.prevlns] and type(self.lnfuncs[self.prevlns]) == "function" then
            self.lnfuncs[self.prevlns]()
            if self.prevlns == 4 or self.prevspin > 0 and self.prevlns > 0 then
                self.strk = self.strk + 1
            else
                self.strk = 0
            end
            self.comb = self.comb + 1
            self.sts.spin[self.prevlns][self.prevspin] = (self.prevspin > 0) and
                self.sts.spin[self.prevlns][self.prevspin] + 1 or
                self.sts.spin[self.prevlns][self.prevspin]
        else
            print("[WARN] not a function (lnfuncs: " .. self.prevlns .. ")")
        end
    else
        self.comb = 0
        self.sts.spin[self.prevlns][self.prevspin] = (self.prevspin > 0) and
            self.sts.spin[self.prevlns][self.prevspin] + 1 or
            self.sts.spin[self.prevlns][self.prevspin]
    end

    self.sts.ac = (self:getClear()) and self.sts.ac + 1 or self.sts.ac

    self.sts.max.comb = (self.sts.max.comb - 1 < self:getComb()) and self:getComb() or self.sts.max.comb
    self.sts.max.strk = (self.sts.max.strk - 1 < self:getStrk()) and self:getStrk() or self.sts.max.strk

    local bwd, bhg = self:getBoardSize()
    if self.lines >= 40 and not clr.forty then
        clr.forty = true
        tClear(self.textEfct)
        effect.newtextf(self.textEfct,
            { c.yellow, string.format("%s/%gL\n", tools.formatTime(self.time), self.lines), c.orange,
                string.format(
                    "%g / %.2fp/s [%g]", self.pieces, self.pieces / self.time, self.keys) },
            cust_f.time,
            settings.blkW * bwd + 40,
            (settings.blkH * bhg) + -cust_f.time:getHeight() + 15, "left", c.yellow,
            0, 4, 1, 1, true, 1, 1, 0.1, 0.1)
    end
    if self.lines >= 200 and not clr.mara then
        clr.mara = true
        tClear(self.textEfct)
        effect.newtextf(self.textEfct,
            { c.green, string.format("%s/%gL\n", tools.formatTime(self.time), self.lines), c.yellow,
                string.format(
                    "%g / %.2fp/s [%g]", self.pieces, self.pieces / self.time, self.keys) },
            cust_f.time,
            settings.blkW * bwd + 40,
            (settings.blkH * bhg) + -cust_f.time:getHeight() + 15, "left", c.yellow,
            0, 4, 1, 1, true, 1, 1, 0.1, 0.1)
    end

    local prevlv, prevmlv = self.lv, self.mlv
    self.lv = math.floor(self.lines / self.nextlines)

    self.mlv = ((prevmlv % 100) ~= 99) and self.mlv + 1 + self.prevlns or self.mlv + self.prevlns
end

function ply:hDrop()
    local _, _, _, _, _, rot_usesonic = rot[self.rotsys](self, self.cblks, self.brd, self.x, self.y, false,
        self.brot, self.d, self.cblk)
    local lowY = states.lowestCells(self.cblks[self.brot], self.brd, self.x, self.y)
    local _, cB, _ = self:getBlk()
    local cl = (settings.hdropeffect ~= 2) and c[tables.col[self.rotsys][cB]] or
        ((type(settings.hdropeffectcol) ~= "table") and tools.hexrgb(settings.hdropeffectcol) or settings.hdropeffectcol)

    if settings.hdropeffect > 0 then
        for y = #self.cblks[self.brot], 1, -1 do
            for x = #self.cblks[self.brot][y], 1, -1 do
                if self.cblks[self.brot][y][x] ~= 0 then
                    effect.newhde(self.hDropEfct, self.x + (x - 1), self.y + (y - 1), settings.blkW, settings.blkH, lowY,
                        { cl[1], cl[2], cl[3], 0.2 }, 1.35)
                end
            end
        end
    end
    self.y = lowY
    self.prevgravy = math.floor(self.y)
    if not self.forcesonic then
        if not rot_usesonic then
            self:lock()
        end
    end
end

function ply:holdfunc(norotreset)
    local _, _, _, _, _, _, mr, rr = rot[self.rotsys](self, self.cblks, self.brd, self.x, self.y, false,
        self.brot, self.d, self.cblk)
    if not self.alreadyHold then
        if self.hold ~= 0 then
            local ctemp = self.cblk
            self.cblk = self.hold
            self.hold = ctemp
            self:setblk(self.cblk)
        else
            self.hold = self.cblk
            if self.next then
                self.cblk = self.next[1]
                table.remove(self.next, 1)
                self:setblk(self.cblk)
            end
        end
        -- memory leak
        if #self.next < self.ndisp then
            tools.concatTab(self.next, rand[self.bagtype](false, self.ndisp, self.next, self.rotsys))
        end
        self:initPos(norotreset)
        self.mr, self.rr = (type(mr) ~= "nil") and mr or 0, (type(rr) ~= "nil") and rr or 0
        self.ldlytimer = 0
        if self.dcd > 0 then
            self.isdcd = true
        end
        self.isfail = self:getFail()
        self.alreadyHold = true
    end
end

function ply:key(k)
    if self.cblks and not self.isfail and not self.isendly and not self.islndly then
        for _, ky in pairs(settings.keys) do
            if k == ky then
                self.keys = self.keys + 1
                break
            end
        end
        if self.keyfunc[k] then
            self.keyfunc[k]()
        end
    end

    dbg.keys(self, k)
end

function ply:keyreleased(k)
    if k == settings.keys.left or k == settings.keys.right then
        self.dastimer = 0
    end
    if k == settings.keys.sdrop then
        self.sdlock = false
    end
end

---updates player object
---@param dt integer
function ply:update(dt)
    if not self.isfail then
        local _, _, _, _, _, rot_usesonic, mr, rr = rot[self.rotsys](self, self.cblks, self.brd, self.x, self.y, false,
            self.brot, self.d, self.cblk)
        local _, bhg = self:getBoardSize()

        local lowestY = states.lowestCells(self.cblks[self.brot], self.brd, self.x, self.y)
        local gUpd = dt * states.frameStep(settings.framestep, self.grav)

        if not self.isendly and not self.islndly then
            if lowestY - self.y >= self.grav then
                self.y = self.y + gUpd
                if states.bMove(self.cblks[self.brot], self.brd, self.x, self.y + 1) then
                    self.prevspin = 0
                end
            else
                self.y = lowestY
                if (rot_usesonic or self.forcesonic) and math.floor(self.y) ~= self.prevgravy then
                    self.ldlytimer = 0
                end
                self.prevgravy = math.floor(self.y)
            end

            if (rot_usesonic or self.forcesonic) then
                if math.floor(self.y) ~= self.prevgravy then
                    self.ldlytimer = 0
                    self.mr, self.rr = (type(mr) ~= "nil") and mr or 0, (type(rr) ~= "nil") and rr or 0
                end
            end

            if self.y >= lowestY then
                local reset = (self.resetmode == 2) and self.rr or self.mr
                if reset <= 0 and self.y >= states.lowestCells(self.cblks[self.brot], self.brd, self.x, self.y) and self.resetmode ~= 3 then
                    self:lock()
                end
                if self.ldlytimer < self.ldly - dt then
                    self.ldlytimer = self.ldlytimer + dt
                else
                    self:lock()
                end
            else
                if not (rot_usesonic or self.forcesonic) then
                    self.ldlytimer = 0
                end
            end
        end

        if self.isendly then
            local en = (self.prevlns <= 0) and self.endly or self.ln_endly
            if self.endlytimer < en - dt then
                self.endlytimer = self.endlytimer + dt
            else
                self:endlyfunc()
                self:ihsfunc()
                self:irsfunc()
                -- if self.grav + ((self.hmult) and bhg or 0) > states.lowestCells(self.cblks[self.brot], self.brd, self.x, self.y) then
                if self.grav > bhg then
                    self.y = states.lowestCells(self.cblks[self.brot], self.brd, self.x, self.y)
                end
                self.isfail = self:getFail()
            end
        end

        if self.islndly then
            if self.lndlytimer < self.lndly - dt then
                self.lndlytimer = self.lndlytimer + dt
            else
                for y = 1, #self.clrYPos do
                    self:lndlyfunc(self.clrYPos[y])
                end
                tClear(self.clrYPos)

                if self.ln_endly > 0 then
                    self.isendly = true
                else
                    self:endlyfunc()
                    self:ihsfunc()
                    self:irsfunc()
                    self.isfail = self:getFail()
                end
            end
        end

        if self.isdcd then
            if self.dcdtimer < self.dcd - dt then
                self.dcdtimer = self.dcdtimer + dt
            else
                self.isdcd, self.dcdtimer = false, 0
            end
        end

        self.time = self.time + dt
    else
        if next(self.lockEfct) ~= nil then
            tClear(self.lockEfct)
        end
        if next(self.fadeBlks) ~= nil then
            tClear(self.fadeBlks)
        end
        if next(self.lineEfct) ~= nil then
            tClear(self.lineEfct)
        end
        if next(self.lPartEfct) ~= nil then
            tClear(self.lPartEfct)
        end
    end
    effect.updatelock(self.lockEfct, dt)
    effect.updatelock(self.fadeBlks, dt)
    effect.updatelclear(self.lineEfct, dt)
    effect.updatelpart(self.lPartEfct, dt)
    effect.updatehde(self.hDropEfct, dt)
    effect.updtextf(self.textEfct, dt)
end

function ply:brdStencil(func, blkW, blkH)
    local bwd, _ = self:getBoardSize()
    lg.stencil(function()
        lg.rectangle("fill", 0, 0, blkW * bwd, blkH * #self.brd)
    end, "replace", 1)
    lg.setStencilTest("equal", 1)
    func()
    lg.setStencilTest()
end

---draws side meter
function ply:drwMtr(col, coloutline, x, w, h, garb, val, max)
    local _, bhg = self:getBoardSize()
    if val and max and not garb then
        local t = (val / max < 1) and val / max or 1
        lg.setColor(col)
        lg.rectangle("fill", x, h * #self.brd, w / 2.5, -((h * bhg) * t))
        if coloutline then
            lg.setColor(coloutline)
        end
        lg.setLineWidth(1)
        lg.setLineWidth(1.5 * (h / 32))
        lg.rectangle("line", x, h * #self.brd, w / 2.5, -(h * bhg))
        lg.setLineWidth(1)
    elseif garb then
        --TODO: Implement garbage meter
    end
end

---draws target line
function ply:drwTrgtLn(w, h, val, max, c, cnear)
    local wd, hg = self:getBoardSize()
    local col

    if val >= max - hg and val < max then
        if c and cnear then
            col = (val < max - 10) and c or cnear
            lg.setColor(col)
        else
            lg.setColor(gCol[settings.colorscheme].white)
        end
        local y = (max - (val - hg)) - hg
        lg.push()
        if self.hmult then
            lg.translate(0, h * hg)
        end
        lg.setLineWidth(1)
        lg.setLineWidth(1.5 * (h / 32))
        lg.line(0, h * (hg - y), w * wd, h * (hg - y))
        lg.setLineWidth(1)
        lg.pop()
    end
end

function ply:drwUI(blkW, blkH)
    --TODO: Finish UI
    local bwd, bhg = self:getBoardSize()
    local yalign = blkH * bhg

    lg.push()
    lg.translate(0, yalign)
    -- place ui elements here
    effect.drawtextf(self.textEfct)
    lg.setColor(1, 1, 1, 1)
    lg.print(tools.formatTime(self.time), cust_f.time, blkW * bwd + 40,
        ((self.hmult) and blkH * bhg or 0) + -cust_f.time:getHeight() - 6)
    lg.pop()
end

local xinit, yinit = 21, 27.4
local keyvars = {
    game = {
        [settings.keys.left] = { xinit, yinit, 1, 1 },
        [settings.keys.right] = { xinit + 2, yinit, 1, 1 },
        [settings.keys.hdrop] = { xinit + 1, yinit - 1, 1, 1 },
        [settings.keys.sdrop] = { xinit + 1, yinit, 1, 1 },
        [settings.keys.cw] = { xinit + (4 - .6), yinit - 1, 1, 1 },
        [settings.keys.ccw] = { xinit + (5 - .6), yinit - 1, 1, 1 },
        [settings.keys.flip] = { xinit + (6 - .6), yinit - 1, 1, 1 },
        [settings.keys.hold] = { xinit + (4 - .6), yinit, 3, 1 },
    },
}
if arg[2] == "debug" then
    keyvars.debug = {
        ["e"] = { xinit + (7.5 - .6), yinit - 1, 1, 1 },
        ["t"] = { xinit + (8.5 - .6), yinit - 1, 1, 1 },
        ["r"] = { xinit + (7.5 - .6), yinit, 1, 1 },
    }
end

function ply:drwOverlay(blkW, blkH)
    local blW, blH = blkW / 1.45, blkH / 1.45
    local _, bhg = self:getBoardSize()
    local function dispkeys(k, x, y, w, h, owd, col, colactive, colbgactive, colo, coloactive)
        local x, y, w, h = blW * x, blH * y, blW * w, blH * h
        local is_k = lk.isDown(k) and (not self.isfail)
        if not game.isPaused then
            lg.setLineWidth(1)
            lg.setLineWidth(owd)
            lg.setColor((is_k) and coloactive or colo)
            lg.rectangle("line", x, y, w, h)
            lg.setLineWidth(1)

            lg.setColor((is_k) and colbgactive or { 1, 1, 1, 0 })
            lg.rectangle("fill", x, y, w, h)
            lg.setColor((is_k) and colactive or col)
            lg.printf((string.len(k) <= 1) and string.sub(string.upper(k), 1, 1) or string.sub(k, 1, 1), cust_f.over, x,
                y + (cust_f.over:getHeight() / 4), w,
                "center")
        end
    end

    lg.push()
    lg.translate(0, blkH * ((self.hmult) and bhg or 0))
    for k, _ in pairs(keyvars) do
        for ky, _ in pairs(keyvars[k]) do
            local key = keyvars[k][ky]
            dispkeys(ky, key[1], key[2], key[3], key[4], 1.5 * (blkH / 32), c.white, c.board, c.white,
                c.white, c.white)
        end
    end
    lg.pop()
end

function ply:drwPiece(blks, blkX, blkY, blkW, blkH, a, ghost, persp, rotcenter, tex, coloverride)
    local py = (settings.smoothfall) and blkY or math.floor(blkY)
    if self.cblk > 0 and self.cblk <= #tables.blk[self.rotsys] then
        local blocks = blks
        local lowesty = (ghost) and states.lowestCells(blocks, self.brd, blkX, blkY) or 0
        local a = (a) and a or 1
        if persp then
            lg.push()
            lg.translate(blkW * math.floor(blkX), blkH * py)
            gfx.dpersp(blocks, blkW, blkH, a, tables.col[self.rotsys],
                (self.isfail and not game.showFailColors) and "gray" or nil)
            lg.pop()
        end
        for y = 1, #blocks do
            for x = 1, #blocks[y] do
                local blk = blocks[y][x]
                local col = (coloverride) and coloverride or
                    (not self.isfail or game.showFailColors) and c[tables.col[self.rotsys][blk]] or c.gray
                if blk ~= 0 then
                    if self.useghost and ghost then
                        gfx.dghost(blk, math.floor(blkX) + x, lowesty + y, blkW, blkH,
                            lerp.linear(settings.ghostopacity, settings.ghostopacity / 1.4, game.gfade),
                            (settings.ghostcolors) and col or gCol[settings.colorscheme].white,
                            (tex) and tex or game.tex[self.cblk])
                    end
                    gfx.dblocks(blk, math.floor(blkX) + x, py + y, blkW, blkH, a, col,
                        (tex) and tex or game.tex[self.cblk])
                end
            end
        end
    end

    if rotcenter then
        local rx, ry = 0, 0
        if next(tables.rcenter[self.rotsys]) ~= nil then
            rx, ry = (tables.rcenter[self.rotsys][self.cblk]) and tables.rcenter[self.rotsys][self.cblk][1] or 0,
                (tables.rcenter[self.rotsys][self.cblk]) and tables.rcenter[self.rotsys][self.cblk][2] or 0
        end
        local rw, rh = blkW / 4, blkH / 4
        lg.setColor(c.white[1], c.white[2], c.white[3],
            (not self.isfail) and lerp.linear(.65, .55, game.gfade) or 0.3)
        self:brdStencil(function()
            lg.rectangle("fill", (blkW * (math.floor(blkX) + rx)) - rw / 2, (blkH * (py + ry)) - rh / 2, rw,
                rh)
        end, blkW, blkH)
    end
end

function ply:drwBoardOutline(blkW, blkH, persp, a)
    local co = (not self.isfail or game.showFailColors) and c.white or c.light_gray

    self:brdStencil(function()
        gfx.doutline(persp, self.brd, blkW, blkH, co, (a) and a or 1)
    end, blkW, blkH)
end

function ply:drwBoardBlk(blkW, blkH, a)
    if settings.perspEfct then
        gfx.dpersp(self.brd, blkW, blkH, a, tables.col[self.rotsys],
            (self.isfail and not game.showFailColors) and "gray" or nil)
    end

    for y = 1, #self.brd do
        for x = 1, #self.brd[y] do
            local blk = self.brd[y][x]
            local col = (not self.isfail or game.showFailColors) and c[tables.col[self.rotsys][blk]] or c.gray
            if blk ~= 0 then
                gfx.dblocks(blk, x, y, blkW, blkH, (a) and a or 1, col, game.tex[self.cblk])
            end
        end
    end
end

---draws player board
function ply:drawBrd(blkW, blkH)
    -- !NOTE
    -- keep base x & y values to 0 if you need to render a object, as it's already handled by lg.translate(x, y)
    local bwd, bhg = self:getBoardSize()
    -- board translate & rotations
    lg.push()
    lg.translate(self.brdX + ((blkW * bwd) / 2), self.brdY + ((blkH * bhg) / 2))
    lg.scale(settings.scale, settings.scale)
    lg.rotate(self.sRval)
    lg.translate((-(blkW * bwd) / 2), -(blkH * bhg) / 2)
    lg.setColor(c.board)
    lg.rectangle("fill", 0, 0, blkW * bwd, blkH * bhg)
    -- lg.setColor(1, 1, 1, 1)
    -- gfx.ctrTxtf("thats right\nit goes to the\nsquare hole", fonts.othr, 200, 200, 50, "center", 0)
    -- playfield area
    -- rendering a rectangle for example could render it offboard if self.hmult is true here
    lg.push()
    lg.translate(0, (self.hmult) and -(blkH * bhg) or 0)

    -- duct tape
    for y = 1, #self.brd do
        for x = 1, #self.brd[y] do
            local grdy = (not self.hmult) and y > 0 or y > bhg
            if grdy then
                gfx.dgrid(x, y, 0, bhg, self.hmult)
            end
        end
    end

    if not game.isPaused then
        if settings.outlineEfct and self.invis <= 0 or settings.outlineEfct and self.isfail or self.invis == 2 and not self.isfail then
            local persp = (settings.perspEfct) and (self.invis ~= 2 or self.isfail) or false
            self:drwBoardOutline(blkW, blkH, persp)
        end
        if self.invis <= 0 or self.isfail then
            self:drwBoardBlk(blkW, blkH)
        end
        if self.invis == 3 and not self.isfail then
            lg.push()
            lg.translate(0, -(blkH / 8))
            effect.drawlock(self.fadeBlks, true, game.tex[self.cblk], -.2)
            lg.pop()
        end
        effect.drawlock(self.fadeBlks, true, game.tex[self.cblk])
        effect.drawlock(self.lockEfct)

        effect.drawlpart(self.lPartEfct, game.tex[self.cblk])

        -- next & hold queue
        -- local sc = 1.075
        local sc = 1.12
        local hn = (self.hmult) and blkH or 0
        lg.push()
        lg.translate(blkW * (bwd + 1), hn * (sc + .175))
        self:drawQueue(self.next, blkW / sc, blkH / sc, self.ndisp, false, true)
        lg.pop()
        lg.push()
        lg.translate((-blkW) * 5, hn * (sc + .175))
        self:drawQueue(self.hold, blkW / sc, blkH / sc, 1, (self.alreadyHold) and c.light_gray or false, true)
        lg.pop()

        if settings.showdanger then
            local tempY = self.initY
            for _ = 1, self.yrec, 1 do
                if not self.hmult then break end
                if not states.bMove(tables.blk[self.rotsys][self.next[1]][1], self.brd, self.initX, tempY) then
                    tempY = tempY - 1
                else
                    break
                end
            end
            if self:getDanger(bhg) == 2 then
                self:drwPiece(tables.blk[self.rotsys][self.next[1]][1], self.initX,
                    tempY,
                    blkW, blkH,
                    0.75, false, false, false, game.tex.danger, c.red)
            end
        end

        effect.drawhde(self.hDropEfct)

        if not self.isendly and not self.islndly then
            self:drwPiece(self.cblks[self.brot], self.x, self.y, blkW, blkH,
                (self.ldly > 0) and (self.ldly - self.ldlytimer) / self.ldly or 1, true, true, settings
                .rotcenter)
        end

        -- local spn = self.prevspin
        -- for i = 1, #tables.spin[self.rotsys][self.brot] do
        --     self:drwPiece({ { (spn[i]) and "S" or "Z" } }, self.x + tables.spin[self.rotsys][self.brot][i][1],
        --         self.y + tables.spin[self.rotsys][self.brot][i][2],
        --         blkW, blkH, 1, false, true, false)
        -- end
        -- for i = 1, #tables.spin[self.rotsys][self.brot] do
        --     lg.setColor(1, 1, 1)
        --     lg.print(self.x + tables.spin[self.rotsys][self.brot][i][1] ..
        --         ", " .. self.y + tables.spin[self.rotsys][self.brot][i][2], cust_f.time,
        --         (self.x + (tables.spin[self.rotsys][self.brot][i][1] + 0.5)) * blkW,
        --         (self.y + (tables.spin[self.rotsys][self.brot][i][2] - 0.25)) * blkH)
        -- end
    end

    self:drwTrgtLn(blkW, blkH, self.val, self.max, c.yellow, c.green)
    self:drwTrgtLn(blkW, blkH, self.val, 40, c.orange, c.red)
    lg.setLineWidth(1)

    if settings.advancedinfo then
        local barw = blkW / 1.5
        lg.setColor(c.white[1] - .1, c.white[2] - .1, c.white[3] - .1, lerp.linear(1, 0.25, self.ldlytimer / self.ldly))
        lg.rectangle("fill", 0, (blkH * #self.brd + 7), (blkW * bwd) * ((self.ldly - self.ldlytimer) / self.ldly), 5)

        for i = 1, (self.rr < 11) and self.rr or 11, 1 do
            lg.setColor(c.white[1] - .6, c.white[2] - .6, c.white[3] - .6, 1)
            lg.rectangle("fill", (barw + (barw * .4)) * (i - 1), blkH * #self.brd + 17, barw, 4)
        end
        for i = 1, (self.rr < 11) and self.rr or 11, 1 do
            if i <= self.mr then
                lg.setColor(c.white[1] - .57, c.white[2] - .57, c.white[3] - .57, 1)
                lg.rectangle("fill", (barw + (barw * .4)) * (i - 1), blkH * #self.brd + 17, barw, 6)
            end
        end
        for i = 1, (self.mr < 11) and self.mr or 11, 1 do
            lg.setColor(c.white[1] - .3, c.white[2] - .3, c.white[3] - .3, 1)
            lg.rectangle("fill", (barw + (barw * .4)) * (i - 1), blkH * #self.brd + 17, barw, 4)
        end
    end

    if self.p_normal then
        self:drwMtr(gCol[settings.colorscheme].orange, c.white, blkW * bwd, settings.blkW, settings.blkH, nil, self
            .val, self.max)
    end
    if self.p_vs then
        self:drwMtr(gCol[settings.colorscheme].red, c.white, -blkW / 2.5, settings.blkW, settings.blkH, self.gQueue)
    end

    self:drwUI(blkW, blkH)
    self:drwOverlay(blkW, blkH)
    dbg.gameinfo(self, bhg)

    -- end of playfield area
    lg.pop()
    lg.setLineWidth(1)
    lg.setLineWidth(1.5 * (blkH / 32))
    lg.setColor(c.white)
    lg.rectangle("line", 0, 0, bwd * blkW, bhg * blkH)
    lg.setLineWidth(1)
    -- end of board translate & rotations
    lg.pop()
end

---draws current queue from number/table
function ply:drawQueue(cblk, w, h, count, forcecol, backdrop)
    local ctr = {
        ars = {
            { 0,  .5 },
            { .5, 0 },
            { .5, 0 },
            { 0,  0 },
            { .5, 0 },
            { .5, 0 },
            { .5, 0 },
        },
        srs = {
            { 0,  .5 },
            { .5, 1 },
            { .5, 1 },
            { 0,  1 },
            { .5, 1 },
            { .5, 1 },
            { .5, 1 },
        },
        nrs = {
            { 0,  -.5 },
            { .5, 0 },
            { .5, 0 },
            { 0,  0 },
            { .5, 0 },
            { .5, 0 },
            { .5, 0 },
        }
    }
    local function q(cb)
        local blk = tables.blk[self.rotsys][cb]
        if cb then
            if cb > 0 and cb <= #tables.blk[self.rotsys] then
                for y = 1, #blk[1] do
                    for x = 1, #blk[1][y] do
                        if blk[1][y][x] ~= 0 then
                            local bl = blk[1][y][x]
                            local col = (not self.isfail or game.showFailColors) and (not forcecol) and
                                c[tables.col[self.rotsys][bl]] or
                                forcecol or
                                c.gray
                            local _, hg = self:getBoardSize()
                            local yh = (self.hmult) and y + hg or y
                            if backdrop then
                                lg.setColor(1, 1, 1, 1)
                                local d = (not self.isfail or game.showFailColors) and .2 or 0
                                gfx.dblocks(bl, x + .165, yh + .165, w, h, .35, { col[1] - d, col[2] - d, col[3] - d })
                            end
                            gfx.dblocks(bl, x, yh, w, h, 1, col, game.tex[cb])
                        end
                    end
                end
            end
        end
    end
    if type(cblk) == "table" then
        if cblk then
            for ndisp = 1, count do
                local cx, cy =
                    (cblk[ndisp] and cblk[ndisp] ~= 0) and ctr[self.rotsys][cblk[ndisp]][1] or 0,
                    (cblk[ndisp] and cblk[ndisp] ~= 0) and ctr[self.rotsys][cblk[ndisp]][2] or 0
                lg.push()
                -- imagine 10pc 40l with this
                -- "messy"
                local l = 6
                local spc = 2.65
                local shftx = (ndisp / l > 1) and math.ceil(ndisp / l) or 1
                lg.translate(w * cx + (w * (4 * (shftx - 1))), (((h * (spc)) * (ndisp - 1)) + (h * cy)))
                if ndisp > l then
                    lg.translate(0, -((h * (spc)) * (l * (math.ceil(ndisp / l) - 1))))
                end
                q(cblk[ndisp])
                -- lg.print(cx .. ", " .. cy .. shftx, 0, h * (#self.brd / 2))
                lg.pop()
            end
        end
    else
        local cx, cy =
            (cblk and cblk > 0) and ctr[self.rotsys][cblk][1] or 0,
            (cblk and cblk > 0) and ctr[self.rotsys][cblk][2] or 0
        lg.push()
        lg.translate(w * cx, h * cy)
        q(cblk)
        lg.pop()
    end
end

return ply
