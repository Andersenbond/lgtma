# Changelog

All notable changes to the LGTM, Actually plugin (`lgtma`). Versions follow
`plugins/lgtma/.claude-plugin/plugin.json`. Planned work is in
[docs/plan-v0.3.md](docs/plan-v0.3.md) and [ROADMAP.md](ROADMAP.md).

## [Unreleased]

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
- **The profile has `levels:` per kind of risk**, plus presets (embedded specialist, app
  developer, generalist, just wants it to work). Profiles with the older `depth:` still
  work, and `levels:` is added next to it.
- **The workflow defers to the user's own coding rules.** `CLAUDE.md`, other skills and
  plugins (test-first, minimalism, plan-then-execute) keep deciding how code is written,
  including the order of work. Each step is still logged right after it is done. `plan.md`
  sits beside any implementation plan the user's own skills make and does not replace it.
- Review feedback, the tour format and setup are updated to the kinds of risk.

### Added

- `docs/ui-design.md` and mockups in `docs/ui/`: the agreed design for confirmation, run
  flavours, report analyses, deviations, the report, feedback, design questions and setup.
- `docs/plan-v0.3.md`: the plan for the next version, including the "How we got here"
  decision trail.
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
