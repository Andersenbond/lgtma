# ~/.lgtm/profile.md
# LGTM, Actually review profile. Written by /lgtm-actually:lgtm-init, updated by feedback.
# The review manager reads this before every plan. Edit it by hand any time.

reviewer: <embedded specialist | app developer | generalist | just wants it to work | standard (setup skipped)>
updated: <YYYY-MM-DD>

# Default depth per kind of part: skim | standard | specialist
depth:
  firmware: standard
  security: standard
  app-ui: standard
  backend: standard
  scripts: skim
  build-config: skim

# Questions every review should answer, e.g. "where is memory allocated, and why the heap?"
concerns: []

# Points to propose whenever they apply / never propose (unless a manager minimum forces it)
always-include: []
never-include: []

# Feedback per review point, newest last: "<date> <change>: <point> - <note>"
feedback:
  useful: []
  noise: []
  missing-something: []

# Standing rules from plain instructions, e.g. "no memory maps for scripts"
rules: []

# Manager minimums (shown here so they are visible; changing them is an open question)
manager-rules:
  - security at standard or above when a change adds a command channel
  - add power-loss review when a change or deviation touches persisted state

# Dated record of additions, removals and depth changes made at confirmation
history: []
