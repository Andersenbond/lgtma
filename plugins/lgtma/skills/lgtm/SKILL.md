---
name: lgtm
description: LGTM, Actually conventions for planning and implementing a multi-file change so its review is planned before any code is written. Use when planning or implementing a feature that touches several files, when the user asks for a reviewable or "LGTM" change, or when .lgtm/<branch>/plan.md exists for the current branch.
allowed-tools: Bash(bash *scripts/paths.sh*), Bash(bash *scripts/render.sh*)
argument-hint: "[what to build]"
---

# LGTM, Actually

The review of this change is planned before any code exists. You design with the user, a
review manager in a fresh context decides what gets reviewed and what evidence is needed,
and you leave that evidence while you code. A fresh agent later writes the tour.

Current state:
!`bash "${CLAUDE_SKILL_DIR}/scripts/paths.sh"`
- Plugin folder: ${CLAUDE_PLUGIN_ROOT}
- This skill's folder: ${CLAUDE_SKILL_DIR}

Task from the user, if any: $ARGUMENTS

All working files live in the working folder above. Never edit production code or build
files to support this workflow. If `.lgtm/` is not ignored by git, add the line `.lgtm/` to
`.git/info/exclude` (not to `.gitignore`), and tell the user.

If the branch is `main` or `master` and no work has started, suggest creating a feature
branch first: the files are kept per branch. In the question, name the repository from the
state above (for example "Create a feature branch in `docsearch` first?") and say the
branch is for the user's project; this plugin's own folder never changes. Staying on main
is a fine answer. The state above was taken when this skill
started: after creating or switching a branch, run
`bash "${CLAUDE_SKILL_DIR}/scripts/paths.sh"` again and use the working folder it prints.
Never write files before you know the final branch.

## Phases

Find the phase in the state above and follow the matching file. Read it before acting.

1. **Design** → [planning.md](planning.md), section "Design". Ends with `plan.md`.
2. **Review planning** → [planning.md](planning.md), section "Review manager". The
   `lgtma:review-manager` subagent writes `review-plan.md`; you never write review
   points yourself.
3. **Confirmation** → [planning.md](planning.md), section "Confirmation". No code until the
   user confirms and `review-plan.md` says `Status: confirmed`.
4. **Implementation** → [implementing.md](implementing.md). Log each REQ, the evidence for
   each review point and every deviation in `decisions.md` as you go, not at the end.
5. **Review** → tell the user to run `/lgtma:tour`, and after reviewing,
   `/lgtma:review-feedback`.

If the user brings a ready spec, skip the questions in Design but still write `plan.md` in
the template's format.
