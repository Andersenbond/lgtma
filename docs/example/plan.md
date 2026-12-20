# Plan: cancellable index with progress

Branch: main · Date: 2026-12-19

`docsearch index` can be stopped with Ctrl+C within a second without ever leaving a broken
`index.json`, and shows `done/total` files while it runs.

## Parts of the change

| Part | What it touches | Expected size |
| --- | --- | --- |
| Index command (CLI orchestration, Ctrl+C handling, progress wiring) | docsearch/cli.py, tests/test_cli.py | medium |
| Cancellable worker and scanner (threads) | docsearch/indexer.py, docsearch/scanner.py, tests/test_scanner.py, new tests/test_indexer.py | small |
| Index persistence (atomic save) | docsearch/index.py, tests/test_index.py | small |
| Docs | README.md | small |

## Requirements

| REQ | Behaviour | Acceptance | Reuse |
| --- | --- | --- | --- |
| REQ-01 | Ctrl+C during `index` stops the command within 1 second, at any stage (scanning, indexing, waiting). | Test raises SIGINT in-process mid-run (scanner and worker each slowed); `main()` returns within 1 s; manual run on a large folder stops promptly. | new SIGINT handler in cli.py::cmd_index, because no signal handling exists (searched) |
| REQ-02 | A cancelled `index` writes nothing: the previous `index.json` is byte-for-byte unchanged, or still absent if there was none. | Test: existing index file identical after cancel; no index file and no temp file created when none existed. | reuse cli.py::cmd_index on_finished (guarded by the cancel flag) |
| REQ-03 | A cancelled `index` prints `cancelled, index unchanged` to stderr and exits with code 130. | Test checks return value 130 and stderr text. | reuse cli.py::main return-code path |
| REQ-04 | Saving the index is atomic: it is written to a temp file in the same folder and renamed over the old one, so an interrupted or failed save never leaves a partial file. | Test: a save that fails mid-write (patched json.dump raising) leaves the old file intact and no temp file behind. | reuse index.py::Index.save, changed to temp file + os.replace |
| REQ-05 | While `index` runs, stderr shows a progress line `[####----] done/total files`; skipped (unreadable) files count as done so it reaches total. Final summary line on stdout is unchanged. | Test captures stderr and finds `2/2 files`; existing `indexed 2 files` stdout test still passes. | reuse progress.py::ProgressReporter |
| REQ-06 | Scanner and worker can be cancelled: after cancel, the scanner emits no more files and the worker stops after the file it is reading. | Unit tests on Scanner.cancel and IndexWorker.cancel. | reuse scanner.py::Scanner, indexer.py::IndexWorker (add cancel()) |

Reuse searches run:
- Grep `signal\.|SIGINT|KeyboardInterrupt|cancel` in docsearch/ and tests/: none found.
- Grep `os\.replace|tempfile` in docsearch/: none found (Index.save writes in place).
- Grep `ProgressReporter` in docsearch/: found progress.py::ProgressReporter, used by cmd_export; reused.
- Grep `Event\(` in docsearch/: no threading.Event yet; worker uses a `_DONE` queue sentinel, reused to wake a blocked worker on cancel.

## Decisions

- Ctrl+C is handled by a SIGINT handler installed for the duration of `cmd_index` (restored in `finally`) that only sets a shared `threading.Event` and posts `loop.quit()` — because a raised KeyboardInterrupt could land anywhere (including inside `save`). Rejected: catching KeyboardInterrupt.
- On cancel nothing is saved; the old index stays — because the user chose this. Rejected: saving a partial index.
- Exit code 130 on cancel — user's choice. Rejected: 1.
- Atomic save via temp file in the same folder + `os.replace` — works on Windows and POSIX as long as the target isn't held open without share-delete. Rejected: writing in place.
- Progress is drawn on the main (loop) thread: `file_indexed` and `failed` are connected with the loop (queued), because ProgressReporter is not thread-safe. Total comes from `scanner.done`, which runs on the loop thread before any queued progress event is processed.
- After cancel, the main thread waits for the worker at most ~1 s (`join(timeout)`); the worker is a daemon thread, so a file read stuck longer cannot block exit and nothing is saved anyway.
- Ctrl+C that arrives after the save has started does not interrupt it: the save completes and the command reports success (the index is complete and consistent).

## Risks

| Risk | REQ | What would go wrong |
| --- | --- | --- |
| Save after cancel | REQ-02 | `on_finished` is already queued when Ctrl+C arrives and saves a partial index anyway. |
| Worker never wakes | REQ-01 | Worker blocked in `queue.get()` never sees the cancel flag and the join waits forever (or the 1 s budget is blown). |
| Scanner blocks loop | REQ-01 | Scanner runs on the loop thread; if it ignores the flag on a big tree, quit is never processed. |
| Handler not restored | REQ-01 | SIGINT handler left installed after `index` returns, so Ctrl+C in a later call (or in tests) is swallowed. |
| Progress race | REQ-05 | Progress drawn from the worker thread, interleaving or corrupting counts; or total set after counts and reset to 0. |
| Temp file left behind / rename fails on Windows | REQ-04 | A failed save leaves `index.json.tmp` around, or `os.replace` raises because the old file is open elsewhere. |
| Progress breaks stdout | REQ-05 | Progress written to stdout mixes with the summary and breaks scripts that read stdout. |

## Review concerns

- Thread safety of cancel: which thread sets the cancel flag and who reads it; no races between worker, scanner and main loop.
- Atomic save on Windows: does the temp-file + os.replace save work on Windows, and what happens if the old file is open?
