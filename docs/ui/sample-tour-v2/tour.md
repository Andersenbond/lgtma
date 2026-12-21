# Review: Snooze and quiet hours

Adds a Snooze button to every pop-up and quiet hours that hold reminders overnight and show them together in the morning.

11 files · +716 −64 (403 of them tests) · 8 questions · against main, 2026-12-21

> Reading guide, not proof of correctness. Locations were opened by the tour writer;
> reasons are the implementer's and designer's, from plan.md and decisions.md.
> Sample written by hand from the nudge run to show the 0.4 format; proof tests were not written.

## Priorities

**Verdict:** Not ready yet: 2 broken promises, 2 rare failures. All four fixes are small and local; the timing rules, the saving order and the quiet command are right.

Tests: ran `py -3.10 -m pytest -q` → 60 passed

### 1. A reminder can silently never appear
Must fix · question 3 · `nudge/store.py:111`

A reminder added during the night can get the number of one that is already held, and is then thrown away.

1. Quiet hours are 22:00–08:00. At 23:00 the newest reminder, number 3 ("call mum"), comes due. It is held and removed from the list, as one-off reminders are.
2. At 01:00 you add "pill" for 02:00. New numbers are the highest in the list plus one, so "pill" also gets number 3.
3. At 02:00 "pill" comes due. The held list already has a number 3, so it is skipped, then deleted like any fired one-off.
4. At 08:00 the pop-up shows "call mum". "pill" is gone, with no message.

Fix: count held reminders when giving out a number.
Proof: no proof test: hand-written sample
Note: the choice of numbering was never recorded (see How we got here).

### 2. The morning pop-up hides reminders past the eighth, and Done deletes them unseen
Must fix · question 6 · `nudge/popup.py:54`

The plan promised every held text in the morning pop-up; it shows 8, then "and 2 more".

1. Ten reminders are held overnight.
2. At 08:00 one pop-up opens with 8 texts and the line "and 2 more".
3. You click Done. All 10 are cleared, and you never saw 2 of them.

Fix: list every text and let the window scroll past a set height.
Proof: no proof test: hand-written sample
Note: the implementer noted this as "simplified" instead of logging a deviation.

### 3. A file locked for more than half a second stops all reminders until restart
Should fix · question 5 · `nudge/store.py:88`

Saving retries for half a second, then raises an error that nothing catches.

1. A virus scanner holds the reminders file open for a second.
2. Saving retries 10 times, 50 ms apart, then raises inside the background check.
3. The background check stops. The app looks fine but shows no reminder from then on.

Fix: catch the error in the background check at `nudge/scheduler.py:61` and try again next second.
Proof: no proof test: hand-written sample

### 4. Every power cut during a save leaves a stray file behind
Should fix · question 4 · `nudge/store.py:77`

Each save writes a temporary file with a new name; one cut off by a power cut is never deleted.

1. The power fails while nudge is saving.
2. The real reminders file is whole, as intended.
3. A file such as `reminders.json.k3j9.tmp` stays in `~/.nudge` for good.

Fix: delete leftover `reminders.json.*.tmp` files when nudge starts.
Proof: no proof test: hand-written sample
Note: the evidence says the next save overwrites it; that stopped being true when every save got its own name.

### Worth knowing
- The test for two saves at once barely tests it: its clock never moves, so it would likely pass without the lock (question 5).
- A long morning list can fill a small screen: 8 wrapped texts make a window about 600 px tall (question 6).

### Paper trail
- Screenshots of the real pop-ups were planned but not taken; window sizes were measured instead.
- The planned manual test (snooze, quit, start again) was not done; an automated test stands in for it.
- Both changes above were logged as touching no review question, so the review manager was never asked again. They touch questions 1 and 6.
- Five files had their line endings rewritten; use `git diff --ignore-cr-at-eol`.

## How it works now

- Every pop-up has Snooze (10 minutes) and Done. Snooze saves a one-off copy of the reminder for later, so it survives a restart.
- `nudge quiet 22:00 08:00` sets quiet hours; `nudge quiet off` turns them off. Both are saved in `reminders.json`.
- A reminder due in quiet hours is held: saved in the file once, not shown.
- At the first check outside quiet hours, all held reminders appear in one pop-up, then the held list is emptied.
- A damaged quiet-hours setting counts as off, so a reminder may pop up at night rather than be lost.

