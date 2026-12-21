# ~/.lgtm/profile.md
# LGTM, Actually review profile. Written by /lgtma:lgtm-init, updated by feedback.
# The review manager reads this before every plan. Edit it by hand any time.

reviewer: <embedded specialist | app developer | generalist | just wants it to work | standard (setup skipped)>
updated: <YYYY-MM-DD>

# Starting level per kind of risk: off | quick look | normal | close
# Each change can still raise a kind where it has a risk; manager minimums still apply.
levels:
  time-logic: normal
  data-safety: normal
  at-once: normal
  security: normal
  error-handling: normal
  screen-states: normal
  accessibility: quick look
  memory: quick look
  reuse: quick look

# Planned for 0.4, not read yet. Usual run: plain | guided | thorough
flavour: guided

# Planned for 0.4, not read yet. Usual report analyses: second-opinion, test-strength, untested-changes,
# where-it-struggled, drift, guesses, unverified-claims, reach
analyses: [second-opinion, drift, unverified-claims]

# Questions every review should answer, e.g. "where is memory allocated, and why the heap?"
# Each becomes a "Your concern" row in the review plan.
concerns: []

# Points to propose whenever they apply / never propose (unless a manager minimum forces it)
always-include: []
never-include: []

# Feedback per review point, newest last: "<date> <change>: <point> (<kind>, <level>) - <note>"
feedback:
  useful: []
  noise: []
  missing-something: []

# Standing rules from plain instructions, e.g. "no memory maps for scripts"
rules: []

# Manager minimums: the floor that levels, never-include and feedback cannot lower.
# Shown here so they are visible; the full list is in the lgtm skill's review-catalogue.md.
manager-rules:
  - security at normal or above when a change accepts outside input or adds a command channel
  - data safety at quick look or above when a change alters what is saved; at normal, with a power-loss question, when that is on a device
  - requirement coverage at quick look for every change
  - reuse at quick look when the plan builds something new

# Dated record of additions, removals and level changes made at confirmation
history: []

# Presets used by /lgtma:lgtm-init (levels in the order above):
#   embedded specialist:   close, close, close, normal, normal, quick look, off, close, quick look
#   app developer:         normal, normal, normal, normal, normal, close, normal, quick look, normal
#   generalist:            normal, normal, normal, normal, normal, normal, quick look, quick look, quick look
#   just wants it to work: quick look, normal, quick look, normal, quick look, quick look, off, off, off
