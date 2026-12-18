# LGTM, Actually — requirements and design

Dec 18, 2026 · @Andersen

## Purpose

LGTM, Actually makes the review of an AI-written change a planned step, decided before any code is written. A review manager reads the design and the reviewer’s profile and decides what needs human judgement and what can be a test. The implementing agent leaves evidence for each review point as it codes, and a fresh agent turns that evidence into a short report the reviewer walks through. The review manager is the core of the tool; the tour is its output.

## Problem

When an AI agent writes the change, the reviewer did not write it, so most of the effort goes into understanding before any judging happens.

- **Where is everything?** The reviewer has to rediscover which files and functions implement each agreed behaviour.
- **What is it supposed to do?** The link between the plan and the code is in nobody’s head.
- **Why this way?** Comments explain what a line does, rarely the strategy: why a signal and not a direct call, why a lambda, what was rejected.
- **Diff order is not execution order.** A diff is sorted by file, so following one user action means jumping between files.
- **Silent duplication.** The agent tends to write new code instead of reusing what exists, for example a separate table-item widget per table instead of one shared widget.

The reasoning behind the code exists while the agent writes it and is lost when the session ends. LGTM, Actually captures it at that moment and hands it to the reviewer.

## Scope

The tour is a per-change review aid: produced for one change, read during that review, and discarded after merge, like a pull request description.

**In scope**

- Changes implemented by Claude Code from an agreed plan, typically a feature spanning several files.
- Mapping each agreed requirement to code, in execution order, with the reasoning behind the approach.
- Flagging uncertainty, shortcuts and possible duplication so review time goes where it matters.
- Mechanical checks that the tour’s claims point at real code.

**Out of scope**

- A permanent map of the codebase that is kept current over time.
- Proving correctness. The tour does not replace tests, static analysis or the reviewer’s verdict.
- Changes written by hand without a plan; the tour can be attempted but its reasoning section will be thin.
- IDE integration (an editor click-through view) in the first version.

## Roles

Four roles run in order. Design and implementation already exist in today’s AI tools; the review manager is what LGTM, Actually adds.

| Role | When it runs | Runs as | Produces | In today’s tools |
| --- | --- | --- | --- | --- |
| Designer | Every change, skipped when the user brings a ready spec | Main session, so it can ask the user questions | `plan.md`: requirements, decisions, risks | Yes: brainstorming steps such as Superpowers’ brainstorm; LGTM, Actually makes it mandatory |
| Review manager | After design, before any code | Subagent with a fresh context; the main session puts its proposal to the user | `review-plan.md`: tests, review points, evidence each point needs | No: the core of this tool |
| Implementer | After the user confirms the review plan | Main session | Code, tests, and `decisions.md` with evidence and deviations | Yes; LGTM, Actually adds evidence and deviation logging |
| Report writer | End of the change | Subagent with a fresh context | The tour report | Partly: change summaries exist, not tied to a review plan |

**Why the implementer does not pick review points.** For the same reason a developer does not choose only the tests that will pass, the implementer does not decide what gets reviewed. The manager judges the design in its own context, before the code exists to bias it.

**Why the manager proposes and the main session asks.** Subagents in Claude Code cannot ask the user questions, so the manager returns a proposal and the main session confirms it with the user.

## Review manager

The review manager turns the design’s risks into one verification plan. For each risk it asks what could go wrong and how anyone would know: what a machine can check becomes a test, what needs judgement becomes a review point, and each review point names the evidence the implementer must leave behind.

### Inputs

- `plan.md`: requirements, decisions and the risks the designer recorded.
- The review profile: the reviewer’s expertise and domain, and what they opened, skipped, praised or asked for in past reviews.
- The shape of the change: which parts it touches (firmware, app UI, a script) and how big each part is.

### Verification plan

The manager writes `review-plan.md`. Example for the onboarding change, “tap a button in the app and the dispenser gives the dog a treat”:

| Risk | Test | Review point | Evidence the implementer leaves |
| --- | --- | --- | --- |
| A treat command from outside the family | An unsigned command is rejected | How a treat request is authenticated, and where keys live | Request flow from button to motor; key storage location |
| The same command replayed | A repeated counter is rejected | Replay protection | Where the counter is checked and stored |
| Motor runs twice or too long | One accepted command gives one dispense | Motor timing and what happens on power loss mid-dispense | Dispense state machine; timeout values and why |
| Firmware runs out of memory | Build fails above the memory budget | Static versus dynamic allocation on the dispenser | Allocation map: what, where, size, why |
| App shows success before the treat drops | UI test against a simulated dispenser | Button states: sending, dropped, failed, offline | One line per state, with the trigger |

