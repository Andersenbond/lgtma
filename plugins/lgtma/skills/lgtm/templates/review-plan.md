# Review plan: <change name>

Status: proposed
Reviewer: <profile reviewer line, or "no profile: normal defaults">
Assuming: <what the levels rest on, in one plain line: users, load, where data lives, what is trusted. For example "one user, local file under 1,000 reminders, file not shared between processes">

## Differs from your usual plan

- <Raised/Lowered/Turned off/Added X, because Y. One line each; "Nothing: matches your profile." if so.>

## Kinds of risk

| Kind | Level | This change | Why off / note | Minimum |
| --- | --- | --- | --- | --- |
| <kind from the catalogue> | off / quick look / normal / close | <one plain sentence on what this kind means for this change; empty when off> | <required when off; otherwise a profile or raise note, or empty> | <rule, or empty> |
| Your concern: <short name> | normal | <the user's concern in plain words> | | |

<One row per core kind, in the catalogue's order, plus extra kinds the change touches and
one row per review concern from plan.md.>

## Parts (worked out)

Each part takes the highest level of any review point that reaches it. Shown on the full
page only; the user sets levels per kind of risk above.

| Part | Level | From |
| --- | --- | --- |
| <part from plan.md> | <level> | <RP ids> |

## Risks

| Risk | Kind | REQ | Test | Review point |
| --- | --- | --- | --- | --- |
| <from plan.md> | <kind> | REQ-nn | <test that would fail, or "none: needs judgement"> | RP-nn, or "none: the test covers it" |

## Review points

<RP-01 is requirement coverage. The rest follow the order of the Kinds of risk table.>

### RP-01 <plain question: what a person who never opened the code wants to know, at most 12 words>
- In short: <technical name, a few words, for example "thread map of cancel">
- Fails if: <a concrete situation that would go wrong, for example "Ctrl+C while the worker holds the queue lock: the program never exits">
- Kind: <main kind> (also: <other kinds, or omit>) · Level: <its kind's level> · Category: <catalogue category>
- Parts: <parts this point reaches>
- Size: quick / medium / deep
- Test: <paired test, or "Reviewed, no test">
- Evidence the implementer records: <specific evidence>
- Expected reach: <files or symbols this point is expected to cover>
- Adds implementation work: no / yes: <what must be collected while coding>
- Origin: risk <name> / concern <text> / profile always-include / minimum: <rule> / deviation DEV-nn

## Totals

- Review points: <n> · paired with a test: <n> · adding implementation work: <n>
- Close checks: <n kinds at close> · kinds off: <n>
- Total review size: <quick / medium / deep> (<n> quick, <n> medium, <n> deep)

## Planned coverage (estimate, before any code)

Estimated from the files each review point and test is expected to reach; the real figure
comes after implementation.

Headline: ~<nn>% of expected changed lines inside at least one review point or its test.

| Code area | Estimated coverage | Not reached |
| --- | --- | --- |
| <area> | ~<nn>% | <files, or —> |

## Gaps

| Gap | Kind of risk | State | Reason or proposal |
| --- | --- | --- | --- |
| <part of the planned change> | <kind, or —> | skipped on purpose / not covered | <reason / "propose RP-nn or a test" / "ask the reviewer"> |

## Considered, left out

Questions considered for this change and not kept, so the user can bring one back
(`add L<n>`). At most 6, the most likely to matter first.

- L1 <plain question> (<kind>): <why: over budget, merged into RP-nn, never-include in the profile, no concrete failure case, dropped by the user>

## Out of scope, worth considering

Not part of the plan and not reviewed. Changing the design means going back to design.

- <behaviour the plan does not include>: <why someone might want it> (at most three, or "None.")

## Suggested diagrams

- <diagram>: <why it shortens the review>. Not suggested: <diagram>, because <reason>.
