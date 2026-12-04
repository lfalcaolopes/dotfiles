hl.config({
  general = {
    gaps_in = 2,
    gaps_out = 4,
    resize_on_border = true,
    snap = {
      enabled = true,
    },
  },
  decoration = {
    rounding = 8,
  },
})

-- Opt another application in to Omarchy's standard transparency.
-- Find its class with: hyprctl clients
-- o.transparent_window("my-app")
-- o.transparent_window("my-app", "0.9 0.85") -- Custom active/inactive opacity.
