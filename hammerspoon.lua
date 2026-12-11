-- ~/.hammerspoon/init.lua
--
-- dofile(os.getenv("HOME") .. "/synced/Projects/dotfiles/hammerspoon.lua")

local hyper = { "cmd", "alt", "ctrl", "shift" }

hs.hotkey.bind(hyper, "R", hs.reload)

local apps = {
    c = "Claude",
    d = "Discord",
    g = "Google Chrome",
    s = "Slack",
    k = "kitty",
    f = "Finder",
    z = "zoom.us",
    m = "Google Meet",
    p = "Spotify",
}

for key, app in pairs(apps) do
    hs.hotkey.bind(hyper, key, function()
        hs.application.launchOrFocus(app)
    end)
end
