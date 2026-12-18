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

| REQ | Behaviour | Risk the manager will see | Effort |
| --- | --- | --- | --- |
| REQ-01 | Tapping "Give treat" sends one command | Double tap sends two | S |
| REQ-02 | The dispenser accepts commands only from paired phones | Someone outside the family sends a treat; a recorded command is replayed | M |
| REQ-03 | One accepted command drops exactly one treat; the motor stops on a timeout | Motor runs twice or never stops; power cut mid-dispense | M |
| REQ-04 | The daily limit is enforced on the dispenser | Limit bypassed after a power cut or by an old app | S |
| REQ-05 | The app shows sending, dropped, limit reached, not paired, out of range | App says "dropped" before the treat falls | S |

## Reviewer presets

| Reviewer | Firmware | Security | App button |
| --- | --- | --- | --- |
| Embedded specialist | specialist | standard | skim |
| App developer | skim | standard | specialist |
| Generalist | standard | standard | standard |
| I just want it to work | skim | standard (minimum: adds a command channel) | skim |

## Review points

A point is proposed when its depth is at or below the part's depth. "Power loss
mid-dispense" is added for every reviewer, because of the deviation in the report.

### Dispenser firmware

| Point | Depth | Test | Evidence | Size | Adds work |
| --- | --- | --- | --- | --- | --- |
| Daily limit on the dispenser | skim | Sixth treat of the day is refused | Where the counter lives and when it resets | quick | no |
| Motor state machine and timeout | standard | One accepted command gives exactly one dispense | State diagram; timeout value and why | medium | no |
| Power loss mid-dispense | added by deviation | Reviewed, no test | What is saved, and what boot does | medium | no |
| Memory budget and allocation map | specialist | Build fails above the 48 KB RAM budget | Allocation map: what, where, size, why | deep | yes: every allocation, its size and why, recorded while coding |
| Interrupt safety | specialist | Reviewed, no test | Data shared between the Bluetooth callback and the motor task, and how it is protected | medium | no |

### Command security

| Point | Depth | Test | Evidence | Size | Adds work |
| --- | --- | --- | --- | --- | --- |
| Signed commands and key storage | skim | An unsigned command is rejected | Request flow from button to motor; where keys live | medium | no |
| Replay protection | standard | A repeated counter is rejected | Where the counter is checked and stored | quick | no |
| Who can pair a phone | standard | Pairing needs the dispenser button held for 3 s | Pairing flow | medium | no |
| Malformed messages | specialist | Fuzz test of the command parser | Length checks before any copy | quick | no |

### App button

| Point | Depth | Test | Evidence | Size | Adds work |
| --- | --- | --- | --- | --- | --- |
| Button feedback states | skim | UI test against a simulated dispenser | One line per state, with its trigger | quick | no |
| Double tap gives one treat | standard | Two taps within 1 s send one command | Where the button is disabled | quick | no |
| Signal flow from tap to Bluetooth | specialist | Reviewed, no test | Sequence diagram | medium | yes: a sequence of every hop from tap to radio |
| Accessibility | specialist | Reviewed, no test | Labels and announcements | quick | no |

## Planned coverage (embedded specialist preset)

| Code area | Coverage | Not reached |
| --- | --- | --- |
| Firmware: motor and limit | 100% | — |
| Firmware: Bluetooth and commands | 100% | — |
| App: Bluetooth link | 100% | — |
| Build and config | 60% | `fw/config.h` |
| App: button and screen | 53% | `app/TreatController.cpp` |

Concerns: Memory 1 point · Timing 1 · Concurrency 1 · Security 3 · Error handling 2 ·
UI states 1 · Accessibility skipped on purpose (app button at skim) · Compatibility **not
covered**: older app versions talking to new firmware; nobody decided.

Diagrams suggested: sequence from tap to motor (crosses phone, radio and firmware); motor
state machine. Not suggested: class diagram (few, small classes).

Contrast: the same manager on a 30-line Python script that exports treat history to CSV
gives one review point (column names and date format of the output) and one test (a known
history produces a known file). No firmware, security or UI points.

## Sample report

### Deviation: daily count is saved hourly, not on every treat
- Plan said: save the treat counter to flash on every treat (REQ-04).
- Implemented: counter kept in RAM and saved once an hour, to limit flash wear
  (`fw/limit.c:40`).
- Effect: after a power cut, up to an hour of treats is forgotten, so the dog can get more
  than the daily limit.
- Handled: touches a review point, so the plan went back to the manager, which added
  "Power loss mid-dispense" for every reviewer.

### Findings per point

| Point | Anchor | State | Finding |
| --- | --- | --- | --- |
| Daily limit on the dispenser | `fw/limit.c:40` | Flag | Counter in RAM, saved hourly, reset at midnight using the time the phone sent at pairing. Flag: clock drift not handled; midnight can move by minutes per month. |
| Motor state machine and timeout | `fw/dispense.c:42` | Evidence found | Idle, running, done or jammed. Motor stops after 1.5 s even if the drop sensor never fires; value from the motor's stall time in its datasheet. |
| Power loss mid-dispense | `fw/boot.c:18` | Flag | On boot the motor is driven home and no treat is dropped. Counter restarts from the last hourly save. Flag: linked to the deviation; the limit can be exceeded after a power cut. |
| Memory budget and allocation map | `fw/memory.ld` | Evidence found | No heap; every buffer static; 31 KB of 48 KB used. BLE receive buffer `fw/ble_rx.c:12` 512 B (longest command plus signature); pairing table `fw/keys.c:9` 8 × 48 B (up to 8 phones); motor task stack `fw/tasks.c:22` 2 KB (measured peak 1.1 KB). |
| Interrupt safety | `fw/ble_rx.c:58` | Evidence found | One shared item, the pending-command flag: set in the Bluetooth callback, read by the motor task, atomic store. |
| Signed commands and key storage | `fw/cmd.c:61` | Evidence found | HMAC-SHA256 over content and counter. Keys in protected flash; app key in the phone keystore. |
| Replay protection | `fw/cmd.c:77` | Evidence found | Each phone's counter must increase; checked before the motor is touched. |
| Who can pair a phone | `fw/pair.c:30` | Evidence found | Pairing window open only while the physical button is held; one key per phone, removable alone. |
| Malformed messages | `fw/cmd.c:35` | Evidence found | Length checked against the 512 B buffer before any copy; unknown command types dropped. |
| Button feedback states | `app/TreatButton.qml:40` | Evidence found | Sending, treat dropped, limit reached, not paired, out of range. "Treat dropped" only after the dispenser confirms. |
| Double tap gives one treat | `app/TreatButton.qml:28` | Evidence found | Button disabled from tap until the dispenser answers or 3 s pass. |
| Signal flow from tap to Bluetooth | `app/TreatController.cpp:51` | Evidence found | QML onClicked → TreatController::giveTreat → BleLink::send (queued, BLE thread) → characteristic write. |
| Accessibility | `app/TreatButton.qml:12` | Evidence missing | Accessible.name set; state changes not announced. |
