# Tour: cancellable index with progress (10 files, 6 requirements, 7 review points)

`docsearch index` can now be stopped with Ctrl+C: a SIGINT handler sets a shared Event that the loop, scanner and worker poll. A cancelled run writes nothing and exits 130. The index is saved atomically (temp file, fsync, `os.replace`), and stderr shows a `done/total files` progress line.

> Reading guide, not proof of correctness. Locations were opened by the tour writer;
> reasoning is the implementer's account from decisions.md. Generated 2026-12-19
> against a369041 (see Hotspot 1: the given base 67c2291 already contains the change).

## Deviations

### DEV-01 Ctrl+C handler only sets an Event; the loop polls it
- Plan said: the SIGINT handler "only sets a shared `threading.Event` and posts `loop.quit()`"; Scanner/IndexWorker get a `cancel()` method.
- Implemented: handler only calls `cancel.set()` (`docsearch/cli.py:30 on_sigint`). `EventLoop.run(stop=None)` polls the Event every 0.1 s (`docsearch/events.py:31`). `cmd_index` calls `worker.close()` and `join(0.8)` in `finally` (`docsearch/cli.py:77-78`). Scanner and worker take `cancel=` in their constructors (`docsearch/scanner.py:10`, `docsearch/indexer.py:11`).
- Effect: same user behaviour. events.py is now in scope, and REQ-06 is tested through the shared Event instead of `cancel()`.
- Handled: the review plan was re-planned for DEV-01 (RP-03, RP-04, new locks-held test, events.py added to reach) and confirmed 2026-12-19.

### DEV-02 REQ-01's 1 s budget is not met during a large save or during Python start-up
- Plan said: REQ-01 stops "within 1 second, at any stage"; also "save completes" if Ctrl+C lands after the save started.
- Implemented: no code change. Kept the save-completes decision (`docsearch/cli.py:50 on_finished`, `docsearch/index.py:48 Index.save`). In the manual run a 67 MB save took 1.66 s after Ctrl+C (exit 0). Ctrl+C in the first ~0.1 s, before the handler is installed, gives Python's default traceback and exit 0xC000013A.
- Effect: Ctrl+C stops in ~0.1 s while scanning or indexing. Once saving has begun, it takes as long as the save. The index is never broken.
- Handled: log says "Touches review points: none" and records it in RP-04 evidence. FLAG: not sent back to the review manager. It changes REQ-01's acceptance and the RP-04 "worst case vs 1 s budget" answer, and the review plan lists only a DEV-01 re-plan.

### FLAG: unlogged deviation — save-error exit code 1
- Plan said: no save-error handling. RP-05 lists a "save error" exit but the plan defines no behaviour for it.
- Implemented: `OSError` from `Index.save` prints `could not save index to ...` and returns 1 (`docsearch/cli.py:59`, `docsearch/cli.py:85`).
- Effect: before, this was a traceback. It is recorded only under REQ-03 "Unsure or simplified", with no DEV entry.

## Review coverage

Planned (estimate from the review plan): ~95% overall. These are estimates, not measured.

| Code area | Planned | Located by the tour writer | Not reached |
| --- | --- | --- | --- |
| cli.py (cmd_index) | ~95% | all of its points (RP-01, 02, 03, 04, 05, 06) | none (argparse help unchanged) |
| events.py (`run(stop)`) | ~100% | all (RP-02, RP-03, RP-04) | none |
| indexer.py, scanner.py | ~100% | all (RP-01, RP-02, RP-03) | none |
| index.py | ~100% | all (RP-07) | none |
| README.md | ~80% | RP-01 (`README.md:13`) | none |
| tests | reached as paired tests | all planned tests present | none |

| Concern | State |
| --- | --- |
| Memory | skipped on purpose: no new allocation pattern; desktop CLI |
| Timing | covered (RP-03, RP-04). See DEV-02: the budget is exceeded during save |
| Concurrency | covered (RP-03, RP-04, RP-06) |
| Security | skipped on purpose: no external input or command channel added |
| Error handling | covered (RP-05, RP-07) |
| UI states | covered (RP-05, RP-06) |
| Accessibility | skipped on purpose: plain-text CLI output |
| Compatibility | covered (RP-07 Windows rename; RP-03 `run()` without `stop`) |
| Thread safety of cancel (plan concern) | covered (RP-03) |
| Atomic save on Windows (plan concern) | covered (RP-07, manual run recorded) |