### Depth by part and by reviewer

The manager sets depth per part of the change, not once for the whole change. In the example, the firmware gets specialist depth, the app standard depth, and a CSV export script only a check of its output format.

| Depth | Typical review points |
| --- | --- |
| Skim | Requirement coverage, output format, untraced changes |
| Standard | Adds design reasons, error handling, UI states, signal flow |
| Specialist | Adds memory map, timing, concurrency, security model, compatibility |

The reviewer’s profile shifts the default: an embedded specialist gets specialist depth on firmware even for small changes, while a reviewer who only wants a working script gets skim depth unless a risk forces more.

### Review catalogue

The manager chooses from a catalogue and leaves the rest available on request:

- **Correctness:** requirement coverage, edge cases, error handling.
- **Embedded:** memory map, stack use, timing, interrupt safety, power loss.
- **Security:** authentication and authorization, secrets, input validation, replay.
- **Concurrency:** thread map, signal flow, locking.
- **UI:** states and feedback, responsiveness, accessibility.
- **Data:** file and message formats, compatibility with older versions, migration.
- **Networking:** timeouts, retries, offline behaviour.
- **Dependencies:** new libraries and their licences.
- **Diagrams:** block, sequence, class, state machine, chosen only when they shorten the review.

### Confirmation with the user

The main session always shows the proposal before implementation and names what differs from the reviewer’s usual plan, for example: “Added replay protection, because this change adds a network command. Dropped the class diagram: three small classes.” The reviewer can add or drop points and change depth per part; that answer goes into the profile.

### Review size and cost

Each review point carries a rough size: quick, medium or deep, never minutes, because minute estimates look precise and are usually wrong. The plan shows the total size so the reviewer can trim a plan that is too heavy for a small change.

Token counts are not shown per point. Diagrams and reading code cost little; the real cost is evidence the implementer must collect while coding, such as recording every allocation for a memory map. The manager flags only those points as “adds implementation work” and asks before keeping them.

## Review coverage

Coverage shows the reviewer what was checked and, just as important, what was not. The manager shows planned coverage when it proposes the plan, before any code; the report shows actual coverage right after the deviations.

### Three views

- **Headline:** the share of changed lines inside at least one review point or its test, drawn as a ring: green at 80% and above, amber from 50%, red below 50%.
- **By code area:** one bar per module or folder with its percentage, and the files no review point reaches.
- **By concern:** memory, timing, concurrency, security, error handling, UI states, accessibility and compatibility, each marked covered, skipped on purpose, or not covered.

Example for the onboarding change, reviewed as an embedded specialist, 89% overall:

| Code area | Coverage | Not reached |
| --- | --- | --- |
| Firmware: motor and limit | 100% | — |
| Firmware: Bluetooth and commands | 100% | — |
| App: Bluetooth link | 100% | — |
| Build and config | 60% | `fw/config.h` |
| App: button and screen | 53% | `app/TreatController.cpp` |

### Two kinds of gap

| Gap | Meaning | Example | Shown as |
| --- | --- | --- | --- |
| Skipped on purpose | A decision, with its reason recorded | Security on a script that only runs on the reviewer’s laptop; accessibility while the app is at skim depth | Grey, with the reason |
| Not covered | Nobody decided | `fw/config.h` with treat size and motor speed; old app versions talking to new firmware | Yellow, and listed among the hotspots |

A not-covered gap is where the reviewer should look first. The manager either proposes a point for it or asks the reviewer to mark it as skipped on purpose.

### How it is measured

- **Planned coverage** uses the files and symbols the manager expects each review point and test to reach.
- **Actual coverage** uses the anchors the implementer recorded as evidence in `decisions.md`, confirmed by the check script, and the code exercised by tests the plan pairs with review points.
- **Limit:** coverage means a line was in scope of a review point, not that it was reviewed well. 100% is not the goal; a short plan with explained gaps is better than a padded one.

## Implementer: evidence and deviations

The implementer records two things in `decisions.md` as it works, not at the end.

