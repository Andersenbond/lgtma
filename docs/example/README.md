# Example: what LGTM, Actually produces

One real run of the plugin, on a small Python note-search CLI with a worker thread and
Qt-style signals. The request: make indexing cancellable with Ctrl+C and show progress.

| File | Written by | What to look at |
| --- | --- | --- |
| [plan.md](plan.md) | Main session, with the user | The agreed behaviour, before any code |
| [review-plan.md](review-plan.md) ([page](review-plan.html)) | Review manager, fresh context | What gets reviewed, how closely, and the evidence asked for |
| [decisions.md](decisions.md) | Implementer, while coding | Why each choice was made; DEV-01 is a deadlock the review plan caught before coding |
| [tour.md](tour.md) ([page](tour.html)) | Tour writer, fresh context | The reviewer's walk through the change, in the order the code runs |

Open the `.html` pages in a browser for the styled view with the diagram drawn (needs
internet).

Made with plugin v0.1 (review point titles were still technical; v0.2 uses plain
questions). The demo app, its prompt and the history of runs per plugin version are kept in
the separate `lgtma_demos` repository.
