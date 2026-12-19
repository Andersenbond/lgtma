#!/usr/bin/env bash
# Gathers the inputs for the tour writer. Exits non-zero when there is no plan.md,
# which aborts the /tour skill: no plan, no tour.

top=$(git rev-parse --show-toplevel 2>/dev/null) || { echo "LGTM, Actually: not a git repository." >&2; exit 1; }
cd "$top" || exit 1

branch=$(git branch --show-current 2>/dev/null)
[ -z "$branch" ] && branch="detached-$(git rev-parse --short HEAD 2>/dev/null)"
work="$top/.lgtm/$branch"

if [ ! -f "$work/plan.md" ]; then
  echo "LGTM, Actually: no plan at $work/plan.md. Plan the change with the lgtm skill first: no plan, no tour." >&2
  exit 1
fi

# Base branch: git config lgtm.base, else main, else master, else origin's default.
base=$(git config --get lgtm.base 2>/dev/null)
if [ -z "$base" ]; then
  for b in main master; do
    if git rev-parse --verify -q "$b" >/dev/null; then base=$b; break; fi
  done
fi
if [ -z "$base" ]; then
  base=$(git symbolic-ref -q --short refs/remotes/origin/HEAD 2>/dev/null)
fi
if [ -z "$base" ]; then
  echo "LGTM, Actually: cannot find a base branch. Set one with: git config lgtm.base <branch>" >&2
  exit 1
fi

fork=$(git merge-base "$base" HEAD 2>/dev/null)
[ -z "$fork" ] && fork=$base
how="merge-base with $base"

# The commit the change started from. plan.md records it ("Base commit: <sha>"). Without
# it, on the base branch itself (merge-base is HEAD, so committed work would vanish from
# the diff), use the last commit made before plan.md was written.
planned=$(sed -n 's/.*Base commit: *`\{0,1\}\([0-9a-f]\{7,40\}\).*/\1/p' "$work/plan.md" | head -1)
if [ -n "$planned" ] && git rev-parse --verify -q "$planned^{commit}" >/dev/null; then
  fork=$(git rev-parse "$planned"); how="from plan.md"
elif [ "$(git rev-parse "$fork" 2>/dev/null)" = "$(git rev-parse HEAD 2>/dev/null)" ]; then
  t=$(date -r "$work/plan.md" +%s 2>/dev/null)
  c=$([ -n "$t" ] && git rev-list -1 --before="$t" HEAD 2>/dev/null)
  if [ -n "$c" ] && [ "$c" != "$fork" ]; then
    fork=$c; how="last commit before plan.md was written (no Base commit in plan.md)"
  fi
fi

echo "- Repository: $top"
echo "- Branch: $branch"
echo "- Working folder: $work"
echo "- Base: $base, diff from $(git rev-parse --short "$fork" 2>/dev/null) ($how)"
echo "- Diff command for the writer: git diff $fork -- <file>   (includes uncommitted changes)"
echo "- Decision log: $work/decisions.md ($( [ -f "$work/decisions.md" ] && echo exists || echo MISSING))"
echo "- Existing tour: $( [ -f "$work/tour.md" ] && echo "yes, will be regenerated" || echo no)"
echo
echo "## Plan"
echo
cat "$work/plan.md"
echo
echo "## Review plan"
echo
if [ -f "$work/review-plan.md" ]; then
  cat "$work/review-plan.md"
else
  echo "MISSING: no review-plan.md. Write the tour per requirement only and flag that the review was not planned."
fi
echo
echo "## Changed files (fork point to working tree)"
echo
stat=$(git diff --stat=120 "$fork" -- . ':(exclude).lgtm')
if [ -n "$stat" ]; then echo "$stat"; else echo "(no changes to tracked files)"; fi
untracked=$(git ls-files --others --exclude-standard -- . ':(exclude).lgtm')
if [ -n "$untracked" ]; then
  echo
  echo "Untracked new files:"
  echo "$untracked" | sed 's/^/  /'
fi
exit 0
