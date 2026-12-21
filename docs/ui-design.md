# UI design: confirming the review plan

Status: agreed design, decided with the user on 2026-12-19/20. Built in 0.3.0: levels per
kind of risk and the confirmation (sections 2-6), as markdown in chat rather than a
widget. The rest is planned in [plan-v0.4.md](plan-v0.4.md).

Mockups (open as files; example content is a made-up Python project):

- [ui/confirm-plan.html](ui/confirm-plan.html): the confirmation view (sections 3-7).
- [ui/run-flavours.html](ui/run-flavours.html): Plain / Guided / Thorough runs and the change
  map (section 8).
- [ui/report-analyses.html](ui/report-analyses.html): picking report analyses and the
  report's "Look closer here" (section 9).
- [ui/deviation.html](ui/deviation.html): the deviation confirmation card mid-coding
  (section 10).
- [ui/report.html](ui/report.html): the review report, `tour.html` (section 11), with the
  feedback ratings on its Finish review page (section 12).
- [ui/design-questions.html](ui/design-questions.html): the design step, "Shape the change"
  (section 13).
- [ui/setup.html](ui/setup.html): setup, "Your review profile" (section 14).

## 1. Goal and the problem today

Before coding starts, the operator confirms what will be reviewed. Today that is 3-4
AskUserQuestion pop-ups: one per part for depth, one per part for which points to keep, one
per gap. Each question line crams a list into one line. It is too much information at once,
and the pop-up cannot be restyled.

Principles kept throughout:

- Plain words. No file, function or class names in what the operator sees.
- No time estimates (minutes) anywhere; they are invented precision.
- Depth is said as **Off / Quick look / Normal / Close** (Close = close check). These map to
  the plugin's off / skim / standard / specialist.
- The operator sees the summary first and the detail one level down.
- Changing something is one click (app) or a few words (CLI).

## 2. The main decision: depth per kind of risk

The operator sets depth **per kind of risk**, not per code part. A kind of risk is something
a reviewer worries about (time logic, data safety, ...). Its review questions sit one level
down under it.

- Each review point (RP-nn) belongs to one main kind and takes its depth from that kind's
  level. It may also be counted under other kinds ("also: error handling"). Example: "Can a
  power cut lose a held reminder?" is data safety, also error handling.
- A kind can have no questions of its own and still be on. Example: error handling, checked
  inside the data, screen and security questions. Its row says so.
- Per-part depth stays, but only on the full HTML page (`review-plan.html`). There it is
  worked out from the kinds: a part gets the highest level of any question that reaches it.
- Requirement coverage ("Does every requirement have code and a test?") is always on. It is
  a footer line, not a row.

### Kinds of risk

Always shown, so a kind that is off is visibly off, with its reason:

| Kind | Covers (catalogue categories) |
| --- | --- |
| Time logic | timing, dates, time zones, schedules, edge minutes |
| Data safety | saved data, power loss, file formats, migrations, compatibility of stored data |
| Things happening at once | concurrency, threads, locks, races between processes |
| Security | input validation, access checks, secrets, command channels |
| Error handling | error paths, failed outside calls, what the user sees |
| Screen states | UI states, double actions, empty, long and error screens |
| Accessibility | keyboard, screen readers, contrast |
| Memory | allocation, growth, limits |
| Reuse | new versus reused code |

Shown only when the change touches them: hardware (embedded), outside services (networking),
dependencies. **Your concern** rows hold the user's own review concerns from `plan.md`. There
is one row per concern, tagged "yours".

## 3. The confirmation view in the desktop app

An inline widget, shown with one line of chat text above it. The picks below were chosen one
part at a time from alternatives (A/B/C) for each part.

The view opens with the run flavour (Plain / Guided / Thorough / Custom, section 8) and ends
with "What the final report shows" (section 9). In between, the parts are:

1. **Summary: stat tiles.** Four numbers: questions, close checks, backed by a test, open
   gaps. They update live as the operator changes things.
2. **Level control: four segmented buttons** per kind: Off / Quick look / Normal / Close.
3. **Layout: list rows.** One row per kind: icon, name, tags, a one-line description of
   what this kind means *for this change*, the level control, and a fold chevron.
   - **Tags:** "minimum" (with a lock), "yours", and the profile note when the profile set
     the level ("Close, as in your last change with money").
4. **Questions: folded.** The chevron opens the review questions under a kind. Each has a
   keep checkbox and a tag, "with a test" or "judgement only". The kind with the most
   questions can start open.
5. **Kinds that are off: greyed rows** in the same list. The description becomes
   "Off: <why>" (for example "Off: API only; the change adds no screens").
6. **Gaps: two buttons per gap** under "Not covered yet": Add a test / Skip on purpose.
   The open-gaps tile counts the unanswered ones.
