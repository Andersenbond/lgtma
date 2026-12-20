# Review plan: cancellable index with progress

Status: confirmed
Confirmed: 2026-12-19 (after DEV-01)
Re-planned for: DEV-01 (handler only sets an Event; the loop polls it)
Previously confirmed: 2026-12-19
Reviewer: standard (setup skipped)

## Differs from your usual plan

- Raised the cancellable worker and scanner to specialist (thread map), because the change adds a signal handler, an Event shared by three threads, and you asked about thread safety of cancel.
- Raised index persistence to specialist (compatibility), because you asked about atomic save on Windows, and you raised persistence to specialist on persistent-todos.
- Added power-loss review on index.json, because your profile's manager rule applies whenever persisted state is touched (the catalogue's "on a device" wording would not force it).
- Added new versus reused components, because the plan has a `new, because` entry (SIGINT handler).
- Security left out (below standard): the change adds no command channel or external input; Ctrl+C is a local signal.
- DEV-01: RP-03 now checks the new design (handler only calls `cancel.set()`, loop polls a `stop` Event) instead of asking whether `loop.quit()` from the handler can re-enter the Queue lock; DEV-01 answers that (yes, it could). RP-03 gets a new test: call the handler while the loop and worker queue locks are held; it must return.
- DEV-01: RP-04 hops redrawn (handler -> Event -> loop poll <=0.1 s -> `cmd_index` calls `worker.close()` + join); new evidence: worst-case stop time (poll + join timeout) against the 1 s budget.
- DEV-01: docsearch/events.py added to reach (RP-02, RP-03); `EventLoop.run(stop=None)` must stay backwards compatible (existing tests/test_events.py and cmd_export).
- DEV-01: REQ-06 tests now set the shared Event passed to the Scanner and IndexWorker constructors instead of calling `cancel()` (RP-01 records the mapping).
- DEV-01 touches no persisted state, so no extra power-loss review. No new review points; still 7.

## Parts and depth

| Part | Depth | Why this depth |
| --- | --- | --- |
| Index command (cli.py, events.py run/stop) | standard | profile backend default; risks Save after cancel, Handler not restored, Progress breaks stdout |
| Cancellable worker and scanner (indexer.py, scanner.py) | specialist | raised by risks Worker never wakes / Scanner blocks loop and concern thread safety of cancel |
| Index persistence (index.py) | specialist | raised by concern atomic save on Windows; minimum power loss |
| Docs (README.md) | skim | profile build/docs-like default; requirement coverage only |

## Risks

| Risk | REQ | Test | Review point |
| --- | --- | --- | --- |
| Save after cancel | REQ-02 | New test: `on_finished` already posted to the loop when cancel is set; index file unchanged | RP-04 (the ordering argument needs judgement) |
| Worker never wakes | REQ-01 | REQ-01 test with slowed worker; REQ-06 test: idle worker blocked in `queue.get()` exits within 1 s after Event set + `close()` | RP-03 |
| Scanner blocks loop | REQ-01 | REQ-01 test with slowed scanner; REQ-06 test: scanner stops emitting after Event set | RP-03 |
| Handler deadlocks on Queue lock (DEV-01) | REQ-01 | New test: hold `loop._queue.mutex` and the worker queue's mutex, call the installed handler in a helper thread, it returns within 1 s | RP-03 (a real signal landing inside `get()` cannot be reproduced on demand) |
| Handler not restored | REQ-01 | Test: `signal.getsignal(SIGINT)` equals the prior handler after normal, cancelled and failing `cmd_index` | RP-05 |
| Progress race | REQ-05 | REQ-05 test (`2/2 files`) | RP-06 (thread of each draw needs judgement) |
| Temp file left behind / rename fails on Windows | REQ-04 | REQ-04 test (json.dump raises); new test where `os.replace` raises leaves old file and no temp | RP-07 (open-file behaviour on Windows needs a manual check) |
| Progress breaks stdout | REQ-05 | Test: stdout is exactly `indexed 2 files\n`, progress only on stderr | none: the test covers it (format also recorded in RP-06) |

## Review points

