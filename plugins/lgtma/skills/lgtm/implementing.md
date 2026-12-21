# Implementing

Start only when `review-plan.md` says `Status: confirmed`. Create `decisions.md` in the
working folder from [templates/decisions.md](templates/decisions.md) before the first code
change.

The log is how the reviewer learns *why*. Only you know it, and only while you write the
code, so write each entry at that moment. An entry written at the end of the session reads
as reasoning invented afterwards.

## The code stays yours

This workflow changes what you record, not how you code. It adds no coding rules of its
own, so it never replaces the ones already in place.

- How the code is written is decided by whatever already governs it: the user's
  `CLAUDE.md`, their other skills and plugins (a test-first skill, a minimalism or cleanup
  skill, an architecture or plan-then-execute skill), and the codebase itself. Keep
  following them exactly as you would without this workflow, including the order of work
  they set and any review or cleanup pass they run. If one of them changes the code after
  you logged a step, update that step's log entry.
- Follow the codebase's existing structure, naming, test layout and comment style.
- Never put REQ, RP or DEV ids, or any mention of this workflow, in code, comments, test
  names, docstrings or commit messages. They point into `.lgtm/`, which git ignores, so for
  anyone else they are references to nothing. Describe the behaviour instead: `# a
  cancelled run never writes the index`, not `# REQ-02`.
- Do not add code only to make evidence easier to show. Add a test hook only where the
  code's own patterns already allow one (an injectable clock, a fake backend). If evidence
  would need something extra, record it in the log as a manual check instead.
- The link from a REQ or RP to its test lives in `decisions.md` (file and test name), not
  in the code.

## Work in log-sized steps

Do not write all the code first and the log after. Work in steps of one REQ (or a few
small REQs that share the same code), in this rhythm:

1. Do the step's work the way you normally would: code and tests in whatever order your
   usual practice or the user's other skills set (tests first is fine).
2. **Immediately** append to `decisions.md` with Edit: the REQ sections, the choices you
   made, the evidence for any review point that code is about, and any deviation that
   happened. One Edit can carry all of them. Do this before
   starting the next step, even when one file serves several REQs.

If you notice you have written code for several steps without logging, stop and log what
you did now, with a note "logged late" on those entries; do not hide it. Never write the
whole log in one write at the end.

## REQ entry

Append one section per REQ:

```markdown
### REQ-nn <one-line behaviour>
- Entry: <file>::<symbol>
- Path: <file>::<symbol> -> <file>::<symbol> -> ...
- Approach: <one or two sentences: the strategy, not what each line does>
- Choices: <CH ids, or none>
- Unsure or simplified: <item, revisit when <trigger>; or none>
- New: <symbols, each with the REQ it serves> | Reused: <symbols>
- Tests: <file>::<test name>, ... (or "none", with the reason)
- Reproduced (bug fixes only): before: <failing test or command and its wrong output> · after: <the same, now passing>
```

For a bug fix, reproduce the bug before you change the code: a failing test, or a command
that shows the wrong result. Record it, then run the same reproduction after the fix. A
fix whose bug was never reproduced says so ("not reproduced: <why>").

- Anchors are `path/from/repo/root::Symbol` (for example
  `src/mission/MissionModel.cpp::MissionModel::removeWaypoint`, or
  `qml/WaypointPanel.qml::deleteButton`). No line numbers: they move.
- Path lists the steps in execution order, the order a user action actually runs, at most
  7 steps.
- Every new class, widget, delegate, model or helper appears under New, with the REQ it
  serves; if it resembles an existing one, say why it is not reused.

## Choices

The reviewer sees how the change got its shape from these entries. Record a choice when a
reviewer would otherwise ask "why this way?": where the code lives, new versus reused, the
shape of data or a file format, which library, how errors, retries or threads are handled,
anything left out. Not naming or formatting. The strategy you would have rejected for a
whole REQ is a choice too.