- **Evidence per review point.** If the plan asks for an allocation map, the implementer records each allocation, its size and the reason when it writes the code. This makes the report cheap to write and hard to make up after the fact.
- **Deviations from the design.** Whenever it changes approach mid-implementation, it logs what the plan said, what it did instead, and why. The report lists deviations first, because code that departs from the agreed design is where bugs most often hide.

A deviation that touches a review point, such as a new network path the security points do not cover, sends the plan back to the review manager before implementation continues.

## Concepts and working files

Five files per change carry the work from plan to review, in `.lgtm/<branch>/`, gitignored by default so production code is untouched. One more file per reviewer holds the review profile.

| File | Written by | When | Holds |
| --- | --- | --- | --- |
| `plan.md` | Designer, with the user | Planning | Requirements as `REQ-nn`, decisions with reasons, risks, reuse decisions |
| `review-plan.md` | Review manager, confirmed by the user | Before implementation | Tests, review points with depth per part, evidence each point needs |
| `decisions.md` | Implementer | During implementation | Anchors (`file::symbol`), approach, rejected options, evidence per review point, deviations from the design |
| `check.json` | Check script | After implementation | Coverage, anchors that do not resolve, untraced changes, duplication candidates, missing evidence |
| `tour.md` | Report writer, fresh context | End of the change | The report the reviewer opens |
| `~/.lgtm/profile.md` | Onboarding, feedback, manager | Ongoing | The reviewer’s expertise, domains, preferred depth, and points they value or skip |

**Why fresh contexts.** Two roles run without the implementer’s context. The review manager judges the design before code exists to bias it. The report writer locates every requirement in the code on its own; where it cannot, or where it disagrees with the log, that disagreement is itself a review flag. Only the implementer knows *why* each choice was made, so it records that in `decisions.md` while it works.

**Anchors instead of in-code tags.** Requirement IDs are recorded against `file::symbol` in the log, not as comments in the source. This keeps the reviewed code identical to the merged code. Keeping in-code tags for long-term traceability is an open question.

## End-to-end workflow

The review is planned before the code exists: the designer agrees the behaviour with the user, and the review manager decides what will be checked and how before the implementer starts.

*Diagram: The review manager plans the review before any code is written (Code Tour workflow · 6 stages, 5 working files and a reviewer profile)*

Two loops keep the plan honest. A deviation that touches a review point goes back to the manager before coding continues. Feedback after each review updates the reviewer’s profile, which shapes the next review plan.

## Functional requirements

The first version needs the plan, the decision log and the fresh-context tour; the mechanical checks follow once the format has proven useful. IDs carry the stage: P plan, I implement, C check, T tour.

| ID | Requirement | Phase |
| --- | --- | --- |
| CT-P-01 | Each agreed requirement gets a stable ID (`REQ-nn`), a one-line behaviour and an observable acceptance note. | Short-term |
| CT-P-02 | Before planning a new component (widget, model, delegate, helper), the agent searches the codebase for an existing one and records *reuse* or *new, because ...* per requirement. | Short-term |
| CT-I-01 | While implementing, the agent records per requirement: entry point and anchors (`file::symbol`), approach taken, alternatives rejected, and anything it was unsure of or simplified. | Short-term |
| CT-I-02 | Every new class, widget or helper appears in the decision log as new or reused, with the requirement it serves. | Short-term |
| CT-I-03 | The implementing agent cannot finish the session while a requirement in the plan has no decision-log entry. | Mid-term |
| CT-C-01 | A script verifies that every requirement has an anchor, every anchor resolves to an existing symbol, and every anchor is in the diff or called from it. | Mid-term |
| CT-C-02 | The script lists changed files that no requirement anchors (untraced changes). | Mid-term |
| CT-C-03 | The script lists duplication candidates: new types sharing a base class or name pattern with existing ones, and near-duplicate code blocks. | Mid-term |
| CT-T-01 | A separate agent with a fresh context writes the tour from the plan, the diff, the decision log and the check report. | Short-term |
| CT-T-02 | Per requirement, the tour gives the entry point, the steps in execution order (`file::symbol` plus one line each), the reasoning, new versus reused components, and flags. | Short-term |
| CT-T-03 | Where the tour-writer cannot locate a requirement, or its location differs from the decision log, it says so instead of guessing. | Short-term |
| CT-T-04 | The tour opens with a short change summary, a coverage table and the review hotspots, in priority order. | Short-term |
| CT-T-05 | Every location in the tour is a path with a line number that opens in the editor or the merge request view. | Mid-term |
| CT-T-06 | The tour can run in CI on each merge request and be posted as its description or a comment. | Long-term |

