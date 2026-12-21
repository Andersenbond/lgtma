# Review catalogue

The review manager picks from this list and leaves the rest available on request. Each
entry gives its kind of risk, the lowest level at which it is normally proposed, its usual
size, a test that can replace or back it, and the evidence the implementer records. "Adds
work" means the evidence must be collected while coding, which costs implementation time:
flag it.

## Kinds of risk

Depth is set per kind of risk, not per code part. Every review point belongs to one main
kind and takes its level from that kind. The plan's "Kinds of risk" table always lists the
core kinds, so a kind that is off is visibly off with its reason. The extra kinds are
listed only when the change touches them.

| Id | Kind (as the user sees it) | Covers |
| --- | --- | --- |
| time-logic | Time logic | timing, dates, time zones, schedules, deadlines, edge minutes |
| data-safety | Data safety | saved data, power loss, file and message formats, migrations, compatibility of stored data |
| at-once | Things happening at once | concurrency, threads, interrupts, locks, races between processes |
| security | Security | input validation, access checks, secrets, command channels |
| error-handling | Error handling | error paths, failed outside calls, what the user or caller sees |
| screen-states | Screen states | UI states, double actions, output the user sees |
| accessibility | Accessibility | labels, announcements, keyboard and focus |
| memory | Memory | allocation, stack, growth, limits |
| reuse | Reuse | new versus reused code |
| hardware | Hardware (extra) | flash wear, device-specific behaviour |
| outside-services | Outside services (extra) | network links, timeouts, offline behaviour |
| dependencies | Dependencies (extra) | new libraries, versions, licences |

Requirement coverage and design reasons are not a kind: they are always on, at quick look.
A user's own review concern gets its own row, "Your concern", at the level the user wants
(normal by default).

## Levels

| Level | Older name | Typical review points |
| --- | --- | --- |
| Off | — | None: the kind is not checked, and the plan says why |
| Quick look | skim | Requirement coverage, output format, untraced changes |
| Normal | standard | Adds design reasons, error handling, UI states, signal flow |
| Close | specialist | Adds memory map, timing, concurrency, security model, compatibility |

A point whose level is above its kind's level is included only when a risk in the plan
forces it; then the kind's level is raised to match. "By risk" in the Kind column means the
point takes the kind of the risk it checks.

## Correctness

| Point | Kind | Level | Size | Test | Evidence | Adds work |
| --- | --- | --- | --- | --- | --- | --- |
| Requirement coverage | always | quick look | quick | One acceptance test per REQ | Entry and path per REQ (always in the log) | no |
| Output format | screen-states | quick look | quick | Known input gives a known output file or message | Format with field names, units, date format | no |
| Edge cases | by risk | normal | medium | Tests for empty, maximum, boundary inputs | List of edge cases considered and where each is handled | no |
| Error handling | error-handling | normal | medium | Tests forcing each error path | One line per error: where detected, what the user or caller sees | no |
| Design reasons | always | normal | quick | — | Approach and rejected options per REQ (always in the log) | no |

## Embedded

| Point | Kind | Level | Size | Test | Evidence | Adds work |
| --- | --- | --- | --- | --- | --- | --- |
| Memory budget and allocation map | memory | close | deep | Build fails above the RAM/flash budget | Allocation map: what, where, size, why; static vs dynamic | yes: every allocation recorded while coding |
| Stack use | memory | close | medium | High-water-mark measurement in a test build | Stack size per task and measured or estimated peak | yes if measured |
| Timing | time-logic | close | medium | Timing test or trace on target/simulator | Deadlines, timeouts and their values with the reason for each | no |
| State machine | by risk | normal | medium | One input sequence gives one expected outcome | States, transitions and triggers; timeout per state | no |
| Interrupt safety | at-once | close | medium | — | Data shared between ISR/callbacks and tasks, and how each is protected | no |
| Power loss | data-safety | normal | medium | Power-cut test on simulator, if available | What is persisted, when, and what boot does with partial state | no |
| Flash wear and persistence | hardware | close | quick | — | Write frequency per persisted item and its reason | no |

## Security

