-- rotation system/wall kicks
local rotsys = {}
local states = require "lua.game.states"
local tables = require "lua.game.tables"

-- return struct: isrot, x, y, offset, movereset, sonicdrop, mreset, rreset
---@param ply table -- player table
---@param blk table -- current block table
---@param mtrx table -- board table
---@param x integer -- x position
---@param y integer -- y position
---@param flip boolean -- for 180 rotation
---@param r integer -- piece rotation
---@param d -1 | 1 | 2 -- rotation direction
---@param cblk integer -- current piece identifier
---@param plyfunc boolean -- use if player values needs to be changed if available
---@return boolean, integer, integer, integer, boolean, boolean, integer, integer
function rotsys.ars(ply, blk, mtrx, x, y, flip, r, d, cblk, plyfunc)
    local mr, rr = 15, 0
    if plyfunc then

    end
    --TODO: Implement I kicks
    if cblk ~= 1 or cblk ~= 4 then
        if not states.bMove(blk[r], mtrx, x, y) then
            if states.bMove(blk[r], mtrx, x + 1, y) then
                return true, x + 1, y, 1, false, true, mr, rr
            end
            if states.bMove(blk[r], mtrx, x - 1, y) then
                return true, x - 1, y, 1, false, true, mr, rr
            end
        end
    end
    if not states.bMove(blk[r], mtrx, x, y) then
        return false, x, y, 0, false, true, mr, rr
    end
    return true, x, y, 1, false, true, mr, rr
end

-- return struct: isrot, x, y, offset, movereset, sonicdrop, mreset, rreset
---@param ply table -- player table
---@param blk table -- current block table
---@param mtrx table -- board table
---@param x integer -- x position
---@param y integer -- y position
---@param flip boolean -- for 180 rotation
---@param r integer -- piece rotation
---@param d -1 | 1 | 2 -- rotation direction
---@param cblk integer -- current piece identifier
---@param plyfunc boolean -- use if player values needs to be changed if available
---@return boolean, integer, integer, integer, boolean, boolean, integer, integer
function rotsys.srs(ply, blk, mtrx, x, y, flip, r, d, cblk, plyfunc)
    local tb = tables.kick.srs
    local mr, rr = 15, 15
    local kick = (cblk ~= 4) and (cblk ~= 1) and tb[1][d][r] or tb[2][d][r] or tb[4][r]
    -- for modifying player states
    if plyfunc then
        -- functionality here
    end
    if flip and not cblk ~= 4 then
        kick = tb[3][r]
    end
    for i = 1, #kick do
        if kick[i][1] and kick[i][2] then
            local tx, ty = kick[i][1], kick[i][2]
            if states.bMove(blk[r], mtrx, x + tx, y - ty) then
                return true, x + tx, y - ty, i, true, false, mr, rr
            end
        end
    end
    return false, x, y, 0, true, false, mr, rr
end

-- return struct: isrot, x, y, offset, movereset, sonicdrop, mreset, rreset
---@param ply table -- player table
---@param blk table -- current block table
---@param mtrx table -- board table
---@param x integer -- x position
---@param y integer -- y position
---@param flip boolean -- for 180 rotation
---@param r integer -- piece rotation
---@param d -1 | 1 | 2 -- rotation direction
---@param cblk integer -- current piece identifier
---@param plyfunc boolean -- use if player values needs to be changed if available
---@return boolean, integer, integer, integer, boolean, boolean, integer, integer
function rotsys.nrs(ply, blk, mtrx, x, y, flip, r, d, cblk, plyfunc)
    if plyfunc then

    end
    if states.bMove(blk[r], mtrx, x, y) then
        return true, x, y, 1, false, false, 10, 10
    end
    return false, x, y, 0, false, false, 10, 10
end

return rotsys