Review manager, deviations, feedback and onboarding (M manager, D deviations, F feedback, O onboarding):

| ID | Requirement | Phase |
| --- | --- | --- |
| CT-M-01 | After design and before code, a review manager in a fresh context writes `review-plan.md` from `plan.md`, the reviewer’s profile and the parts the change touches. | Short-term |
| CT-M-02 | For each risk, the plan says whether it is checked by a test, a review point, or both. | Short-term |
| CT-M-03 | Each review point names the evidence the implementer must record. | Short-term |
| CT-M-04 | Depth (skim, standard, specialist) is set per part of the change. | Short-term |
| CT-M-05 | The main session shows the plan to the user, names what differs from the usual plan and why, and records additions and removals in the profile. | Short-term |
| CT-D-01 | The implementer logs every deviation from the design: what the plan said, what it did, and why. | Short-term |
| CT-D-02 | A deviation that touches a review point returns the plan to the review manager before coding continues. | Mid-term |
| CT-D-03 | The report lists deviations before any other section. | Short-term |
| CT-F-01 | After a review, the user rates each review point in one tap: useful, not useful, or something was missing. | Short-term |
| CT-F-02 | `/review-feedback` runs a short retro at any time and shows what it changed in the profile. | Mid-term |
| CT-F-03 | The manager uses passive signals as feedback: points opened, skipped or commented on. | Mid-term |
| CT-O-01 | `/lgtm-init` walks the user through a built-in example and builds the first profile from their choices. | Short-term |
| CT-O-02 | The user can skip onboarding or run it on their own task instead. | Short-term |
| CT-O-03 | After a bug fix, LGTM, Actually asks whether a review point should have caught it, and records the answer. | Mid-term |

Review coverage, size and cost (C coverage):

| ID | Requirement | Phase |
| --- | --- | --- |
| CT-C-04 | The review plan shows planned coverage: overall share of changed lines, per code area, and per concern. | Short-term |
| CT-C-05 | Every gap is either skipped on purpose, with a recorded reason, or not covered; not-covered gaps appear among the hotspots. | Short-term |
| CT-C-06 | The report shows actual coverage from recorded evidence and the check script, right after the deviations. | Mid-term |
| CT-M-06 | Each review point has a size (quick, medium, deep); points whose evidence adds implementation work are flagged before the user confirms. | Short-term |

## Non-functional requirements

The tour earns its place only if reading it is faster than reading the diff, so length and honesty matter more than completeness. The numeric limits below are starting targets to tune after the first trial.

- **Short.** At most 7 steps per requirement and 2 sentences of reasoning; the whole tour readable in about 10 minutes for a change of around 20 files.
- **Honest.** The tour never states a location the tour-writer has not opened. Unknowns and disagreements are labelled, never smoothed over.
- **Traceable reasoning.** Every “why” in the tour comes from `decisions.md` and is marked as such; the tour-writer does not invent rationale.
- **Low overhead.** The decision log adds a few lines per requirement to the implementing agent’s work and needs no extra prompting from the user.
- **Non-intrusive.** No changes to production code or build files by default; all working files stay in `.lgtm/`.
- **Local.** Runs on the developer’s machine or in the existing CI; no external services beyond Claude Code itself.
- **Repeatable.** Re-running `/tour` on the same branch regenerates the tour from the current state.
- **Language fit.** Works on a C++/Qt/QML repository first; the check script uses Python 3 and standard tools (`git`, `ctags` or `clangd`, a copy-paste detector).

## Architecture in Claude Code

The tool is five skills, two subagents, one script and one hook, all checked into the repository under `.claude/`; only the reviewer’s profile lives in the home folder. Judgement lives in the skills and subagents; anything that must happen every time lives in the script and the hook, because a skill is an instruction the agent may skip and a hook is not.

