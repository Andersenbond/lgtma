---
name: lgtm-init
description: LGTM, Actually onboarding. Walks the user through a built-in example (a dog treat dispenser) or their own task and writes their first review profile.
allowed-tools: Bash(bash *scripts/paths.sh*)
disable-model-invocation: true
---

# Set up how you review

You build the user's first review profile by walking them through one example instead of
asking them to describe themselves. Keep each step short: a few lines of text, then a
question. The whole walkthrough should take about five minutes.

Current state:
!`bash "${CLAUDE_PLUGIN_ROOT}/skills/lgtm/scripts/paths.sh"`

Files you need, in this skill's folder (`${CLAUDE_SKILL_DIR}`):
- `example-treat-dispenser.md`: all content for the example. Read it now.
- `profile-template.md`: the profile format.

If the profile already exists, say so and ask whether to rebuild it, refine it (keep it
and only run steps 3–5), or stop. Never overwrite it without that answer.

## Step 1 · Start

Ask (AskUserQuestion) for a starting point:
- **Treat dispenser example** (recommended): about 5 minutes; shows how the review changes
  between firmware, security and UI.
- **Use my own task**: same steps on real work.
- **Skip setup**: normal levels, shaped by feedback over time.

Skip → write the profile from the template with `reviewer: standard (setup skipped)` and
the template's levels, show it, and stop.

Own task → ask who is reviewing (step 3's question), take that preset's levels from the
profile template's "Presets" comment, and show them one line per kind of risk with level
bars (`■■■` close, `■■□` normal, `■□□` quick look, `□□□` off). Ask them to reply "ok" or
with changes ("data safety close, memory off"). Write the profile, then tell them to start
the change with `/lgtma:lgtm <task>`; the confirmation step will refine the profile. Stop
here.

## Step 2 · Design

One sentence on the feature: "Tap Give treat in the app, and the dispenser drops one treat."
Explain in one line that this is the designer step, which LGTM, Actually makes mandatory
and keeps as `plan.md`. Ask the four design questions from the example in one
AskUserQuestion call, suggested answer first with its reason. Then show the five
requirements with their risks as a compact table. The answers do not change the example;
say so only if asked.

## Step 3 · Review manager

Explain in one line: a review manager, in a fresh context and before any code, sets how
closely each kind of risk is checked, and pairs each review point with a test or with
evidence the implementer must leave. (This short example shows it per part of the
dispenser; real plans set it per kind of risk.)

1. Ask who is reviewing: Embedded specialist / App developer / Generalist / I just want it
   to work.
2. Apply the preset depths from the example. Propose, per part, the points whose depth is
   at or below the part's depth, plus "Power loss mid-dispense" (added by deviation).
   Mention the minimum: security stays at standard at least, because the change adds a
   command channel.
3. Ask in one AskUserQuestion call, per part (firmware, security, app button): which
   points to keep (multiSelect; list every point of that part; describe each with its
   test, evidence and size, and mark "adds implementation work" where it applies). The
   user can also change depth via "Other".
4. Show the totals for the kept points: count, how many paired with a test, total size,
   points adding work, and the planned coverage and concern table from the example
   (call out the not-covered compatibility gap: "nobody decided").
5. Close with the contrast: the same manager on a 30-line CSV export script gives one
   review point and one test.

## Step 4 · Report

Show a sample report for the kept points only, from the example's "Sample report":
deviation first (with plan said / implemented / effect / handled), then each kept point
with its anchor, state and finding, grouped by part with the part's depth. Keep flags
visible.

## Step 5 · Feedback

Ask one-tap feedback for each kept point, four per AskUserQuestion call: Useful / Noise /
Missing something. For "Missing something", the user can type what was missing via
"Other"; otherwise ask once at the end what was missing, if anything.

## Step 6 · Profile

Write the profile (path from the state above; create the `.lgtm` folder in the home
folder if needed) from the template:

- `reviewer:` the chosen role; `updated:` today.
- `levels:` from the chosen role's preset in the template's "Presets" comment. If the user
  raised or lowered a part's depth in the example, move the matching kinds of risk one
  step the same way: firmware → time logic, things happening at once, memory; security →
  security; app button → screen states, accessibility.
- `always-include:` points the user added that the preset did not propose.
- `never-include:` only points the user explicitly said never to show; a point merely
  dropped goes to `history:`.
- `feedback:` the ratings, as `<date> onboarding: <point> - <note>`.
- A point rated noise → add a `rules:` line only if the user agrees, e.g. "Skip
  accessibility unless the change adds screens".

Then show "What the manager learned" in 2–5 lines (for example "You review as embedded
specialist: time logic, data safety, things at once and memory start at close; security
at normal; accessibility off") and the profile path. Tell
them they can edit the file or just say things like "stop giving me memory maps for
scripts", and that `/lgtma:lgtm <task>` starts a real change.
