local fonts    = require "lua.default.fonts"
local gCol     = require "lua.gCol"
local lerp     = require "lua.lerp"
--TODO: Use tables for scenes, not functions (?)
local scenes   = {}
local lg       = love.graphics
local fail     = fonts.beeg
local game     = require "lua.default.game"
local settings = require "lua.default.settings"
local c        = gCol[settings.colorscheme]
fail:setLineHeight(0.8)

function scenes.game(...)
    local arg = { ... }
    local ply = arg[1]

    --TODO: Improve background graphics
    lg.setColor(c.bg)
    lg.rectangle("fill", 0, 0, lg.getWidth(), lg.getHeight())

    lg.setColor(1, 1, 1, 1)
    ply:drawBrd(settings.blkW, settings.blkH)

    if ply.isfail then
        lg.push()
        lg.translate(0, (lg.getHeight() / 2) - fail:getHeight())
        lg.setColor(c.red[1] - .4, c.red[2] - .4, c.red[3] - .4, 1)
        lg.printf("GAME\nOVER", fail, 3, 3, lg.getWidth(), "center")
        lg.setColor(gCol[settings.colorscheme].red)
        lg.printf("GAME\nOVER", fail, 0, 0, lg.getWidth(), "center")
        lg.setColor(1, 1, 1, 0.5)
        lg.printf(
            { c.red, "<" .. settings.keys.restart .. ">", c.gray, " restart game\n", c.orange, "<I>", c.gray,
                " show colors" }, fonts.othr, 2,
            ((fail:getHeight() * 2) - (fonts.othr:getHeight() / 2)) + 2, lg.getWidth(), "center")
        lg.setColor(1, 1, 1, 1)
        lg.printf(
            { c.red, "<" .. settings.keys.restart .. ">", c.white, " restart game\n", c.orange, "<I>", c.white,
                " show colors" }, fonts.othr, 0,
            (fail:getHeight() * 2) - (fonts.othr:getHeight() / 2), lg.getWidth(), "center")
        lg.pop()
    end

    lg.setColor(0, 0, 0, 0.25 * ((not game.isPauseDelay) and game.palp or 1 - game.pdlytmr / 1))
    lg.rectangle("fill", 0, 0, lg.getWidth(), lg.getHeight())
    lg.push()
    lg.translate(0, (-fonts.main:getHeight() / 2) + lg.getHeight() / 2)
    lg.setColor(.5, .5, .5, .45 * (game.palp / 1))
    lg.printf("PAUSED", fonts.main, 3, 3, lg.getWidth(), "center")
    lg.setColor(1, 1, 1, 1 * (game.palp / 1))
    lg.printf("PAUSED", fonts.main, 0, 0, lg.getWidth(), "center")
    lg.printf(
        { c.yellow, "<" ..
        string.upper(string.sub(settings.keys.pause, 1, 1)) .. string.sub(settings.keys.pause, 2, -1) .. ">", c.white,
            " to continue" }, fonts.othr, 0, 40,
        lg.getWidth(), "center")
    lg.printf({ c.orange, "[#" .. game.pcount .. "] ", { 1, 1, 1, .5 }, string.format("%.2fs", game.ptimer) }, fonts
        .othr, 0, 60, lg.getWidth(), "center")
    -- might change consider a better results design soon
    lg.pop()

    lg.push()
    local wd, hg, wdouter, hgouter = 250, 20, 8, 8
    lg.translate(lg.getWidth() / 2, (lg.getHeight()) / 2)
    -- alpha: (0.75 * ((game.isPauseDelay) and game.pdlytmr or 1 / 1)) * game.pdlyalp, backup
    lg.scale(game.scale, game.scale)
    lg.translate(-wd / 2, -hg / 2)
    lg.setLineWidth(1)
    lg.setColor(c.bg[1], c.bg[2], c.bg[3], game.pdlyalp)
    lg.rectangle("fill", 0 - (wdouter / 2), 0 - (hgouter / 2), wd + wdouter, hg + hgouter)
    lg.setColor(c.gray[1], c.gray[2], c.gray[3], game.pdlyalp)
    lg.setLineWidth(1.65)
    lg.rectangle("line", 0 - (wdouter / 2), 0 - (hgouter / 2), wd + wdouter, hg + hgouter)
    lg.setLineWidth(1)
    lg.setColor(1, 1, 1,
        lerp.linear((not game.isPauseDelay) and 0 or 0.25, (not game.isPauseDelay) and game.pdlyalp or 1,
            (not game.isPauseDelay) and 1 or game.pdlytmr / 1))
    lg.rectangle("fill", 0, 0, lerp.easeOutQuad(0, wd, ((not game.isPauseDelay) and 1 or game.pdlytmr / 1)), hg)
    lg.pop()
end

return scenes
