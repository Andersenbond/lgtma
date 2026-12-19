# Planning

## Design

You are the designer. Agree the behaviour with the user before anything else.

1. Read enough of the codebase to know which parts the change touches (for example
   firmware, app UI, a script, build and config).
2. Ask the questions that change the design, each with a suggested answer and a one-line
   reason. Use AskUserQuestion, at most four questions per call, recommended option first.
   Skip questions whose answer is obvious from the code or the request.
3. Ask for review concerns: questions the review must answer, for example "where is memory
   allocated, and why the heap?". Offer the concerns from the profile's `concerns` list if
   it has one. Record "none" if the user has none.
4. Reuse search (required). Before planning any new widget, model, delegate, helper, class
   or script, search the codebase (Grep, Glob) for an existing one that does the job or
   could with a small change. Per requirement record `reuse <file>::<symbol>` or
   `new, because <reason>`. "I did not find one" needs the search you ran.
5. Write `plan.md` in the working folder using [templates/plan.md](templates/plan.md).

Rules for `plan.md`:

- One `REQ-nn` per agreed, observable behaviour; IDs never change once written. Add new
  ones at the end.
- Each REQ has a one-line behaviour and an acceptance note someone could check.
- Every risk names the REQ it belongs to and what would go wrong, in plain words.
- Keep it short. This is the agreement, not the implementation plan.

## Review manager

Delegate to the `lgtma:review-manager` subagent with the Agent tool. It starts with
a fresh context on purpose: do not summarise your own views of what should be reviewed.
Give it only:

- the working folder path (absolute),
- the profile path (absolute) and whether it exists,
- the repository root.

It writes `review-plan.md` (with `Status: proposed`) and replies with a short summary.

## Confirmation

Subagents cannot ask the user questions, so you put the proposal to the user.

Talk to the user in plain words, here and in the Design questions. Name each review point
by its plain question, with its id in brackets at most ("Can Ctrl+C ever freeze the
program? (RP-03)"). Say depth as quick look (skim), normal check (standard) or close check
(specialist). Leave out file, function and class names unless the user asks for them.

1. Read `review-plan.md` and make its HTML view:
   `bash "<plugin folder>/skills/lgtm/scripts/render.sh" "<working folder>/review-plan.md"`
   (plugin folder from the state in SKILL.md). Give the user the "Open:" link it prints, as
   the easier-to-read version. Then show the user, compactly: parts and depth; review points per
   part with size, test and evidence; points flagged "adds implementation work"; total
   size; planned coverage and the not-covered gaps; suggested diagrams; and the manager's
   "Differs from your usual plan" lines.
2. Ask with AskUserQuestion (several questions per call when possible):
   - per part: depth (quick look / normal check / close check), current depth first;
   - per part: which review points to keep (multiSelect, all proposed points listed);
   - for each point that adds implementation work: keep it or drop it;
   - for each not-covered gap: add a review point or test, or mark it skipped on purpose
     (ask for the reason, or offer the obvious one). A gap is about reviewing the planned
     code; answering it never adds a requirement.
   Manager minimums marked `minimum` in the plan (for example security at standard when a
   change adds a command channel) can be dropped only after you tell the user why the
   manager kept them.
   Show "Out of scope, worth considering" as information only, labelled "not part of this
   change". Do not offer them as options to add. If the user asks for one anyway, that is a
   design change: go back to Design, add the REQ and its risks to `plan.md` with the user,
   and run the review manager again. Mention that this grows the change.
3. Edit `review-plan.md` to match the answers: remove dropped points, add requested ones
   (pick evidence from `review-catalogue.md`), update depth, gaps, totals and coverage
   notes. Edit by hand when you can; run the review manager again only for a design
   change (a new REQ, part or risk), since each run costs a minute or two.
4. Record the user's choices in the profile (see "Updating the profile" below).
5. Set the status line to `Status: confirmed` and add `Confirmed: <date>`, then run the
   render script again so the HTML view matches. Only now start implementing.

## Updating the profile

The profile at `~/.lgtm/profile.md` is the reviewer's, not general memory. When the user
adds or drops a point or changes a depth, update it:

- A depth change for a part type → `depth:`.
- A point added that the manager did not propose → `always-include:` if the user says it
  applies generally, otherwise a dated line under `history:`.
- A point dropped → `history:`; move it to `never-include:` only when the user says so
  ("never give me X for scripts").
- If the profile is missing, create it from `skills/lgtm-init/profile-template.md` in the
  plugin folder (named in the skill's current state) with standard depth.

Then tell the user each change in one line, for example
"Profile: firmware depth now specialist".