7. **Confirm: one button and a change count** ("2 changes"). Confirm uses `sendPrompt`
   to put only the changes into the operator's reply:
   ```
   Confirm the review plan with these changes:
   - Data safety: close → normal
   - Skip on purpose: Wording and layout of the reminder email
   ```
   or `Confirm the review plan as proposed.`

Also in the view:

- **Change hints.** When a level differs from the proposal, a line under the row says what
  that does:
  - "Was close. Less evidence is recorded; the tour gives it a lighter look."
  - "Was off. A question will be added for this before coding starts."
  - "Its questions are dropped; the tour will say this was not checked."
  - "The implementer records more evidence while coding; the tour looks at it closely."
- **Minimums.** Clicking Off on a minimum first shows why the manager kept it ("Kept because
  the change adds an endpoint that takes ids from outside. Click Off again to turn it off
  anyway."). A second click turns it off.
- **Anything else to check?** A free-text box. Its text goes into the reply as
  "Also check: ...".
- **Full page.** A link to `review-plan.html`, the full read-only view.

## 4. The CLI fallback

Plain text in the chat, built from the same data. The picks: level bars, questions indented
under each kind, a plain reply to change things, and gaps in the same reply.

```text
Review plan: Late fees and due-date reminders
10 questions · 2 close checks · 8 backed by a test · 2 gaps
Full page: .lgtm/main/review-plan.html

Time logic       ■■■ close
   1 Is a book late exactly at the end of its due day, in the library's time zone?
   2 Are late fees right across a daylight-saving change?
Data safety      ■■■ close   (close, as in your last change with money)
   3 Can a fee be charged twice, or lost, if the nightly job stops halfway?
   4 Do existing loans get sensible due dates after the upgrade?
At once          ■■□ normal
   5 Can a return and the nightly fee job clash on the same loan?   judgement only
Security         ■■□ normal  minimum: new endpoint takes ids from outside
   6 Can a borrower see or waive someone else's fees?
Error handling   ■■□ normal
   7 What happens to reminders when the mail server is down?
Your concern     ■■□ normal
   8 Is the same reminder ever emailed twice?
Reuse            ■□□ quick
   9 What is new code, and why couldn't existing code do it?        judgement only
Screen states    □□□ off     API only; the change adds no screens
Memory           □□□ off     one nightly pass over open loans
Accessibility    □□□ off     no screens; the email is plain text

Always checked: every requirement has code and a test that proves it.

Gaps (skipped on purpose unless you say otherwise)
   1 Wording and layout of the reminder email
   2 Fee job on a server whose clock is in another time zone

In the final report (on unless you say otherwise)
   a Second opinion        b Test strength (adds a test run)
   c Untested changes      d Where it struggled (implementer logs retries)
   e Drift from the plan   f Guesses (implementer records them)
   g Unverified claims     h Reach of the change: off

Run: guided (your usual). Say "plain" or "thorough" to switch.
Reply "ok" to confirm, or say what to change, for example:
   data safety normal, drop 9, test 2, report -d +h
```

- A question's number is its RP number. The manager numbers RPs in the order of the kinds,
  so the list reads 1, 2, 3...
- What the operator can type, in any order and with commas: `<kind> off|quick|normal|close`,
  `drop <n>`, `keep <n>`, `test <gap>`, `skip <gap>`, `also check <text>`,
  `report -<letter> +<letter>`, `plain`, `guided`, `thorough`, `ok`.
  Unanswered gaps count as skipped on purpose.
- Turning off a minimum gets the one-line reason first and needs a second "yes".
- Claude answers with the changes, the new totals, any profile lines, and "Confirmed":
  ```text
  Changed:
     At once: normal → close (the implementer records more evidence; the tour looks closely)
     Gap 2: test added (fee job with the server clock in another time zone)
     Dropped question 9 (reuse)
  Now 10 questions · 3 close checks · 9 backed by a test · 0 gaps open
  Profile: "things happening at once" raised to close for API changes
  Confirmed. Starting the implementation.
  ```

The desktop app gets the widget when a widget tool is available, and the text otherwise.
Replies are read the same way in both, since the widget's reply is plain text.

## 5. Data the view needs from `review-plan.md`

Both views are built from `review-plan.md` alone, without reading code. It needs:

- **Kinds of risk** (new section, replaces "Parts and depth" as the main table):

  | Kind | Level | This change | Why off / note | Minimum |
  | --- | --- | --- | --- | --- |
  | Data safety | close | The reminders file now also keeps quiet hours, so a bad write loses more. | profile: close, as in your last two changes | |
  | Security | normal | The new quiet command accepts typed times. | | input from outside |
  | Memory | off | | small lists in a desktop app | |

  The "This change" text is one plain sentence, written by the manager for this change.
  "Why off" is required when the level is off.
- **Per review point**: `Kind: <main kind> (also: <kinds>)` replaces `Part: · Depth:`, and
  the depth comes from the kind. `Test:` (to tag "with a test" or "judgement only") and
  `Origin:` stay. `Origin: concern <text>` puts the point under a "Your concern" row.
- **Gaps**: as today, plus an optional `Kind` column.
- **Summary numbers**: worked out from the above by the skill. The manager does not write
  them twice.
- **Full page only**: "Parts and depth", Risks, planned coverage, Out of scope and Suggested
  diagrams stay as they are, for `review-plan.html`.

## 6. What each change does after confirming

| Operator change | What the skill does | Manager re-run? |
| --- | --- | --- |
| Raise or lower a kind's level | Update the level, the depth of its points and the evidence to record (from the catalogue's depth table) | no |
| Off → a level | Add a question from `review-catalogue.md` for that kind and this change | no |
| A level → Off | Remove its points; the tour states it was not checked | no |
| Drop / keep a question | Remove or restore that RP | no |
| Gap → add a test | Add the test to the paired RP or to the Risks table | no |
| Gap → skip on purpose | Record the reason (offer the obvious one) | no |
| "Also check: ..." | Add a "Your concern" row and a question for it | only if it is a design change (a new REQ) |

