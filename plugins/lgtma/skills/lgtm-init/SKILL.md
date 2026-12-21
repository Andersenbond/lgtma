---
name: lgtm-init
description: LGTM, Actually onboarding. Walks the user through a built-in example (a dog treat dispenser) or their own task and writes their first review profile.
allowed-tools: Bash(bash *scripts/paths.sh*)
disable-model-invocation: true
---

# Set up how you review

You build the user's first review profile by walking them through one example instead of
asking them to describe themselves. Keep each step short: a few lines of text, then a
question. Show everything in chat the way the lgtm skill's `planning.md` (Confirmation,
step 2) says: markdown with bold labels and short bullets, never tables, code blocks or
bars, so it reads well in the terminal and the desktop app.

Current state:
!`bash "${CLAUDE_PLUGIN_ROOT}/skills/lgtm/scripts/paths.sh"`

Files you need, in this skill's folder (`${CLAUDE_SKILL_DIR}`):
- `example-treat-dispenser.md`: all content for the example. Read it now.
- `profile-template.md`: the profile format.

If the profile already exists, say so and ask whether to rebuild it, refine it (keep it
and only run steps 3–5), or stop. Never overwrite it without that answer.

## Step 1 · Start

Ask (AskUserQuestion) for a starting point:
- **Treat dispenser example** (recommended): shows how the review changes with who is
  reviewing, across firmware, security and the app's screen.
- **Use my own task**: same steps on real work.
- **Skip setup**: normal levels, shaped by feedback over time.

Skip → write the profile from the template with `reviewer: standard (setup skipped)` and
the template's levels, show it, and stop.

Own task → ask who is reviewing (step 3's question), take that preset's levels from the
profile template's "Presets" comment, and show them as one bullet per kind of risk
(`- **Data safety** · close`). Ask them to reply "ok" or
with changes ("data safety close, memory off"). Write the profile, then tell them to start
the change with `/lgtma:lgtm <task>`; the confirmation step will refine the profile. Stop
here.

## Step 2 · Design

One sentence on the feature: "Tap Give treat in the app, and the dispenser drops one treat."
Explain in one line that this is the designer step, which LGTM, Actually makes mandatory
and keeps as `plan.md`. Ask the four design questions from the example in one
AskUserQuestion call, suggested answer first with its reason. Then show the five
requirements with their risks from the example, as bullets. The answers do not change the example;
say so only if asked.

## Step 3 · Review manager

Explain in one line: a review manager, in a fresh context and before any code, sets how
closely each kind of risk is checked, and pairs each question with a test or with evidence
the implementer must leave.

1. Ask who is reviewing (AskUserQuestion, one choice): Embedded specialist / App developer /
   Generalist / I just want it to work.
2. Take that reviewer's levels from the example's "Reviewer presets" and the questions it
   gets from "Questions each preset gets". Show them the way a real confirmation looks
   (the lgtm skill's `planning.md`, Confirmation, step 2), shortened: the title line, the
   summary line, each kind with its level and its questions as bullets (marking "adds
   work" where it applies), the kinds not asked separately, the gap, and the reply line.
   Mention the two minimums in one line each.
3. Read the reply with the same reply words as a real confirmation: `ok`,
   `<kind> off|quick|normal|close`, `drop <n>`, `keep <n>`. A changed level adds or
   removes the example's questions for that kind by the rule in the example. Lowering a
   minimum gets the one-line reason and a second yes, as in a real run. Show the changed
   list once, then go on.
4. Close with the contrast: the same manager on a 30-line CSV export script gives one
   question and one test.

## Step 4 · Report

Show a sample report for the kept questions only, from the example's "Sample report":
the deviation first (plan said / implemented / effect / handled), then each kept question
as a bullet with its location, state and finding, grouped by kind with its level. Keep
flags visible. Same markdown style: bold labels, one level of bullets.

## Step 5 · Feedback

Ask in plain text, once, for a rating per kept question: useful, noise or missing
something. Give an example reply: `1 useful, 5 noise, 3 missing: what boot does to the
motor`. Unrated questions count as no opinion.

## Step 6 · Profile

Write the profile (path from the state above; create the `.lgtm` folder in the home
folder if needed) from the template:

- `reviewer:` the chosen role; `updated:` today.
- `levels:` the chosen role's preset from the template's "Presets" comment, with every
  level the user changed in step 3 applied to its kind.
- `always-include:` questions the user kept that the preset did not propose.
- `never-include:` only questions the user explicitly said never to show; a question
  merely dropped goes to `history:`.
- `feedback:` the ratings, as `<date> onboarding: <question> (<kind>, <level>) - <note>`.
- A question rated noise → add a `rules:` line only if the user agrees, for example "Skip
  accessibility unless the change adds screens".

Then show "What the manager learned" in 2–5 lines (for example "You review as embedded
specialist: time logic, data safety, things at once and memory start at close; security
at normal; accessibility off") and the profile path. Tell them they can edit the file or
just say things like "stop giving me memory maps for scripts", and that
`/lgtma:lgtm <task>` starts a real change.
