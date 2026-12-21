# Changelog

All notable changes to the LGTM, Actually plugin (`lgtma`). Versions follow
`plugins/lgtma/.claude-plugin/plugin.json`. Planned work is in
[docs/plan-v0.4.md](docs/plan-v0.4.md) and [ROADMAP.md](ROADMAP.md).

## [Unreleased]

### Changed

- **The tour is now a report in six tabs** (Priorities, How it works now, Code tour,
  Questions, How we got here, Full record). It opens with a verdict and the findings in
  four tiers (must fix, should fix, worth knowing, paper trail), each told once as numbered
  steps with its fix. Plain words in the reading tabs; ids only in Full record.
- **The tour writer runs the project's tests once and proves its findings** with a failing
  test per must-fix and should-fix finding, in `.lgtm/<branch>/repro/`. A finding whose test
  passes is dropped.
- **Decision points in the code tour and the decision map**: choices are tagged stated at
  the time, inferred by the tour or not recorded, with what they were chosen over. The page
  draws them as an animated map with filters, from an `lgtm-decisions` block in `tour.md`.
- **The page** (`view.html`) shows a 0.4 tour with tabs, finding cards, count tiles, a
  question list with verdict buttons (Looks right, Needs a change, Not sure) and Copy for
  chat. Review plans and older tours keep the previous layout.
- `/lgtma:review-feedback` accepts the verdicts pasted from the page.

### Added

- `docs/ui/sample-tour-v2/`: a hand-written 0.4 tour of the nudge change and its page.

## [0.3.0] - 2026-12-21

### Changed

- **Depth is set per kind of risk, not per part of the code.** Kinds: time logic, data
  safety, things happening at once, security, error handling, screen states, accessibility,
  memory, reuse, plus hardware, outside services and dependencies when the change touches
  them. Levels: off, quick look, normal, close. The review catalogue, review plan template
  and review manager use the new kinds and levels. Each review question has a `Kind:` line,
  and per-part depth is now worked out from the kinds.
- **Confirmation is plain text with reply words** instead of AskUserQuestion pop-ups, for
  example "data safety normal, drop 9, test 2". Manager minimums need a reason, and a
  second yes from the user, before they can be lowered.
- **The confirmation is shown as markdown that reads well in the terminal and the desktop
  app**: a title, a summary line, each kind of risk in bold with its questions as bullets,
  then gaps, left-out questions and out-of-scope ideas, each with the reply word that
  changes it. No code block, tables or level bars. Setup (`/lgtma:lgtm-init`) uses the same
  style and no longer gives time estimates.
- **The profile has `levels:` per kind of risk**, plus presets (embedded specialist, app
  developer, generalist, just wants it to work). A profile from 0.2 (`depth:` per kind of
  part) is converted once, on the first run: the proposed levels are shown for an `ok`, and
  the old block is kept as a comment.
- **The workflow defers to the user's own coding rules.** `CLAUDE.md`, other skills and
  plugins (test-first, minimalism, plan-then-execute) keep deciding how code is written,
  including the order of work. Each step is still logged right after it is done. `plan.md`
  sits beside any implementation plan the user's own skills make and does not replace it.
- Review feedback, the tour format and setup are updated to the kinds of risk. The setup
  example (the treat dispenser) now proposes questions per kind of risk and is confirmed
  with the same reply words as a real run.
- **Tour hotspots are ranked by what the user would suffer**: must fix (a broken promise
  or lost data), should fix (rare, no recovery), worth knowing, then the paper trail.
  Before, a missing screenshot could outrank a lost reminder.
- **Stricter deviation rules for the implementer.** Building less than a requirement's
  acceptance line is always a deviation, and planned evidence that was not produced always
  touches its review question, so it goes back to the review manager. "Before you finish"
  is now a checklist per review question and requirement.
- **Review plan length budgets raised** (small about 75 lines, medium about 140, large
  about 230), to make room for the Assuming line, "Fails if" lines and the left-out list.
- **Manager minimums are a floor feedback cannot lower.** Learned levels and
  `never-include:` give way to a minimum when a change triggers it. Data safety now has a
  minimum of quick look whenever a change alters what is saved, on any platform (normal,
  with a power-loss point, on a device).

### Added

