# LGTM, Actually

Makes the review of an AI-written change a planned step, decided before any code is written.
A review manager reads the design and the reviewer's profile and decides what needs human
judgement and what can be a test. The implementing agent leaves evidence for each review
point as it codes, and a fresh agent turns that evidence into a short tour the reviewer walks
through.

Design: [docs/requirements-and-design.md](docs/requirements-and-design.md) ·
Onboarding flow: [docs/onboarding-example.md](docs/onboarding-example.md) ·
Stages: [ROADMAP.md](ROADMAP.md) (this is Stage 1) ·
Changes: [CHANGELOG.md](CHANGELOG.md) · Next: [docs/plan-v0.4.md](docs/plan-v0.4.md).

**Your code stays yours.** LGTMA changes what is recorded, never how code is written. Your
`CLAUDE.md`, other skills and plugins (test-first, minimalism, architecture) keep deciding
that, including the order of work.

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
| Once | `/lgtma:lgtm-init` | Onboarding on the treat-dispenser example (or your own task, or skip); writes `~/.lgtm/profile.md` with a level per kind of risk |
| Plan | `/lgtma:lgtm <what to build>` (or just ask for a multi-file feature) | Design questions → `plan.md` → review manager (fresh context) → `review-plan.md` → you confirm in chat with reply words (`ok`, `data safety close`, `drop 7`, `test 1`, `add L2`, `assume …`) |
| Build | (same session) | The implementer logs each REQ, the choices it made and what it weighed, evidence per review question and deviations in `decisions.md` |
| Review | `/lgtma:tour` | A fresh-context tour writer locates every requirement itself, checks the log against the code, writes `tour.md` with hotspots ranked by user impact and "How we got here" |
| After | `/lgtma:review-feedback` | A rating per review question, disagreements with choices, optional retro; updates your profile and says what changed |
| Later | `/lgtma:lgtm` again, or "continue" | Picks up an unfinished change from its files and says where it stands |

The base branch for the tour is `main`, else `master`, else `origin`'s default. Override it
per repository with `git config lgtm.base <branch>`.

## Files

Per change, in `.lgtm/<branch>/` of the repository (added to `.git/info/exclude`, so neither
production code nor `.gitignore` changes):

| File | Written by | Holds |
| --- | --- | --- |
| `plan.md` | Designer, with you | `REQ-nn`, acceptance, decisions with the options not picked, risks as concrete failure cases, review concerns, parts |
| `review-plan.md` | Review manager, confirmed by you | The Assuming line, a level per kind of risk, review questions each with a "Fails if" case, a test or evidence, gaps, questions considered and left out |
| `decisions.md` | Implementer, while coding | Anchors (`file::symbol`), choices (`CH-nn`: chosen, weighed, why), evidence per question (tests, `ran:` commands, manual checks), deviations with "revisit when" |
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
- Ratings live in `/review-feedback` (run after the review), since the tour is generated
  before the review happens.
