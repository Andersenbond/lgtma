# Plan: <change name>

Branch: <branch> · Base commit: <sha from "Base commit" in the state> · Date: <YYYY-MM-DD>

<One or two sentences: what the change does, for whom.>

## Parts of the change

| Part | What it touches | Expected size |
| --- | --- | --- |
| <e.g. Dispenser firmware> | <folders or files> | <small / medium / large> |

## Requirements

| REQ | Behaviour | Acceptance | Reuse |
| --- | --- | --- | --- |
| REQ-01 | <one-line observable behaviour> | <how someone checks it> | reuse <file>::<symbol> / new, because <reason> |

Reuse searches run: <the searches, one line each, e.g. "Grep 'QStyledItemDelegate' in src/: found WaypointItemDelegate">

## Decisions

One entry per design question asked, and per design choice you made without asking that a
reviewer might question.

- <question or choice>: <option chosen> (<user's pick / suggested, accepted / designer's
  choice>) — because <reason>. Not picked: <option> — <one-line reason>; <option> —
  <reason>. (Or "Not picked: none weighed".)

## Risks

| Risk | REQ | What would go wrong (a concrete case) |
| --- | --- | --- |
| <short name> | REQ-nn | <a situation and its wrong result, in plain words: "two reminders due in the same second: one is never shown"> |

## Review concerns

- <question the review must answer, or "none">