| Risk | REQ | Planned check | Present |
| --- | --- | --- | --- |
| Save after cancel | REQ-02 | test + RP-04 | yes (`tests/test_cli_cancel.py:96`) |
| Worker never wakes | REQ-01 | tests + RP-03 | yes (`tests/test_cli_cancel.py:47`, `tests/test_indexer.py:29`) |
| Scanner blocks loop | REQ-01 | tests + RP-03 | yes (`tests/test_cli_cancel.py:47` [scanner], `tests/test_scanner.py:23`) |
| Handler deadlocks on Queue lock (DEV-01) | REQ-01 | test + RP-03 | yes (`tests/test_cli_cancel.py:126`) |
| Handler not restored | REQ-01 | test + RP-05 | yes (`tests/test_cli_cancel.py:151`: normal, cancelled, exception) |
| Progress race | REQ-05 | test + RP-06 | yes (`tests/test_cli_cancel.py:184`) |
| Temp file left behind / rename fails on Windows | REQ-04 | tests + RP-07 | yes (`tests/test_index.py:37`, `tests/test_index.py:57`; manual run recorded) |
| Progress breaks stdout | REQ-05 | test only | yes (`tests/test_cli_cancel.py:192`, exact stdout) |

| REQ | Behaviour | Located | Flags |
| --- | --- | --- | --- |
| REQ-01 | Ctrl+C stops within 1 s | yes | 1 (DEV-02) |
| REQ-02 | Cancel writes nothing | yes | 0 |
| REQ-03 | Cancel message + exit 130 | yes | 1 (unlogged save-error exit) |
| REQ-04 | Atomic save | yes | 0 |
| REQ-05 | Progress line on stderr | yes | 0 |
| REQ-06 | Scanner/worker cancellable | yes | 0 |

Untraced changes: none.
Tests:
- `tests/test_cli_cancel.py` (new) covers REQ-01/02/03/05, the handler restore, the locks-held handler and the save error.
- `tests/test_index.py` covers REQ-04.
- `tests/test_indexer.py` (new) and `tests/test_scanner.py` cover REQ-06.
- `tests/test_cli.py` is unchanged and still covers the `indexed 2 files` check (`tests/test_cli.py:12`).
- The plan put the CLI tests in `tests/test_cli.py`; they were added in the new `test_cli_cancel.py` instead.

Measured coverage needs the check script (not in this version).

## Hotspots

1. Inputs: the given base/fork point 67c2291 is the commit that contains the whole change, so `git diff 67c2291 -- <file>` is empty and the "changed files" list says none. This tour reads `git diff a369041 67c2291`; review with that range. FLAG
2. DEV-02: REQ-01's 1 s budget is broken during a save (1.66 s measured) and at start-up. It is logged with "Touches review points: none" and has no re-plan, although it changes RP-04's budget answer (`docsearch/cli.py:50`). FLAG: not sent back to the review manager
3. REQ-03/RP-05: new save-error path (stderr message, return 1) not in the plan and logged only under "Unsure or simplified" (`docsearch/cli.py:59`). FLAG: unlogged deviation
4. RP-05: a non-OSError exception in the worker thread kills it without emitting `finished`, so the loop runs until Ctrl+C. The log says this is pre-existing and unchanged (`docsearch/indexer.py:45`). Observation
5. REQ-04: `mkstemp` gives the temp file mode 0600, so after `os.replace` the saved index.json is owner-only on POSIX (`docsearch/index.py:59`). Unsure (logged)
6. RP-07: the folder is not fsynced after the rename, so after a power cut the rename may be lost (old file comes back). An orphan `index.json.*.tmp` is never cleaned up (`docsearch/index.py:65`). Unsure (logged); cleanup is out of scope in the review plan
7. REQ-05: no progress is shown while the scan runs, so a very large tree is silent at first. `skipped` lines now start with a newline (`docsearch/cli.py:45`). Unsure (logged)
8. REQ-01: the handler is installed only when `cmd_index` runs on the main thread; elsewhere Ctrl+C keeps its default behaviour (`docsearch/cli.py:69`). Unsure (logged)
9. REQ-06: `Scanner.cancelled` and `IndexWorker.cancelled` are identical one-line helpers (`docsearch/scanner.py:17`, `docsearch/indexer.py:26`). Possible duplicate (minor)
10. RP-03: the deadlock test calls the handler from a helper thread while holding both queue mutexes. A real signal landing inside `get()` on the main thread cannot be reproduced, and the review plan accepts this proxy (`tests/test_cli_cancel.py:126`). Unsure
11. POSIX real-terminal Ctrl+C was never run (Windows only). The reviewer is asked about it. Not covered (skipped on purpose)

