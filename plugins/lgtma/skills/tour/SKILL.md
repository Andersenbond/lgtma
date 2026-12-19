---
name: tour
description: Write a reviewer's tour of the current branch (LGTM, Actually), from its plan, review plan, decision log and diff, in a fresh context.
allowed-tools: Bash(bash *scripts/gather.sh*), Bash(bash *scripts/render.sh*)
disable-model-invocation: true
context: fork
agent: lgtma:tour-writer
background: false
---

Write the review tour for this change. You did not write it.

## Inputs
!`bash "${CLAUDE_SKILL_DIR}/scripts/gather.sh"`

## Check report

Not available in this version (Stage 1): there is no check script yet. Do not claim any
mechanical check passed.

## Task

1. Read `${CLAUDE_SKILL_DIR}/tour-format.md` and follow it.
2. Locate every REQ yourself first; only then read the decision log at the path above and
   compare.
3. Write `tour.md` in the working folder above, replacing any existing one.
4. Make the HTML view: `bash "${CLAUDE_PLUGIN_ROOT}/skills/lgtm/scripts/render.sh" "<working folder>/tour.md"`.
5. Reply as your Output instructions say.
