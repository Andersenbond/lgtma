# Built-in example: one tap, one treat

Tap "Give treat" in a phone app, and a dog treat dispenser drops one treat. File names,
line numbers and timings are invented.

## Design questions (suggested answer first)

| Question | Options | Reason for the suggestion |
| --- | --- | --- |
| How does the phone reach the dispenser? | Bluetooth LE · Home Wi-Fi · Cloud service | Works without internet; short range keeps strangers away. |
| Who may give a treat? | Paired family phones · Anyone nearby | Pairing needs the button on the dispenser, so only people at home can add a phone. |
| Daily treat limit? | Set in the app, default 5 · No limit | Enforced on the dispenser, so a buggy or old app cannot overfeed. |
| Firmware style | C, static memory only · C++ with heap | Small microcontroller with 64 KB RAM; no heap means no fragmentation. |

## Requirements and risks

- **REQ-01** Tapping "Give treat" sends one command. Risk: a double tap sends two.
- **REQ-02** The dispenser accepts commands only from paired phones. Risk: someone outside
  the family sends a treat; a recorded command is replayed.
- **REQ-03** One accepted command drops exactly one treat; the motor stops on a timeout.
  Risk: the motor runs twice or never stops; a power cut mid-dispense.
- **REQ-04** The daily limit is enforced on the dispenser. Risk: the limit is bypassed after
  a power cut or by an old app.
- **REQ-05** The app shows sending, dropped, limit reached, not paired, out of range. Risk:
  the app says "dropped" before the treat falls.

## Reviewer presets

Levels per kind of risk come from the "Presets" comment in `profile-template.md`. For this
example the kinds that matter are:

| Reviewer | Time logic | Data safety | At once | Security | Screen states | Accessibility | Memory |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Embedded specialist | close | close | close | normal | quick look | off | close |
| App developer | normal | normal | normal | normal | close | normal | quick look |
| Generalist | normal | normal | normal | normal | normal | quick look | quick look |
| I just want it to work | quick look | normal | quick look | normal | quick look | off | off |

Manager minimums for this change: security at normal (it adds a command channel), and
data safety at normal with a power-loss question (it saves state on a device).

## Review questions, by kind of risk

A question is proposed when the reviewer's level for its kind is at or above the question's
level (off < quick look < normal < close). Question 3 is proposed for every reviewer,
because of the data safety minimum.

**Time logic**
1. Does the daily limit reset at the right moment? · quick look · Test: the sixth treat of
   the day is refused · Evidence: where the counter lives and when it resets
2. Does the motor always stop? · normal · Test: one accepted command gives exactly one
   dispense · Evidence: state diagram; timeout value and why

**Data safety**
3. What happens if the power fails mid-dispense? · minimum · Reviewed, no test · Evidence:
   what is saved, and what boot does

**Things happening at once**
4. Can the Bluetooth callback and the motor task corrupt shared data? · close · Reviewed,
   no test · Evidence: data shared between them, and how it is protected

**Memory**
5. Does everything fit in the 48 KB RAM budget? · close · Test: the build fails above the
   budget · Evidence: allocation map (what, where, size, why) · Adds work: every
   allocation, its size and why, recorded while coding

**Security** (minimum: normal)
6. Is an unsigned command rejected, and where do keys live? · quick look · Test: an
   unsigned command is rejected
7. Can a recorded command be replayed? · normal · Test: a repeated counter is rejected
8. Who can pair a phone? · normal · Test: pairing needs the dispenser button held for 3 s
9. Can a malformed message overflow a buffer? · close · Test: fuzz test of the command
   parser

**Screen states**
10. Does the button show every state, and "dropped" only after the dispenser confirms? ·
    quick look · Test: UI test against a simulated dispenser
11. Does a double tap give one treat? · normal · Test: two taps within 1 s send one command
12. What is every hop from tap to radio? · close · Reviewed, no test · Adds work: a
    sequence of every hop

**Accessibility**
13. Are the button and its states announced? · normal · Reviewed, no test

Questions each preset gets:
- Embedded specialist: 1, 2, 3, 4, 5, 6, 7, 8, 10.
- App developer: 1, 2, 3, 6, 7, 8, 10, 11, 12, 13.
- Generalist: 1, 2, 3, 6, 7, 8, 10, 11.
- I just want it to work: 1, 3, 6, 7, 8, 10.

Gap for every reviewer: older app versions talking to new firmware. Nobody decided.

Contrast: the same manager on a 30-line Python script that exports treat history to CSV
gives one question (are the column names and date format right?) and one test (a known
history produces a known file). No firmware, security or screen questions.

## Sample report

**Deviation: the daily count is saved hourly, not on every treat**
- Plan said: save the treat counter to flash on every treat (REQ-04).
- Implemented: the counter is kept in RAM and saved once an hour, to limit flash wear
  (`fw/limit.c:40`).
- Effect: after a power cut, up to an hour of treats is forgotten, so the dog can get more
  than the daily limit.
- Handled: it touches question 3, so the plan went back to the review manager, which
  raised data safety to close for this change.

**Findings, by question**
- **1 Daily limit** (`fw/limit.c:40`) · Flag: the counter resets at midnight using the
  time the phone sent at pairing; clock drift is not handled, so midnight can move by
  minutes per month.
- **2 Motor stops** (`fw/dispense.c:42`) · Evidence found: idle, running, done or jammed;
  the motor stops after 1.5 s even if the drop sensor never fires (the motor's stall time
  from its datasheet).
- **3 Power loss** (`fw/boot.c:18`) · Flag: on boot the motor is driven home and no treat
  is dropped, but the counter restarts from the last hourly save, so the limit can be
  exceeded (linked to the deviation).
- **4 Shared data** (`fw/ble_rx.c:58`) · Evidence found: one shared item, the
  pending-command flag, set in the callback and read by the motor task with an atomic
  store.
- **5 Memory budget** (`fw/memory.ld`) · Evidence found: no heap, every buffer static,
  31 KB of 48 KB used; receive buffer 512 B (longest command plus signature), pairing
  table 8 × 48 B, motor task stack 2 KB (measured peak 1.1 KB).
- **6 Signed commands** (`fw/cmd.c:61`) · Evidence found: HMAC-SHA256 over content and
  counter; keys in protected flash and in the phone keystore.
- **7 Replay** (`fw/cmd.c:77`) · Evidence found: each phone's counter must increase,
  checked before the motor is touched.
- **8 Pairing** (`fw/pair.c:30`) · Evidence found: the pairing window is open only while
  the button is held; one key per phone, removable alone.
- **9 Malformed messages** (`fw/cmd.c:35`) · Evidence found: length checked against the
  512 B buffer before any copy; unknown command types dropped.
- **10 Button states** (`app/TreatButton.qml:40`) · Evidence found: "Treat dropped" only
  after the dispenser confirms.
- **11 Double tap** (`app/TreatButton.qml:28`) · Evidence found: the button is disabled
  from the tap until the dispenser answers or 3 s pass.
- **12 Tap to radio** (`app/TreatController.cpp:51`) · Evidence found: QML onClicked →
  TreatController::giveTreat → BleLink::send (queued, BLE thread) → characteristic write.
- **13 Accessibility** (`app/TreatButton.qml:12`) · Evidence missing: the button has a
  label, but state changes are not announced.
