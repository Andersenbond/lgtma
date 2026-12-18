`/lgtm-init` · onboarding example

# One tap, one treat: set up how you review

A tiny feature with three very different things to review: firmware on a small device, security of the command, and an app button. Your choices below become your first review profile.

Built-in example: file names, line numbers and timings are invented.

[Step 1 **Start** Pick the example, your own task, or skip](#start) [Step 2 **Design** Questions, requirements, risks](#design) [Step 3 **Review manager** What gets reviewed, at what depth, with what evidence](#manager) [Step 4 **Report** Deviations first, then your review points](#report) [Step 5 **Feedback** One tap per point; becomes your profile](#feedback)

[Start](#start) [Design](#design) [Review manager](#manager) [Report](#report) [Feedback](#feedback) [Your profile](#profile)

## 1 · Pick a starting point

**Treat dispenser example**

About 5 minutes. Shows how the review changes between firmware, security and UI.

**Use my own task**

Runs the same steps on real work. The profile is built from that review instead.

**Skip setup**

Starts with a standard-depth profile. Feedback shapes it over time.

Tap “Give treat” in the app, and the dispenser drops one treat for the dog. The whole feature. The rest of this page follows it from design to review.

## 2 · The designer asks what changes the design

Each question has a suggested answer. This is the brainstorming step most AI tools already have; LGTM, Actually makes it mandatory and keeps its output as `plan.md`.

### How does the phone reach the dispenser?

Bluetooth LE Home Wi-Fi Cloud service

Works without internet; short range keeps strangers away.

### Who may give a treat?

Paired family phones Anyone nearby

Pairing needs the button on the dispenser, so only people at home can add a phone.

### Daily treat limit?

Set in the app, default 5 No limit

Enforced on the dispenser, so a buggy or old app cannot overfeed.

### Firmware style

C, static memory only C++ with heap

Small microcontroller with 64 KB RAM; no heap means no fragmentation.

| REQ | Behaviour | Risk the manager will see | Effort | Est. tokens |
| --- | --- | --- | --- | --- |
| REQ-01 | Tapping “Give treat” sends one command | Double tap sends two | S | \~15k |
| REQ-02 | The dispenser accepts commands only from paired phones | Someone outside the family sends a treat; a recorded command is replayed | M | \~40k |
| REQ-03 | One accepted command drops exactly one treat; the motor stops on a timeout | Motor runs twice or never stops; power cut mid-dispense | M | \~30k |
| REQ-04 | The daily limit is enforced on the dispenser | Limit bypassed after a power cut or by an old app | S | \~20k |
| REQ-05 | The app shows sending, dropped, limit reached, not paired, out of range | App says “dropped” before the treat falls | S | \~20k |

Runs in a fresh context, before any code exists

## 3 · The review manager decides what you will review

It splits the change into parts, sets a depth for each, and pairs every review point with a test or with evidence the implementer must leave. Tell it who is reviewing; then add or drop points.

I'm reviewing as

● Embedded specialist ○ App developer ○ Generalist ○ I just want it to work

Added for every reviewer: “Power loss mid-dispense”, because the implementer deviated from the design on the daily counter.

### Dispenser firmware

Depth

[x] **Daily limit on the dispenser**skim Test: Sixth treat of the day is refused\
Evidence: Where the counter lives and when it resets\
Review size: quick [x] **Motor state machine and timeout**standard Test: One accepted command gives exactly one dispense\
Evidence: State diagram; timeout value and why\
Review size: medium [x] **Power loss mid-dispense**added by deviation Test: Reviewed, no test\
Evidence: What is saved, and what boot does\
Review size: medium [x] **Memory budget and allocation map**specialist Test: Build fails above the 48 KB RAM budget\
Evidence: Allocation map: what, where, size, why\
Review size: deep · Adds work The implementer records every allocation, its size and why while coding [x] **Interrupt safety**specialist Test: Reviewed, no test\
Evidence: Data shared between the Bluetooth callback and the motor task, and how it is protected\
Review size: medium

### Command security

Depth

[x] **Signed commands and key storage**skim Test: An unsigned command is rejected\
Evidence: Request flow from button to motor; where keys live\
Review size: medium [x] **Replay protection**standard Test: A repeated counter is rejected\
Evidence: Where the counter is checked and stored\
Review size: quick [x] **Who can pair a phone**standard Test: Pairing needs the dispenser button held for 3 s\
Evidence: Pairing flow\
Review size: medium [ ] **Malformed messages**specialist Test: Fuzz test of the command parser\
Evidence: Length checks before any copy\
Review size: quick

### App button

Depth

[x] **Button feedback states**skim Test: UI test against a simulated dispenser\
Evidence: One line per state, with its trigger\
Review size: quick [ ] **Double tap gives one treat**standard Test: Two taps within 1 s send one command\
Evidence: Where the button is disabled\
Review size: quick [ ] **Signal flow from tap to Bluetooth**specialist Test: Reviewed, no test\
Evidence: Sequence diagram\
Review size: medium · Adds work The implementer keeps a sequence of every hop from tap to radio [ ] **Accessibility**specialist Test: Reviewed, no test\
Evidence: Labels and announcements\
Review size: quick

**Planned coverage** Before any code: what your review points will reach. Share of changed lines inside at least one review point or its test.

Firmware: motor and limit 100%

Firmware: Bluetooth and commands 100%

App: button and screen 53% Not reached: app/TreatController.cpp

App: Bluetooth link 100%

Build and config 60% Not reached: fw/config.h

**Memory** 1 point

**Timing** 1 point

**Concurrency** 1 point

**Security** 3 points

**Error handling** 2 points

**UI states** 1 point

**Accessibility** Skipped on purpose: app button at skim depth

**Compatibility** Not covered: older app versions talking to new firmware. Nobody decided.

Covered Skipped on purpose Not covered: look here

**Diagrams suggested:** sequence from tap to motor (crosses phone, radio and firmware); motor state machine. Not suggested: class diagram (few, small classes).

**9** review points

**7** paired with a test

**Deep** review size

**89%** of changed lines covered

**1** points that add implementation work

**Same manager, a different change: a 30-line Python script that exports treat history to CSV** One review point: column names and date format of the output. One test: a known history produces a known file. No firmware, security or UI points; about 2 minutes to review.

## 4 · The report follows your plan

Written by a fresh agent after implementation. It shows only the points you kept, deviations from the design first.

Deviation **Daily count is saved hourly, not on every treat**

Plan said

Save the treat counter to flash on every treat (REQ-04).

Implemented

Counter kept in RAM and saved once an hour, to limit flash wear (`fw/limit.c:40`).

Effect

After a power cut, up to an hour of treats is forgotten, so the dog can get more than the daily limit.

Handled

Touches a review point, so the plan went back to the manager, which added “Power loss mid-dispense” for you at every depth.

**Review coverage** What this review checked, and what it did not. Share of changed lines inside at least one review point or its test.

Firmware: motor and limit 100%

Firmware: Bluetooth and commands 100%

App: button and screen 53% Not reached: app/TreatController.cpp

App: Bluetooth link 100%

Build and config 60% Not reached: fw/config.h

**Memory** 1 point

**Timing** 1 point

**Concurrency** 1 point

**Security** 3 points

**Error handling** 2 points

**UI states** 1 point

**Accessibility** Skipped on purpose: app button at skim depth

**Compatibility** Not covered: older app versions talking to new firmware. Nobody decided.

Covered Skipped on purpose Not covered: look here

### Dispenser firmware · specialist

Flag **Daily limit on the dispenser** `fw/limit.c:40`

Counter in RAM, saved to flash hourly, reset at midnight using the time the phone sent at pairing.

**Flag:** Clock drift is not handled; midnight can move by minutes per month.

Test: Sixth treat of the day is refused · review size: quick

Evidence found **Motor state machine and timeout** `fw/dispense.c:42`

Idle, running, done or jammed. The motor stops after 1.5 s even if the drop sensor never fires; value from the motor’s stall time in its datasheet.

Test: One accepted command gives exactly one dispense · review size: medium

Flag **Power loss mid-dispense** `fw/boot.c:18`

On boot the motor is driven home and no treat is dropped. The counter restarts from the last hourly save.

**Flag:** Linked to the deviation: the daily limit can be exceeded after a power cut.

Test: Reviewed, no test · review size: medium

Evidence found **Memory budget and allocation map** `fw/memory.ld`

No heap; every buffer is static. 31 KB of the 48 KB budget used.

| Allocation | Where | Size | Why |
| --- | --- | --- | --- |
| BLE receive buffer | `fw/ble_rx.c:12` | 512 B | Longest command plus signature; static so it can never fail at run time |
| Pairing table | `fw/keys.c:9` | 8 × 48 B | Up to 8 family phones, one key each |
| Motor task stack | `fw/tasks.c:22` | 2 KB | Measured high-water mark 1.1 KB, kept with margin |

Test: Build fails above the 48 KB RAM budget · review size: deep

Evidence found **Interrupt safety** `fw/ble_rx.c:58`

One shared item, the pending-command flag: set in the Bluetooth callback, read by the motor task, written with an atomic store.

Test: Reviewed, no test · review size: medium

### Command security · standard

Evidence found **Signed commands and key storage** `fw/cmd.c:61`

Each command carries an HMAC-SHA256 over its content and counter. Keys sit in the microcontroller’s protected flash; the app keeps its key in the phone keystore.

Test: An unsigned command is rejected · review size: medium

Evidence found **Replay protection** `fw/cmd.c:77`

Each phone’s counter must increase. It is checked before the motor is touched.

Test: A repeated counter is rejected · review size: quick

Evidence found **Who can pair a phone** `fw/pair.c:30`

The pairing window opens only while the physical button is held. Each phone gets its own key, so one can be removed alone.

Test: Pairing needs the dispenser button held for 3 s · review size: medium

### App button · skim

Evidence found **Button feedback states** `app/TreatButton.qml:40`

Sending, treat dropped, limit reached, not paired, out of range. “Treat dropped” appears only after the dispenser confirms.

Test: UI test against a simulated dispenser · review size: quick

## 5 · One tap per point

Asked once, right after you finish a review. For more, run `/review-feedback` any time: it asks what helped, what was noise and what was missing, then shows what it changed.

Daily limit on the dispenser

Motor state machine and timeout

Power loss mid-dispense

Memory budget and allocation map

Interrupt safety

Signed commands and key storage

Replay protection

Who can pair a phone

Button feedback states

## Your first profile

The manager reads this before every plan. It changes with feedback, and you can tell it directly at any time, for example “stop giving me memory maps for scripts”.

### What the manager learned

- You review as embedded specialist: firmware specialist, security standard, app skim.
- Tap Useful, Noise or Missing something above to see feedback land here.

```
# ~/.lgtm/profile.md
# written by /lgtm-init; updated by feedback

reviewer: embedded specialist
depth:
  firmware: specialist
  security: standard
  app-ui: skim
always-include:
  - (none yet)
never-include:
  - (none yet)
feedback:
  useful: []
  noise: []
  missing-something: []
manager-rules:
  - security at standard or above when a change adds a command channel
  - add power-loss review when a deviation touches persisted state
```