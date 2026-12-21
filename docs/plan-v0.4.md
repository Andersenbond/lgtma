# Plan for 0.4 (phases 0–2 shipped in 0.3.0)

Status: proposal, 2026-12-20; updated 2026-12-21 after the first full run on 0.3.0-dev.
Phases 0–2 shipped in 0.3.0 (2026-12-21); phases 3–6 are the plan for 0.4.
Combines the agreed UI design ([ui-design.md](ui-design.md)) with ideas taken from other
review tools (ponytail, pstack, thermonuclear review), the "How we got here" decision trail,
the report v2 mockup ([ui/report-v2.html](ui/report-v2.html)) and a listen-only mode.

The rule that holds across all of it: **LGTMA changes what is recorded and shown, never how
the code is written.** The user's own `CLAUDE.md`, skills and plugins keep deciding that
(see "The code stays yours" in `skills/lgtm/implementing.md`).

## Where we are

- Phase 1 (depth per kind of risk, plain-text confirmation, "the code stays yours") and
  phase 2 below are built. The confirmation is now markdown that reads well in the terminal
  and the desktop app.
- Released as 0.3.0. It also has the implementer reporting rules (3f) and hotspots ranked
  by user impact, the first piece of 3b.
- Phase 0's baseline run is done: nudge from scratch, driven by the user
  (`lgtma_demos/nudge/repo/.lgtm/snooze-quiet-hours/`). Every phase 2 feature produced
  output: 11 choice entries, all checked against the code; "How we got here" in the tour;
  `ran:` evidence; the left-out list.
- What that run taught us:
  - **The tour finds real bugs.** Three: a reused reminder number loses a reminder, the
    morning pop-up hides texts past the eighth, and a locked file stops the scheduler.
  - **The report is hard to use.** 377 lines for a 716-line change. The findings start at
    line 82, ranked by process rather than by what the user would suffer. Each is repeated
    three or four times, and it is written in ids and file:line. Phase 3 fixes this.
  - **The implementer under-reports.** It logged a dropped promise as "simplified", and
    marked two dropped pieces of evidence "touches review points: none". Phase 3f fixes
    this.

## Phase 0: settle what is done (done)

Committed phase 1, bumped to 0.3.0-dev, refreshed the installed copy, re-ran nudge from
scratch.

## Phase 2: the decision trail and less noise (done)

The most wanted feature, and cheap: about 2-5% more tokens per run, no new tool calls.

### 2a. "How we got here"

The reviewer can see how the change got its shape and why other options were rejected, and
overrule any of it.

What gets recorded, and by whom:

| Source | What | When |
| --- | --- | --- |
| Design (`plan.md`) | each design question, the option picked, **the options not picked with their one-line reason**, and whether the user picked it or accepted the suggestion | when `plan.md` is written |
| Implementer (`decisions.md`) | a **Choice** entry: what was chosen, what else was weighed, why | in the same edit as each step's log entry |
| Implementer (`decisions.md`) | deviations, as today, plus `Revisit when:` for shortcuts and simplifications | when they happen |
| Review manager (`review-plan.md`) | **Considered, left out**: candidate questions it dropped, one line each with the reason (kinds that are off already have a reason) | when it writes the plan |
| Tour writer (`tour.md`) | **Left out of the tour**: things it noticed and judged not worth a flag, one line each | when it writes the tour |

Rules for Choice entries:

- Only choices a reviewer would otherwise question: where the code lives, new versus
  reused, data shape, which library, how errors and concurrency are handled, anything
  dropped. Not naming or formatting.
- Only alternatives actually weighed. "None weighed" is a valid answer. Never invent options
  to fill the field: that costs tokens and misleads the reviewer.
- Each Choice names the review question or requirement it belongs to.

How it is shown:

- In the report, a **How we got here** page: design decisions (with the user's answers),
  then implementation choices, deviations, and both "left out" lists, in that order.
- On each question page, its own choices under "Why this way".
- Labelled honestly as "the implementer's stated reasons": the log is the model's account,
  written at the moment, not a recording of its reasoning.
- The tour writer checks claims it can check against the code (for example "reuses the
  existing sentinel": does it exist?) and flags those that don't hold.
- Overrule: a choice or a left-out item can get "disagree: <note>" in the verdict paste,
  like a question ("choice 3 disagree: should have reused the mail template").

### 2b. Less noise, clearer assumptions (from ponytail)

- **Concrete failure case.** Every risk in `plan.md`, every review question, and every tour
  flag names a situation that would go wrong ("two reminders due in the same second: one is
  lost"). If none can be named, it is dropped, or moved to "left out" with that reason.
- **Assumptions line.** The review manager writes `Assuming:` at the top of the review plan
  (load, users, where data lives, what is trusted). It is shown at confirmation, so a wrong
  assumption is caught before coding.
- **A floor feedback cannot lower.** Security (when the change takes outside input) and data
  safety (when it changes saved data) never go below Quick look through learned levels.
  The user can still turn them off for one change, with the existing two-step minimum rule.

### 2c. Evidence and resuming (from pstack)

- **`ran:` evidence.** Besides a test or "manual", evidence can be `ran: <command> → <what
  came out>`, for checks that are real but not tests (read the saved file back, run the
  CLI).
- **Bug fixes reproduce first.** When the change is a bug fix, the evidence includes the
  reproduction before the edit and the same reproduction passing after.
- **Resume.** When `.lgtm/<branch>/` already has a confirmed plan and a log, the lgtm skill
  reads them, says in a few lines where the work stands, and continues. The review manager
  only runs again if the plan changed.

Files: `skills/lgtm/{SKILL.md, planning.md, implementing.md}`, `templates/{plan.md,
decisions.md, review-plan.md}`, `agents/{review-manager.md, tour-writer.md}`,
`skills/tour/tour-format.md`, `skills/review-feedback/SKILL.md`, `profile-template.md`.

## Phase 3: report v2

Replaces the earlier report plan. The design is the mockup
[ui/report-v2.html](ui/report-v2.html), built from the nudge run. It keeps what ui-design
section 11 agreed (questions with status dots, verdicts, Copy for chat) and changes what the
reader meets first. The goal: **reviewing the report is easier than reading the code.**

**Status (2026-12-21): first cut built, not yet run live.**

- Built: the tour format with six tabs (Priorities, How it works now, Code tour, Questions,
  How we got here, Full record), findings in four tiers told once, the tour writer running
  the tests and writing failing proof tests in `.lgtm/<branch>/repro/`, decision points
  tagged stated, inferred or not recorded (3a-3c, most of 3d), the decision map from an
  `lgtm-decisions` block (3e), and the page: tabs, finding cards, question verdicts with
  Copy for chat, links between findings and questions. `/lgtma:review-feedback` takes the
  pasted verdicts. Sample: [ui/sample-tour-v2/tour.md](ui/sample-tour-v2/tour.md),
  written by hand from the nudge run.
- Not yet: a live `/lgtma:tour` run with the new tour writer (it could not run from this
  session), report profiles and the views catalogue (3g), analyses and "Not measured"
  (rest of 3d).

### 3a. Layout: five panels

The full layout. A report profile (3g) chooses which of these panels, and which extra views,
appear, and in what order.

Tabs across the top:

1. **Priorities** (opens first). A verdict line ("Not ready yet: 2 broken promises, 2 rare
   failures"), counts per priority that jump to their section, then every item:
   - **Must fix**: the change breaks a promise (a requirement, or data the user would lose).
   - **Should fix**: rare, but nothing recovers by itself.
   - **Low**: worth knowing (weak tests, shortcuts to revisit), then the paper trail
     (missing evidence, wrong logging, diff noise). Low items are shown in full, last, never
     hidden.
   - A **Copy for chat** button with the fix request.
2. **How it works now.** The behaviour in a few plain bullets, a picture of the main thing's
   life (states and what moves it between them), the saved data before and after, and who
   writes it. Most of the code then only carries this out.
3. **How to read the code.** A reading order through the logic, **findings or not**: the
   few places that hold every decision. Each place has:
   - what it does, in plain words;
   - **decisions made here**: what was chosen and what it was chosen over, each tagged
     *stated at the time*, *inferred by the tour* or *not recorded*;
   - its questions and findings, or "no findings: correct, but central to the change";
   - a bar showing how much of the change is read in order, skimmed, or tests read by
     name.
4. **Questions.** The question list appears only on this tab, grouped by kind of risk, with
   status dots. A question page: In short, links to its findings (never repeats them),
   where to look, test, and your verdict. Finish copies the verdicts for chat.
5. **How we got here.** Opens with the **decision map** (3e). Below it, in words: only the
   decisions linked to a finding, plus close calls. The rest are folded under "show the
   other N". Then the review manager's "left out" list.

### 3b. Findings: ranked by impact, told once, proven

- Ranked by what the user of the software would suffer, not by which process rule was
  broken. Process gaps are always Low.
- Each finding appears once, as a short story ("At 01:00 you add 'pill'…"), with the fix,
  where in the code, and its question. Everything else links to it.
- **Proof tests**: for each Must fix and Should fix, the tour writer writes a failing test
  into `.lgtm/<branch>/repro/`, never into the code, and runs it. The finding says
  "red test: <file>". If it cannot write one, it says why.
- The tour writer **re-runs the test suite** itself, and shows the real result next to the
  implementer's `ran:` claims.

### 3c. Decision points

The tour writer finds the places where a real choice was made (data structure, algorithm,
concurrency, error policy, data format, API boundary, anything dropped). For each one it
writes the choice and the realistic alternatives, judged against this code's constraints.

- **Stated at the time**: the choice entries in `decisions.md`, and design decisions in
  `plan.md`.
- **Inferred by the tour**: choices nobody stated. The tour writer names the alternative
  itself, always labelled as its own judgement. Example: "new number = highest + 1, over a
  saved counter that never reuses numbers". Nobody weighed that, and it was the root of
  bug 1.
- **Not recorded**: a choice the code shows but the log does not have. This is also a
  paper-trail item.

### 3d. Files and data

- `tour.md` keeps one section per panel, in a fixed order, as the text source.
  `render.sh` and `view.html` build the tabs from it. The tour writer writes no HTML.
- The decision map's data is a fixed block in `tour.md`: one line per decision with its
  area, choice, source, reason, findings, close-call mark and alternatives (each marked
  tried or better where it applies). `view.html` draws the map from it.
- Ids (REQ, RP, CH, DEV, L) appear only in links and in the full trace kept in the `.md`
  files, never in the reading text.
- Remove the coverage tables with estimated percentages. Keep measured numbers only.
- **Not measured** names what the report does not judge (code quality, style). It suggests
  a code-quality review the user has installed, such as `/ponytail-review` or a
  thermonuclear review, instead of doing that job itself.
- Report analyses at no extra run cost: **second opinion**, **drift from the plan**,
  **unverified claims**, **guesses**. They feed Priorities and the question flags. Later,
  once tooling exists: test strength (deliberate breaks), untested changes, reach of the
  change.
- `/lgtma:review-feedback` reads the Copy for chat paste and asks only for what is missing.

### 3e. The decision map

How we got here, drawn as a tree, so the reviewer sees the shape of the change at a glance.
The mockup is in the How we got here tab of [ui/report-v2.html](ui/report-v2.html).

- **Layout**, left to right: the change, then its areas (where the data lives, saving, the
  pop-up…), then each choice, then what it was chosen over.
- **Where each choice came from**, as a coloured dot: the user's pick, stated at the time,
  tried first (or "seen in the session" in listen mode), inferred by the tour, or not
  recorded.
- **Findings**: a choice linked to a finding glows red and carries the finding's number.
  The badge opens Priorities.
- **Alternatives** are faint dashed pills, with two marks:
  - **tried and dropped**: struck through, with what happened ("✕ tried: one fixed name");
  - **the better option**: amber with a ◇, where the tour judges the rejected option would
    have avoided a finding ("a counter saved in the file").
- **Close calls** have a dashed border.
- **Hover** a choice: everything else dims, its path and alternatives light up, and a card
  shows the reason, the source and any linked finding.
- **Filters**: everything, linked to a finding, close calls, and not stated by anyone. The
  last shows the choices nobody weighed, which is where the nudge run's worst bug came
  from.
- **Motion**: the branches draw in once when the tab opens, then stay still. No motion when
  the system asks for reduced motion.
- **Where it shows**: only in the HTML report. In the terminal, How we got here stays the
  written list.
- **Data**: the tour writer groups the choices into areas (at most 8), and marks "tried"
  only where `decisions.md` or the session log shows the attempt. It marks "better" only
  where a finding's fix is that alternative.

### 3f. Implementer reporting (from the nudge run)

Two mechanical rules instead of trusting the implementer's own report:

- Any planned evidence that is not produced **automatically touches its review question**.
  That is a deviation that goes back to the review manager.
- Anything "simplified" against a requirement's acceptance line **is a deviation**, not an
  "unsure" note.
- A small check (in `paths.sh` or the tour skill) compares the review plan's evidence list
  with `decisions.md`, and lists what is missing before the tour is written.

Files: `agents/tour-writer.md`, `skills/tour/{SKILL.md, tour-format.md}`,
`skills/lgtm/{view.html, implementing.md, scripts/render.sh}`, `review-feedback/SKILL.md`.

### 3g. Report views and report profiles

Not everyone wants every panel. One reviewer wants only the decision map, another only the
code tour. Mockup: [ui/report-views.html](ui/report-views.html).

**The view catalogue.** Each view answers one question. The tour writer makes only the
views in the chosen profile.

| Group | View | Answers |
| --- | --- | --- |
| Decide | Priorities | What must change before this is accepted? |
| Decide | Questions and verdicts | Did each planned risk get checked? |
| Behaviour | How it works now | What does the feature do, in plain words? |
| Behaviour | Lifecycle (state diagram) | What states can the main thing be in, and what moves it? |
| Behaviour | Sequence diagram | Who calls whom, in what order, for one key action? |
| Behaviour | Data before and after | What changed in saved data, a schema or an API contract? |
| Structure | Change map | Which modules changed, and which depend on them? |
| Structure | Class diagram | Which classes are new or changed, and how do they relate? (new members highlighted) |
| Structure | Reach of the change | What else calls the changed code and could break? |
| Structure | Concurrency map | Which threads or processes touch which shared data, and where are the locks? |
| Structure | Data flow and trust boundaries | Where does outside input enter, and what checks it? |
| Read the code | Code tour | Which few places hold the logic, and what was decided there? (3a) |
| Read the code | Annotated diff | What is each hunk for: logic, plumbing, tests or noise? |
| Read the code | File heatmap | Which files carry the risk, by size and risk? |
| How it was made | Decision map | What was chosen over what, and which choices led to findings? (3e) |
| How it was made | Session timeline | What was tried, which test runs failed, what changed after? (listen mode) |
| Evidence | Promise trace | Does every promise have code and a test? |
| Evidence | Test map and strength | What does each test prove, and would it catch a break? |
| Evidence | Paper trail | Which evidence is missing or doesn't match the code? |

Notes on making them:
- **Diagrams** (lifecycle, sequence, class, change map, concurrency, data flow) are drawn
  by `view.html` from small data blocks in `tour.md`, like the decision map. They are never
  free-form pictures, so they look the same every run. In the terminal each one falls back
  to a short list or a Mermaid block.
- **A diagram is made only where it fits.** No class diagram for a shell script, no
  concurrency map without threads. A view that does not fit says so in one line instead of
  being left out silently.
- **Reach** is approximate from code search (callers by name). With a language server it
  is exact. The report says which one it used.
- **Test strength** needs a test run with deliberate breaks. Until then that view shows the
  test map only, and says "strength not measured".
- **Session timeline** exists only in listen mode.

**Report profiles: up to 3.** A profile is a name and an ordered list of views. Saved in
`~/.lgtm/profile.md`:

```text
reports:
  quick-check (default): priorities, how, reading
  full-review: priorities, questions, reading, decisions, trace
  architecture: changemap, classes, sequence, data, decisions
```

- **Pick one per review:** `/lgtma:tour architecture`. Without a name, the default is
  used. The report page has a switcher between profiles. A view that was not made shows
  "make this view", which re-runs only that part.
- **Always on:** the verdict line (and the count of must-fix findings) is shown in every
  profile, so a small profile can never hide a must-fix finding. This is the same floor
  idea as the manager minimums.
- **Cost:** fewer views, fewer tokens. A profile with only the decision map skips the
  writing for the code tour, the diagrams and the question pages. The review itself, with
  its findings, still runs in full.
- **Presets**, offered at setup: Quick check, Full review, Architecture, and "Decisions
  only" (decision map plus priorities).

**Setup.** `/lgtma:lgtm-init` gets a "Your reports" step after the review levels:
- In the desktop app: the picker page (catalogue cards with a sketch of each view, three
  profile slots, ordering, a default). Copy for chat returns the `reports:` block.
- In the terminal: the presets as a markdown list, then reply words, for example
  `quick: priorities, map, tour` or `default architecture`.
- Changeable later with `/lgtma:review-feedback` ("show me less", "always add the class
  diagram") or by editing the profile.

## Phase 4: listen mode

For users who want Claude Code's own design and implementation, unchanged. LGTMA only
watches, then writes the same report v2, labelled **"Watched, not planned"**. It is also the
easiest way in: install the plugin, change nothing, get a report.

### 4a. How it works

- `/lgtma:listen` turns it on for the current branch. A plugin hook records the session id,
  where its log is, and the starting commit in `.lgtm/<branch>/listen.md`. The hook does not
  involve the model and adds nothing to its context, so the code is written exactly as it
  would be without LGTMA.
- `/lgtma:report` runs three fresh-context steps:
  1. **Session reader**: pulls out of the session log only what matters: the user's
     requests, a plan-mode plan, edits in order, commands with their real output,
     approaches tried and abandoned, and choices named in visible replies. It writes
     `.lgtm/<branch>/session.md`, so the large log is read once.
  2. **Review manager, after the fact**: sets the questions from the request, the diff and
     `session.md`, using the profile's levels as usual.
  3. **Tour writer**: report v2 from all of it.

### 4b. Where decisions come from

The model's private reasoning is not kept. In the nudge session log, 31 of 33 reasoning
blocks were empty. So decision points come from three sources, strongest first, each
labelled in the report:

1. **Said in the session**: choices the model named in a reply or a plan ("unordered_map for
   O(1) lookup").
2. **Seen in the session**: what its actions show. For example, it wrote `std::map`, ran the
   benchmark, then switched to `std::unordered_map`. The log has both edits and the output
   between them, so this is "tried X, chose Y because of Z", with proof.
3. **Inferred from the code**: as in 3c, the tour's own judgement.

Evidence gets stronger than in a planned run: test runs are quoted from the log, including
runs that failed before the final pass. These are not "ran:" claims taken on trust.

**Light listen (optional, off by default).** One sentence of instruction: "when you choose
between real alternatives, name them in one sentence". It changes what the model says, not
what it codes, but it is still an influence, so the user turns it on.

### 4c. What listen mode loses, said in the report

- There was no design step, no review plan before code, and no deviation caught while it
  happened.
- The questions were set after the code was written. The report says so at the top.
- The report ends with how much planning would have changed. Example: "3 of the 4 findings
  are questions a review manager would have asked before coding." This is the case for
  using the planned mode on risky changes.

### 4d. Cost

Nothing while the user works. At report time the session log can be large, so the session
reader extracts first, and only `session.md` goes to the next steps. Sessions that were
compacted still have the full log on disk. A subagent's work is in its own log, which the
reader follows.

Files: new `skills/listen/SKILL.md`, `skills/report/SKILL.md`, `agents/session-reader.md`,
`hooks/hooks.json` with a small recording script. Changes to `review-manager.md` (after the
fact) and `tour-writer.md` (the decision sources).

Open questions for this phase:
- Which hook events give the transcript path most reliably.
- How to handle several sessions on one branch.
- Whether light listen should be a profile setting.

## Phase 5: run flavours, design view, deviations

From ui-design sections 8, 10 and 13.

- **Flavours:** Listen (phase 4), Plain (no review manager, only "Plan OK?"), Guided
  (default), Thorough (each level one step up, all analyses). Chosen at the design step, by reply word, flag
  (`/lgtma:lgtm --plain`) or profile `flavour:`.
- **Shape the change** as one text view: questions with lettered options and reasons, draft
  requirements, risks, not part of this change, the flavour; reply like "3b, drop REQ-05,
  plain". The options not picked feed "How we got here".
- **Deviations in three kinds:** logged only (one line, keep going), touches the review (the
  card as text, pause), changes the feature (back to design). `For users:` line in DEV
  entries. The review manager returns its list of differences on a re-run.

## Phase 6: desktop widgets and setup

From ui-design sections 3, 10, 13 and 14. Only after the text versions work, since every
widget reads the same data and reply words.

- Widget templates for confirmation, deviation and design (one data object each, so Claude
  does not redesign them every run). About 8 KB output per widget: shown only in the desktop
  app, text everywhere else.
- `/lgtma:lgtm-init` as one setup view: review levels with the four presets, then report
  profiles (3g). The example walk-through becomes optional.

## Not taking

- pstack's arena and swarm (parallel candidates and workers), and its playbook router: a
  different problem, and they would compete with the user's own process.
- Thermonuclear and ponytail's code-quality rules: they judge the code; we make it
  verifiable. We point to them instead (phase 3d).
- A model self-confidence score: poorly calibrated; "Guesses" replaces it.

## Open items

- Presets' levels are a first guess; tune with real ratings.
- How test strength breaks code cheaply (mutation tool per language, or a few hand-picked
  breaks).
- Whether the structure diagrams (class, change map, reach) come from a script, a language
  server or the tour writer.
- Whether a requirement-by-requirement view is still needed in the report.