| Component | Path | Mechanism | Role |
| --- | --- | --- | --- |
| `lgtm` | `.claude/skills/lgtm/SKILL.md` | Skill, Claude invokes it when relevant | Design, evidence and deviation conventions; calls the review manager after design |
| `review-manager` | `.claude/agents/review-manager.md` | Subagent with its own fresh context | Writes `review-plan.md` from the plan, profile and catalogue |
| `review-catalogue.md` | `.claude/skills/lgtm/review-catalogue.md` | Skill supporting file | Review points by category and depth, and the evidence each needs |
| `/tour` | `.claude/skills/tour/SKILL.md` | Skill, user-invoked, `context: fork` | Gathers plan, review plan, log, diff stat and check report; hands them to `tour-writer` |
| `tour-writer` | `.claude/agents/tour-writer.md` | Subagent with its own fresh context | Locates each requirement independently and writes the report |
| `/review-feedback` | `.claude/skills/review-feedback/SKILL.md` | Skill, user-invoked | Short retro; updates the profile and shows what changed |
| `/lgtm-init` | `.claude/skills/lgtm-init/SKILL.md` | Skill, user-invoked | Onboarding on the built-in example; writes the first profile |
| `tour_check.py` | `.claude/skills/tour/scripts/tour_check.py` | Script, called by `/tour` and the hook | Mechanical checks, including missing evidence; writes `check.json` |
| Stop hook | `.claude/settings.json` | Hook on the `Stop` event | Keeps the implementer working while a requirement or review point has no log entry |

### `lgtm` skill

Loaded by Claude during planning and implementation. It only sets conventions, so it stays short.

```markdown
---
name: lgtm
description: Conventions for planning and implementing a multi-file change so it can be reviewed with a tour. Use when planning or implementing a feature that touches several files.
---

## Planning
Write .lgtm/<branch>/plan.md. For each agreed behaviour:
- REQ-nn, a one-line behaviour, an acceptance note
- Reuse: search for existing widgets, models, delegates and helpers first.
  Record "reuse <symbol>" or "new, because <reason>".

## While implementing
After finishing each REQ, append to .lgtm/<branch>/decisions.md:

### REQ-nn
- Entry: <file>::<symbol>
- Path: <file>::<symbol> -> <file>::<symbol> -> ...
- Approach: <one or two sentences>
- Rejected: <alternative> because <reason>
- Unsure or simplified: <item, or none>
- New: <symbols> | Reused: <symbols>

Write each entry when the REQ is done, not at the end of the session.
```

### `/tour` skill

Invoked by the user. Lines starting with `!` run before the subagent sees the prompt, so the inputs arrive already inlined. A missing plan makes the first `cat` fail, which aborts the skill: no plan, no tour. The base branch is `main` here and should become a setting.

```markdown
---
name: tour
description: Write a reviewer's tour of the current branch.
disable-model-invocation: true
context: fork
agent: tour-writer
background: false
---

Branch: !`git branch --show-current`

## Plan
!`cat .lgtm/$(git branch --show-current)/plan.md`

## Decision log
!`cat .lgtm/$(git branch --show-current)/decisions.md`

## Changed files
!`git diff --stat main...HEAD`

## Check report
!`python3 "${CLAUDE_SKILL_DIR}/scripts/tour_check.py" --base main || true`

## Task
Write .lgtm/<branch>/tour.md following [tour-format.md](tour-format.md).
Then reply with the hotspots section only.
```

### `tour-writer` subagent

Starts with a fresh context: it sees the inputs above and the project’s CLAUDE.md, never the implementing session. It may write only the tour.

```markdown
---
name: tour-writer
description: Writes a review tour from a plan, decision log and diff. Used by /tour.
tools: Read, Grep, Glob, Bash, Write
---

You did not write this change. A reviewer will use your tour to find
their way through it.

For each REQ in the plan:
1. Find the entry point and follow the runtime path yourself (Read,
   Grep, git diff). Open every file you cite.
2. Compare with the anchors in the decision log. If they differ, or you
   cannot find the behaviour, write "FLAG:" and say what you found.
3. Take the reasoning only from the decision log. Never invent it.
4. List new versus reused components; flag new ones that resemble
   existing ones.

Write only .lgtm/<branch>/tour.md. Do not edit source files.
```

### `review-manager` subagent

Runs after design. It cannot ask the user questions, so it returns a proposal that the main session confirms.