```mermaid
stateDiagram-v2
    [*] --> Waiting
    Waiting --> Shown: due, outside quiet hours
    Waiting --> Held: due in quiet hours
    Held --> Shown: first check after quiet hours
    Shown --> Waiting: Snooze, a copy 10 min later
    Shown --> [*]: Done
```

Before:

```json
{"reminders": [{"id": 1, "time": "09:00", "text": "stand up"}]}
```

After:

```json
{"reminders": [{"id": 1, "time": "09:00", "text": "stand up"}],
 "quiet": {"start": "22:00", "end": "08:00"},
 "held": [{"id": 3, "text": "call mum"}]}
```

Who writes `reminders.json`:

- The background check, every second, holding the lock for its whole run.
- Snooze, from the pop-up, holding the same lock while it saves its copy.
- Separate `nudge add` and `nudge quiet` commands, without the lock (an accepted gap).

## Code tour

You do not need to read all 716 changed lines. These 4 places, about 130 lines, hold the logic and every decision that shaped it.

### 1. `nudge/scheduler.py` lines 36–61 · 26 lines
The background check: decides, every second, whether a due reminder is shown, held or released. Read it first; everything else serves it.

Decisions made here:
- Release at the first check outside quiet hours (stated at the time). Over: the exact end minute, missed if the PC sleeps through 08:00.
- Show the list first, then empty it (stated at the time). Over: empty first, which loses the list on a crash.

Questions 2, 5 · finding 3

### 2. `nudge/store.py` lines 70–111 · 42 lines
Saving and numbering: every save writes a temporary file and renames it over the real one; `add` gives out the next number.

Decisions made here:
- A new temporary name for every save (stated, tried a fixed name first). Over: one fixed name, which two saves at once renamed away.
- New number = highest in the list + 1 (inferred by the tour). Over: a counter saved in the file.

Questions 3, 4 · findings 1, 4

### 3. `nudge/popup.py` lines 43–90 · 48 lines
The pop-up: one reminder or the morning list, with Snooze and Done.

Decisions made here:
- At most 8 texts, then "and N more" (not recorded). Over: list all and scroll.

Question 6 · finding 2

### 4. `nudge/cli.py` lines 49–104 · 56 lines
The quiet command and the Snooze callback. No findings: correct, but it is where input is checked and Snooze saves.

Questions 7, 8 · no findings

The rest: README and argument wiring, skim; tests (403 lines), read by name.

## Questions

### 1. Does every promised behaviour have a test and a place in the code?
Always checked · quick look · Evidence found

In short: each of the 8 promised behaviours has code and at least one test. The one manual check, a restart during a snooze, was not done.
Findings: none
Where to look: `nudge/cli.py:104`
Test: one or more per promise; 60 pass

### 2. Is every reminder held at night shown once at the end?
Time logic · close · Evidence found

In short: one rule decides everything: at the first check outside quiet hours, the whole held list is shown and emptied. Midnight, the exact end minute and sleeping past 08:00 all go through it.
Findings: none
Where to look: `nudge/scheduler.py:36`
Test: test_scheduler.py: 22:00 held, 07:59:59 held, 08:00 released

### 3. Can any save, or an old file, lose quiet hours or held reminders?
Data safety · close · Evidence found

In short: every save reads the whole file, changes its own part and writes everything back. Old files load with missing parts as off or empty. But numbering ignores held reminders.
Findings: finding 1
Where to look: `nudge/store.py:93`, `nudge/store.py:111`
Test: test_store.py: old file, settings kept after a write

### 4. What survives if the power fails or nudge closes mid-save?
Data safety · close · FLAG: evidence disagrees with code

In short: the real file is always whole. A cut between showing and emptying the morning list shows it twice, never zero times.
Findings: finding 4
Where to look: `nudge/store.py:70`, `nudge/scheduler.py:43`
Test: judgement only

### 5. Can a Snooze click and the background check overwrite each other?
At once · close · Evidence found

In short: one lock per running nudge; the check holds it for its whole run and Snooze while saving, so one waits for the other.
Findings: finding 3
Where to look: `nudge/scheduler.py:36`, `nudge/cli.py:90`
Test: test_cli.py: snoozes and checks on two threads (weak)

