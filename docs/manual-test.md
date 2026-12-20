# Manual test: Stage 1 in the Claude Code app

Demo repository: `C:\repos\private\not_porn\lgtma_demos\todo\repo` (a small Python todo CLI that
forgets everything between runs). The plugin is installed at user scope from this folder,
so edits here apply to new sessions.

Start a **new Code session** with the demo folder as its working directory for each run.

## Run 1 — onboarding

Prompt:

```
/lgtma:lgtm-init
```

Check:
- [ ] The state block shows the profile path as missing.
- [ ] Start choice → treat example; four design questions; requirements table.
- [ ] Reviewer choice changes the proposed points per part; security stays at standard.
- [ ] Sample report shows the deviation first, only the kept points.
- [ ] One-tap feedback, then `~/.lgtm/profile.md` is written and "What the manager learned"
      is shown.

## Run 2 — plan, implement, tour

Prompt:

```
/lgtma:lgtm Make the todo list persistent and useful: save todos to a JSON file between runs, add a "done <index>" command, and add "export" that prints all todos as CSV.
```

Check, in order:
- [ ] It suggests a feature branch (the repo is on `main`), and adds `.lgtm/` to
      `.git/info/exclude`.
- [ ] Design questions with suggested answers (file location, format, what happens on a
      corrupt file, ...) and a question about review concerns.
- [ ] `.lgtm/<branch>/plan.md` with REQ-nn, acceptance notes, reuse decisions with the
      searches run, risks.
- [ ] The `lgtma:review-manager` subagent runs (not the main session writing the plan).
- [ ] `review-plan.md` has depth per part, a test or review point per risk, evidence per
      point, sizes, planned coverage marked as an estimate, gaps, and "Differs from your
      usual plan". Persisted state should bring data-format / corrupt-file points.
- [ ] You are asked to confirm (depth, points to keep, gaps); the profile records changes;
      `Status: confirmed` is set before any code is written.
- [ ] During implementation `decisions.md` grows per REQ, with evidence per RP and any
      deviation logged.

Then, in the same session:

```
/lgtma:tour
```

- [ ] Runs as the `lgtma:tour-writer` agent (the open question from testing).
- [ ] `tour.md`: deviations, coverage with risks table, hotspots, review points,
      requirements; locations are `path:line`; "Why (decision log)".
- [ ] Reply is the hotspots, the path, and the review-feedback line.

## Run 3 — feedback

```
/lgtma:review-feedback
```

- [ ] One-tap rating per kept review point, optional retro, profile updated, each change
      listed in one line.

## Notes to bring back

Anything that was skipped, asked twice, unclear, too long, or done by the wrong role.
