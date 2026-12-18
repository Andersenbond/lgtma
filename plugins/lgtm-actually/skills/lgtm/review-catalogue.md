# Review catalogue

The review manager picks from this list and leaves the rest available on request. Each
entry gives the lowest depth at which it is normally proposed, its usual size, a test that
can replace or back it, and the evidence the implementer records. "Adds work" means the
evidence must be collected while coding, which costs implementation time: flag it.

Depth meaning:

| Depth | Typical review points |
| --- | --- |
| Skim | Requirement coverage, output format, untraced changes |
| Standard | Adds design reasons, error handling, UI states, signal flow |
| Specialist | Adds memory map, timing, concurrency, security model, compatibility |

A point below the part's depth is included only when a risk in the plan forces it.

## Correctness

| Point | Depth | Size | Test | Evidence | Adds work |
| --- | --- | --- | --- | --- | --- |
| Requirement coverage | skim | quick | One acceptance test per REQ | Entry and path per REQ (always in the log) | no |
| Output format | skim | quick | Known input gives a known output file or message | Format with field names, units, date format | no |
| Edge cases | standard | medium | Tests for empty, maximum, boundary inputs | List of edge cases considered and where each is handled | no |
| Error handling | standard | medium | Tests forcing each error path | One line per error: where detected, what the user or caller sees | no |
| Design reasons | standard | quick | — | Approach and rejected options per REQ (always in the log) | no |

## Embedded

| Point | Depth | Size | Test | Evidence | Adds work |
| --- | --- | --- | --- | --- | --- |
| Memory budget and allocation map | specialist | deep | Build fails above the RAM/flash budget | Allocation map: what, where, size, why; static vs dynamic | yes: every allocation recorded while coding |
| Stack use | specialist | medium | High-water-mark measurement in a test build | Stack size per task and measured or estimated peak | yes if measured |
| Timing | specialist | medium | Timing test or trace on target/simulator | Deadlines, timeouts and their values with the reason for each | no |
| State machine | standard | medium | One input sequence gives one expected outcome | States, transitions and triggers; timeout per state | no |
| Interrupt safety | specialist | medium | — | Data shared between ISR/callbacks and tasks, and how each is protected | no |
| Power loss | standard | medium | Power-cut test on simulator, if available | What is persisted, when, and what boot does with partial state | no |
| Flash wear and persistence | specialist | quick | — | Write frequency per persisted item and its reason | no |

## Security

| Point | Depth | Size | Test | Evidence | Adds work |
| --- | --- | --- | --- | --- | --- |
| Authentication and authorization | standard | medium | Unauthenticated / unauthorized request is rejected | Request flow from entry to action; where the check happens | no |
| Secrets and key storage | standard | medium | — | Where each key or secret lives, who can read it, how it is provisioned | no |
| Input validation | standard | quick | Fuzz or malformed-input test of the parser | Length and range checks before any copy or use | no |
| Replay protection | standard | quick | Repeated message is rejected | Where the counter/nonce is checked and stored | no |
| Pairing and enrolment | standard | medium | Enrolment needs the physical/explicit step | Enrolment flow and how a device or user is removed | no |

## Concurrency

| Point | Depth | Size | Test | Evidence | Adds work |
| --- | --- | --- | --- | --- | --- |
| Thread map | specialist | medium | — | Which code runs on which thread; thread affinity of each new object | no |
| Signal flow | standard | medium | — | Each signal/slot or callback hop from trigger to effect, with connection type (direct/queued) | no |
| Locking | specialist | medium | Stress test with concurrent access | Each shared item, its lock, lock order | no |

## UI

| Point | Depth | Size | Test | Evidence | Adds work |
| --- | --- | --- | --- | --- | --- |
| States and feedback | skim | quick | UI test against a simulated backend | One line per state, with the trigger that enters it | no |
| Double action / responsiveness | standard | quick | Repeated input within N ms gives one action | Where input is debounced or disabled; long work moved off the UI thread | no |
| Accessibility | specialist | quick | — | Labels, announcements, keyboard/focus order | no |

## Data

| Point | Depth | Size | Test | Evidence | Adds work |
| --- | --- | --- | --- | --- | --- |
| File and message formats | standard | quick | Round-trip test | Format definition and version field | no |
| Compatibility with older versions | specialist | medium | Old client/new server (and reverse) test | What happens when each side is older | no |
| Migration | standard | medium | Migration test from the previous format | Migration steps and what happens on failure | no |

## Networking

| Point | Depth | Size | Test | Evidence | Adds work |
| --- | --- | --- | --- | --- | --- |
| Timeouts and retries | standard | quick | Test with a slow or dropped link | Each timeout and retry count, with the reason | no |
| Offline behaviour | standard | quick | Test with no link | What the user sees and what is queued or dropped | no |

## Dependencies

| Point | Depth | Size | Test | Evidence | Adds work |
| --- | --- | --- | --- | --- | --- |
| New libraries and licences | skim | quick | — | Each new dependency, version, licence, why it is needed | no |

## Reuse

| Point | Depth | Size | Test | Evidence | Adds work |
| --- | --- | --- | --- | --- | --- |
| New versus reused components | skim | quick | — | Each new class/widget/helper with the existing one it resembles and why it is not reused | no |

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

Kept regardless of profile depth. The main session may drop one only after telling the
user why it was kept.

- Security at standard or above when a change adds a command channel, network endpoint,
  or anything accepting external input.
- Power-loss review when the change, or a deviation, touches persisted state on a device.
- Requirement coverage at skim for every part.
- New versus reused components whenever the plan has a `new, because` entry.
