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
they exist. A tour from 0.4 numbers its questions; use those numbers when you show them. If the profile is missing, create it from
`${CLAUDE_PLUGIN_ROOT}/skills/lgtm-init/profile-template.md` and say so. If there is no
review plan for this branch, skip the ratings and go straight to the retro.

## 0 · A review pasted from the page

The tour page's "Copy for chat" gives lines like `Looks right: 1, 2` and
`Needs a change: 3 (should keep the id)`, numbered as the review questions. If the
arguments or the conversation hold such a review, use it: questions marked "Needs a change"
are change requests for this change (list them at the end and offer to make them), and
"Not sure" ones get one plain sentence from the tour each. These are verdicts on the code,
not ratings of the questions, so still do step 1, but say which questions the user already
looked at.

## 1 · One tap per point

Unless the arguments say `retro`, rate each kept review point (RP-nn) of the confirmed
review plan with AskUserQuestion, four points per call. For each: the point's plain
question title as the question, with its id in brackets, options Useful / Noise / Missing
something. The user can type a note through "Other". Mention flags from the tour next to
the point they belong to, in one plain sentence, so the user remembers what it said. Leave
out file, function and class names.

## 2 · How we got here

If the tour has a "How we got here" section, ask once in plain text whether the user
disagrees with any choice, or thinks something left out should have been checked. Show
the ids they can name (CH-nn choices, L-n left out by the review manager, items left out
of the tour) and an example reply: "disagree CH-03: should reuse the mail template; L2
should have been asked". "Nothing" is a fine answer.

- A disagreement with a choice is a change request for this change: list it at the end
  and offer to make it. Record it under `history:` as `<date> <change>: disagreed with
  <choice in plain words> - <note>`.
- A left-out item that should have been checked counts as "missing something" for its
  kind (see section 4).

## 3 · Retro (optional)

After the ratings ask once whether they want a short retro (skip asking if the arguments
say `retro`; go straight to it). The retro is three short questions, asked one at a time
in plain text, each answerable in a sentence or "nothing": what helped, what was noise,
what was missing.

## 4 · Update the profile

Change `~/.lgtm/profile.md` only, never general memory:

- Each rating → `feedback:` under useful / noise / missing-something, as
  `<date> <change>: <point> (<kind>, <level>) - <note>`, where `<change>` is a short slug of the `# Plan:` title in plan.md (the branch name alone is ambiguous when work happens on main).
- A point rated noise twice or more across reviews for the same kind of risk at the same
  level, or called noise in the retro → propose a `rules:` or `never-include:` line, or a
  lower starting level for that kind in `levels:`; apply it only if the user agrees.
  Ratings never remove a manager minimum (see the catalogue): a lower level or a
  `never-include:` line still gives way to a minimum when a change triggers it. Say so
  when the proposal touches security or data safety.
- Something missing → propose an `always-include:` entry or a `concerns:` question; apply
  it only if the user agrees.
- A plain instruction from the user ("stop giving me memory maps for scripts") → add it to
  `rules:` directly.
- Set `updated:` to today.

Finish with each change in one line, for example
"Dropped class diagrams for changes under 5 files", or "No profile changes: ratings
recorded."
