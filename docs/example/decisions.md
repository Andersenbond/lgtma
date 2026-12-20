# Decisions: cancellable index with progress

Written by the implementer while coding. Entries are added as each REQ, review point and
deviation happens, not at the end.

## Deviations

### DEV-01 Ctrl+C handler only sets an Event; the loop polls it
- Plan said: the SIGINT handler "only sets a shared `threading.Event` and posts `loop.quit()`" (plan.md Decisions; RP-03, RP-04).
- Did instead: the handler only calls `cancel.set()` (cli.py::cmd_index handler). `events.py::EventLoop.run` gains an optional `stop` Event that it checks every iteration (≤0.1 s, its existing `get` timeout). After the loop returns, `cmd_index` itself (normal main-thread code, not the handler) wakes the worker with `IndexWorker.close()` and joins it. Scanner and worker get the same Event in their constructors and check it per file.
- Why: `queue.Queue` guards itself with a non-reentrant `threading.Lock`. A Python signal handler runs on the main thread between bytecodes, so it can run while the main thread holds that lock (inside `EventLoop.run`'s `get()`, or inside `worker.add` → `queue.put` while the scanner runs). Calling `loop.quit()` (a `put`) or `worker.close()` from the handler would then try to take the same lock again and hang forever. `Event.set` from the handler is safe: the main thread never calls `wait()` on that Event, and `is_set()` takes no lock. This answers RP-03's re-entry question: yes, the planned design could deadlock.
- Effect: same behaviour for the user. Code now touches docsearch/events.py (new optional `stop` argument on `EventLoop.run`, backwards compatible); the handler never touches a queue.
- Touches review points: RP-03, RP-04 (changes the cancel path they cover); new file in reach: events.py
- Handled: review manager rewrote RP-03 (new design, re-entry question answered, new locks-held handler test) and RP-04 (new hop list, worst-case stop time vs 1 s), added risk "Handler deadlocks on Queue lock", added events.py to RP-02/RP-03 reach, REQ-06 tests use the shared Event. User confirmed 2026-12-19; join timeout set to 0.8 s.

### DEV-02 REQ-01's 1 s budget is not met during a large save or during Python start-up
- Plan said: REQ-01 "Ctrl+C during `index` stops the command within 1 second, at any stage"; plan.md Decisions also says a Ctrl+C after the save started lets the save complete.
- Did instead: kept the plan's save decision (cli.py::cmd_index.on_finished, index.py::Index.save). Found in the manual run that the two conflict for large indexes: a 67 MB save took 1.66 s after Ctrl+C (completed, exit 0). A Ctrl+C in the first ~0.1 s, while Python is still importing modules (before cmd_index installs its handler), gives Python's default KeyboardInterrupt traceback and exit 0xC000013A.
- Why: interrupting the save would mean either a partial index (forbidden) or abandoning a complete one; finishing it is the plan's choice. Start-up happens before any docsearch code runs, and nothing has been written yet.
- Effect: for the user, Ctrl+C stops within ~0.1 s while scanning or indexing, but can take as long as the save (proportional to index size) once saving began; in both edge cases the index is never broken.
- Touches review points: none (no code change; recorded in RP-04's evidence, which already covers the "after save started" case)

## Requirements

### REQ-06 Scanner and worker can be cancelled
- Entry: docsearch/scanner.py::Scanner.run, docsearch/indexer.py::IndexWorker.run
- Path: cli.py::cmd_index handler sets Event -> scanner.py::Scanner.cancelled (checked per directory and per file name) -> returns without emitting `done`; indexer.py::IndexWorker.run checks IndexWorker.cancelled after each queue.get -> breaks -> emits finished
- Approach: one shared `threading.Event`, passed as the new optional `cancel` constructor argument to Scanner and IndexWorker (replaces the `cancel()` method in plan.md, per DEV-01: a method that also put `_DONE` would be unsafe from the handler). A worker idle in `queue.get()` is woken by the existing `close()` sentinel, called from cmd_index after the loop returns.
- Rejected: a `cancel()` method on each object that also wakes the worker, because waking needs `queue.put`, which must not run in the signal handler (DEV-01). Rejected: `get(timeout=...)` polling in the worker, because the existing `_DONE` sentinel already wakes it with no polling delay.
- Unsure or simplified: a cancelled Scanner does not emit `done`, so `progress.start` and the direct `worker.close` never run for it; cmd_index closes the worker itself. The worker still emits `finished` on cancel (on_finished ignores it).
- New: Scanner.cancel/cancelled, IndexWorker.cancel/cancelled (REQ-06) | Reused: IndexWorker.close and `_DONE` sentinel (wake-up)

### REQ-04 Saving the index is atomic
- Entry: docsearch/index.py::Index.save
- Path: cli.py::cmd_index.on_finished -> index.py::Index.save -> tempfile.mkstemp (same folder) -> json.dump + flush + os.fsync -> os.replace
- Approach: write the whole index to a unique temp file next to the target, fsync it, then `os.replace` it over the old file; on any exception (BaseException, so KeyboardInterrupt too) delete the temp and re-raise.
- Rejected: a fixed `index.json.tmp` name, because two concurrent runs would write the same temp file. Rejected: writing in place, because an interrupted write leaves truncated JSON.
- Unsure or simplified: on POSIX `mkstemp` creates the file with mode 0600, so after the first save index.json is owner-only instead of following the umask; harmless for a personal notes index, not handled. The folder is not fsynced after the rename (no portable way on Windows), so after a power cut the rename itself may be lost (old file is back, still valid).
- New: none (inline in Index.save) | Reused: Index.save

### REQ-01 Ctrl+C stops `index` within 1 second
- Entry: docsearch/cli.py::cmd_index.on_sigint
- Path: cli.py::cmd_index.on_sigint (cancel.set) -> scanner.py::Scanner.run returns at next file (if scanning) -> events.py::EventLoop.run(stop=cancel) returns within 0.1 s -> cli.py::cmd_index finally: IndexWorker.close + join(0.8 s) -> signal handler restored
- Approach: the handler only sets one shared Event (DEV-01); every long-running piece polls it at a fine grain (scanner per file, worker per file, loop every 0.1 s); the main thread then wakes and joins the worker with a bounded timeout.
- Rejected: catching KeyboardInterrupt, because it can be raised anywhere (inside save, inside a queue lock). Rejected: join without timeout, because a worker stuck on one slow file read would break the 1 s budget; it is a daemon thread and nothing is saved after cancel.
- Unsure or simplified: the handler is installed only when cmd_index runs on the main thread (signal.signal raises otherwise); off the main thread Ctrl+C keeps its default behaviour. A second Ctrl+C just sets the Event again.
- New: cmd_index.on_sigint, `cancel` Event, WORKER_JOIN_TIMEOUT (REQ-01) | Reused: EventLoop.run (new `stop` arg), IndexWorker.close

### REQ-02 A cancelled `index` writes nothing
- Entry: docsearch/cli.py::cmd_index.on_finished
- Path: worker.finished (queued) -> cli.py::cmd_index.on_finished checks cancel.is_set() -> returns without save; or EventLoop.run returns on stop before on_finished runs at all
- Approach: two guards on the only call to Index.save: the loop stops running queued calls once the Event is set, and on_finished re-checks the Event right before saving (covers Ctrl+C arriving while on_finished is queued or between loop iterations).
- Rejected: saving a partial index (user chose to keep the old file).
- Unsure or simplified: a Ctrl+C that lands after on_finished's check but before save finishes lets the save complete and exits 0 (plan.md decision); the result is a complete, valid index.
- New: none | Reused: cmd_index.on_finished

### REQ-03 Cancel prints `cancelled, index unchanged` and exits 130
- Entry: docsearch/cli.py::cmd_index (tail)
- Path: loop.run returns -> finally (close, join, restore handler) -> no "status" in result -> progress.finish if a total was set -> stderr message -> return EXIT_CANCELLED -> cli.py::main returns it -> __main__ SystemExit(130)
- Approach: on_finished records the outcome in a dict on the loop thread; anything without an outcome is a cancel.
- Rejected: raising an exception for cancel, because main() already maps return values to the exit code.
- Unsure or simplified: added a save-error exit (OSError from save -> "could not save index to ...: ..." on stderr, return 1) instead of a traceback; not in plan.md, small and part of RP-05's exit list.
- New: EXIT_CANCELLED, `result` dict (REQ-03) | Reused: cli.py::main return-code path

### REQ-05 Progress line `done/total files` on stderr
- Entry: docsearch/cli.py::cmd_index progress wiring
- Path: scanner.py::Scanner.run -> scanner.done (direct) -> progress.py::ProgressReporter.start(total); worker.file_indexed / worker.failed (queued to loop) -> ProgressReporter.advance; on_finished -> ProgressReporter.finish
- Approach: reuse ProgressReporter unchanged with label "files" on its default stream (stderr); all its calls happen on the loop thread.
- Rejected: drawing from the worker thread (ProgressReporter is not thread-safe).
- Unsure or simplified: the "skipped ..." message now starts with a newline so it does not overwrite the progress line; the progress line is redrawn under it on the next update. No progress is shown while the scan is still running (total unknown); for a very large tree the scan phase is silent.
- New: cmd_index.on_failed (REQ-05, replaces the inline lambda) | Reused: progress.py::ProgressReporter

## Evidence

### RP-02 New versus reused components
- Anchors: docsearch/cli.py::cmd_index, docsearch/events.py::EventLoop.run, docsearch/scanner.py::Scanner, docsearch/indexer.py::IndexWorker, docsearch/index.py::Index.save
- SIGINT handler `cmd_index.on_sigint`: new. Resembles `EventLoop.quit` (ends the loop), but quit posts to a queue and is unsafe from a handler (DEV-01), so it is not used there; quit is still used for normal completion.
- `threading.Event` (`cancel`): new, one instance shared by handler, loop, scanner and worker. Nothing existing held a cross-thread flag.
- `stop` argument on `EventLoop.run`: new optional parameter on an existing method, rather than a new loop class; default None keeps old behaviour (tests/test_events.py unchanged and passing).
- `Scanner.cancel`/`cancelled`, `IndexWorker.cancel`/`cancelled`: new constructor argument + one-line helper each. The worker's wake-up reuses the existing `_DONE` sentinel via `IndexWorker.close()`; no new wake mechanism.
- Progress: reuses `progress.py::ProgressReporter` unchanged (same class `cmd_export` uses).
- Atomic save: no helper; inline in `Index.save` (only one writer of files in the codebase).

### RP-03 Thread map of cancel
- Anchors: docsearch/cli.py::cmd_index.on_sigint, docsearch/events.py::EventLoop.run, docsearch/scanner.py::Scanner.run, docsearch/indexer.py::IndexWorker.run, docsearch/indexer.py::IndexWorker.close
- Signal handler (runs on the main thread, between bytecodes, possibly while the main thread holds a queue lock): writes `cancel` via `cancel.set()` only. Touches no queue, no Index, no ProgressReporter, prints nothing. `Event.set` takes the Event's own Condition lock; the main thread never holds that lock outside `set` because nothing calls `cancel.wait()` (grep: no `.wait(` on cancel in docsearch/), so it cannot re-enter it. If the worker thread were inside `is_set()` that takes no lock.
- Main/loop thread: reads `cancel.is_set()` at the top of every `EventLoop.run` iteration (at most every 0.1 s, the existing `get` timeout); runs `Scanner.run`, which reads `cancel.is_set()` before each directory and each file name and calls `worker.add` (worker queue put); runs all queued slots (progress, on_failed, on_finished; on_finished reads `cancel.is_set()` before `Index.save`). After `run` returns, in `finally`: `worker.close()` (worker queue put, normal context) and `worker.join(0.8)`.
- Worker thread: blocks in `queue.get()`; after each get reads `cancel.is_set()` and stops; writes Index (`add_file`, under Index's own lock); emits file_indexed/failed/finished, all queued to the loop (loop queue put from the worker thread, normal context).
- Blocked worker wake-up: `IndexWorker.close()` puts `_DONE`; called from cmd_index's `finally` on the main thread after the loop has returned, never from the handler.
- Deadlock test: tests/test_cli_cancel.py::test_handler_does_not_deadlock_while_queue_locks_are_held holds `loop._queue.mutex` and `worker.queue.mutex`, calls the installed handler, and it returns (in a helper thread, since a deadlock on the main thread would hang the test run; same code path). A real signal landing inside `get()` cannot be reproduced on demand.
- Tests: test_ctrl_c_stops_within_a_second_and_keeps_old_index[worker|scanner], tests/test_indexer.py (both), tests/test_scanner.py::test_scanner_stops_when_cancel_event_set, tests/test_events.py unchanged.

### RP-05 Exit paths of cmd_index
- Anchors: docsearch/cli.py::cmd_index, docsearch/cli.py::main
- Success: progress line finished with newline on stderr; stdout `indexed N files, W words -> path`; return 0.
- Cancel (any stage): progress finished if a total was known; stderr `cancelled, index unchanged`; nothing written; return 130.
- Ctrl+C after save started: save completes, success output, return 0 (by design, see REQ-02).
- Save error (OSError from Index.save, e.g. PermissionError): stderr `could not save index to <path>: <error>`; old file intact, temp removed (RP-07); return 1. Test: test_save_error_reports_and_returns_1.
- Scan error / unexpected exception in a slot on the loop thread: propagates out of `loop.run` with a traceback (as before); `finally` still closes/joins the worker and restores the handler. Test: test_sigint_handler_restored_on_every_exit (RuntimeError from Scanner.run).
- Unexpected exception in the worker thread (not OSError on read): the worker dies without emitting finished, so the loop never quits until Ctrl+C (pre-existing behaviour, not changed; Ctrl+C now gets out of it cleanly with 130).
- Join timeout (worker still busy after 0.8 s): treated as cancel, return 130; the daemon worker is abandoned at process exit; nothing saved.
- Handler restore: `signal.signal(SIGINT, previous)` in `finally`, installed only on the main thread. Test: test_sigint_handler_restored_on_every_exit (normal, cancelled, exception).
- Second Ctrl+C while cancelling: sets the already-set Event; no effect.

### RP-06 Progress: thread and format
- Anchors: docsearch/cli.py::cmd_index (progress wiring, on_failed, on_finished), docsearch/progress.py::ProgressReporter
- `start(total)`: called by `scanner.done`, a direct connection, so on the loop thread inside `Scanner.run`. `advance()`: from `worker.file_indexed` and `worker.failed`, both queued to the loop. `finish()`: in on_finished (loop thread) or in cmd_index's tail on the main thread after the loop has stopped. All on one thread, never concurrently.
- Why `start` cannot follow an `advance`: queued advances sit in the loop queue and the loop only takes the next item after the current one (`Scanner.run`, which calls `start` before returning) completes. A cancelled scan never calls `start`, and its queued advances are never run because the loop stops.
- Format: `\r[####----] done/total files` on stderr (ProgressReporter default stream), redrawn at most every 0.1 s, final draw + newline at finish. Skipped files call `advance()` too, so the bar reaches total. stdout carries only the summary line. Tests: test_progress_on_stderr_stdout_unchanged, test_skipped_files_count_towards_progress.

### RP-04 Cancel signal flow and the save decision
- Anchors: docsearch/cli.py::cmd_index, docsearch/cli.py::cmd_index.on_sigint, docsearch/cli.py::cmd_index.on_finished, docsearch/events.py::EventLoop.run, docsearch/cli.py::main
- Hops: Ctrl+C -> CPython's C handler flags SIGINT -> `on_sigint` runs on the main thread at the next bytecode -> `cancel.set()` -> (if scanning) `Scanner.run` sees it at the next file and returns without `done` -> `EventLoop.run(stop=cancel)` sees it at its next iteration (≤0.1 s: the `get` timeout) and returns -> `finally`: `worker.close()` (direct put, main thread) + `worker.join(0.8)` -> handler restored -> no outcome recorded -> stderr message, return 130 -> `main` -> exit code 130. Connections: handler->Event is a plain call; worker signals (file_indexed, failed, finished) are queued to the loop; scanner.file_found->worker.add and scanner.done->progress.start/worker.close are direct (loop thread).
- Where on_finished checks: first line of `on_finished`, right before `Index.save`.
- Ctrl+C before scan (during Python start-up, before cmd_index installs the handler): Python's default KeyboardInterrupt traceback, exit 0xC000013A; nothing written (no index code has run). After the handler is installed but before/while scanning: scanner returns, cancelled, 130.
- Ctrl+C mid-index: worker finishes its current file and stops; loop returns; 130; nothing written.
- Ctrl+C after `finished` was queued: loop returns before running on_finished, or on_finished sees the Event; 130; nothing written. Tests: test_cancel_after_on_finished_queued_does_not_save[before_loop_runs_it|inside_on_finished].
- Ctrl+C after save started: only sets the Event; save completes; success output, exit 0.
- Timing: poll 0.1 s + join timeout 0.8 s = worst case ~0.9 s plus the current file read. Exception: Ctrl+C during a save completes the save first; for the 67 MB manual index below that took 1.66 s, i.e. over the 1 s budget, by design (plan.md decision "save completes").
- Manual real-terminal run (Windows 10, py 3.10, 20 000 notes, 67 MB baseline index.json): a driver in its own console started `docsearch index` and sent a real console Ctrl+C with `GenerateConsoleCtrlEvent(CTRL_C_EVENT, 0)`.
  - at 0.16 s (scanning, no progress line yet): `cancelled, index unchanged`, rc 130, exited 0.000 s after Ctrl+C
  - at 0.31 s (1167/20000): rc 130, 0.016 s
  - at 1.00 s (7441/20000): rc 130, 0.047 s
  - at 2.02 s (16227/20000): rc 130, 0.094 s
  - at 3.02 s (indexing done, save in progress): save completed, rc 0, 1.656 s after Ctrl+C
  - at 0.06 s (Python still importing modules): default KeyboardInterrupt traceback, rc 0xC000013A
  - every run: baseline index.json sha256 unchanged (3.02 s rewrote identical content), no temp file left.
  - Harness note: in this environment Ctrl+C was disabled for the whole process tree (inherited `SetConsoleCtrlHandler(NULL, TRUE)` flag; even a bare `time.sleep` child did not get KeyboardInterrupt), so the driver calls `SetConsoleCtrlHandler(NULL, FALSE)` before starting the child. A user's normal terminal does not have this flag.
- Not covered: real-terminal Ctrl+C on POSIX (skipped on purpose, no machine); the reviewer is asked about it.

### RP-07 Atomic save on Windows and power loss
- Anchors: docsearch/index.py::Index.save, tests/test_index.py
- Temp file: `tempfile.mkstemp(prefix="<name>.", suffix=".tmp", dir=<folder of target>)`, e.g. `index.json._m59vebm.tmp`, unique per save; same folder so `os.replace` is a same-volume rename.
- Cleanup: any exception (BaseException) between mkstemp and the rename (json.dump error, fsync error, os.replace error, KeyboardInterrupt) removes the temp and re-raises. Tests: test_failed_write_keeps_old_file_and_removes_temp (json.dump writes partial output then raises), test_failed_replace_keeps_old_file_and_removes_temp (os.replace raises PermissionError).
- What the user sees if `os.replace` fails: `could not save index to <path>: [WinError 5] Access is denied: '<tmp>' -> '<path>'` on stderr, exit 1 (cli.py::cmd_index.on_finished catches OSError).
- Manual Windows run (file held open): another Python process held `held.json` open (`open(path, 'rb')`, Python's default share mode has no FILE_SHARE_DELETE) while `docsearch --index held.json index notes/d000` ran: progress reached 500/500, then the message above, rc 1, held.json sha256 unchanged, no temp file left. After the holder exited, the same command succeeded (rc 0).
- Flush/fsync: data is `flush()`ed and `os.fsync()`ed before the rename. The folder is not fsynced (no portable way on Windows).
- Power cut: before the rename, the old file (or none) plus possibly an orphan `index.json.*.tmp`; after the rename, the new complete file; never a truncated index.json. Observed for real: a hard kill (TaskStop) of a run in the middle of writing a 3.2 GB temp left only `index.json.9abdl3kt.tmp`, no index.json. Orphan temp cleanup is out of scope (review plan "Out of scope").
- POSIX note: mkstemp creates the temp with mode 0600, so the saved index becomes owner-only (see REQ-04 "Unsure or simplified").

### RP-01 Requirement coverage
- REQ-01: entry cli.py::cmd_index.on_sigint; tests test_ctrl_c_stops_within_a_second_and_keeps_old_index[worker|scanner] (real `_thread.interrupt_main(SIGINT)`, asserts <1.0 s), test_handler_does_not_deadlock_while_queue_locks_are_held; manual run under RP-04.
- REQ-02: entry cli.py::cmd_index.on_finished; tests test_ctrl_c_stops_within_a_second_and_keeps_old_index (byte-identical, no temp), test_cancel_without_previous_index_creates_no_file, test_cancel_after_on_finished_queued_does_not_save[both].
- REQ-03: entry cli.py::cmd_index tail; tests assert rc 130 and `cancelled, index unchanged` (test_ctrl_c_stops_within_a_second_and_keeps_old_index).
- REQ-04: entry index.py::Index.save; tests test_failed_write_keeps_old_file_and_removes_temp, test_failed_replace_keeps_old_file_and_removes_temp, test_save_and_load_round_trip (unchanged); manual run under RP-07.
- REQ-05: entry cli.py::cmd_index progress wiring; tests test_progress_on_stderr_stdout_unchanged, test_skipped_files_count_towards_progress, tests/test_cli.py (unchanged, `indexed 2 files`).
- REQ-06: entries scanner.py::Scanner.run, indexer.py::IndexWorker.run; the constructor argument `cancel=<threading.Event>` replaces plan.md's `cancel()` method (DEV-01); tests tests/test_scanner.py::test_scanner_stops_when_cancel_event_set, tests/test_indexer.py::test_worker_stops_after_current_file_when_cancelled, tests/test_indexer.py::test_idle_worker_exits_quickly_after_cancel_and_close.
- README.md: new paragraph under the usage block documents the progress line, Ctrl+C, `cancelled, index unchanged`, exit 130 and the atomic save.
