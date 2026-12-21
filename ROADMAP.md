# Roadmap

Stages are defined by what you can do at the end of each one. Requirement IDs refer to
[docs/requirements-and-design.md](docs/requirements-and-design.md).

## Stage 1 — Plan the review, get a tour (current)

A loop you can trial on real changes.

- **Plan.** The `lgtm` skill runs the designer step: questions with suggested answers, then
  `.lgtm/<branch>/plan.md` with `REQ-nn`, acceptance notes, reuse decisions, risks, review
  concerns and the parts of the change. (CT-P-01, CT-P-02, CT-P-03)
- **Review manager.** A fresh-context subagent writes `review-plan.md`: parts and depth,
  test and/or review point per risk, evidence per point, size per point, "adds implementation
  work" flags, planned coverage (estimated) by area and concern, gaps, suggested diagrams.
  (CT-M-01…04, CT-M-06, CT-C-04, CT-C-05)
- **Confirmation.** The main session shows the proposal, names what differs from the usual
  plan, applies your changes, records them in the profile and marks the plan
  `Status: confirmed`. (CT-M-05)
- **Implementation log.** The implementer appends per-REQ entries, evidence per review point
  and deviations to `decisions.md` as it works. A deviation that touches a review point goes
  back to the manager (instruction only; enforced in Stage 2). (CT-I-01, CT-I-02, CT-I-04,
  CT-D-01)
- **Tour.** `/lgtma:tour` has a fresh-context subagent write `tour.md`: header,
  deviations, coverage, hotspots, then one walk per review point and requirement, with
  writer-disagreement flags. Markdown only. (CT-T-01…04, CT-T-07 partly, CT-T-08, CT-D-03)
- **Feedback.** `/lgtma:review-feedback`: one-tap rating per review point and an
  optional short retro; updates `~/.lgtm/profile.md` and says what changed. (CT-F-01, CT-F-02)
- **Onboarding.** `/lgtma:lgtm-init`: the treat dispenser example, your own task, or
  skip; writes the first profile. (CT-O-01, CT-O-02)
- **Packaging.** Installable from git as a Claude Code plugin marketplace.

Added in 0.3: levels per kind of risk, confirmation in chat with reply words, the decision
trail ("How we got here"), concrete failure cases, the Assuming line, `ran:` evidence,
resuming. Next, in [docs/plan-v0.4.md](docs/plan-v0.4.md): report v2 (priorities, how it
works, code tour, decision map, report profiles) and a listen-only mode.

Known Stage 1 limits: coverage in the tour is the planned estimate plus what the tour-writer
located, not measured; no mechanical check report; nothing forces the implementer to log.

## Stage 2 — Checked and enforced

- `tour_check.py` writes `check.json`: log coverage, anchors resolve (Universal Ctags when
  installed, otherwise a regex fallback; the method is recorded), anchors in the change,
  untraced changes, missing evidence. (CT-C-01, CT-C-02)
- Actual coverage in the tour from resolved anchors. (CT-C-06)
- Stop hook: keeps the implementer working while a REQ or review point has no log entry;
  enforced only after `review-plan.md` says `Status: confirmed`; honours `stop_hook_active`.
  (CT-I-03)
- Deviation touching a review point blocks until the manager has re-planned. (CT-D-02)
- `.lgtm/config.yml`: base branch, format, limits. (CT-T-07) An offline HTML view (bundled libraries) could follow the Stage 1 view, which needs internet for drawing.

## Stage 3 — Smarter review

- Duplication candidates: shared Qt base class or name pattern; copy-paste detector when
  installed. (CT-C-03)
- Clickable `path:line` locations. (CT-T-05)
- Passive signals: points opened, skipped, commented on. (CT-F-03)
- Bug-after-merge check. (CT-O-03)
- Review time and noise tracking.

## Stage 4 — Team and CI

- `/tour` in CI with `claude -p`, posted to the merge request. (CT-T-06)
- Team profiles alongside personal ones.
- Success metrics dashboard.