Profile updates (one line told to the operator for each):

- A level change for a kind → `levels:` for that kind, only when the operator says it applies
  generally. Otherwise a dated line under `history:`.
- A dropped question → `history:`. It moves to `never-include:` only on an explicit "never".

## 7. The full HTML pages

`review-plan.html` and `tour.html` stay as the full read-only views, from `view.html` and
`render.sh`. `review-plan.html` gets the kinds-of-risk table at the top, plus the worked-out
per-part depth. The confirmation view links to it as "Full page".

## 8. Run flavours

Not every run needs the full guided review. The operator picks a **flavour** per run. Each
flavour is a layer on top of the one before, so moving between them only adds or removes
layers:

| | Plain | Guided (default) | Thorough |
| --- | --- | --- | --- |
| Before coding | plan and requirements only: "Plan OK?" | + kinds of risk and questions to confirm | + each level raised one step |
| While coding | where each requirement lives in the code | + evidence per question | + retries and guesses logged |
| In the report | change map, file walk, drift from the plan | + tour by question, second opinion | + all report analyses (section 9) |
| Review manager runs | no | yes | yes |

- **Plain** is the closest thing to reviewing everything by hand, and the fastest run.
- **Custom.** Ticking or unticking any item turns the run into "Custom, based on <flavour>".
  If the items match a flavour again, it shows that flavour.
- **The report always has the same order:** Look closer here (measurements) → Tour by
  question → Change map and file walk. A flavour only decides which layers are filled. The
  change map is in every report, even a Thorough one, so the hand-review view is always
  there.
- **The change map (plain layer):**
  - a class diagram of the change: new, changed, and unchanged classes shown for context,
    with arrows for calls or use;
  - a file walk in reading order, each file with its status, size and requirements;
  - drift from the plan.
  - Class and file names are fine here, because they are what a hand review uses. The "no
    code names" rule applies to the guided layers.
- **Seamless upgrade after coding.** Every item says whether it is "later ok" or
  "before coding".
  - Later ok: change map, drift, requirement locations, second opinion, test strength,
    untested changes, reach. These can be added from the report ("also run test strength").
  - Before coding, because they are recorded while coding: kinds of risk and questions,
    evidence per question, the tour by question, retries, guesses. If the operator asks for
    one later, the report says it was not recorded for this run.
- **Choosing.** First at the design step (section 13), before the review manager would run,
  so a Plain run never pays for it. The confirmation view shows it again at the top and can
  still switch; choosing Plain there drops the questions. In the CLI: one word in the reply
  (`plain`, `guided`, `thorough`) or a flag when starting (`/lgtma:lgtm --plain`). The
  profile keeps the operator's usual flavour (`flavour: guided`). In a Plain run the skill
  asks only "Plan OK?" and skips the confirmation view.

## 9. Report analyses

Measurements of the written code that the final report (the tour) can show. The operator
picks them at confirmation; the report shows their results. They are not a second list of
risks to plan: they report where the finished code looks shaky, and each result links to
the review question it belongs to.

There is no model self-confidence score: a model's rating of its own code is poorly
calibrated, and a number would be invented precision. The useful form is **Guesses**, a
checkable list of what the implementer assumed without checking.

| Analysis | What the report shows | Cost | Later ok? |
| --- | --- | --- | --- |
| Second opinion | where the tour writer, finding each requirement on its own, lands somewhere else than the implementer's evidence | none (tour writer already does it) | yes |
| Test strength | breaks the new code on purpose in 5-10 places; which breaks no test noticed | adds a test run after coding | yes |
| Untested changes | changed lines no test runs, per question | adds a test run after coding | yes |
| Where it struggled | code rewritten many times, tests that failed again and again before passing | implementer logs retries | no |
| Drift from the plan | deviations, code in unplanned places, new libraries | none | yes |
| Guesses | what the implementer assumed without checking | implementer records them | no |
| Unverified claims | evidence that says something was checked, with nothing showing it ran | none | yes |
| Reach of the change | other places that use changed code and that no question or test covers | a search after coding | yes |

