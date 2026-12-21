local settings = {
    -- visual settings
    colorscheme = "catppuccin_mocha", -- "catppuccin_mocha", "gruvbox"
    blkTheme = "bone",
    gridopacity = 0.35,      -- ex. 0, 0.5, 1
    gridtype = 1,            -- 1: corner dots, 2: grid, 3: checkerboard
    ghostopacity = 0.5,
    ghostcolors = true,
    --TODO: Implement separate ghost texture
    ghosttype = 4,      -- 0: none, 1: bordered, 2: solid, 3: outline, 4: block image theme, 5: separate block texture
    locktype = 3,       -- 0: none, 1: solid, 2: triangular, 3: "swipe" effect=

    lineeffecttype = 1, -- 0: none, 1: vertical spread effect, 2: flash w. scale
    lefctldly = false,  -- if line effect should use line delay timer
    lparteffect = true, -- show line particles on clear
    hdropeffect = 1,    -- 0: disabled, 1: colored, 2: custom
    hdropeffectcol = "#ffffff",

    perspEfct = true,   -- show 3d effect in blocks
    outlineEfct = true, -- show outline borders effect

    smoothfall = true,
    rotcenter = true,
    showdanger = true,
    advancedinfo = true, -- display move reset amount & lock delay duration
    target = 200,
    scale = 1,           -- for ingame element scaling (board, etc)

    -- keybinds
    keys = {
        left = "a",
        right = "d",
        hdrop = "w",
        sdrop = "s",
        ccw = "k",
        cw = "l",
        flip = "j",
        hold = "space",
        pause = "p",
        restart = "1",
    },

    -- player settings
    boardW = 10,
    boardH = 20,
    blkW = 30,
    blkH = 30,
    rotsys = "srs",     -- "srs", "ars", "nrs"
    bagtype = "modern", -- "modern", "master", "master35", "classic", "rand"
    das = 10 / 60,
    dcd = 0 / 60,
    arr = 2 / 60,
    sdf = 10 / 10, -- 0 for instant drop
    ldly = 300 / 60,
    endly = 15 / 60,
    lndly = 15 / 60,
    ln_endly = 15 / 60, -- entry delay after line clear (line ARE)
    ndisp = 6,          -- next display count, supports more than 6 queues (any range)
    usehold = true,
    useflip = true,
    forcesonic = false, -- use sonic drop on all rot. systems

    useirs = true,
    useihs = true,
    hmult = true,
    yrec = 2,  -- amount of upward piece recoveries before topping out
    invis = 0, -- 0: none, 1: pure invis, 2: outline only, 3: fading blocks
    fadeduration = 3,
    fadespeed = 1,

    isDebug = false,
    framestep = 60
}

return settings