- **How we got here: the decision trail.** The reviewer can see how the change got its
  shape and overrule it.
  - `plan.md` Decisions record each design question, the option chosen and who chose it,
    and the options not picked with their reasons.
  - The implementer logs **Choice** entries (`CH-nn`) in `decisions.md` for choices a
    reviewer would question: what was chosen, what else was actually weighed ("none
    weighed" is allowed), and why. They go in the same edit as each step's log.
  - The review manager lists **Considered, left out** (`L1`...): candidate questions it
    did not keep, with the reason. `add L2` at confirmation brings one back.
  - The tour has a **How we got here** section: design decisions, choices (each checked
    against the code where it can be: `checked: holds`, a FLAG, or `not checkable`),
    shortcuts to revisit, and what the manager and the tour writer left out.
  - `/lgtma:review-feedback` asks once whether the user disagrees with a choice or wants a
    left-out item checked.
- **Concrete failure cases.** Every risk in `plan.md`, every review question (`Fails if:`)
  and every tour hotspot names a situation and its wrong result. Candidates without one are
  left out, with that reason, instead of padding the plan.
- **Assuming line.** The review manager states what its levels rest on (users, load, where
  data lives, what is trusted). It is shown at confirmation and corrected with
  `assume <text>`.
- **`ran:` evidence.** Evidence can be a command that was run and what it printed, besides
  a test or a manual check. The tour shows it as "ran, as stated".
- **Bug fixes reproduce first.** A bug-fix REQ records the reproduction before the edit and
  the same reproduction passing after.
- **Revisit when.** Shortcuts and simplifications in deviations and "Unsure or simplified"
  name what would make them wrong.
- **Resuming.** The phase line shows an implementation in progress. The lgtm skill then
  reads the working files, says where the work stands and continues, without re-running
  the review manager unless the plan changed.
- `docs/ui-design.md` and mockups in `docs/ui/`: the agreed design for confirmation, run
  flavours, report analyses, deviations, the report, feedback, design questions and setup.
- `docs/plan-v0.4.md`: the plan for the next version: report v2 (findings ranked by user
  impact, how it works now, a code tour with decision points, proof tests, the decision
  map, report profiles) and a listen-only mode, with lessons from the first full run.
- `docs/ui/report-v2.html`: the report v2 mockup, built from the nudge run, with the decision
  map and a planned/listen switch.
- `docs/ui/report-views.html`: the catalogue of report views and up to 3 report profiles.
- README: what each file holds now, reply words, resuming, and "your code stays yours".
- This changelog.

## [0.2.1] - 2026-12-19

### Added

- "The code stays yours" in the implementing guide. The workflow never puts REQ, RP or DEV
  ids in code, comments, test names or commit messages, and adds no code just to make
  evidence easier to show. The link from a requirement to its test lives in
  `decisions.md` (`Tests:` and `Test:` lines).

## [0.2.0] - 2026-12-19

### Added

- HTML views. `render.sh` turns `review-plan.md` and `tour.md` into `.html` pages
  (`view.html`): foldable sections, a side menu, status pills, Mermaid diagrams, and light
  and dark themes. The skills print an "Open:" link.

### Changed

- Plain wording. Each review point is titled as a plain question of 12 words or fewer,
  with an "In short" line for the technical name. Depth is said as quick look, normal
  check or close check. No time estimates.
- The tour shows at most 7 numbered hotspots (FLAG and "Not covered" are always numbered),
  with the rest under "Minor". Evidence per review point is at most 4 bullets or one table.

## [0.1.4] - 2026-12-19

### Changed

- The review manager keeps to its size budget: user concerns count inside it, and a
  re-plan keeps the same budget. It cuts in a fixed order and states the line count and
  the reason when it has to go over.
- The branch question names the user's repository and says this plugin's own folder never
  changes.

## [0.1.3] - 2026-12-19

### Fixed

- Feedback entries are labelled with the change (a slug of the plan title), not the branch
  name, so work on `main` no longer shows up as "main".

## [0.1.2] - 2026-12-19

### Fixed

- The tour diff was empty when the work was committed on the base branch. `plan.md` now
  records the base commit. When it has none, `gather.sh` falls back to the last commit
  before `plan.md` was written.

## [0.1.1] - 2026-12-19

### Fixed

- `/lgtma:tour` and the other skills failed with "Shell command permission check failed".
  The skills now declare `allowed-tools` for their own scripts.

## [0.1.0] - 2026-12-18

### Added

- First release, Stage 1 of the roadmap: the `lgtm` skill (design, plan, review manager,
  confirmation, implementation log), the review manager and tour writer agents,
  `/lgtma:tour`, `/lgtma:review-feedback`, `/lgtma:lgtm-init`, and the plugin marketplace.
