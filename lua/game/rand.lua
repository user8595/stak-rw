local rand = {}

local states = require "lua.game.states"
local tools = require "lua.tools"
local tables = require "lua.game.tables"
local bagdef = { 1, 2, 3, 4, 5, 6, 7 }

local lmth = love.math

--- 7 bag randomizer
---@param init boolean
---@param ndisp integer
---@param next table
---@param rotsys string
---@return table
function rand.modern(init, ndisp, next, rotsys)
    if init then
        local init_n = next
        for _ = 1, (ndisp > #tables.blk[rotsys]) and math.ceil(ndisp / #tables.blk[rotsys]) or 1 do
            local sh = states.shuffle(bagdef)
            tools.concatTab(init_n, sh)
        end
        return init_n
    else
        local sh = states.shuffle(bagdef)
        return sh
    end
end

function rand.master(init, ndisp, next, rotsys)
    if init then
    else
    end
end

function rand.master35(init, ndisp, next, rotsys)
    if init then
    else
    end
end

function rand.classic(init, ndisp, next, rotsys)
    if init then
    else
    end
end

function rand.rand(init, ndisp, next, rotsys)
    if init then
        local init_n = next
        local n = (ndisp > 0) and ndisp or 1
        for _ = 1, math.ceil(n / #tables.blk[rotsys]) * #tables.blk[rotsys] do
            init_n[#init_n + 1] = lmth.random(1, #tables.blk[rotsys])
        end
        return init_n
    else
        local init_n = next
        for _ = 1, #tables.blk[rotsys] do
            init_n[#init_n + 1] = lmth.random(1, #tables.blk[rotsys])
        end
        return init_n
    end
end

return rand