```markdown
---
name: review-manager
description: Plans the review of a change from its design. Used by lgtm after planning.
tools: Read, Grep, Glob, Write
skills: lgtm
---

You plan how a change will be verified. You have not seen its code.

Read .lgtm/<branch>/plan.md, ~/.lgtm/profile.md and
review-catalogue.md. Then:
1. Split the change into parts (firmware, app UI, script, ...).
2. For each risk in the plan: a test, a review point, or both.
3. Set depth per part from the profile and the risks.
4. For each review point, name the evidence the implementer must record.
5. Prefer few points. Every point must change what the reviewer does.

Write .lgtm/<branch>/review-plan.md. Reply with a short summary
that names what differs from the profile's usual plan, and why.
```

### `/review-feedback` skill

```markdown
---
name: review-feedback
description: Give feedback on LGTM, Actually reviews and update the review profile.
disable-model-invocation: true
---

Review profile: !`cat ~/.lgtm/profile.md`
Last review plan: !`cat .lgtm/$(git branch --show-current)/review-plan.md`

Ask three short questions: what helped, what was noise, what was missing.
Update ~/.lgtm/profile.md. Then list each change in one line,
for example "Dropped class diagrams for changes under 5 files".
```

### Stop hook

Runs when the implementing agent tries to finish. The script exits 0 when the branch has no `plan.md`, so ordinary sessions are unaffected, and exits 2 with the missing `REQ` IDs otherwise, which sends Claude back to complete the log. Claude Code limits repeated blocks, so a stuck session still ends.

```json
{
  "hooks": {
    "Stop": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "python3 \"$CLAUDE_PROJECT_DIR\"/.claude/skills/tour/scripts/tour_check.py --log-coverage-only"
          }
        ]
      }
    ]
  }
}
```

