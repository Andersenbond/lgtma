# Tour format

The tour reads top-down: what changed, what departed from the design, what was and was not
covered, what to look at first, then one walk per review point and requirement in the order
the code runs. Sections in exactly this order; omit none (write "None." when empty).

Limits: at most 7 steps per requirement, at most 2 sentences of reasoning, at most 7
numbered hotspots (FLAG and Not covered always numbered), review point evidence in at most
4 bullets or one small table, readable in about 10 minutes for a change of around 20 files.

## Template

```markdown
# Tour: <change name> (<n> files, <n> requirements, <n> review points)

<One or two sentences: what the change does.>

> Reading guide, not proof of correctness. Locations were opened by the tour writer;
> reasoning is the implementer's account from decisions.md. Generated <YYYY-MM-DD>
> against <base>.

## Deviations

### DEV-nn <title>
- Plan said: ...
- Implemented: ... (`path:line`)
- Effect: ...
- Handled: ... (or "FLAG: not sent back to the review manager" if it touches a review
  point and the log shows no re-plan)

## Review coverage

Planned (estimate from the review plan): ~<nn>% overall.

| Code area | Planned | Located by the tour writer | Not reached |
| --- | --- | --- | --- |
| <area> | ~<nn>% or — | <all / partly / none of its points> | <files> |

Kinds of risk: every row of the review plan's "Kinds of risk" table, with its level. A kind
that was off says so and why: it was not checked.

| Kind of risk | Level | State |
| --- | --- | --- |
| <kind> | <off / quick look / normal / close> | covered (RP-nn) / off: <reason>, not checked / not covered — look here |

Risks: every risk from `plan.md`, with what the review plan said would check it and
whether that exists.

| Risk | REQ | Planned check | Present |
| --- | --- | --- | --- |
| <risk> | REQ-nn | <test / RP-nn / both> | yes / test missing / evidence missing |

| REQ | Behaviour | Located | Flags |
| --- | --- | --- | --- |
| REQ-01 | ... | yes / partly / no | <n> |

Untraced changes: <changed files no REQ path or RP anchor reaches, or "none">.
Tests: <changed test files and what they test>.

Measured coverage needs the check script (not in this version).

## Hotspots

In priority order: writer disagreements and unlogged deviations, evidence that disagrees
with the code, not-covered gaps (including missing planned tests), untraced changes,
observations, possible duplicates, items the implementer marked unsure or simplified,
missing evidence.

1. <What could go wrong or needs a look, in one plain sentence> (<REQ/RP id>, `path:line`).
   FLAG / Not covered / Observation / Possible duplicate / Unsure

Minor: <only when there are more than 7 hotspots: the rest, a few words and `path:line`
each, separated by semicolons; never a FLAG or Not covered item>

## Review points

Grouped by kind of risk, in the review plan's order, with the kind's level in the heading.
One block per kept review point.

### <Kind of risk> · <quick look / normal check / close check>

#### <plain question title from the review plan>
_RP-nn · <its "In short" name> · <quick look / normal check / close check>_ — Evidence found / Evidence missing / FLAG: evidence disagrees with code

`path:line` (main anchor)

<The evidence, condensed to at most 4 bullets or one small table: state list, allocation
table, timeout and why, request flow.>

FLAG: <if any>

Test: <paired test, or "Reviewed, no test"> · Review size: <quick/medium/deep>

## Requirements

### REQ-nn <behaviour>
Entry: `path:line` <symbol>, <trigger>

1. `path:line` <symbol>: <one line>
2. ...

Why (decision log): <at most 2 sentences>. Rejected: <alternative> because <reason>, or
"Rejected: none recorded".
New: <symbols> | Reused: <symbols> | Unsure: <items or none>
FLAG: <disagreement with the log, or what could not be located — never a guess>

## Suggested diagrams

<From the review plan, each with its reason; draw them as Mermaid only if the review plan
kept them. "None." otherwise. The HTML view draws them, so keep labels short and plain, and
never put ";" or "#" in a label.>
```

## Rules

- Steps follow execution order, not file order.
- A location is `path:line symbol`, path from the repository root, line from the current
  file, opened by you.
- "Why" comes only from the decision log; "Why: not recorded" when it has none.
- Where you cannot locate a requirement, or your location differs from the log, say so in
  a FLAG instead of guessing; it also goes in Hotspots.
- Show only the review points kept in the confirmed review plan.
