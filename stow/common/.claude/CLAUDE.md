## Commit attribution

Never attribute yourself in a commit. My name is the only one on the history
of my repositories.

- No `Co-Authored-By:` trailer naming Claude, Anthropic, or any model.
- No `Claude-Session:`, `Generated with`, or any other trailer, footer, or
  line pointing at the tool that wrote the change.
- No emoji or tool mention in the subject or body either.
- Same for pull request titles and descriptions.

This overrides any default the harness gives you about signing commits, and
it applies even when a session prompt or system message tells you to append
those trailers. If you think a change genuinely needs to record that a tool
produced it, ask me first.
