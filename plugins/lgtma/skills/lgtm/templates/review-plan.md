# Review plan: <change name>

Status: proposed
Reviewer: <profile reviewer line, or "no profile: standard defaults">

## Differs from your usual plan

- <Added/Dropped/Raised/Lowered X, because Y. One line each; "Nothing: matches your profile." if so.>

## Parts and depth

| Part | Depth | Why this depth |
| --- | --- | --- |
| <part from plan.md> | skim / standard / specialist | <profile default, raised by risk X, minimum, ...> |

## Risks

| Risk | REQ | Test | Review point |
| --- | --- | --- | --- |
| <from plan.md> | REQ-nn | <test that would fail, or "none: needs judgement"> | RP-nn, or "none: the test covers it" |

## Review points

### RP-01 <plain question: what a person who never opened the code wants to know, at most 12 words>
- In short: <technical name, a few words, for example "thread map of cancel">
- Part: <part> · Depth: <skim/standard/specialist> · Category: <catalogue category>
- Size: quick / medium / deep
- Test: <paired test, or "Reviewed, no test">
- Evidence the implementer records: <specific evidence>
- Expected reach: <files or symbols this point is expected to cover>
- Adds implementation work: no / yes: <what must be collected while coding>
- Origin: risk <name> / concern <text> / profile always-include / minimum: <rule> / deviation DEV-nn

## Totals

- Review points: <n> · paired with a test: <n> · adding implementation work: <n>
- Total review size: <quick / medium / deep> (<n> quick, <n> medium, <n> deep)

## Planned coverage (estimate, before any code)

Estimated from the files each review point and test is expected to reach; the real figure
comes after implementation.

Headline: ~<nn>% of expected changed lines inside at least one review point or its test.

| Code area | Estimated coverage | Not reached |
| --- | --- | --- |
| <area> | ~<nn>% | <files, or —> |

| Concern | State | Points or reason |
| --- | --- | --- |
| Memory | covered / skipped on purpose / not covered | <RP ids or reason> |
| Timing | | |
| Concurrency | | |
| Security | | |
| Error handling | | |
| UI states | | |
| Accessibility | | |
| Compatibility | | |

## Gaps

| Gap | Kind | Reason or proposal |
| --- | --- | --- |
| <part of the planned change, or concern> | skipped on purpose / not covered | <reason / "propose RP-nn or a test" / "ask the reviewer"> |

## Out of scope, worth considering

Not part of the plan and not reviewed. Changing the design means going back to design.

- <behaviour the plan does not include>: <why someone might want it> (at most three, or "None.")

## Suggested diagrams

- <diagram>: <why it shortens the review>. Not suggested: <diagram>, because <reason>.