### RP-01 Requirement coverage
- Part: all four · Depth: skim · Category: Correctness
- Size: quick
- Test: one acceptance test per REQ-01..06 as listed in plan.md (REQ-06 via the shared Event, per DEV-01)
- Evidence the implementer records: entry point, code path and test name per REQ; for REQ-06, which constructor argument replaces `cancel()`; README section that documents Ctrl+C, exit 130 and the progress line.
- Expected reach: cli.py::cmd_index, events.py::EventLoop.run, indexer.py, scanner.py, index.py::Index.save, README.md, all touched tests
- Adds implementation work: no
- Origin: minimum: requirement coverage at skim for every part

### RP-02 New versus reused components
- Part: Index command, worker and scanner · Depth: skim · Category: Reuse
- Size: quick
- Test: Reviewed, no test
- Evidence the implementer records: each new piece (SIGINT handler, threading.Event, `stop` argument on EventLoop.run, Event checks in Scanner/IndexWorker, temp-file helper if any) with the existing thing it resembles (`_DONE` sentinel / `IndexWorker.close`, `EventLoop.quit`, ProgressReporter) and why it is or is not reused.
- Expected reach: cli.py::cmd_index, events.py::EventLoop.run, indexer.py::IndexWorker, scanner.py::Scanner
- Adds implementation work: no
- Origin: minimum: new versus reused whenever the plan has a `new, because` entry

### RP-03 Thread map of cancel
- Part: worker and scanner, Index command · Depth: specialist · Category: Concurrency
- Size: medium
- Test: REQ-01 slowed-scanner and slowed-worker tests; REQ-06 tests; new handler-with-locks-held test; existing tests/test_events.py unchanged and passing
- Evidence the implementer records: per context (signal handler, main/loop thread, worker) what it reads or writes: Event, loop queue, worker queue, Index; confirmation the handler only calls `cancel.set()` and nothing in the main thread calls `cancel.wait()`. Where the scanner and worker check `is_set()` and how often; how a blocked worker wakes (`close()` from `cmd_index` after `run` returns).
- Expected reach: cli.py SIGINT handler, events.py::EventLoop.run, scanner.py::Scanner.run, indexer.py::IndexWorker.run/close
- Adds implementation work: no
- Origin: concern thread safety of cancel; risks Worker never wakes, Scanner blocks loop, Handler deadlocks on Queue lock (DEV-01)

### RP-04 Cancel signal flow and the save decision
- Part: Index command · Depth: standard · Category: Concurrency (signal flow)
- Size: medium
- Test: new test with `on_finished` posted before cancel; REQ-02 tests (existing file byte-identical, no file and no temp when none existed)
- Evidence the implementer records: result of one manual real-terminal Ctrl+C run on a large folder (Windows); each hop from Ctrl+C to exit (handler, Event, loop poll, `close()`, join) and where `on_finished` checks the flag. What happens for Ctrl+C before scan, mid-index, after `finished` queued, and after save started (plan says save completes, exit 0). Poll interval, join timeout, and the worst-case total against the 1 s budget.
- Expected reach: cli.py::cmd_index, cli.py::cmd_index.on_finished, cli.py::main, events.py::EventLoop.run
- Adds implementation work: yes: one manual real-terminal Ctrl+C run, result recorded
- Origin: risk Save after cancel; gap real-terminal Ctrl+C

### RP-05 Exit paths of cmd_index
- Part: Index command · Depth: standard · Category: Correctness (error handling)
- Size: quick
- Test: REQ-03 test (130 and `cancelled, index unchanged` on stderr); handler-restored test for normal, cancelled and exception paths
- Evidence the implementer records: one line per exit (success, cancel, scan or worker error, save error, join timeout): what stderr/stdout show, the return code, and that the `finally` restores the previous SIGINT handler.
- Expected reach: cli.py::cmd_index, cli.py::main
- Adds implementation work: no
- Origin: risk Handler not restored

