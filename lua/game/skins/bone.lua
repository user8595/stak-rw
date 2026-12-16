--TODO: Improve skin loading
-- per skin config file as settings.lua
-- {filter = "nearest" | linear}
-- scan for folder names, check if settings.blkTheme is using the available values in folder, apply skin images from there

-- i just realized
-- that this is a security vulnearbility if i dont hard code the loading asap

--TODO: Change to universal template
-- change to 2 variants, one for per block skin and single image skin
local bone = {
    -- anything to make it easy to understand :oyes:
    [1] = love.graphics.newImage("assets/blocks/bone/bone.png"),
    [2] = love.graphics.newImage("assets/blocks/bone/bone.png"),
    [3] = love.graphics.newImage("assets/blocks/bone/bone.png"),
    [4] = love.graphics.newImage("assets/blocks/bone/bone.png"),
    [5] = love.graphics.newImage("assets/blocks/bone/bone.png"),
    [6] = love.graphics.newImage("assets/blocks/bone/bone.png"),
    [7] = love.graphics.newImage("assets/blocks/bone/bone.png"),
    [8] = love.graphics.newImage("assets/blocks/bone/bone.png"), -- garbage blocks
    [9] = love.graphics.newImage("assets/blocks/bone/bone.png"), -- bone blocks
    ghost = love.graphics.newImage("assets/blocks/bone/bone.png"),
    danger = love.graphics.newImage("assets/blocks/bone/danger.png"),
}

for _, v in pairs(bone) do
    v:setFilter("nearest", "nearest")
end

return bone