**Picking (confirmation view, last section, "What the final report shows").** One switch
per analysis, with the cost as a plain tag (never a time). The profile's usual picks start
on. In the CLI, the analyses are a lettered list in the same reply, changed with
`report -d +h`.

**Showing (top of the report, "Look closer here").** One line per analysis that was on:

- each line has a warning or OK mark and a short result ("7 of 9 breaks caught", "1
  disagreement");
- opening a line shows its items, each linked to its question ("Time logic, question 2");
- analyses that were off are named at the bottom as "Not measured", so the report never
  looks cleaner than what was checked.

```text
Look closer here
 ! Second opinion       1 disagreement
     Waiving fees: a waive path in the bulk import has no staff check   (security, q6)
 ! Test strength        7 of 9 breaks caught
     Charging the due day itself: no test failed                        (time logic, q1)
     Counting the clock-change day twice: no test failed                (time logic, q2)
 ! Where it struggled   fee calculator rewritten 11 times; clock-change test failed 4 times
   Untested changes     94% of changed lines run by a test
   Drift from the plan  1 agreed change, 1 new library
   Guesses              2      Unverified claims  1
Not measured: reach of the change
```

**Over time, for the profile:** ratings per kind of risk (useful or noise), and bugs found
later in kinds that were set to Quick look or Off. Those tell the profile whether its
default levels are right.

## 10. Deviation confirmation

Mid-coding, when the implementer departs from the plan. Three kinds, by how much they
interrupt:

| Kind | When | What the operator sees | Coding |
| --- | --- | --- | --- |
| Logged only | the deviation touches no review question and adds no risk | one line in chat ("Logged: the reminder email uses the existing mail template. No review question affected.") | keeps going |
| Touches the review | it changes code a question covers, or adds a risk (new persisted state, thread, input, network path) | the deviation card below | pauses |
| Changes the feature | it adds or changes a requirement | one line saying it needs a design decision; then back to Design, and the review manager runs again | stops |

Logged-only deviations still appear in the report under "Drift from the plan".

**The card (desktop app):**

- **Header:** "Coding paused: a change from the plan", the change name and "change <n> of
  this run". The DEV-nn id stays in `decisions.md` and the full plan. A "Full plan" link.
- **Four plain lines:** Plan said / Did instead / Why / For users.
- **What changes in the review**, with a one-line reason ("Fees can now be written from two
  places at once"), as a short list of differences:
  - **↑ / ↓** a kind of risk raised or lowered (old → new), with its reason, and a level
    control (Quick look / Normal / Close) to adjust it right there;
  - **+** a new question (with its test tag) or a new test;
  - **~** a question that now covers more, with what changed;
  - **−** a question or test no longer needed.
- **Three answers**, each put into the operator's reply with `sendPrompt`:
  - **Accept and continue** (primary): "Accept change 1 and continue.", or with the level
    changed: "Accept change 1, but set things happening at once to normal."
  - **Follow the plan instead**: "Undo change 1: follow the plan, ...". The implementer
    reverts and continues as planned.
  - **Send my note**: a free-text box ("Charge at the desk, but let the nightly job skip
    returned loans"); the reply is "About change 1: <note>". It shows an inline error if
    empty.

**CLI:** the same card as text.

```text
Coding paused: a change from the plan (change 1)
  Plan said    Fees are added once a night by the nightly job.
  Did instead  Fees are also worked out and charged when a late book is returned.
  Why          A borrower at the desk should pay before leaving.
  For users    Borrowers see the fee at the desk.

What changes in the review (fees can now be written from two places at once)
  ↑ At once      normal → close
  + 11 Can a desk return and the nightly job both charge the same late day?  (with a test)
  ~  3 Can a fee be charged twice, or lost...? now also covers desk returns
  + test: return a late book while the nightly job runs; one fee per day

Reply "ok" to accept, "undo" to follow the plan, or tell me what to change.
```

It accepts the same change words as the confirmation (section 4), for example
`ok, at once normal`.

**Flow** (as today, with the pop-ups replaced):

1. The implementer writes the DEV entry, including a new `For users:` line.
2. The review manager runs again and updates `review-plan.md`.
3. The skill builds the card from the DEV entry and the plan's before/after.
4. The skill applies the answer, records `Handled:` under the DEV entry, and updates the
   profile only if a level was changed and the operator says it applies generally.

In a Plain run (no review questions), every deviation is either logged only or changes the
feature. The card never appears.

**Data the card needs:** from the DEV entry, plan said, did instead, why, and for users.
From the review manager's re-run, the list of differences: kinds whose level changed (old,
new, reason), and questions and tests added, widened or removed. The manager should return
this list in its reply, so the skill doesn't have to diff `review-plan.md`.

## 11. The report

The report is `tour.html`: a page that opens in the desktop app's browser pane (or any
browser). It is not an inline widget: it stays put, has room, and can be reopened. In chat,
after `/lgtma:tour`, Claude shows only the "Look closer here" lines and the "Open:" link
that the render script prints. `tour.md` stays as the text source.

**Layout:** a list on the left and a page on the right.

- **Left list**, in the fixed layer order of section 8:
  - "Look closer here" with a count;
  - the questions, grouped by kind of risk with its level ("Time logic · close"). A
    question added by a deviation sits under its kind;
  - "Change map and file walk" (the plain layer), last;
  - a status dot per question: yellow = look closer (an analysis flagged it), then the
    operator's verdict: green = looks right, red = needs a change, blue = not sure. A
    legend sits under the list;
  - a progress count in the header ("4 of 11 reviewed").
- **Look closer here** (the page that opens first): the analyses' results (section 9), each
  item linking to its question.
- **A question page**, always in this order:
  1. tags: kind and level, requirement (or "change 1" or "concern"), and how many flags;
  2. the question, as its plain title;
  3. **In short**: the implementer's answer in 2-3 plain sentences;
  4. **flags**: analysis results for this question (test strength, second opinion, guesses,
     where it struggled), shown right under the answer;
  5. **Where to look**: file and line, with the diff lines (added and removed);
  6. **Evidence the implementer left**: a short list;
  7. **Test**: name and result, or "judgement only";
  8. **Your verdict**: Looks right / Needs a change / Not sure. Needs a change and Not sure
     open a one-line note. Then **Next**.
- **Change map and file walk**: as in section 8. A file no question covers is marked "no
  question".
- Code names (files, functions) are fine in the report: the reviewer is reading code here.
  Question titles and "In short" stay plain.

**Verdicts back to Claude:**

- The page keeps the verdicts while you read (in the browser's storage, per change). In the
  app's browser pane that lasts only while the tab is open.
- **Finish review** opens the feedback page (section 12). Its **Copy for chat** copies the
  verdicts and ratings as text, ready to paste into the chat. The verdict part:
  ```text
  My review of "Late fees and due-date reminders":
  1 looks right
  6 needs a change: bulk import needs the staff check too
  2 not sure: is the clock-change day really counted once?
  Not reviewed: 3, 4, 5, 7, 8, 10, 11
  ```
- Claude then lists what needs a change and offers to fix it. The verdicts are also the
  first half of `/lgtma:review-feedback`, which can then ask only "was this question
  useful?".

**CLI:** the report is navigated by question.

```text
Review guide: Late fees and due-date reminders (guided, 11 questions)
Look closer: second opinion q6 · test strength q1 q2 · struggled q2
  Time logic (close)    1 ! late at end of due day      2 ! daylight-saving fees
  Data safety (close)   3   charged twice or lost       4   due dates after upgrade
  At once (close)       5   return vs nightly job      11   desk return vs job
  Security (normal)     6 ! see or waive others' fees
  ...
Say "q1" to read a question, "map" for the change map, or give verdicts:
  "1 right, 6 change: bulk import needs the staff check"
```

`q<n>` prints one question page in the same order as the app (plain headings and the diff
lines). Verdicts are typed in the same form as the pasted text.

**Data the page needs**, from `tour.md`, the review plan and the analyses:

- per question: number, kind, level, plain title, requirement, the "In short" text,
  location and diff lines, the evidence list, the test and its result, and the flags;
- the "Look closer here" results;
- the change map.

`tour.md` keeps one section per question in this order, so `render.sh` can build the page
without the tour writer writing HTML.

## 12. Feedback ratings

The feedback is the last page of the report (Finish review), not a separate round of
pop-ups. One paste carries both the verdicts and the ratings. `/lgtma:review-feedback`
stays for a review done later (`retro`), for the CLI, and for when nothing was pasted.

**The page, top to bottom:**

1. **Verdict counts** from reading: looks right, needs a change, not sure, not reviewed.
2. **Were these the right questions?**
   - One row per question: its verdict dot, the title and kind, then
     **Useful / Noise / Missed the point**.
   - All optional; a click again clears it. **Mark the rest useful** handles the usual
     case.
   - "Missed the point" (the question was asked, but not the one that mattered) replaces
     today's "missing something".
3. **Was each level right?**
   - One row per kind of risk that was on: "was close" and **Too much / Right / Too
     little**, with Right selected at first.
   - This feeds `levels:` directly. Today depth is only lowered after two noise ratings.
4. **Which report analyses helped?** Chips, pre-set to those that found something. The
   ones kept become the usual picks (`analyses:`).
5. **What did the review miss?** One line. It becomes a concern for similar changes.
6. **Your profile after this**: a live preview of what the ratings would change. For
   example "Reuse rated noise twice now: Claude will ask whether to start it one level
   lower for changes like this."
7. **Copy for chat.**

**The pasted text:**

```text
My review of "Late fees and due-date reminders":
1 looks right
6 needs a change: bulk import needs the staff check too
2 not sure: is the clock-change day really counted once?
Not reviewed: 3
Ratings: useful 1 2 3 4 5 6 7 8 11; noise 10
Levels: Reuse too much
Helpful analyses: Second opinion, Test strength
Missed: Nobody checked what the fee page shows when a fee is waived
```

Claude answers with what needs a change (and offers to fix it), then one line per profile
change. Changes that would apply generally are proposed, not saved, until the operator
agrees ("Profile: reuse starts at off for API changes. OK?"). Per-change ratings go to
`feedback:` and `history:` without asking, as today.

**CLI** (`/lgtma:review-feedback`): one reply instead of pop-ups.

```text
Rate the questions (all optional; anything not named counts as useful):
  1 late at end of due day   2 clock-change fees   3 charged twice   ...  10 reuse
Levels were: time logic close · data safety close · at once close · security normal · reuse quick
Reply like: "noise 10, missed 7: retry wait, reuse too much, missed: waived fee page"
```

**Profile mapping:**

| Rating | Profile |
| --- | --- |
| Useful / Noise / Missed the point per question | `feedback:` useful / noise / missed-the-point, dated, with the kind and level |
| Noise twice for the same kind and level | Proposal: start that kind one level lower for changes like this |
| Level too much / too little | Proposal: `levels:` one step down or up, generally or for this kind of change |
| Helpful analyses | `analyses:` usual picks |
| What the review missed | `concerns:` for similar changes, or `always-include:` if the operator says it applies always |

## 13. Design questions ("Shape the change")

At the start of every change, before `plan.md` is written. Today this is up to four
AskUserQuestion pop-ups, then the requirements and risks as a table in chat. It becomes one
view.

**The view, top to bottom:**

1. **The request** in quotes, and what it touches in plain words ("loans, the fees API, a
   new nightly job, email").
2. **Questions that change the design.** One block per question, with its options as cards.
   The suggested option is already picked and tagged "suggested", and every option has a
   one-line reason (its pros and cons). Accepting all suggestions needs no clicks.
   Questions whose answer is obvious from the code or the request are still skipped.
3. **What will be built**: the draft requirements (REQ-01...).
   - They are rewritten live as answers change; a changed one is tagged "from your
     answer".
   - **×** marks one "not now"; an input adds one (tagged "yours").
4. **Risks spotted**, read-only, with the note "These shape the review plan." They react to
   answers too. For example, charging at the desk adds "Desk and nightly job charging at
   once", the same risk the deviation mockup (section 10) catches mid-coding.
5. **Not part of this change**: information only. Adding one is a design change, as today.
6. **This run**: Plain / Guided / Thorough, the profile's usual picked, with one line on
   what comes next (section 8).
7. **Write the plan**: puts only what differs from the suggestions into the reply, plus the
   flavour:
   ```text
   Write the plan with these answers:
   - 3. When are fees charged? → Nightly, and also when a late book is returned at the desk
   - Not now: Existing loans get a due date when the upgrade runs.
   - Add: Staff can see a list of all unpaid fees
   Run: guided.
   ```
   or "Write the plan with the suggested answers. Run: guided."

**CLI:**

```text
Shape the change: "Add late fees and due-date reminder emails"
Touches: loans, the fees API, a new nightly job, email

1 When does a book count as late?
  a* End of its due day, library time zone   (matches what borrowers expect)
  b  24 hours after it was due
2 How much is the fee?
  a* Flat per day, capped at the book's price
  b  Flat per day, no cap
3 When are fees charged?
  a* Once a night by a background job        (one place writes fees)
  b  Nightly and at the desk on return
4 When are reminder emails sent?
  a* Two days before, and on the first late day
  b  Only once late

Draft requirements (from the * answers)
  REQ-01 A book is late from the end of its due day, in the library's time zone.
  ...
Risks spotted: time zones and clock changes · charging twice · mail down · ...
Not part of this change: online payment · SMS · lost books

Reply "ok", or for example: "3b, drop REQ-05, add: staff see all unpaid fees, plain"
```

**Data the view needs.** Unlike the other views, there is no file yet. The skill gathers:

- the questions with their options and reasons;
- one draft requirement text per answer combination that matters (each requirement says
  which question it depends on);
- the fixed requirements, the risks (with the answers that add them), out of scope, and
  the usual flavour.

After the reply, it writes `plan.md` as today.

## 14. Setup ("Your review profile")

`/lgtma:lgtm-init` becomes one view built from the same pieces as the confirmation view.
Today's version, the example walk-through with pop-ups that ask for depth per kind of part,
becomes optional.

**The view, top to bottom:**

1. **Three ways in:**
   - **Quick setup** (this page, the default);
   - **Walk through an example first**: today's guided demo, but it runs the real views
     (Shape the change → confirmation → report) on the example instead of pop-ups;
   - **Skip: use standard**.
2. **Who reviews these changes?** Four presets, each filling everything below:

   | Preset | Levels (time, data, at once, security, errors, screens, accessibility, memory, reuse) | Run | Report analyses |
   | --- | --- | --- | --- |
   | Embedded specialist | close, close, close, normal, normal, quick, off, close, quick | guided | second opinion, test strength, where it struggled, guesses |
   | App developer | normal ×5, close, normal, quick, normal | guided | second opinion, untested changes, drift |
   | Generalist | normal ×6, quick, quick, quick | guided | second opinion, drift, unverified claims |
   | Just wants it to work | quick, normal, quick, normal, quick, quick, off, off, off | plain | second opinion, test strength |

3. **Starting level per kind of risk**: the confirmation view's rows and Off / Quick look /
   Normal / Close control. Changes from the preset are tagged "changed". The security
   minimum is stated: never below normal when a change takes outside input.
4. **Your usual run**: Plain / Guided / Thorough, each with a one-line description.
5. **Your usual report analyses**: chips.
6. **A preview on an example change** ("add late fees to a library API"): the number of
   questions, close checks, and kinds that are off, before any raises for that change's own
   risks. A Plain run says "you would only be asked 'Plan OK?'".
7. **Save profile**: puts the choices into the reply; Claude writes `~/.lgtm/profile.md`.

**If a profile exists,** the same view opens filled with the current values. Levels that
ratings changed are tagged "from your feedback". Today's rebuild / refine / stop question
goes away: the operator edits the page, or replies "ok" to keep it.

**CLI:**

```text
Your review profile (starting points; each change can raise them)
Who reviews?  1 embedded specialist  2 app developer  3* generalist  4 just wants it to work

Levels (generalist)
  Time logic      ■■□ normal      Screen states   ■■□ normal
  Data safety     ■■□ normal      Accessibility   ■□□ quick
  At once         ■■□ normal      Memory          ■□□ quick
  Security        ■■□ normal      Reuse           ■□□ quick
  Error handling  ■■□ normal
Usual run: guided · Report: second opinion, drift, unverified claims

Reply "ok", a preset number, or changes like "data safety close, plain, report +test strength"
```

**What gets saved:**

```yaml
reviewer: generalist
levels:            # off | quick | normal | close
  time-logic: normal
  data-safety: normal
  at-once: normal
  security: normal
  error-handling: normal
  screen-states: normal
  accessibility: quick
  memory: quick
  reuse: quick
flavour: guided
analyses: [second-opinion, drift, unverified-claims]
```

The rest of the profile (concerns, always/never, feedback, rules, history) stays as it is.

## 15. Changes the plugin would need

Not done yet. This note is design only.

- **`skills/lgtm/planning.md`, Confirmation**:
  - Replace the AskUserQuestion steps: show the widget when a widget tool is available,
    otherwise print the CLI text of section 4.
  - Read the reply (widget text or typed) with the grammar in section 4, and apply the
    changes from section 6.
  - Keep the rules: minimums need a reason before they are dropped; Out of scope is
    information only; no time estimates.
- **New `skills/lgtm/templates/confirm-widget.html`**: the agreed widget with a single data
  object (title, kinds, questions, gaps) that the skill fills from `review-plan.md`. Claude
  then does not redesign it each time. Based on `docs/ui/confirm-plan.html`.
- **`agents/review-manager.md`**:
  - Set a level per kind of risk (start from the profile's `levels:`, raise for plan risks,
    apply minimums).
  - Write the "This change" sentence for each kind and the reason for each kind that is off.
  - Give each RP a main kind and number RPs in kind order.
  - Work out per-part depth for the full page.
  - Update the 12-line reply to report levels per kind.
- **`skills/lgtm/templates/review-plan.md`**:
  - Add the "Kinds of risk" section (section 5) and `Kind:` in each RP.
  - Mark "Parts and depth" as worked out.
  - The Concern/State table in Planned coverage folds into the kinds table.
- **`skills/lgtm/review-catalogue.md`**: tag each entry with its kind of risk, and keep the
  depth table, read as levels.
- **`skills/lgtm-init/profile-template.md`** and `lgtm-init`:
  - Replace `depth:` per kind of part with `levels:` per kind of risk (off / quick / normal /
    close).
  - Concerns become "Your concern" rows.
  - `lgtm-init` asks for levels per kind of risk.
- **`skills/review-feedback/SKILL.md`**: the "noise twice" suggestion lowers the level of a
  kind of risk instead of the depth for a kind of part.
- **`skills/lgtm/view.html`, `scripts/render.sh`**: render the kinds table and the
  worked-out part depth.
- **`agents/tour-writer.md`**:
  - Say which kinds were off and that they were not checked (could group the tour by kind;
    see open items).
  - Write the report in the fixed layer order of section 8.
  - Always write the change map: class diagram and file walk.
  - Write "Look closer here" from the analyses' results, including the disagreements it
    already finds (second opinion).
- **Run flavours** (section 8):
  - `SKILL.md` and `planning.md` read the flavour (argument, reply word, or profile
    `flavour:`).
  - Plain skips the review manager and the confirmation view.
  - Thorough raises each level one step and turns on all analyses.
  - `implementing.md` records only what the flavour and analyses need.
- **Report analyses** (section 9):
  - `review-plan.md` gets a "Report analyses" list of the ones picked.
  - `implementing.md` logs retries and guesses in `decisions.md` only when those are on.
  - A step after coding (in the tour skill, for example `scripts/gather.sh`) runs the
    deliberate-break and test-coverage checks and the reach search. The tour writer turns
    the results into "Look closer here".
  - "Also run <analysis>" from the report reruns that step for one analysis.
- **Profile**: `flavour:` (usual run) and `analyses:` (usual picks), next to `levels:`.
- **Deviation confirmation** (section 10):
  - `implementing.md` "Deviations": the three kinds; a `For users:` line in the DEV
    template (`templates/decisions.md`); show the card (widget or CLI text) instead of the
    confirmation pop-ups; logged-only deviations get one line in chat.
  - New `templates/deviation-widget.html`, based on `docs/ui/deviation.html`.
  - `agents/review-manager.md`: on a deviation re-run, return the list of differences
    (levels, questions and tests added, widened or removed) in its reply.
- **The report** (section 11):
  - `skills/tour/tour-format.md`: one section per question, in kind order, each with the
    fields of section 11; "Look closer here" first; the change map last. This replaces
    today's Review coverage / Hotspots / Review points / Requirements split (hotspots become
    flags on their question, or "Look closer here" items).
  - `skills/lgtm/view.html` and `scripts/render.sh`: render `tour.html` as the left-list
    page, with verdict buttons, browser storage and Finish review (based on
    `docs/ui/report.html`).
  - `skills/tour/SKILL.md`: after writing, show the "Look closer here" lines and the Open
    link in chat; read pasted or typed verdicts; `q<n>` and `map` for the CLI.
  - `skills/review-feedback/SKILL.md`: reuse verdicts already given, and ask only what is
    missing.
- **Feedback ratings** (section 12):
  - The Finish review page in `view.html` (based on `docs/ui/report.html`).
  - `skills/review-feedback/SKILL.md`:
    - read the pasted text, and apply the profile mapping of section 12;
    - the CLI asks in one reply;
    - "missing something" becomes "missed the point";
    - level ratings per kind of risk replace the noise-twice depth rule as the main signal
      (noise twice stays as a proposal).
  - `profile-template.md`: `feedback:` gets `missed-the-point`; entries carry kind and
    level.
- **Design questions** (section 13):
  - `skills/lgtm/planning.md` "Design":
    - show the "Shape the change" view (widget or CLI text) instead of the AskUserQuestion
      calls and the separate requirements table;
    - read the reply (changed answers, not now, add, flavour);
    - ask the flavour here, and skip the review manager for Plain.
  - New `templates/design-widget.html`, based on `docs/ui/design-questions.html`.
- **Setup** (section 14):
  - `skills/lgtm-init/SKILL.md`:
    - quick setup as the default (widget or CLI text) with the four presets;
    - the example walk-through rewritten to use the new views;
    - the "profile exists" case opens the view filled in.
  - `skills/lgtm-init/example-treat-dispenser.md`: kinds of risk and levels instead of
    parts and depths.
  - New `templates/setup-widget.html`, based on `docs/ui/setup.html`.

## 16. Open items

- Whether the presets' levels are right; they are a first guess, to be tuned with real
  ratings.
- Design questions with more than two or three options, or free-text answers: the cards
  should hold up to four options plus "Other".
- Whether a requirement view (REQ by REQ) is still needed in the report, or the questions
  plus the change map's REQ tags are enough.
- Whether "Your concern" rows can be turned off, or only have their level changed.
- How test strength breaks code (a mutation tool per language, or the tour writer making
  a few hand-picked breaks), and how it stays cheap.
- Whether the change map's class diagram is generated from the diff by a script or drawn by
  the tour writer.
- The widget is about 8 KB of output per confirmation. The template keeps that predictable,
  but it costs tokens on every plan.
