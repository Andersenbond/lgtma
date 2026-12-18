# Implementing

Start only when `review-plan.md` says `Status: confirmed`. Create `decisions.md` in the
working folder from [templates/decisions.md](templates/decisions.md) before the first code
change.

The log is how the reviewer learns *why*. Only you know it, and only while you write the
code, so write each entry at that moment. An entry written at the end of the session reads
as reasoning invented afterwards.

## After finishing each REQ

Append its section:

```markdown
### REQ-nn <one-line behaviour>
- Entry: <file>::<symbol>
- Path: <file>::<symbol> -> <file>::<symbol> -> ...
- Approach: <one or two sentences: the strategy, not what each line does>
- Rejected: <alternative> because <reason>
- Unsure or simplified: <item, or none>
- New: <symbols, each with the REQ it serves> | Reused: <symbols>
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
2. Show the user what changed in the plan and get confirmation, as in planning.md
   "Confirmation".
3. Record under the DEV entry: `Handled: <what the manager changed>`.
4. Then continue.

## Before you finish

Check that every REQ in `plan.md` has a section, every RP has evidence or a reason, and
every deviation is logged. Then tell the user the change is ready for
`/lgtma:tour`.
