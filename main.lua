local lg, lk, lm, lw = love.graphics, love.keyboard, love.mouse, love.window
local tick = require("libs.tick")
local settings = require("lua.default.settings")
local fonts = require("lua.default.fonts")
local dbg = require("lua.dbg")
local game = require("lua.default.game")
local loop = require("lua.game.scene.loop")
local scenes = require("lua.game.scene.scenes")
local defvals = require("lua.default.defvals")

gamever = "v0.1dev"
local gametitle = "stak-plus " .. (string.sub(gamever, 1, 1) == "v" and string.sub(gamever, 2, -1) or gamever)

local ply = defvals.newply(
	settings.usehold,
	settings.useflip,
	settings.useirs,
	settings.useihs,
	settings.forcesonic,
	settings.yrec,
	settings.invis,
	settings.fadeduration,
	settings.fadespeed,
	true
)

--debug vars
local resetcount = 0
local mousetmr = 0

function love.load()
	if arg[2] == "debug" then
		settings.isDebug = true
	end

	lw.setTitle(gametitle)

	-- the culmination of your soul
	tick.rate = 1 / settings.framestep

	lg.setDefaultFilter("nearest", "nearest")

	love.window.setVSync(1)
	-- for y = 1, #ply.brd do
	--     for x = 1, #ply.brd[y] do
	--         if x < y then
	--             ply.brd[y][x] = "Z"
	--         end
	--     end
	-- end
end

---@param k love.KeyConstant
function love.keypressed(k)
	if k == "f4" then
		settings.isDebug = (not settings.isDebug) and true or false
	end
	if k == "f11" or lk.isDown("lalt", "ralt") and k == "return" then
		lw.setFullscreen((not lw.getFullscreen()) and true or false)
	end
	if k == "0" then
		settings.scale = lg.getHeight() / 720
	end

	if k == settings.keys.pause and not ply.isfail then
		if not game.isPaused then
			game.pcount = game.pcount + 1
			game.pdlytmr = 0
		else
			game.isPauseDelay = true
		end
		game.isPaused = (not game.isPaused) and true or false
	end

	if not game.isPaused and not game.isPauseDelay then
		ply:key(k)

		if ply.isfail then
			if k == "i" then
				game.showFailColors = (not game.showFailColors) and true or false
			end
		end
		if k == "escape" then
			if not game.isPaused and not ply.isfail then
				game.pcount = game.pcount + 1
				game.pdlytmr = 0
			end
			game.isPaused = (not ply.isfail) and true
			if ply.isfail then
				love.event.quit(0)
			end
			-- a replay system
			-- using tables as lists of frame events
			-- must be fixed at 60 frames
			-- so maybe aftery 1/60ths of a second, add the current action to the replay list?
			-- use another variable for the game settings
			-- rest (board state, next queue, ply state (except for stats, handle that by the game itself?)) put in the frame events table
			-- and you need a framestep limiter (?)
			-- or not
		end
		-- is this safe for the gc
		if k == settings.keys.restart then
			ply = defvals.newply(
				settings.usehold,
				settings.useflip,
				settings.useirs,
				settings.useihs,
				settings.forcesonic,
				settings.yrec,
				settings.invis,
				settings.fadeduration,
				settings.fadespeed,
				true
			)
			resetcount = resetcount + 1
			game.showFailColors = false
			game.pcount = 0
			game.ptimer = 0
		end
	else
		if k == "escape" then
			love.event.quit(0)
		end
	end
end

function love.keyreleased(k)
	ply:keyreleased(k)
end

function love.mousemoved(x, y)
	mousetmr = 0
	lm.setVisible(true)
end

function love.mousereleased(x, y, b, istouch) end

function love.focus(f)
	ply:focus(f)
end

function love.resize(w, h)
	local bwd, bhg = ply:getBoardSize()
	settings.scale, game.scale = h / 720, h / 720
	ply:setBrdPos((w / 2) - ((settings.blkW * bwd) / 2), (h / 2) - ((settings.blkH * bhg) / 2))
end

function love.update(dt)
	loop[game.scene](ply, dt)

	if not game.isPaused and not game.isPauseDelay and not ply.isfail then
		if mousetmr < 4 then
			mousetmr = mousetmr + dt
		else
			lm.setVisible(false)
		end
	else
		lm.setVisible(true)
		mousetmr = 0
	end
	if lk.isDown("=") then
		settings.scale = settings.scale + dt
	end
	if lk.isDown("-") then
		settings.scale = settings.scale - dt
	end
end

function love.draw()
	scenes[game.scene](ply)

	if settings.isDebug then
		dbg.stsinfo(ply, resetcount)
	end
	lg.setColor(1, 1, 1, 0.25)
	lg.print(gamever, fonts.othr, 10, lg.getHeight() - 25)
end
