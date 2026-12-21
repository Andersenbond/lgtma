#!/usr/bin/env bash
# Prints where LGTM, Actually keeps its files for the current branch and which phase it is in.
# Never fails: its output is injected into skill prompts, and a failing command would abort them.

winpath() {
  if command -v cygpath >/dev/null 2>&1; then cygpath -m "$1"; else printf '%s' "$1"; fi
}

home_dir=$(winpath "$HOME")
profile="$home_dir/.lgtm/profile.md"
if [ -f "$HOME/.lgtm/profile.md" ]; then
  if grep -q "^levels:" "$HOME/.lgtm/profile.md"; then profile_state="exists"
  elif grep -q "^depth:" "$HOME/.lgtm/profile.md"; then profile_state="exists, older format; convert it first, see \"Profile from 0.2\" in SKILL.md"
  else profile_state="exists"; fi
else profile_state="missing"; fi

top=$(git rev-parse --show-toplevel 2>/dev/null)
if [ -z "$top" ]; then
  echo "- Git: not a git repository. LGTM, Actually keeps its files per branch, so it needs one."
  echo "- Profile: $profile ($profile_state)"
  exit 0
fi

branch=$(git branch --show-current 2>/dev/null)
if [ -z "$branch" ]; then branch="detached-$(git rev-parse --short HEAD 2>/dev/null)"; fi
work="$top/.lgtm/$branch"

state() { if [ -f "$work/$1" ]; then echo "exists"; else echo "missing"; fi; }

status="none"
if [ -f "$work/review-plan.md" ]; then
  status=$(grep -m1 -i '^Status:' "$work/review-plan.md" | sed 's/^[Ss]tatus:[[:space:]]*//')
  [ -z "$status" ] && status="unknown"
fi

if [ ! -f "$work/plan.md" ]; then phase="design (no plan.md yet)"
elif [ ! -f "$work/review-plan.md" ]; then phase="review planning (plan.md written, no review plan yet)"
elif [ "$status" != "confirmed" ]; then phase="awaiting confirmation of the review plan (Status: $status)"
elif [ ! -f "$work/tour.md" ] && [ -f "$work/decisions.md" ]; then
  logged=$(grep -c '^### REQ-' "$work/decisions.md" 2>/dev/null)
  phase="implementation in progress (decisions.md has ${logged:-0} REQ entries; resume)"
elif [ ! -f "$work/tour.md" ]; then phase="implementation (review plan confirmed)"
else phase="review (tour written)"
fi

excluded="no"
if git check-ignore -q "$top/.lgtm/x" 2>/dev/null; then excluded="yes"; fi

echo "- Repository: $top"
echo "- Branch: $branch"
echo "- Base commit (HEAD now, record it in plan.md): $(git rev-parse --short HEAD 2>/dev/null || echo none)"
echo "- Working folder: $work"
echo "- plan.md: $(state plan.md) · review-plan.md: $(state review-plan.md) (Status: $status) · decisions.md: $(state decisions.md) · tour.md: $(state tour.md)"
echo "- Phase: $phase"
echo "- .lgtm/ ignored by git: $excluded"
echo "- Profile: $profile ($profile_state)"
exit 0
