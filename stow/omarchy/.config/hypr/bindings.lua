hl.config({
  binds = {
    workspace_back_and_forth = true,
  },
})

-- SUPER + W is bound by Omarchy to its default close dispatcher.
hl.unbind("SUPER + W")
o.bind("SUPER + W", "Close window", "hypr-close-window")

-- Swap Omarchy's window and monitor cycling shortcuts.
hl.unbind("ALT + TAB")
hl.unbind("ALT + SHIFT + TAB")
hl.unbind("CTRL + ALT + TAB")
hl.unbind("CTRL + ALT + SHIFT + TAB")

o.bind("ALT + TAB", "Focus on next monitor", hl.dsp.focus({ monitor = "+1" }))
o.bind("ALT + SHIFT + TAB", "Focus on previous monitor", hl.dsp.focus({ monitor = "-1" }))
o.bind("CTRL + ALT + TAB", "Focus on next window", hl.dsp.window.cycle_next())
o.bind("CTRL + ALT + SHIFT + TAB", "Focus on previous window", hl.dsp.window.cycle_next({ next = false }))
o.bind("CTRL + ALT + TAB", "Reveal active window on top", hl.dsp.window.bring_to_top())
o.bind("CTRL + ALT + SHIFT + TAB", "Reveal active window on top", hl.dsp.window.bring_to_top())

-- Study layout: browser on the Teach index at full height on the left,
-- Obsidian top right, terminal bottom right, on the current workspace.
o.bind("SUPER + SHIFT + U", "Study layout", "study-layout")

-- Dictation that always lands in the Claude Code tmux session, not the
-- focused window.
o.bind("SUPER + D", "Dictate to Claude Code", "dictate-to-claude")
o.bind("SUPER + ALT + D", "Stop Claude Code speaking", "claude-tts stop")

-- Dictation keys from before Alt + Space and Right Alt became the defaults.
-- Remove these lines to give the keys back to applications.
if o.dictation_installed and o.dictation_installed() then
  o.bind("SUPER + CTRL + X", "Toggle dictation", "omarchy-dictation toggle")
  o.bind_hold("F9", "Start dictation (push-to-talk)", "omarchy-dictation start", "Stop dictation (push-to-talk)", "omarchy-dictation stop")
end