## Review points

### Index command · standard

#### RP-04 Cancel signal flow and the save decision — Evidence found
`docsearch/cli.py:54 cmd_index.on_finished` (the cancel check before save)

- Hops, as located: Ctrl+C → `on_sigint` `cancel.set()` (`cli.py:34`) → scanner returns at its next file (`scanner.py:28`) → `EventLoop.run` sees `stop` at the top of its next iteration, at most 0.1 s later (`events.py:31`, `get(timeout=0.1)` at `events.py:34`) → `finally`: `worker.close()` + `join(WORKER_JOIN_TIMEOUT=0.8)` (`cli.py:77-78`, constant `cli.py:18`) → handler restored → `return EXIT_CANCELLED` (`cli.py:90`).
- Two guards stop a queued save: the loop stops taking queued calls, and `on_finished` re-checks the Event (`cli.py:54`).
- Worst case: 0.1 + 0.8 ≈ 0.9 s plus the current file read. The exception is a save already under way (DEV-02).
- The log records a manual Windows run (20 000 notes) with the outcome for each stage. Mid-scan and mid-index stops took 0.000–0.094 s. During the save, the save completed (rc 0, 1.656 s). During start-up, Python's default traceback.

Test: `tests/test_cli_cancel.py:96` (both variants), `:47`, `:82` · Review size: medium

#### RP-05 Exit paths of cmd_index — Evidence found
`docsearch/cli.py:75` (`finally`)

| Exit | What the user sees | Return code |
| --- | --- | --- |
| success | stdout summary | 0 (`cli.py:84`) |
| save OSError | stderr `could not save index...` | 1 (`cli.py:86`) |
| cancel, any stage | stderr `cancelled, index unchanged` | 130 (`cli.py:89-90`) |
| Ctrl+C after save started | success output | 0 |
| join timeout | treated as cancel | 130 |
| exception on the loop thread | traceback | — |
| second Ctrl+C | no effect | — |

`finally` restores the previous handler (`cli.py:80`). `main` returns the value and `__main__` turns it into the exit code (`docsearch/__main__.py:3`). Matches the code.

Test: `tests/test_cli_cancel.py:151`, `:218`, `:47` · Review size: quick

#### RP-06 Progress: thread and format — Evidence found
`docsearch/cli.py:40` (progress wiring)

- `start(total)` runs from `scanner.done`, a direct connection on the loop thread inside `Scanner.run` (`cli.py:40`).
- `advance` runs from `file_indexed` and `failed`, both queued to the loop (`cli.py:42`, `cli.py:48`). Skipped files advance too (`cli.py:46`).
- `finish` runs in `on_finished` (`cli.py:56`) or at the tail (`cli.py:88`).
- So every call is on the main thread. Queued advances can run only after `Scanner.run` returns.
- Output goes to stderr by default (`docsearch/progress.py:33`).

Test: `tests/test_cli_cancel.py:184`, `:196` · Review size: quick

### Cancellable worker and scanner · specialist

#### RP-03 Thread map of cancel — Evidence found
`docsearch/cli.py:30 on_sigint`

- Handler: only `cancel.set()` (`cli.py:34`); no queue, Index, progress or print. Grep finds no `.wait(` in `docsearch/`, which matches the claim that nothing waits on the Event.
- Main/loop thread:
  - polls `stop.is_set()` at the top of each loop iteration (`events.py:31`);
  - runs `Scanner.run`, which checks the Event per directory and per file (`scanner.py:24`, `scanner.py:28`) and calls `worker.add` (a queue put);
  - runs the queued slots;
  - after the loop, calls `worker.close()` and `join` (`cli.py:77-78`).
- Worker: blocks in `queue.get()`, checks the Event after each get (`indexer.py:37`) and emits signals queued to the loop. An idle worker is woken by the `_DONE` sentinel from `close()` (`indexer.py:32`).
- `run()` without `stop` behaves as before; `tests/test_events.py` is unchanged.

Test: `tests/test_cli_cancel.py:47` [worker|scanner], `:126`; `tests/test_indexer.py:8`, `:29`; `tests/test_scanner.py:23` · Review size: medium

### Index command, worker and scanner · skim

#### RP-02 New versus reused components — Evidence found
`docsearch/cli.py:21 cmd_index`

- New:
  - `on_sigint`: resembles `EventLoop.quit` (`events.py:49`), but quit is unsafe from a handler.
  - the `cancel` Event.
  - the `stop` argument on the existing `run`.
  - `cancel=` and `cancelled()` on Scanner and IndexWorker.
