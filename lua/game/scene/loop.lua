-- relative to current scene
--TODO: Migrate to tables/OOP for scene handling
-- waah
local loop     = {}
local lk, lm   = love.keyboard, love.mouse
local settings = require "lua.default.settings"
local game     = require "lua.default.game"
local tools    = require "lua.tools"
function loop.game(...)
    local arg = { ... }
    local ply, dt = arg[1], arg[#arg]
    if not game.isPaused then
        if not ply.isCountdown and not game.isPauseDelay then
            if lk.isDown(settings.keys.left) and not lk.isDown(settings.keys.right) then
                ply:shiftBlk(-1, lk.isDown(settings.keys.sdrop), dt)
            end
            if lk.isDown(settings.keys.right) and not lk.isDown(settings.keys.left) then
                ply:shiftBlk(1, lk.isDown(settings.keys.sdrop), dt)
            end
            if lk.isDown(settings.keys.sdrop) then
                ply:drop(dt)
            end
            ply:update(dt)
            game.gfade, game.ginv = tools.invPulse(game.gfade, game.ginv, 1, 0.65, dt)
        end
        if game.palp > 0 then
            game.palp = game.palp - dt * 16
        end
        if game.isPauseDelay then
            if game.pdlyalp < 1 - dt then
                game.pdlyalp = game.pdlyalp + dt * 16
            end
            if game.pdlytmr < 1 - dt then
                game.pdlytmr = game.pdlytmr + dt
            else
                game.pdlytmr = 0
                game.isPauseDelay = false
            end
        else
            if game.pdlyalp > 0 then
                game.pdlyalp = game.pdlyalp - dt * 11
            end
        end
    else
        if game.pdlyalp > 0 then
            game.pdlyalp = game.pdlyalp - dt * 11
        end
        if game.palp < 1 then
            game.palp = game.palp + dt * 16
        end
        game.ptimer = game.ptimer + dt
    end
end

return loop
