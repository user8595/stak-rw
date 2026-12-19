function love.conf(t)
    -- new/neo to plus
    t.identity = "stak-plus"
    t.version = "11.5"
    t.console = (arg[2] == "debug" and not arg[#arg] == "no-console")
    t.window.icon = "/assets/icon.png"
    t.window.title = "stak-plus"
    t.window.width = 1280
    t.window.height = 720
    t.window.minwidth = 640
    t.window.minheight = 480
    t.window.resizable = true
end