| Point | Kind | Level | Size | Test | Evidence | Adds work |
| --- | --- | --- | --- | --- | --- | --- |
| Authentication and authorization | security | normal | medium | Unauthenticated / unauthorized request is rejected | Request flow from entry to action; where the check happens | no |
| Secrets and key storage | security | normal | medium | — | Where each key or secret lives, who can read it, how it is provisioned | no |
| Input validation | security | normal | quick | Fuzz or malformed-input test of the parser | Length and range checks before any copy or use | no |
| Replay protection | security | normal | quick | Repeated message is rejected | Where the counter/nonce is checked and stored | no |
| Pairing and enrolment | security | normal | medium | Enrolment needs the physical/explicit step | Enrolment flow and how a device or user is removed | no |

## Concurrency

| Point | Kind | Level | Size | Test | Evidence | Adds work |
| --- | --- | --- | --- | --- | --- | --- |
| Thread map | at-once | close | medium | — | Which code runs on which thread; thread affinity of each new object | no |
| Signal flow | at-once | normal | medium | — | Each signal/slot or callback hop from trigger to effect, with connection type (direct/queued) | no |
| Locking | at-once | close | medium | Stress test with concurrent access | Each shared item, its lock, lock order | no |

## UI

| Point | Kind | Level | Size | Test | Evidence | Adds work |
| --- | --- | --- | --- | --- | --- | --- |
| States and feedback | screen-states | quick look | quick | UI test against a simulated backend | One line per state, with the trigger that enters it | no |
| Double action / responsiveness | screen-states | normal | quick | Repeated input within N ms gives one action | Where input is debounced or disabled; long work moved off the UI thread | no |
| Accessibility | accessibility | close | quick | — | Labels, announcements, keyboard/focus order | no |

## Data

| Point | Kind | Level | Size | Test | Evidence | Adds work |
| --- | --- | --- | --- | --- | --- | --- |
| File and message formats | data-safety | normal | quick | Round-trip test | Format definition and version field | no |
| Compatibility with older versions | data-safety | close | medium | Old client/new server (and reverse) test | What happens when each side is older | no |
| Migration | data-safety | normal | medium | Migration test from the previous format | Migration steps and what happens on failure | no |

## Networking

| Point | Kind | Level | Size | Test | Evidence | Adds work |
| --- | --- | --- | --- | --- | --- | --- |
| Timeouts and retries | outside-services | normal | quick | Test with a slow or dropped link | Each timeout and retry count, with the reason | no |
| Offline behaviour | outside-services | normal | quick | Test with no link | What the user sees and what is queued or dropped | no |

## Dependencies

| Point | Kind | Level | Size | Test | Evidence | Adds work |
| --- | --- | --- | --- | --- | --- | --- |
| New libraries and licences | dependencies | quick look | quick | — | Each new dependency, version, licence, why it is needed | no |

## Reuse

| Point | Kind | Level | Size | Test | Evidence | Adds work |
| --- | --- | --- | --- | --- | --- | --- |
| New versus reused components | reuse | quick look | quick | — | Each new class/widget/helper with the existing one it resembles and why it is not reused | no |

## Diagrams

Propose a diagram only when it shortens the review, and say why.

| Diagram | Propose when | Do not propose when | Adds work |
| --- | --- | --- | --- |
| Sequence | Work crosses threads, processes or devices | Everything happens in one call stack | yes: every hop recorded while coding |
| State machine | A motor, protocol, connection or UI with more than three states | Two states, or states are obvious | no |
| Block | A new component or a change spanning several modules | One module | no |
| Class | Several new classes with inheritance or ownership worth seeing | Few, small or flat classes | no |
| Signal map | Qt change with several new signal/slot connections | One or two connections | no |

## Manager minimums

Kept regardless of the profile's levels, its `never-include:` list and anything learned
from feedback: they are the floor ratings cannot lower. Mark each in the Minimum column of
the plan's "Kinds of risk" table. The main session may lower or drop one for a single
change only after telling the user why it was kept.

- Security at normal or above when a change adds a command channel, network endpoint, or
  anything accepting external input.
- Data safety at quick look or above when the change, or a deviation, changes what is
  saved or how (a file format, a database table, a settings file). At normal or above,
  with a power-loss point, when that saved state is on a device.
- Requirement coverage at quick look for every change.
- Reuse at quick look or above, with the new-versus-reused point, whenever the plan has a
  `new, because` entry.
