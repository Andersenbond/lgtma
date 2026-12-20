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
2. **Immediately** append to `decisions.md` with Edit: the REQ sections, the evidence for
   any review point that code is about, and any deviation that happened. Do this before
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
- Rejected: <alternative> because <reason>
- Unsure or simplified: <item, or none>
- New: <symbols, each with the REQ it serves> | Reused: <symbols>
- Tests: <file>::<test name>, ... (or "none", with the reason)
```

- Anchors are `path/from/repo/root::Symbol` (for example
  `src/mission/MissionModel.cpp::MissionModel::removeWaypoint`, or
  `qml/WaypointPanel.qml::deleteButton`). No line numbers: they move.
- Path lists the steps in execution order, the order a user action actually runs, at most
  7 steps.
- Every new class, widget, delegate, model or helper appears under New, with the REQ it
  serves; if it resembles an existing one, say why it is not reused.

## Evidence per review point

For each review point `RP-nn` in `review-plan.md`, record the evidence it asks for under
its heading in the "Evidence" section, **when you write the code it is about**:

```markdown
### RP-nn <review point title>
- Anchors: <file>::<symbol>, ...
- Test: <file>::<test name>, or "manual: <what was checked>"
- <the evidence the plan asked for: allocation map rows, state list, timeout values and
  why, request flow, key storage location, ...>
```

Evidence for a concern from `plan.md` goes under its RP the same way. If you cannot produce
the evidence (for example the point no longer applies), say so under the heading; never
leave a heading empty or delete it.

## Deviations

Whenever you depart from `plan.md` or `review-plan.md`, append to "Deviations" before you
continue. Leaving out anything planned is a deviation too: a test the review plan pairs
with a risk or review point, evidence a point asks for, or part of a requirement. Do not
record those only under "Unsure or simplified"; that field is for doubts about what you
did build.

```markdown
### DEV-nn <short title>
- Plan said: <what the plan said, with REQ or RP id>
- Did instead: <what you did, with anchor>
- Why: <reason>
- Effect: <what this changes for the user or the reviewer>
- Touches review points: <RP ids, "new risk", or none>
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

Check that every REQ in `plan.md` has a section, every RP has evidence or a reason, and
every deviation is logged. Then tell the user the change is ready for
`/lgtma:tour`.