```markdown
### CH-nn <what was decided, in plain words>
- For: <REQ-nn / RP-nn>
- Chose: <what>, at <file>::<symbol>
- Weighed: <alternative> — <why not>; <alternative> — <why not>. Or "none weighed".
- Why: <reason, one or two sentences>
```

- Write it when you make the choice, in the same Edit as the step's log.
- Only alternatives you actually weighed. "None weighed" is a fine answer; never invent
  options to fill the field.
- A reason that rests on something in the code ("the queue already has a stop marker")
  names it, so the tour writer can check it.

## Evidence per review point

For each review point `RP-nn` in `review-plan.md`, record the evidence it asks for under
its heading in the "Evidence" section, **when you write the code it is about**:

```markdown
### RP-nn <review point title>
- Anchors: <file>::<symbol>, ...
- Test: <file>::<test name>, or "ran: <command> → <what came out>", or "manual: <what was checked>"
- <the evidence the plan asked for: allocation map rows, state list, timeout values and
  why, request flow, key storage location, ...>
```

Prefer evidence from the real thing over "it compiles": a test, or a command you ran with
what it printed (`ran: nudge list --file t.json → shows the snoozed copy at 14:10`), or a
value read back from where it is stored. Use "manual" only for what neither can show.
Never write "ran:" for a command you did not run.

Evidence for a concern from `plan.md` goes under its RP the same way. If you cannot produce
the evidence (for example the point no longer applies), say so under the heading; never
leave a heading empty or delete it.

## Deviations

Whenever you depart from `plan.md` or `review-plan.md`, append to "Deviations" before you
continue. Leaving out anything planned is a deviation too: a test the review plan pairs
with a risk or review point, evidence a point asks for, or part of a requirement. Do not
record those only under "Unsure or simplified"; that field is for doubts about what you
did build.

Two cases are always deviations, with no judgement call:

- **Less than the acceptance line.** If what you built does less than a requirement's
  acceptance line in `plan.md` (shows 8 of 10 items, covers one of two cases, a fixed limit
  the plan did not mention), log a DEV, even if you also note it under "Unsure or
  simplified".
- **Planned evidence or test not produced.** A screenshot, manual run, measurement or test
  that a review point asks for and you did not produce is a DEV that **touches that review
  point**: name its RP id. Never write "Touches review points: none" for it.

```markdown
### DEV-nn <short title>
- Plan said: <what the plan said, with REQ or RP id>
- Did instead: <what you did, with anchor>
- Why: <reason>
- Effect: <what this changes for the user or the reviewer>
- Touches review points: <RP ids, "new risk", or none>
- Revisit when: <for a shortcut or simplification, what would make it wrong, for example "more than one process writes the file"; otherwise omit>
```

A deviation touches a review point when it changes code a review point covers, or adds a
risk no point covers (a new network path, new persisted state, a new thread, a new input).
Then stop coding and:

1. Run the `lgtma:review-manager` subagent again, giving it the working folder,
   the profile path and the DEV id. It updates `review-plan.md`.
2. Show the user what changed: the DEV entry in plain words (plan said, did instead,
   why), then the manager's list of differences (↑ ↓ + ~ −), with question numbers. Ask
   them to reply "ok", "undo" (follow the plan instead), or what to change, using the
   reply words of planning.md "Confirmation".
3. Record under the DEV entry: `Handled: <what the manager changed>`.
4. Then continue.

## Before you finish

Go through this list item by item; do not judge it as a whole:

1. For each RP in `review-plan.md`: each evidence item and test it asks for is in
   `decisions.md`. Anything missing has a DEV that names this RP (see Deviations).
2. For each REQ in `plan.md`: its acceptance line is met in full. Anything less has a DEV.
3. Every DEV that names an RP has a `Handled:` line, so the review manager saw it.
4. Every CH id a REQ names exists.

Then tell the user the change is ready for `/lgtma:tour`, and list in one line anything
from 1-2 that you logged as a deviation.
