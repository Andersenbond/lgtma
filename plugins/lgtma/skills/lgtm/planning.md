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
- Every risk names the REQ it belongs to and a concrete case: a situation and the wrong
  result it gives ("two reminders due in the same second: one is never shown"). If you
  cannot name one, it is not a risk yet; leave it out.
- Decisions record every design question you asked: the option chosen, who chose it (the
  user's pick, or your suggestion accepted), and the options not picked with the one-line
  reason you gave. Add design choices you made without asking when a reviewer might
  question them. These are how the reviewer later sees why the change has this shape.
- Keep it short. This is the agreement, not the implementation plan. If the user's own
  skills make an implementation plan or architecture sketch, they still do; `plan.md` sits
  beside it and does not replace it.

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
by its plain question, with its number ("3 Can Ctrl+C ever freeze the program?"); the
number is its RP number. Say levels as off, quick look, normal or close. Leave out file,
function and class names unless the user asks for them. No time estimates.

1. Read `review-plan.md` and make its HTML view:
   `bash "<plugin folder>/skills/lgtm/scripts/render.sh" "<working folder>/review-plan.md"`
   (plugin folder from the state in SKILL.md).
2. Show the plan in chat as markdown built from the plan alone. It must read well in the
   terminal and in the desktop app, at any width, so:
   - no code block, table, aligned columns or bars; nothing that needs a fixed-width font;
   - every line that stands alone is its own paragraph (a blank line before and after) or
     a bullet. Two lines with no blank line between them run together into one;
   - one level of bullets, one item per bullet, one sentence per item;
   - kinds in the plan's order; leave out a section that would be empty.

   ```markdown
   ### Review plan: <change name>

   <n> questions · <n> checked closely · <n> gaps · [full page](<the "Open:" link>)

   **Assuming:** <the plan's Assuming line>

   **<Kind>** · close · <profile, raise or minimum note in a few words, if any>

   - **<n>** <plain question> *(no test, judgement only)*
   - **<n>** <plain question> *(adds <the extra work>)*

   **<Kind>** · normal

   - **<n>** <plain question>

   **Your concern** · normal

   - **<n>** <plain question>

   **Always checked**

   - **1** Does every promised behaviour have a test and a place in the code?

   **Not asked separately**

   - <Kind> · normal · checked inside <n> and <n>
   - <Kind> · off · <why off>

   **Gaps**, skipped unless you say `test 1` (or another gap number)

   - **1** <gap>

   **Left out**, say `add L1` (or another number) to bring one back

   - **L1** <plain question> (<reason in a few words>)

   **Not part of this change**

   - <out-of-scope idea>

   **Differs from your usual plan**

   - <one difference not already said on a kind's line>

   Reply `ok`, or say what to change, for example `data safety normal`, `drop 7`, `test 1`.
   ```

   The question count includes requirement coverage; "checked closely" counts kinds at
   close.
3. Read the reply. The user can write, in any order and with commas:
   - `ok`: confirm as proposed;
   - `<kind> off|quick|normal|close`: change a kind's level;
   - `drop <n>` / `keep <n>`: remove or restore a question;
   - `test <gap>` / `skip <gap>`: add a test for a gap, or skip it on purpose (ask for the
     reason only if none is obvious). Unanswered gaps count as skipped on purpose. A gap is
     about reviewing the planned code; answering it never adds a requirement;
   - `also check <text>`: a new "Your concern" row with a question for it;
   - `add L<n>`: bring back a question the manager left out, as a new review point under
     its kind;
   - `assume <text>`: correct the Assuming line. If the new assumption changes a risk (for
     example several processes now share the file), say which kinds or questions it
     affects and adjust them; run the review manager again only if it adds a risk.
   If anything is unclear, ask once in plain words.
   Manager minimums (the Minimum column) can be lowered or turned off only after you tell
   the user, in one line, why the manager kept them, and they say yes again.
   "Not part of this change" is information only. If the user asks for one anyway, that is
   a design change: go back to Design, add the REQ and its risks to `plan.md` with the
   user, and run the review manager again. Mention that this grows the change.
4. Edit `review-plan.md` to match:
   - a level change: update the kind's row and the Level of its points; raising a kind
     adds the evidence its new level asks for (from `review-catalogue.md`), lowering
     trims it;
   - off to a level: add a question for that kind from the catalogue, made concrete for
     this change; a level to off: remove its points and give the reason in its row;
   - dropped and added questions, gaps, totals and the worked-out Parts table;
   - a dropped question moves to "Considered, left out" with "dropped by the user"; an
     added `L<n>` leaves that list.
   Edit by hand when you can; run the review manager again only for a design change (a
   new REQ, part or risk).
5. Answer in a few lines: what changed (one line each, with what it does, for example
   "At once: normal → close (more evidence recorded; the tour looks closely)"), the new
   totals, and each profile change (see below).
6. Set the status line to `Status: confirmed` and add `Confirmed: <date>`, then run the
   render script again so the HTML view matches. Only now start implementing.

## Updating the profile

The profile at `~/.lgtm/profile.md` is the reviewer's, not general memory. When the user
changes a level, or adds or drops a question, update it:

- A level change for a kind → `levels:` only when the user says it applies generally
  ("always give me data safety at close"); otherwise a dated line under `history:`.
- A question added that the manager did not propose → `always-include:` if the user says
  it applies generally, otherwise a dated line under `history:`.
- A question dropped → `history:`; move it to `never-include:` only when the user says so
  ("never give me X for scripts").
- If the profile is missing, create it from `skills/lgtm-init/profile-template.md` in the
  plugin folder (named in the skill's current state) with the template's levels.
- If the profile still has the older `depth:` per kind of part and no `levels:`, convert
  it first as SKILL.md's "Profile from 0.2" says.

Then tell the user each change in one line, for example
"Profile: data safety now starts at close".
