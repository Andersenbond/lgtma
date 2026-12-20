---
name: review-feedback
description: Give feedback on an LGTM, Actually review. One-tap rating per review point, an optional short retro, and an update to the review profile.
allowed-tools: Bash(bash *scripts/paths.sh*)
disable-model-invocation: true
argument-hint: "[retro]"
---

# Review feedback

Current state:
!`bash "${CLAUDE_PLUGIN_ROOT}/skills/lgtm/scripts/paths.sh"`

Arguments: $ARGUMENTS

Read the profile and, from the working folder above, `review-plan.md` and `tour.md` if
they exist. If the profile is missing, create it from
`${CLAUDE_PLUGIN_ROOT}/skills/lgtm-init/profile-template.md` and say so. If there is no
review plan for this branch, skip the ratings and go straight to the retro.

## 1 · One tap per point

Unless the arguments say `retro`, rate each kept review point (RP-nn) of the confirmed
review plan with AskUserQuestion, four points per call. For each: the point's plain
question title as the question, with its id in brackets, options Useful / Noise / Missing
something. The user can type a note through "Other". Mention flags from the tour next to
the point they belong to, in one plain sentence, so the user remembers what it said. Leave
out file, function and class names.

## 2 · Retro (optional)

After the ratings ask once whether they want a short retro (skip asking if the arguments
say `retro`; go straight to it). The retro is three short questions, asked one at a time
in plain text, each answerable in a sentence or "nothing": what helped, what was noise,
what was missing.

## 3 · Update the profile

Change `~/.lgtm/profile.md` only, never general memory:

- Each rating → `feedback:` under useful / noise / missing-something, as
  `<date> <change>: <point> (<kind>, <level>) - <note>`, where `<change>` is a short slug of the `# Plan:` title in plan.md (the branch name alone is ambiguous when work happens on main).
- A point rated noise twice or more across reviews for the same kind of risk at the same
  level, or called noise in the retro → propose a `rules:` or `never-include:` line, or a
  lower starting level for that kind in `levels:`; apply it only if the user agrees.
- Something missing → propose an `always-include:` entry or a `concerns:` question; apply
  it only if the user agrees.
- A plain instruction from the user ("stop giving me memory maps for scripts") → add it to
  `rules:` directly.
- Set `updated:` to today.

Finish with each change in one line, for example
"Dropped class diagrams for changes under 5 files", or "No profile changes: ratings
recorded."
