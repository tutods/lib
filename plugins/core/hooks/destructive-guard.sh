#!/usr/bin/env bash
# PreToolUse(Bash): irreversible commands (reset --hard, clean, force push, recursive rm, DROP/TRUNCATE, remote access) get a human "ask" even in auto mode; recursive rm stays free only when every target is under /tmp or $TMPDIR.
# No `set -e`: every failure path must exit 0 (allow).
set -uo pipefail

cmd=$(jq -r '.tool_input.command // ""' 2>/dev/null) || exit 0
[ -n "$cmd" ] || exit 0

recursive_rm_outside_tmp() {
  local seg tok recursive targets_ok
  while IFS= read -r seg; do
    recursive=0
    # No target at all (xargs feeds them) counts as outside /tmp.
    targets_ok=""
    # shellcheck disable=SC2086
    set -f
    for tok in ${seg#*rm}; do
      tok=${tok//[\"\']/}
      case "$tok" in
        --recursive) recursive=1 ;;
        -*[rR]*) [[ "$tok" != --* ]] && recursive=1 ;;
        -*) ;;
        *)
          case "$tok" in
            *'/../'* | *'/..') targets_ok=0 ;;
            /tmp/* | '$TMPDIR'/* | '${TMPDIR}'/*) [ -n "$targets_ok" ] || targets_ok=1 ;;
            *) targets_ok=0 ;;
          esac
          ;;
      esac
    done
    set +f
    if [ "$recursive" = 1 ] && [ "$targets_ok" != 1 ]; then return 0; fi
  done < <(printf '%s' "$cmd" | grep -Eo '(^|[[:space:];&|/\\])rm[[:space:]][^;&|]*')
  return 1
}

force_push() {
  local seg
  while IFS= read -r seg; do
    if printf '%s' "$seg" | grep -Eq '[[:space:]]push[[:space:]]' &&
      printf '%s' "$seg" | grep -Eq '[[:space:]](-[a-zA-Z]*f[a-zA-Z]*|--force[a-z-]*)([[:space:]=]|$)|[[:space:]]\+[^[:space:]]'; then
      return 0
    fi
  done < <(printf '%s' "$cmd" | grep -Eo 'git[[:space:]][^;&|]*')
  return 1
}

whole_tree_checkout() {
  local seg
  while IFS= read -r seg; do
    case "$seg" in *--staged*) [[ "$seg" == *--worktree* ]] || continue ;; esac
    return 0
  done < <(printf '%s' "$gitcmd" | grep -Eo 'git[[:space:]]+(checkout|restore)([[:space:]]+[^[:space:];&|]+)*[[:space:]]+\.([[:space:]]|$)')
  return 1
}

# Global options (`git -C dir`, `-c k=v`, `--no-pager`) dropped so the subcommand patterns below see `git <subcommand>`.
gitcmd=$(printf '%s' "$cmd" | sed -E 's/(^|[^[:alnum:]_-])git([[:space:]]+(-[Cc][[:space:]]+[^[:space:]]+|--no-pager|--(git-dir|work-tree)(=|[[:space:]]+)[^[:space:]]+))+/\1git/g') || gitcmd=$cmd

what=""
if printf '%s' "$gitcmd" | grep -Eq 'git[[:space:]]+reset([[:space:]]+-[^[:space:]]+)*[[:space:]]+--hard'; then
  what="git reset --hard"
elif printf '%s' "$gitcmd" | grep -Eq 'git[[:space:]]+clean([[:space:]]+-[^[:space:]]*)*[[:space:]]+-[a-zA-Z]*[fdx]'; then
  what="git clean"
elif whole_tree_checkout; then
  what="git checkout/restore of the whole tree"
elif force_push; then
  what="git push --force"
elif recursive_rm_outside_tmp; then
  what="recursive rm outside /tmp"
elif printf '%s' "$cmd" | grep -Eq '(^|[[:space:];&|])find[[:space:]].*(-delete|-exec[[:space:]]+rm)'; then
  what="find with -delete or -exec rm"
elif printf '%s' "$cmd" | grep -Eq 'docker([[:space:]]+|-)compose[[:space:]]([^;&|]*[[:space:]])?down[[:space:]]([^;&|]*[[:space:]])?(-[a-zA-Z]*v[a-zA-Z]*|--volumes)([[:space:]]|$)|docker[[:space:]]+(volume[[:space:]]+(rm|prune)|system[[:space:]]+prune([[:space:]]+[^;&|]*)?[[:space:]]--volumes)'; then
  what="docker compose down -v or volume removal (deletes local data)"
elif printf '%s' "$cmd" | grep -Eiq '(^|[^a-z])(drop|truncate)[[:space:]]+(table|database|schema)[[:space:]]'; then
  what="DROP/TRUNCATE"
fi

reason="Destructive: $what. Irreversible, so it needs your explicit yes here rather than auto approval."
# Command position only (segment start, after a wrapper, or opening a quoted `sh -c` body), with or without a path: the Bash(ssh *) ask rules miss /usr/bin/ssh, env ssh and sh -c.
cmd_start='(^|[;&|(`'"'"'"]|\$\()[[:space:]]*((env|command|exec|sudo|nohup|time|xargs|[A-Za-z_][A-Za-z0-9_]*=[^[:space:]]*)[[:space:]]+)*\\?([^[:space:];&|'"'"'"]*/)?'
remote_re="$cmd_start"'((ssh|scp|sftp|rsync|mosh|nc|ncat|telnet)([[:space:]]|$)|gcloud[[:space:]]([^;&|]*[[:space:]])?compute[[:space:]]+(ssh|scp)|kubectl[[:space:]]([^;&|]*[[:space:]])?(exec|cp|attach)[[:space:]]|aws[[:space:]]([^;&|]*[[:space:]])?ssm[[:space:]]+start-session|gh[[:space:]]+(codespace|cs)[[:space:]]+(ssh|cp))'
upload_re="$cmd_start"'curl([[:space:]][^;&|]*)?([[:space:]]-[a-zA-Z]*T|--upload-file|[[:space:]=]["'"'"']?@)'
if [ -z "$what" ] && printf '%s' "$cmd" | grep -Eq "$remote_re"; then
  what="remote"
  reason="Remote access (ssh, scp, sftp, rsync, mosh, nc, telnet, gcloud compute ssh, kubectl exec, aws ssm, gh codespace). It needs your explicit yes here rather than auto approval."
elif [ -z "$what" ] && printf '%s' "$cmd" | grep -Eq "$upload_re"; then
  what="upload"
  reason="curl uploads a local file (-T or @file). It needs your explicit yes here rather than auto approval."
fi

[ -n "$what" ] || exit 0

jq -cn --arg r "$reason" \
  '{hookSpecificOutput: {hookEventName: "PreToolUse", permissionDecision: "ask", permissionDecisionReason: $r}}' 2>/dev/null

exit 0
