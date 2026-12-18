local flash = {}
---creates new color flash object
---@param cols table -- colors to cycle in flash, structure: {{1, 0, 1}, {1, 0, 0}, ..}
---@param spd integer -- cycle speed
---@param t integer -- timer limit before increment
function flash.newcol(cols, spd, t)
    return {
        cols = cols,
        idx = 1,
        timer = 0,
        spd = spd,
        t = t,
    }
end

---updates color flash object
---@param dt integer
function flash.updateFlash(col, dt)
    if col.timer < col.t then
        col.timer = col.timer + dt * col.spd
    else
        if col.idx + 1 <= #col.cols then
            col.idx = col.idx + 1
        else
            col.idx = 1
        end
        col.timer = col.timer - col.t
    end
end

---sets color from color flash object
function flash.setColor(col)
    return col.cols[col.idx]
end

return flash
