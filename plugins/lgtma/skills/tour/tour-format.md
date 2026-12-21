# Tour format (report v2)

The tour is a report for a person deciding whether to accept the change. The goal: reading
it is easier than reading the code. It opens with what to do, then how the change works,
then where to look in the code, then the review questions, then how the change got its
shape. The full trace for audits comes last.

Each `## ` section becomes a tab in the HTML view, in this order. Keep the headings exactly
as written; omit none (write "None." when one is empty). The page also reads two fixed
formats, the finding blocks and the `lgtm-decisions` block: follow them to the letter, or
those parts show as plain text.

## Who reads what

- **Priorities**: everyone. Must be enough on its own to decide.
- **How it works now**: anyone who did not write the change.
- **Code tour**: reviewers who read code.
- **Questions**: reviewers who sign off question by question.
- **How we got here**: anyone asking why it is built this way.
- **Full record**: audits. Ids live here.

## Writing rules

- **Plain words first.** In every section but Full record, name things by what they do.
  Ids (REQ, RP, CH, DEV, L) appear only in the small tag lines shown below and in Full
  record. File locations go in backticks as `path:line`.
- **Each finding once.** A finding is told in Priorities. Everywhere else, refer to it as
  "finding 2"; never retell it.
- **Concrete cases.** Every finding is a situation and its wrong result, told as short
  numbered steps. What you cannot state that way goes under "Left out of this tour".
- **Stated, seen or inferred.** Reasons come from `plan.md` and `decisions.md` only.
  Choices you work out yourself from the code are marked "inferred by the tour"; never
  present them as the implementer's.
- **No estimates presented as data.** No planned-coverage percentages.
- Markdown only, no HTML. Mermaid for diagrams; never put ";" or "#" in a label.

## Template

````markdown
# Review: <change name>

<One or two sentences: what the change does.>

<n> files · +<added> −<removed> (<n> of them tests) · <n> questions · against <base>, <YYYY-MM-DD>

> Reading guide, not proof of correctness. Locations were opened by the tour writer;
> reasons are the implementer's and designer's, from plan.md and decisions.md.

## Priorities

**Verdict:** <Ready / Ready with small fixes / Not ready yet>: <the count in plain words,
for example "2 broken promises, 2 rare failures">. <One sentence: how big the fixes are,
and what is fine.>

Tests: <what you ran and the result, for example "ran `py -3.10 -m pytest` → 60 passed";
or "not run: <why>">

### 1. <Finding title: what goes wrong, in plain words>
Must fix · question <n> · `<path:line>`

<One sentence summary.>

1. <Step of the concrete case.>
2. <Step.>
3. <The wrong result.>

Fix: <the smallest change that fixes it, in one sentence>
Proof: <`<working folder>/repro/<file>` fails now, as expected; or "no proof test: <why>">
Note: <optional, one line: for example how the log described it>

### 2. ...
Should fix · question <n> · `<path:line>`
...

### Worth knowing
- <One line: what and why it does not need a fix now> (question <n>)

### Paper trail
- <One line: missing evidence, a deviation not logged or not re-planned, a wrong log claim>

## How it works now

<Three to six bullets: what the feature does now, in plain words, from the code you read.
Each bullet one behaviour.>

<If the change has a main thing with states (an order, a job, a reminder, a connection),
its life as a Mermaid state diagram:>

```mermaid
stateDiagram-v2
    Waiting --> Held: due in quiet hours
```

<If saved data, a schema, a file format or an API contract changed, before and after as
two small examples (JSON, SQL, a struct) with "Before" and "After" labels. If several
threads or processes touch shared data, a bullet list "Who writes <the data>", one bullet
each, saying what protects it.>

## Code tour

You do not need to read all <n> changed lines. These <n> places, about <n> lines, hold the
logic and every decision that shaped it.

### 1. `<path>` lines <a>–<b> · <n> lines
<What this code does, in one or two plain sentences, and why to read it first.>

Decisions made here:
- <What was chosen> (<stated at the time / inferred by the tour / not recorded>). Over:
  <the alternative and its cost>.

Questions <n>, <n> · <findings <n> / no findings: correct, but central to the change>

### 2. ...

The rest: <what to skim, for example argument checks and README; tests (<n> lines), read
by name>.