References: [skills](https://code.claude.com/docs/en/skills.md), [subagents](https://code.claude.com/docs/en/sub-agents.md), [hooks](https://code.claude.com/docs/en/hooks-guide.md).

## Tour format

The tour reads top-down: what changed, what to look at first, then one walk per requirement in the order the code runs. `tour-format.md` holds this template.

1. **Header**: change name, file count, requirement count, one or two sentences on what the change does.
2. **Deviations**: every departure from the design, with its effect and how it was handled.
3. **Review coverage**: the ring, coverage by code area and by concern, and the not-covered gaps.
4. **Hotspots**: flags, writer disagreements, not-covered gaps, duplication candidates, items the implementer marked unsure.
5. **Per review point and requirement**: entry point; numbered steps as `path:line symbol` plus one line; the evidence; reasoning quoted from the decision log; flags.

An illustrative example for a Qt change, with invented names:

```markdown
# Tour: waypoint-editing (12 files, 3 requirements)

Adds delete and reorder actions to the waypoint table and keeps the
map in sync.

## Coverage
| REQ    | Behaviour                                | Located | Flags |
| REQ-01 | Delete removes the selected waypoint     | yes     | 0     |
| REQ-02 | Drag to reorder updates sequence numbers | yes     | 1     |
| REQ-03 | Map redraws after any change             | partly  | 1     |

## Hotspots
1. REQ-03: map refresh happens in two places; the log names one. FLAG
2. REQ-02: new RowDragDelegate resembles the existing
   WaypointItemDelegate. Possible duplicate.

## REQ-01 Delete removes the selected waypoint
Entry: qml/WaypointPanel.qml:142, Delete button onClicked
1. qml/WaypointPanel.qml:142: calls controller.removeSelected()
2. src/mission/WaypointController.cpp:88 removeSelected(): reads the
   selection model, emits removeRequested(index)
3. src/mission/MissionModel.cpp:210 removeWaypoint(): beginRemoveRows /
   endRemoveRows
4. src/map/MissionLayer.cpp:57 onRowsRemoved(): drops the marker

Why (decision log): the controller emits a signal instead of calling
the model, so the panel does not depend on the model. Rejected:
removing in QML, because the undo stack lives in C++.
New: none. Reused: MissionModel, MissionLayer. Unsure: none.
```

## Onboarding

`/lgtm-init` builds the first review profile by walking the user through one built-in example instead of asking them to describe themselves. The [onboarding example page](https://claude.ai/artifact/6zH4aFy84TEAxKRw9rzXFQ) shows the flow; its names and numbers are invented.

The example is one small feature: **tap “Give treat” in a phone app, and a dog treat dispenser drops one treat.** It is small enough to follow in about five minutes, yet it has three parts that need very different review:

| Part | Why it is in the example | Typical review points |
| --- | --- | --- |
| Dispenser firmware | Tight memory, a motor that must stop, power loss | Motor state machine and timeout, allocation map, interrupt safety, daily limit |
| Command security | Only family phones may give treats | Signed commands and key storage, replay protection, pairing, malformed messages |
| App button | What the user sees and can do | Feedback states, double tap, signal flow, accessibility |

1. **Start.** The user picks the example, their own task, or skips setup (a standard-depth profile).
2. **Design.** The designer asks four questions with suggested answers and writes five requirements with their risks.
3. **Review manager.** The user says who is reviewing (embedded specialist, app developer, generalist, or “I just want it to work”). The manager sets a depth per part and proposes review points, each with its test or evidence; the user adds or drops points. The manager also keeps its own minimums, for example security at standard depth because the change adds a command channel, and explains when it does.
4. **Report.** A sample report for the chosen points, opening with a deviation: the implementer saved the daily counter hourly instead of on every treat, so the manager added a power-loss review point.
5. **Feedback.** One tap per point: useful, noise, or missing something.
6. **Profile.** The choices and feedback are written to `~/.lgtm/profile.md`, and the page shows what the manager learned.

A short contrast closes the manager step: the same manager on a 30-line Python script that exports treat history gives one review point, the output format.

After onboarding the profile keeps changing: through the one-tap question after each review, through `/review-feedback`, and through plain instructions such as “stop giving me memory maps for scripts”.

## Output customization

The reviewer chooses how the report looks; the review manager chooses what it covers. Profiles below are starting presets: onboarding picks one, and feedback refines it into the reviewer’s own profile. Format choices go into `.lgtm/config.yml`, and a flag on `/tour` can override them for one change.

- **Format.** HTML for a click-through page with drawn diagrams; Markdown for a merge request description, with diagrams as Mermaid.
- **Profiles.** Defaults for artifacts and concerns, chosen by what the reviewer is looking for:

| Profile | Artifacts | Concerns |
| --- | --- | --- |
| Quick skim | None; coverage, hotspots and walkthrough only | None |
| Architecture | Block diagram, sequence, signal map | None |
| Performance and memory | Sequence, signal map | Memory allocation, thread safety |
| Traceability | Block diagram, trace matrix (requirement to code to test) | Error handling |

- **Concerns.** Questions the review must answer, asked during planning, for example “where is memory allocated, and why the heap?”. The manager turns each into review points with evidence.
- **Suggested artifacts.** The manager proposes diagrams based on the change and says why: a sequence diagram when work crosses threads or devices, a state machine for a motor or protocol, no class diagram when classes are few and flat.
- **Size and cost.** Review size per point and in total (quick, medium, deep), and a flag on points whose evidence adds implementation work.

```yaml
# .lgtm/config.yml
format: html            # html | markdown
profile: performance
artifacts: [sequence, signal-map]
concerns:
  - memory-allocation   # "Where is memory allocated, and why the heap?"
  - thread-safety
suggest_artifacts: true
estimates: true
limits:
  steps_per_requirement: 7
  reasoning_sentences: 2
```

New functional requirements:

- **CT-P-03:** Planning asks for review concerns and records them in `plan.md`.
- **CT-I-04:** The implementing agent records evidence for each concern in `decisions.md`.
- **CT-T-07:** The report follows `config.yml` for format, and lists any suggested artifacts with a reason.
- **CT-T-08:** The report shows review coverage before the hotspots.

All four fit the short-term trial.

## Verification checks

`tour_check.py` checks that the tour’s claims point at real code; it does not judge whether the code is correct. A failing check becomes a hotspot in the tour, not a build failure, until the trial shows the checks are reliable.

| Check | How | A failure means |
| --- | --- | --- |
| Log coverage | Every `REQ` in `plan.md` has a section in `decisions.md` | The implementer skipped a requirement or its log entry |
| Anchors resolve | Each `file::symbol` exists, using `ctags` or `clangd` symbol lookup | The log points at something that is not there |
| Anchors in the change | Each anchor is in `git diff` or reachable from a changed symbol | The requirement may be implemented elsewhere, or not at all |
| Untraced changes | Changed files not covered by any anchor or path | Work the plan did not ask for, or a missing requirement |
| Structural duplicates | New classes sharing a Qt base class (for example `QStyledItemDelegate`, `QAbstractTableModel`) or a name pattern with existing ones | A candidate for reuse; the reviewer decides |
| Copy-paste duplicates | A copy-paste detector such as PMD CPD on changed C++ files | Near-identical code; renamed copies may still slip through |
| Writer disagreement | `tour-writer` locates each requirement before reading the log, then compares | Either the log or the tour-writer is wrong; both are worth a look |

The last check is done by the subagent rather than the script, which is the main reason the tour is written in a fresh context.

## Feedback and learning

Feedback reaches the review manager at natural moments, so the reviewer never has to remember to give it.

| Channel | When | Effort | What it changes |
| --- | --- | --- | --- |
| One-tap rating | Right after a review | About 10 seconds | Per point: useful, noise, missing something |
| Passive signals | During review | None | Points opened, skipped or commented on |
| Plain instruction | Any time | One sentence | A standing rule, such as “no memory maps for scripts” |
| `/review-feedback` | When the reviewer has real thoughts | A few minutes | Short retro: what helped, what was noise, what was missing |
| Bug-after-merge check | When a bug is fixed | One question | Whether a review point should have caught it |

Every channel updates `~/.lgtm/profile.md`, not general memory, and the manager says back what it changed, for example “Dropped class diagrams for changes under 5 files”. The reviewer can read and correct the profile at any time.

## Measuring success

LGTM, Actually works if review gets faster without letting more bugs through. Track these per change, starting with the trial:

- **Review time:** minutes from opening the report to approval, against the manager’s estimate.
- **Escaped bugs:** bugs found after merge, each classified by the bug-after-merge check: a review point existed and was missed (the report was unclear), or no point existed (the manager chose wrong).
- **Noise:** share of review points rated noise or skipped. A rising share means the manager picks too much.
- **Report accuracy:** steps or anchors that pointed at the wrong code.
- **Deviations caught:** deviations logged versus deviations found by the reviewer that were not logged.

## Roadmap

Start with the smallest version that tests the core question: does reading the tour first make review of a big AI-written change faster?

**Short-term: trial on real changes**

- Write the `lgtm` skill with design, evidence and deviation conventions, and the review catalogue.
- Write the `review-manager` and `tour-writer` subagents and the `/tour` skill.
- Build `/lgtm-init` with the treat dispenser example and the first profile.
- Run on three real changes; the reviewer confirms each review plan and reads the report before the diff.
- Exit criteria: no mislocated steps, review time at or below the estimate, and the reviewer prefers starting from the report.

**Mid-term: make it dependable**

- Add `tour_check.py` with log coverage, anchor resolution, untraced changes and missing evidence.
- Add the Stop hook, and send deviations that touch a review point back to the manager.
- Add the one-tap rating, passive signals and `/review-feedback`.
- Add duplication candidates and clickable locations.

**Long-term: make it part of the workflow**

- Run `/tour` in CI with `claude -p` on each merge request and post the report there.
- Add the bug-after-merge check and the success metrics dashboard.
- Support team profiles alongside personal ones, for shared review standards.
- Package the skills, subagents and script as a plugin for other repositories.

## Risks

The main risk is a confident tour that points at the wrong code, because the reviewer then trusts it more than the diff.

| Risk | Mitigation |
| --- | --- |
| A step names the wrong location | Anchors resolved by the script; fresh-context writer locates independently; every step is a clickable path |
| Reasoning written after the fact to sound plausible | Log entries written per requirement as it is finished; the tour quotes the log and marks it as the implementer’s account |
| Implementing agent skips the log | Stop hook blocks finishing while a requirement has no entry |
| Tour grows into another wall of text | Step and sentence limits in `tour-format.md`; hotspots first |
| Duplication heuristics produce noise | Reported as candidates for the reviewer, never as failures |
| Tour taken as proof of correctness | The tour states that it is a reading guide; tests and review still decide |
| Skill text costs context in every session | `lgtm` kept short; `/tour` loads only when invoked |

## Open questions

- Should the review manager run on a different model from the implementer for a more independent view?
- Which manager minimums are fixed (such as security for new command channels) and which can a profile override?
- How should personal and team profiles combine when a team has its own review standard?
- Keep requirement IDs as comments in the code after merge, or only in the decision log?
- Commit `.lgtm/` with the branch, or keep it local and paste the report into the merge request?
- How to define “the change” when one plan spans several merge requests?
