-- wall kicks
local rotsys = {}
local states = require "lua.game.states"
local tables = require "lua.game.tables"

-- return struct: isrot, x, y, offset, movereset
function rotsys.ars(blk, mtrx, x, y, _, r, _, cblk)
    --TODO: Implement I kicks
    if cblk ~= 1 or cblk ~= 4 then
        if not states.bMove(blk[r], mtrx, x, y) then
            if states.bMove(blk[r], mtrx, x + 1, y) then
                return true, x + 1, y, 1, false
            end
            if states.bMove(blk[r], mtrx, x - 1, y) then
                return true, x - 1, y, 1, false
            end
        end
    end
    if not states.bMove(blk[r], mtrx, x, y) then
        return false, x, y, 0, false
    end
    return true, x, y, 1, false
end

-- might be useful then
-- return struct: isrot, x, y, offset, movereset
function rotsys.srs(blk, mtrx, x, y, flip, r, d, cblk)
    local tb = tables.kick.srs
    local kick = (cblk ~= 4) and (cblk ~= 1) and tb[1][d][r] or tb[2][d][r] or tb[4][r]
    if flip and not cblk ~= 4 then
        kick = tb[3][r]
    end
    for i = 1, #kick do
        if kick[i][1] and kick[i][2] then
            local tx, ty = kick[i][1], kick[i][2]
            if states.bMove(blk[r], mtrx, x + tx, y - ty) then
                return true, x + tx, y - ty, i, true
            end
        end
    end
    return false, x, y, 0, true
end

-- return struct: isrot, x, y, offset, movereset
function rotsys.nrs(blk, mtrx, x, y, _, r, _, cblk)
    if states.bMove(blk[r], mtrx, x, y) then
        return true, x, y, 1, false
    end
    return false, x, y, 0, false
end

return rotsys