## Questions

### <n>. <the question's plain title from the review plan>
<Kind of risk> · <level> · <Evidence found / Evidence missing / FLAG: evidence disagrees
with code>

In short: <two or three plain sentences: how the code answers the question>
Findings: <finding <n>, or "none">
Where to look: `<path:line>`, `<path:line>`
Test: <test names, or "judgement only">

### <n>. ...

## How we got here

```lgtm-decisions
area: <area of the code, plain words>
- <choice> | source: <you / designer / stated / tried / inferred / not recorded> | why: <reason> | finding: <n> | close | over: <alternative>; <alternative> (tried: <what happened>); <alternative> (better)
```

<Then, in words, only the decisions linked to a finding and the close calls:>

- **<choice>** (<source>): because <reason>. <How it links to a finding, or why it is a
  close call.>

Left out by the review manager: <its "Considered, left out" lines in plain words, or
"none">.

Left out of this tour: <things you noticed and judged not worth a finding, one line each
with the reason, at most 5, or "none">.

## Full record

### Deviations
#### DEV-nn <title>
- Plan said: ...
- Implemented: ... (`path:line`)
- Effect: ...
- Handled: ... (or "FLAG: not sent back to the review manager")

### Requirements
#### REQ-nn <behaviour>
Entry: `path:line` <symbol>, <trigger>
1. `path:line` <symbol>: <one line>
Why (decision log): <at most 2 sentences, or "not recorded">. Choices: <CH ids, or none>.
New: <symbols> | Reused: <symbols> | Unsure: <items, with their "revisit when">
FLAG: <disagreement with the log, or what could not be located>

### Kinds of risk
- <kind> · <level> · <covered by question <n> / off: <reason> / not covered>

### Tests and untraced changes
Tests: <changed test files and what they test>.
Untraced: <changed files no requirement or question reaches, or "none">.
````

## The finding blocks

- One `### <n>. <title>` per Must fix and Should fix finding, numbered in order across
  both, Must fix first.
- The line under the title starts with the tier, exactly `Must fix` or `Should fix`, then
  ` · question <n>` (or ` · no question`), then ` · ` and the main location in backticks.
- Then the summary sentence, the numbered steps, and the `Fix:`, `Proof:` and optional
  `Note:` lines, each starting a line.
- Worth knowing and Paper trail are each one `### ` heading with one bullet per item.
  They are always shown in full, never folded away.
- Tiers: **Must fix**: a requirement not met, data lost or wrong, a crash or hang the user
  would hit. **Should fix**: rare, but nothing recovers by itself. **Worth knowing**: weak
  tests, shortcuts, unsure items, possible duplicates. **Paper trail**: missing evidence,
  deviations not logged or not re-planned, wrong log claims where the code is fine. One
  problem that is both a process gap and a broken promise is Must fix, with the process
  part in its `Note:`.

## The lgtm-decisions block

One fenced block with the language `lgtm-decisions`. Lines:

- `area: <name>` starts a group (at most 8 groups).
- `- <choice> | <field> | <field> ...` is one decision, in its area. Fields, separated by
  ` | `, in any order after the choice:
  - `source: <you / designer / stated / tried / inferred / not recorded>`: the user's
    pick; the designer's choice in plan.md; stated in decisions.md; stated, and the log or
    session shows an alternative was tried first; worked out by you; or in the code but
    missing from the log.
  - `why: <reason>`, from the log; for `inferred`, your reading of the code, said as such.
  - `finding: <n>` or `finding: <n>, <n>` when the choice led to a finding.
  - `close` when a reviewer could reasonably have chosen the other way.
  - `over: <alt>; <alt>`: the alternatives. Mark one `(tried: <what happened>)` only when
    the log shows it was tried. Mark one `(better)` only when it is the fix of a finding.
- Include every CH entry, every design decision from plan.md, and the choices you
  inferred. No line breaks inside a decision line.

## Rules

- Steps follow execution order, not file order.
- Every location is one you opened, with the line from the current file.
- Show only the review questions kept in the confirmed review plan, numbered as there.
- "How we got here" in words never adds reasons of your own: what the plan and log do not
  say is "not recorded"; what you inferred says "inferred by the tour".
