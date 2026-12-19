# LGTM, Actually

Makes the review of an AI-written change a planned step, decided before any code is written.
A review manager reads the design and the reviewer's profile and decides what needs human
judgement and what can be a test. The implementing agent leaves evidence for each review
point as it codes, and a fresh agent turns that evidence into a short tour the reviewer walks
through.

Design: [docs/requirements-and-design.md](docs/requirements-and-design.md) ·
Onboarding flow: [docs/onboarding-example.md](docs/onboarding-example.md) ·
Stages: [ROADMAP.md](ROADMAP.md) (this is Stage 1).

## Install

This repository is a Claude Code plugin marketplace with one plugin, `lgtma`.

```
claude plugin marketplace add <git-url-or-owner/repo>
claude plugin install lgtma@lgtma
```

Or inside a session: `/plugin marketplace add <git-url-or-owner/repo>`, then `/plugin`.
For local development: `claude --plugin-dir ./plugins/lgtma`.

Needs `git` and `bash` (Git Bash on Windows, which Claude Code already uses).


## Example

See [docs/example](docs/example/) for one real run: plan, review plan, decision log and tour, with HTML pages. Demo apps and the run history per plugin version live in the separate `lgtma_demos` repository.

## Use

| Step | Command | What happens |
| --- | --- | --- |
| Once | `/lgtma:lgtm-init` | Onboarding on the treat-dispenser example (or your own task, or skip); writes `~/.lgtm/profile.md` |
| Plan | `/lgtma:lgtm <what to build>` (or just ask for a multi-file feature) | Design questions → `plan.md` → review manager (fresh context) → `review-plan.md` → you confirm |
| Build | (same session) | The implementer logs each REQ, evidence per review point and deviations in `decisions.md` |
| Review | `/lgtma:tour` | A fresh-context tour writer locates every requirement itself, compares with the log, writes `tour.md`, replies with the hotspots |
| After | `/lgtma:review-feedback` | One tap per review point, optional retro; updates your profile and says what changed |

The base branch for the tour is `main`, else `master`, else `origin`'s default. Override it
per repository with `git config lgtm.base <branch>`.

## Files

Per change, in `.lgtm/<branch>/` of the repository (added to `.git/info/exclude`, so neither
production code nor `.gitignore` changes):

| File | Written by | Holds |
| --- | --- | --- |
| `plan.md` | Designer, with you | `REQ-nn`, acceptance, reuse decisions, risks, review concerns, parts |
| `review-plan.md` | Review manager, confirmed by you | Depth per part, tests, review points with evidence and size, planned coverage, gaps |
| `decisions.md` | Implementer, while coding | Anchors (`file::symbol`), approach, rejected options, evidence per point, deviations |
| `tour.md` | Tour writer, fresh context | The report you open before the diff |
| `tour.html`, `review-plan.html` | Render script | The same documents as a styled page with drawn diagrams; open the link the tour or the confirmation step gives you (drawing needs internet) |

Per reviewer: `~/.lgtm/profile.md`.

## Layout

```
.claude-plugin/marketplace.json
plugins/lgtma/
  .claude-plugin/plugin.json
  agents/review-manager.md        fresh-context review planner
  agents/tour-writer.md           fresh-context tour writer
  skills/lgtm/                    conventions, phases, catalogue, templates
  skills/tour/                    /tour: gathers inputs, forks to tour-writer
  skills/lgtm-init/               onboarding, example data, profile template
  skills/review-feedback/         ratings and retro
```

## Differences from the design doc

- Packaged as a plugin, so commands are namespaced (`/lgtma:tour`).
- `/tour` does not inline `decisions.md`; it passes its path so the tour writer locates every
  requirement before reading the log, which makes the writer-disagreement check real.
- The review manager does not preload the `lgtm` skill (its text is written for the main
  session); it reads the catalogue and template directly.
- The tour has no check report and labels coverage as the review plan's estimate; measured
  coverage comes with the check script in Stage 2.
- `review-plan.md` carries `Status: proposed | confirmed`, the phase marker the Stage 2 Stop
  hook will use.
- One-tap ratings live in `/review-feedback` (run after the review), since the tour is
  generated before the review happens.