- Reused: `IndexWorker.close`/`_DONE` for the wake-up; `ProgressReporter` unchanged (also used by `cmd_export`, `cli.py:107`).
- The atomic save is inline in `Index.save`.
- Grep found no other `Event()` or `cancel` helper. The two `cancelled()` helpers duplicate each other (Hotspot 9).

Test: Reviewed, no test · Review size: quick

### All parts · skim

#### RP-01 Requirement coverage — Evidence found
`docsearch/cli.py:21 cmd_index`

- The log lists an entry and tests for each REQ, and every listed test exists.
- REQ-06: the `cancel=<threading.Event>` constructor argument replaces `cancel()`.
- The README paragraph covering progress, Ctrl+C, exit 130 and the atomic save is at `README.md:13`.

Test: one per REQ (see Requirements) · Review size: quick

### Index persistence · specialist

#### RP-07 Atomic save on Windows and power loss — Evidence found
`docsearch/index.py:48 Index.save`

- Writes `mkstemp(prefix="index.json.", suffix=".tmp", dir=<target folder>)` (`index.py:59`), then `json.dump`, `flush` and `fsync` (`index.py:64`), then `os.replace` (`index.py:65`).
- `except BaseException` removes the temp file and re-raises (`index.py:66`). A PermissionError reaches the user as a stderr message with exit 1 (`cli.py:59`).
- Manual Windows run (log), with the file held open by another process: rc 1, file unchanged, no temp file left.
- Power cut: either the old file (plus possibly an orphan temp) or the new file. The folder is not fsynced (Hotspot 6).

Test: `tests/test_index.py:37`, `tests/test_index.py:57`; manual run recorded · Review size: medium

## Requirements

### REQ-01 Ctrl+C during `index` stops the command within 1 second
Entry: `docsearch/cli.py:30 cmd_index.on_sigint`, Ctrl+C while `python -m docsearch index <folder>` runs (`docsearch/__main__.py:3` → `docsearch/cli.py:139 main` → `docsearch/cli.py:21 cmd_index`)

1. `docsearch/cli.py:70 cmd_index`: installs `on_sigint`, saving the previous handler (main thread only, `cli.py:69`).
2. `docsearch/cli.py:34 on_sigint`: `cancel.set()` only.
3. `docsearch/scanner.py:28 Scanner.run`: if scanning, returns before the next file without `done`.
4. `docsearch/events.py:31 EventLoop.run`: `stop.is_set()` makes it return, at most 0.1 s later.
5. `docsearch/cli.py:77 cmd_index` `finally`: `worker.close()` wakes an idle worker; `join(timeout=0.8)` (`cli.py:78`).
6. `docsearch/cli.py:80 cmd_index`: restores the previous SIGINT handler.

Why (decision log): a raised KeyboardInterrupt "can be raised anywhere (inside save, inside a queue lock)", and posting or putting from the handler can deadlock on the non-reentrant Queue lock (DEV-01). A join without timeout could break the budget on a stuck read; the worker is a daemon thread and nothing is saved. Rejected: catching KeyboardInterrupt; join without timeout.
New: `on_sigint`, `cancel` Event, `WORKER_JOIN_TIMEOUT` | Reused: `EventLoop.run` (new `stop` arg), `IndexWorker.close` | Unsure: handler only on the main thread; a second Ctrl+C only sets the Event again
FLAG: budget not met during save or start-up (DEV-02, Hotspot 2).

### REQ-06 Scanner and worker can be cancelled
Entry: `docsearch/cli.py:34 on_sigint` sets the shared Event passed at `docsearch/cli.py:25-26`. The log names `Scanner.run`/`IndexWorker.run`, the inner functions on the same path.

1. `docsearch/scanner.py:24 Scanner.run`: checks `cancelled()` per directory and per file (`scanner.py:28`), then returns without emitting `done`.
2. `docsearch/indexer.py:36 IndexWorker.run`: after each `queue.get()`, breaks if `_DONE` or `cancelled()` (`indexer.py:37`).
3. `docsearch/indexer.py:49 IndexWorker.run`: still emits `finished(count)`, which `on_finished` ignores after cancel.

Why (decision log): a `cancel()` method that also woke the worker needs `queue.put`, which must not run in the handler (DEV-01). Rejected: `cancel()` method, for that reason; `get(timeout)` polling, because the `_DONE` sentinel already wakes the worker with no delay.
New: `cancel` constructor argument + `cancelled()` on Scanner and IndexWorker | Reused: `IndexWorker.close`, `_DONE` | Unsure: a cancelled Scanner never emits `done`, so `cmd_index` closes the worker itself