### 6. What does each pop-up show, and what if Snooze is double-clicked?
Screen states · normal · Evidence missing

In short: a single pop-up shows its text, a morning pop-up a heading and a list. A second Snooze click is ignored because the window is already closed.
Findings: finding 2
Where to look: `nudge/popup.py:43`, `nudge/popup.py:76`
Test: test_popup.py: single, list, double click

### 7. What does the quiet command say for wrong input?
Error handling · normal · Evidence found

In short: bad times, equal start and end, and the wrong number of values print a message and save nothing.
Findings: none
Where to look: `nudge/cli.py:49`
Test: test_cli.py: bad input

### 8. Was anything built new that existing code already did?
Reuse · quick look · Evidence found

In short: no. The quiet command reuses the time parser, and Snooze saves through the existing add.
Findings: none
Where to look: `nudge/timeparse.py:52`
Test: judgement only

## How we got here

```lgtm-decisions
area: Where the data lives
- Quiet hours saved in reminders.json | source: you | why: one file to keep in step; a flag on run would not survive a restart | over: a separate settings.json; a flag on nudge run
- New parts at the top level of the file | source: stated | why: an older nudge still reads data["reminders"] | over: a nested settings object
area: Snooze
- Snooze saves a one-off copy | source: you | why: a restart would lose an in-memory timer | over: an in-memory timer
- The copy gets a new number, no link | source: designer | why: one-off reminders are deleted when they fire | finding: 1 | over: a snoozed_until field on the original
area: Quiet hours
- Held reminders saved in the file, once each | source: you | why: memory would lose them on close | over: hold every firing; keep them in memory
- Release at the first check after quiet hours | source: stated | why: the exact minute is missed if the PC sleeps | over: release on the exact end minute
- A damaged setting counts as off | source: stated | why: a pop-up at night beats a lost reminder | close | over: count it as always quiet; stop nudge with an error
area: Saving
- Temporary file, then rename | source: stated | why: a power cut leaves the old file whole | over: write in place
- A new temporary name for every save | source: tried | why: two saves at once renamed each other's file away | finding: 4 | over: one fixed name (tried: the two-thread test failed)
- Retry 10 × 50 ms, then raise | source: stated | why: Windows briefly refuses to replace an open file | finding: 3 | over: keep the change for the next second (better)
area: Numbering
- New number = highest in the list + 1 | source: inferred | why: nobody weighed it; it ignores held reminders | finding: 1 | over: a counter saved in the file (better)
area: The pop-up
- One Snooze and one Done for the list | source: you | why: per-reminder buttons make a tall window | close | over: buttons per reminder
- At most 8 texts, then "and N more" | source: not recorded | why: never recorded; breaks "show them together" | finding: 2 | over: list all and scroll (better)
```

- **New number = highest in the list + 1** (inferred by the tour): nobody weighed it, and it ignores held reminders, which is finding 1.
- **At most 8 texts** (not recorded): a limit the plan never mentions; it breaks the promise to show them together, finding 2.
- **A damaged setting counts as off** (stated): a close call; "always quiet" would lose nothing but delay reminders.

Left out by the review manager: whether quiet hours should follow time zones when travelling (out of scope for a desktop tool).

Left out of this tour: the README wording (style only).

## Full record

### Deviations
#### DEV-01 Screenshots replaced by measured window sizes
- Plan said: screenshots of both pop-ups as evidence for question 6.
- Implemented: window heights measured in a test (`tests/test_popup.py:40`).
- Effect: nobody has looked at the real windows.
- Handled: FLAG: not sent back to the review manager

### Requirements
#### REQ-01 Snooze on every pop-up
Entry: `nudge/popup.py:76` snooze, Snooze button click
1. `nudge/popup.py:76` snooze: closes the window and calls back
2. `nudge/cli.py:90` on_snooze: saves a one-off copy 10 minutes later
Why (decision log): a restart would lose an in-memory timer. Choices: CH-02, CH-03.
New: on_snooze | Reused: Store.add | Unsure: none

### Kinds of risk
- Time logic · close · covered by question 2
- Data safety · close · covered by questions 3 and 4
- Security · off: no outside input beyond the local command line

### Tests and untraced changes
Tests: test_store.py, test_scheduler.py, test_popup.py, test_cli.py, test_timeparse.py.
Untraced: none.
