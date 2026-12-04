dofile((os.getenv("OMARCHY_PATH") or "/usr/share/omarchy") .. "/default/hypr/bootstrap.lua")

require("default.hypr.omarchy")

require("hypr.monitors")
require("hypr.input")
require("hypr.bindings")
require("hypr.looknfeel")
require("hypr.autostart")
require("hypr.host")
local ws = require("hypr.workspaces").id

require("default.hypr.toggles")

o.window("^(zen)$",             { workspace = ws(1) .. " silent" })
o.window("^(code)$",             { workspace = ws(2) .. " silent" })
o.window("^([dD][bB]eaver)$",    { workspace = ws(3) .. " silent" })
o.window("^([Pp]ostman)$",       { workspace = ws(4) .. " silent" })
o.window("^([sS]team)$",         { workspace = ws(4) .. " silent" })
o.window("^steam_app_[0-9]+$",   { workspace = ws(5) .. " silent" })
o.window("^(cs2)$",             { workspace = ws(5) .. " silent" })
o.window("^chromium-web\\.whatsapp\\.com__", { workspace = ws(6) .. " silent" })

o.window("^([sS]team)$",   { tile = true })
o.window("^([Pp]ostman)$", { tile = true })
pcall(require, "/home/lfalcao/.config/hypr/openwhispr-binds.lua")