### REQ-02 A cancelled `index` writes nothing
Entry: `docsearch/cli.py:67`: `worker.finished` queued to the loop → `cmd_index.on_finished`

1. `docsearch/events.py:31 EventLoop.run`: once the Event is set, the loop returns and no more queued calls run, including a queued `on_finished`.
2. `docsearch/cli.py:54 on_finished`: if the Event is set, returns before `progress.finish` and `index.save` (`cli.py:58`).

Why (decision log): two guards on the only call to `Index.save`, covering a Ctrl+C that arrives while `on_finished` is queued or between loop iterations. Rejected: saving a partial index (user chose to keep the old file).
New: none | Reused: `cmd_index.on_finished` | Unsure: Ctrl+C after the check but before the save finishes lets the save complete, exit 0

### REQ-04 Saving the index is atomic
Entry: `docsearch/cli.py:58 on_finished` → `docsearch/index.py:48 Index.save`

1. `docsearch/index.py:59 Index.save`: `tempfile.mkstemp` in the target's folder, with a unique name.
2. `docsearch/index.py:64 Index.save`: `json.dump`, `flush`, `os.fsync`.
3. `docsearch/index.py:65 Index.save`: `os.replace(tmp, path)`.
4. `docsearch/index.py:66 Index.save`: on any `BaseException`, removes the temp file and re-raises.

Why (decision log): a fixed `index.json.tmp` name would collide between two concurrent runs, and writing in place leaves truncated JSON when interrupted. Rejected: fixed temp name; writing in place.
New: none (inline) | Reused: `Index.save` | Unsure: 0600 mode on POSIX; folder not fsynced

### REQ-05 Progress line `done/total files` on stderr
Entry: `docsearch/cli.py:27 cmd_index` (`ProgressReporter("files")`), drawn while `index` runs

1. `docsearch/cli.py:40`: `scanner.done` → `ProgressReporter.start(total)` (direct, loop thread; `docsearch/progress.py:18`).
2. `docsearch/cli.py:42`: `worker.file_indexed` queued to the loop → `advance()` (`docsearch/progress.py:23`).
3. `docsearch/cli.py:44 on_failed`: queued; prints `\nskipped ...` to stderr, then `advance()`.
4. `docsearch/cli.py:56 on_finished`: `progress.finish()` before the save; summary on stdout at `cli.py:63`.

Why (decision log): ProgressReporter is not thread-safe, so every call runs on the loop thread. Rejected: drawing from the worker thread.
New: `cmd_index.on_failed` | Reused: `progress.py::ProgressReporter` | Unsure: no progress while scanning; leading newline on `skipped`

### REQ-03 Cancel prints `cancelled, index unchanged` and exits 130
Entry: `docsearch/cli.py:82 cmd_index` tail, reached after `loop.run` returns on cancel

1. `docsearch/cli.py:82 cmd_index`: no `status` in `result`, so this is a cancel (`saved`: 0, `error`: 1).
2. `docsearch/cli.py:87 cmd_index`: ends the progress line if a total was set.
3. `docsearch/cli.py:89 cmd_index`: prints `cancelled, index unchanged` to stderr; returns `EXIT_CANCELLED` (130, `cli.py:17`).
4. `docsearch/cli.py:141 main` → `docsearch/__main__.py:3` `SystemExit(130)`.

Why (decision log): `main()` already maps return values to the exit code. Rejected: raising an exception for cancel.
New: `EXIT_CANCELLED`, `result` dict | Reused: `cli.py::main` return-code path | Unsure: added save-error exit 1
FLAG: save-error exit is an unlogged deviation (Hotspot 3).

## Suggested diagrams

The review plan keeps one: a sequence diagram of Ctrl+C to exit. One picture answers RP-03 and RP-04 faster than prose.

```mermaid
sequenceDiagram
    participant U as Ctrl+C
    participant H as on_sigint (main thread)
    participant L as EventLoop.run / Scanner.run (main thread)
    participant W as IndexWorker (thread)
    U->>H: SIGINT, at the next bytecode
    H->>H: cancel.set() (no queue, no print)
    L->>L: Scanner.run sees is_set() at next file, returns without done
    L->>L: run(stop) sees is_set() within 0.1 s, returns
    W->>W: after current file, get() then is_set(), break, emit finished (queued, never run)
    L->>W: finally: close() puts _DONE (wakes idle worker)
    L->>W: join(timeout=0.8)
    L->>L: restore handler; no status, so stderr message, return 130
```