### RP-06 Progress: thread and format
- Part: Index command · Depth: standard · Category: Concurrency (signal flow) / Correctness (output format)
- Size: quick
- Test: REQ-05 test (`2/2 files` on stderr); stdout-exact test
- Evidence the implementer records: which thread calls `ProgressReporter.start/advance/finish` and through which connection; why `start(total)` cannot run after an `advance`; progress line format, stream, and how skipped files are counted.
- Expected reach: cli.py::cmd_index progress wiring, progress.py::ProgressReporter (used as is)
- Adds implementation work: no
- Origin: risks Progress race, Progress breaks stdout

### RP-07 Atomic save on Windows and power loss
- Part: Index persistence · Depth: specialist · Category: Data (compatibility) / Embedded (power loss)
- Size: medium
- Test: REQ-04 test; new test with `os.replace` raising. Manual on Windows: hold `index.json` open in another process, run `index`, record the outcome
- Evidence the implementer records: temp file name and folder, cleanup on each failure, what the user sees if `os.replace` raises (e.g. PermissionError when the file is open). Whether the data is flushed/fsynced before the rename and what a power cut can leave behind (old file, new file, orphan temp).
- Expected reach: index.py::Index.save, tests/test_index.py
- Adds implementation work: yes: one manual Windows run with the file held open, result recorded
- Origin: concern atomic save on Windows; risk Temp file left behind; minimum: power-loss review when persisted state is touched

## Totals

- Review points: 7 · paired with a test: 6 · adding implementation work: 2
- Total review size: medium (4 quick, 3 medium, 0 deep)

## Planned coverage (estimate, before any code)

Estimated from the files each review point and test is expected to reach; the real figure
comes after implementation.

Headline: ~95% of expected changed lines inside at least one review point or its test.

| Code area | Estimated coverage | Not reached |
| --- | --- | --- |
| cli.py (cmd_index) | ~95% | argparse help text, if changed |
| events.py (EventLoop.run `stop`) | ~100% | — |
| indexer.py, scanner.py | ~100% | — |
| index.py | ~100% | — |
| README.md | ~80% (RP-01 only) | wording beyond the Ctrl+C/progress section |
| tests | reached as paired tests | — |

| Concern | State | Points or reason |
| --- | --- | --- |
| Memory | skipped on purpose | no new allocation pattern; desktop CLI |
| Timing | covered | RP-03, RP-04 (1 s budget, poll interval, join timeout, scanner check interval) |
| Concurrency | covered | RP-03, RP-04, RP-06 |
| Security | skipped on purpose | no external input or command channel added |
| Error handling | covered | RP-05, RP-07 |
| UI states | covered | RP-05, RP-06 (progress, cancelled message, exit code) |
| Accessibility | skipped on purpose | plain-text CLI output |
| Compatibility | covered | RP-07 (Windows rename); RP-03 (`EventLoop.run()` without `stop` unchanged); index.json format unchanged |

## Gaps

| Gap | Kind | Reason or proposal |
| --- | --- | --- |
| Ctrl+C on POSIX (only Windows machine) | skipped on purpose | no POSIX machine; in-process SIGINT test runs on both; reviewer is asked about a real-terminal POSIX run |
| Real-terminal Ctrl+C on a large folder (REQ-01 manual check) | covered | manual Windows run recorded under RP-04 (adds implementation work) |
| Real SIGINT landing inside `queue.get()` | covered (proxy) | not reproducible on demand; the locks-held handler test plus RP-03 evidence stand in for it |
| Second Ctrl+C while cancelling | skipped on purpose | plan does not define it; RP-05 records what happens |

## Out of scope, worth considering

Not part of the plan and not reviewed. Changing the design means going back to design.

- Leftover temp file cleanup on the next run: a power cut mid-save can orphan the temp file and nothing removes it.
- Second Ctrl+C forces immediate exit: common CLI convention if the 1 s join is ever too slow.

## Suggested diagrams

- Sequence (Ctrl+C to exit across signal handler, loop thread, worker): after DEV-01 the cancel goes handler -> Event -> loop poll -> `close()` -> join, plus a queued `on_finished`; one picture answers RP-03 and RP-04 faster than prose. Adds work: hops recorded while coding (already the RP-04 evidence).
- Not suggested: state machine (cancel has two states), block (no new module; events.py only gains an argument), class (no new classes), signal map (only two new queued connections).
