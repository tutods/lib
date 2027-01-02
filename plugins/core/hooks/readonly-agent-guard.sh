#!/usr/bin/env bash
# PreToolUse(Bash): the read-only review agents (reviewer, sub-reviewer, closing-reviewer, ui-walker, security-walker) never change the repo or the PR. Their "never edits" rule is prose; this makes it a block.
# Needs `agent_type` in the hook input. Without it (main session, or a Claude Code that does not send the field) every command is allowed, so check in a live run that the field arrives. No `set -e`: every failure path must exit 0.
set -uo pipefail

input=$(cat) || exit 0
agent=$(printf '%s' "$input" | jq -r '.agent_type // ""' 2>/dev/null) || exit 0
case "${agent##*:}" in
  reviewer | sub-reviewer | closing-reviewer | ui-walker | security-walker) ;;
  *) exit 0 ;;
esac

cmd=$(printf '%s' "$input" | jq -r '.tool_input.command // ""' 2>/dev/null) || exit 0
[ -n "$cmd" ] || exit 0

deny() {
  jq -cn --arg r "$1" \
    '{hookSpecificOutput: {hookEventName: "PreToolUse", permissionDecision: "deny", permissionDecisionReason: $r}}' 2>/dev/null
  exit 0
}

# Try the rest of a `lead` pattern first: without it the whole cannot match.
lead=

# A pipe without pipefail: a here-string needs a temp file, `< <()` needs /dev/fd, and grep -q quitting early must not read as no match.
has() { [[ -z $lead || $2 != "$lead"* ]] || has "$1" "${2#"$lead"}" || return 1; (set +o pipefail; printf '%s\n' "$1" | grep -Eq -- "$2"); }

segment_start='(^|[;&|(`]|\$\()[[:space:]]*((env|command|sudo|nohup|time)[[:space:]]+)*'

# Global options dropped so the patterns below see `git <subcommand>`, the same way destructive-guard.sh does it.
gitopts='s/(^|[^[:alnum:]_-])git([[:space:]]+(-[Cc][[:space:]]+[^[:space:]]+|--no-pager|--(git-dir|work-tree)(=|[[:space:]]+)[^[:space:]]+))+/\1git/g'
gitcmd=$(printf '%s' "$cmd" | sed -E "$gitopts") || gitcmd=$cmd
ghopts='s/(^|[^[:alnum:]_-])gh([[:space:]]+[a-z][a-z-]*)?([[:space:]]+(-R[=[:space:]]*|--repo(=|[[:space:]]+))[^[:space:];&|()`]+)+/\1gh\2/g'
redirects='s/[0-9]*>&[0-9-]+//g;s/&?[0-9]*>>?[&|]?[[:space:]]*[^[:space:];&|(`]*//g'

if has "$gitcmd" "${segment_start}git[[:space:]]+(add|am|apply|branch[[:space:]]+(-[dDmMcCf]|--(delete|move|copy|force))|checkout|cherry-pick|clean|commit|merge|mv|pull|push|rebase|reset|restore|revert|rm|switch|tag[[:space:]]+[^-[:space:];&|<>()\`\\\\]|update-ref)([[:space:]]|$)"; then
  deny "This agent is read-only: no git command that changes the working tree, the index, a branch or a remote."
fi

# `git stash` alone saves, `git stash list` and `git worktree list` read.
if has "$gitcmd" "${segment_start}git[[:space:]]+(stash([[:space:]]*($|[;&|)])|[[:space:]]+(push|pop|apply|drop|clear|save|create|store)([[:space:]]|$))|worktree[[:space:]]+(add|remove|move|prune|lock|unlock|repair)([[:space:]]|$))"; then
  deny "This agent is read-only: no git command that changes the working tree, the index, a branch or a remote."
fi

set -f
IFS=$'\n'
for call in $(printf '%s' "$gitcmd" | grep -Eo "${segment_start}git[[:space:]]+config([[:space:]][^;&|]*)?"); do
  has "$call" "git[[:space:]]+config([[:space:]]+--(global|local|system|worktree))*[[:space:]]+(--get[a-z-]*|--list|-l|get|list)([[:space:]]|$)" ||
    deny "This agent is read-only: git config only with --get or --list right after config."
done

# The `gh pr`, `issue` and `api` checks read `cmd` raw, then each chain of `\` lines joined from its first line and from every line the shell could start on: after a `#`, or after a `<`, as a heredoc can end on a line like `E\`.
joins='
  { more = /(^|[^\\])(\\\\)*\\$/; part[++n] = $0 }
  more { part[n] = substr($0, 1, length($0) - 1) }
  n == 1 || ((hash || heredoc) && !/^[ \t]*#/) { if (++starts > 20) exit 1; from[starts] = n }
  { hash = /#/ }
  /</ { heredoc = 1 }
  !more {
    for (i = 1; i <= starts; i++) { for (j = from[i]; j <= n; j++) printf "%s", part[j]; print "" }
    n = starts = 0
  }'
# The extra newline ends a chain left open by a last `\`.
ghviews=$cmd$'\n'$(printf '%s\n\n' "$cmd" | awk "$joins") ||
  deny "This agent is read-only: too many lines ending in \`\\\` follow a \`#\` or a \`<\` to check. Split the command: run each part on its own, or put it on one line."
ghviews+=$'\n'$(printf '%s' "$ghviews" | sed -E "$ghopts")

if has "$ghviews" "${segment_start}gh[[:space:]]+(pr[[:space:]]+(checkout|comment|create|edit|lock|merge|ready|close|reopen|review|unlock|update-branch)|issue[[:space:]]+(comment|create|edit|close)|api[[:space:]]+[^;&|]*(-X|--method)[[:space:]=]*(POST|PUT|PATCH|DELETE))"; then
  deny "This agent is read-only: the conductor posts to the pull request, never a reviewer or walker."
fi

# `gh api` posts as soon as it carries a field or an input file, with no `-X`. An explicit GET and a GraphQL query stay reads.
for call in $(printf '%s' "$ghviews" | grep -Eo "${segment_start}gh[[:space:]]+api[[:space:]][^;&|]*" | grep -E '(^|[[:space:]])(-[fF]|--field|--raw-field|--input)' | LC_ALL=C sort -u); do
  # An explicit GET counts only ahead of any `#` that could open a comment.
  has "$call" '^([^#]|[^[:space:]()`#]#)*(-X|--method)[[:space:]=]*GET' && continue
  if has "$call" "^${segment_start}gh[[:space:]]+api[[:space:]]+graphql([[:space:]]|\$)" && ! (set +o pipefail; printf '%s\n' "$call" | grep -iq mutation); then
    continue
  fi
  deny "This agent is read-only: the conductor posts to the pull request, never a reviewer or walker."
done
unset IFS
set +f

# A write passes only when the paths it names are under a temporary directory (screenshots, scratch files) and none has `..`. `cp`, `ln` and `install` may read from the repo, so only their last argument counts.
intmp='function intmp(t) { gsub(/["\x27\\]/, "", t); return t ~ /^(\/tmp\/|\/private\/tmp\/|\/var\/folders\/|\$TMPDIR|\$\{TMPDIR\})/ && t !~ /(^|\/)\.\.([\/)]|$)/ }'
# `plain`: every line is a reader with literal arguments, alone or piped to readers, so nothing its quotes hold can run. An allowlist: any other option or word keeps the full checks.
len='\$\{#[[:alnum:]_]+\}'
literal="('([^-+'][^']*)?'|\"((${len}|[^-+\"\$\`\\!])(${len}|[^\"\$\`\\!])*)?\"|${len}|[[:alnum:]_./:@][[:alnum:]_./:=,@%+-]*(#[[:alnum:]_][[:alnum:]_./:=,@%+-]*)?)"
literals="([ ]+(2>/dev/null|--|-[ABCEFGHILPRSTUVabcefghilmnopqrstuvwxz0-9]+|${literal}))*"
reader="(rg|grep|jq|echo|cat|head|tail|wc)${literals}"
plain=0
[ "$(printf '%s\n' "$cmd" | grep -Evc -- "^((git grep${literals}|${reader})([ ]*\\|[ ]*${reader})*[ ]*)?\$")" = 0 ] && plain=1

if [ "$plain" = 0 ] && ! { printf '%s\n' "$cmd" | sed -E "$redirects" && printf '%s\n' "$cmd" | sed -E 's/[0-9]*>>?[[:space:]]*[^[:space:];&|]*//g'; } | tr ';&|(`' '\n\n\n\n\n' | awk "$intmp"'
  {
    i = 1
    while ($i ~ /^(env|command|sudo|nohup|time)$/) i++
    tool = $i
    inplace = $0 ~ /(sed[[:space:]]+(-[a-zA-Z]*i|--in-place)|perl[[:space:]]+-[a-zA-Z]*i)/
    if (tool == "xargs" || tool == "find")
      for (j = i + 1; j <= NF; j++) if ($j ~ /^(rm|mv|cp|mkdir|touch|chmod|ln|truncate|install|tee|-delete)$/) bad = 1
    if (tool !~ /^(rm|mv|cp|mkdir|touch|chmod|ln|truncate|install|tee)$/ && !inplace) next
    last_only = tool ~ /^(cp|ln|install)$/ || inplace
    skip = tool == "chmod"
    last_ok = 1
    for (j = i + 1; j <= NF; j++) {
      if ($j ~ /^-/) continue
      if (skip) { skip = 0; continue }
      last_ok = intmp($j)
      if (!last_ok && !last_only) bad = 1
    }
    if (!last_ok) bad = 1
  }
  END { exit bad }'; then
  deny "This agent is read-only: no command that creates, moves, edits or deletes a file outside a temporary directory, and a path with \`..\` is never inside one."
fi

# When the whole command is `cat` heredocs, alone, piped to jq, cat, grep, head, tail or wc, or assigned as `x="$(cat <<'D'` ... `)"`, the checks below read only the first line, without its openers: one with no body left would count as never closed. The assigned name must be lowercase: an uppercase one can be an integer special (`RANDOM`), and assigning to it evaluates the body. A body the shell can still run stays code: any expansion but a `$name` or `${name}` with no `[` or `:` modifier after it, and inside `$( )` a `)` or an early `D`.
dataonly='
  NR == 1 {
    rest = $0
    if (sub(/^[[:lower:]_][[:lower:]0-9_]*="\$\(cat[ \t]+/, "", rest)) wrap = 1
    else if (!sub(/^cat[ \t]+/, "", rest)) no = 1
    while (match(rest, /^<<-?[ \t]*(\047[A-Za-z_][A-Za-z0-9_]*\047|[A-Za-z_][A-Za-z0-9_]*)[ \t]*/)) {
      d = substr(rest, 3, RLENGTH - 2)
      rest = substr(rest, RLENGTH + 1)
      strip[++n] = sub(/^-/, "", d)
      literal[n] = d ~ /\047/
      gsub(/[ \t\047]/, "", d)
      delim[n] = d
    }
    if (!n || (wrap && (rest != "" || n > 1 || !literal[1]))) no = 1
    if (rest !~ /^(\|[ \t]*(jq|cat|grep|head|tail|wc)([ \t]+(\047[^\047]*\047|[^ \t|;&<>()$`{}\\#"\047]+))*[ \t]*)*$/) no = 1
    k = 1
    next
  }
  k <= n {
    line = $0
    if (strip[k]) sub(/^\t+/, "", line)
    if (line == delim[k]) { k++; next }
    if (wrap && (line ~ /\)/ || index(line, delim[k]) == 1)) no = 1
    if (!literal[k]) {
      gsub(/\\[\\`$]/, ".", line)
      gsub(/\$\{[A-Za-z0-9_]+\}/, "$.", line)
      if (line ~ /`|\$[({]|\$[^ \t]*\[|\$[^A-Za-z0-9_ \t"]*[A-Za-z0-9_]*:|\\$/) no = 1
    }
    next
  }
  wrap == 1 && $0 == ")\"" { wrap = 2; next }
  { no = 1 }
  END { if (no || k <= n || wrap == 1) exit 1; print "cat " rest }'
if first=$(printf '%s\n' "$cmd" | awk "$dataonly"); then cmd=$first; fi

# A tripwire for mistakes, not a sandbox: an inline, stdin or piped interpreter script is denied in command position; a quoted argument with spaces or shell metacharacters is blanked unless a shell re-reads it, and a heredoc body counts only when a shell reads it or, unquoted, for its substitutions.
heredocs='
  delim != "" {
    line = $0
    if (strip) sub(/^\t+/, "", line)
    if (line == delim) { delim = ""; next }
    if (feed || (!quoted && $0 ~ /\$\(|`/)) print
    next
  }
  { print }
  {
    bare = ""
    for (i = 1; i <= length($0); i++) {
      c = substr($0, i, 1)
      if (c == "\"" || c == "\x27") {
        j = index(substr($0, i + 1), c)
        if (j == 0) break
        s = substr($0, i, j + 1)
        if (substr($0, 1, i - 1) ~ /<<-?[[:space:]]*$/) bare = bare s
        else bare = bare "_"
        i += j
        continue
      }
      if (c == "#" && (i == 1 || substr($0, i - 1, 1) ~ /[[:space:];&|]/)) break
      bare = bare c
    }
  }
  match(bare, /(^|[^<])<<-?[[:space:]]*["\x27]?[A-Za-z_][A-Za-z0-9_.-]*/) {
    d = substr(bare, RSTART, RLENGTH)
    sub(/^[^<]*<</, "", d)
    strip = d ~ /^-/
    sub(/^-?[[:space:]]*/, "", d)
    quoted = d ~ /^["\x27]/
    gsub(/["\x27]/, "", d)
    delim = d
    feed = bare ~ /(^|[;&|({`]|\$\()[[:space:]]*((((sudo|env|xargs|command|exec|nohup|time|timeout|nice|if|elif|then|else|do|while|until|!)[[:space:]]+|[A-Za-z_][A-Za-z0-9_]*=[^[:space:]]*[[:space:]]+)(-[sIk][[:space:]]+[^-[:space:]][^[:space:]]*[[:space:]]+|-[^[:space:]]*[[:space:]]+|[0-9]+[smhd]?[[:space:]]+|[A-Za-z_][A-Za-z0-9_]*=[^[:space:]]*[[:space:]]+)*)*)([^[:space:]]*\/)?(bash|sh|zsh|eval)([[:space:]]|$)/ || substr(bare, RSTART + RLENGTH) ~ /\|/
    if (narrow) feed = bare ~ /(^|[;&|({`]|\$\()[[:space:]]*((((sudo|env|xargs|command|exec|nohup|time)[[:space:]]+|[A-Za-z_][A-Za-z0-9_]*=[^[:space:]]*[[:space:]]+)(-[^[:space:]]*[[:space:]]+|[A-Za-z_][A-Za-z0-9_]*=[^[:space:]]*[[:space:]]+)*)*)([^[:space:]]*\/)?(bash|sh|zsh|eval)([[:space:]]|$)/ || substr(bare, RSTART + RLENGTH) ~ /\|/
  }
  END { exit delim != "" }'
# An opener that never closes can be a shift (`1<<n`), so `raw` adds the whole command to what the checks read.
raw=
code=$(printf '%s\n' "$cmd" | awk "$heredocs") || raw=$cmd
# A second pass where fewer commands count as a shell reading a heredoc. The interpreter check reads both passes, so either one can deny.
ncode=$(printf '%s\n' "$cmd" | awk -v narrow=1 "$heredocs") || raw=$cmd
[ -z "$raw" ] || [ "${#cmd}" -le 100000 ] || deny "This agent is read-only: a command over 100000 characters with an unclosed \`<<\` is too long to check. Split it: close the heredoc, or run the part with a \`<<\` shift on its own."
code=$(printf '%s' "$code" | sed -E 's/[[:space:]]-exec(dir)?[[:space:]]/; /g') || code=$cmd
reread=0
has "$code" '(^|[;&|({`]|\$\()[[:space:]]*((((sudo|env|xargs|command|exec|nohup|time|timeout|nice|if|elif|then|else|do|while|until|!)[[:space:]]+|[A-Za-z_][A-Za-z0-9_]*=[^[:space:]]*[[:space:]]+)(-[sIk][[:space:]]+[^-[:space:]][^[:space:]]*[[:space:]]+|-[^[:space:]]*[[:space:]]+|[0-9]+[smhd]?[[:space:]]+|[A-Za-z_][A-Za-z0-9_]*=[^[:space:]]*[[:space:]]+)*)*)([^[:space:]]*/)?((bash|sh|zsh)([[:space:]]+([-+][a-zA-Z]*[oO][[:space:]]+[A-Za-z_]+|--(rcfile|init-file)[[:space:]]+[^[:space:]]+|[-+][^[:space:]]*))*([[:space:]]*($|[;&|)<]|[0-9]*>)|[[:space:]]+-[a-zA-Z]*[cs][a-zA-Z]*([[:space:]]|$)|[[:space:]][^;&|]*<)|eval([[:space:]]|$))' && reread=1
shell='(^|[;&|({`]|\$\()[[:space:]]*((((sudo|env|xargs|command|exec|nohup|time)[[:space:]]+|[A-Za-z_][A-Za-z0-9_]*=[^[:space:]]*[[:space:]]+)(-[^[:space:]]*[[:space:]]+|[A-Za-z_][A-Za-z0-9_]*=[^[:space:]]*[[:space:]]+)*)*)([^[:space:]]*/)?(bash|sh|zsh|eval)([[:space:]]|$)'
wide=$reread
has "$code" "$shell" && wide=1
nreread=0
has "$ncode" "$shell" && nreread=1
joined=$(printf '%s' "$code" | sed -E -e ':a' -e '/\\$/N; s/\\\n//; ta' | tr '\n' ';') || joined=$code
njoined=$(printf '%s' "$ncode" | sed -E -e ':a' -e '/\\$/N; s/\\\n//; ta' | tr '\n' ';') || njoined=$ncode
# On lines of their own, so a quote in `raw` cannot pair with one in `code`: once as if no shell re-reads it, once as if one does.
if [ -n "$raw" ]; then
  raw=$(printf '%s' "$raw" | sed -E -e 's/[[:space:]]-exec(dir)?[[:space:]]/; /g' -e ':a' -e '/\\$/N; s/\\\n//; ta' | tr '\n' ';') || raw=$cmd
  joined+=$'\n'$raw$'\n'$raw
fi
unquote='NR > 1 { reread = NR - 2 }
{
  gsub(/["\x27\\]/, "\n&\n")
  n = split($0, p, "\n")
  for (i = 1; i <= n; i++) {
    c = p[i]
    if (i % 2) { printf "%s", c; continue }
    if (c == "\\") continue
    meta = run = 0
    for (j = i + 1; j <= n && p[j] != c; j++) {
      if (p[j] ~ /[[:space:];&|()<>]/) meta = 1
      if (c == "\"" && p[j] ~ /\$\(|`/) run = 1
    }
    if (j > n || reread || !meta || run) while (++i < j) printf "%s", p[i]
    else printf "%s", blank
    i = j
  }
  print ""
}'
cased=$(printf '%s' "$joined" | awk -v reread="$reread" -v blank=_ "$unquote" | sed -E 's/\$\{?IFS\}?/ /g') || cased=$cmd
words=$(printf '%s' "$joined" | awk -v reread="$wide" -v blank= "$unquote" | sed -E 's/\$\{?IFS\}?/ /g' | tr '[:upper:]' '[:lower:]') || words=$cmd
nwords=$(printf '%s' "$njoined" | awk -v reread="$nreread" -v blank= "$unquote" | sed -E 's/\$\{?IFS\}?/ /g' | tr '[:upper:]' '[:lower:]') || nwords=$cmd
valued='(--filter|--dir|--prefix|(--)?workspace|--rcfile|--init-file|-[a-z]*o|-[fcwisk])[[:space:]]+[^[:space:];&|]+'
wrap="[[:space:]({]*(((/[^[:space:]]*/)?(env|command|exec|sudo|nohup|time|nice|xargs|npx|bunx|bun|x|pnpm|yarn|npm|dlx|run|timeout|bash|sh|zsh|eval|if|elif|then|else|do|while|until|!)|[0-9]+[smhd]?|[a-z_]+=[^[:space:]]*|${valued}|-[^[:space:]]*)[[:space:]]+)*"
lead="(^|[;&|({\`]|\\\$\\()${wrap}"
# Read twice: `unquote` drops the backslash of `\>| git tag v1`, where the `|` is a pipe and `git` no redirect target.
stripped=$({ printf '%s\n' "$cased" && printf '%s\n' "$cased" | sed -E 's/>+(\||&[^0-9-])/\1/g'; } | sed -E -e "$redirects" -e "$gitopts" -e "$ghopts") || stripped=$cased
gwords=$(printf '%s' "$stripped" | tr '[:upper:]' '[:lower:]') || gwords=$words

if has "$gwords" "${lead}git[[:space:]]+(branch(([[:space:]]+(-q|--quiet|-v|-vv|-t|--track(=[a-z]+)?|--no-track|--create-reflog))*[[:space:]]+[^-[:space:];&|<>()#\`]|[^;&|]*[[:space:]](-u|--set-upstream-to|--unset-upstream|--edit-description))|remote([[:space:]]+(-v|--verbose))*[[:space:]]+(add|remove|rm|rename|set-url|set-head|set-branches|prune)([[:space:];&|)]|$))"; then
  deny "This agent is read-only: no git branch or remote change. Pass the commit or ref straight to \`git log\`, \`git diff\` or \`git show\`, list with \`git branch -a\` or \`git remote -v\`, and report any change the fix needs."
fi

# `git tag` only lists or verifies: a listing call is renamed to `git ok`, and any `git tag` left is denied. The `tagshow` options do not stop a later name from creating a tag: `-n-1` undoes `-n`, and `--no-points-at` undoes `--points-at`.
tagval="[^[:space:];&|(){}\`\"']+"
tagshow="[[:space:]]+(-i|-n[0-9]*|--ignore-case|--omit-empty|--no-column|--no-color|--(column|color)(=${tagval})?|--points-at((=|[[:space:]]+)${tagval})?|--(sort|format)(=|[[:space:]]+)${tagval})"
taglist='[[:space:]]+(-i*li*(n[0-9]*)?|--list|-v|--verify|--contains|--no-contains|--merged|--no-merged)'
# Only a closing backtick ends a call, so each one gets a `;` in front: an opening one glued to an option can hide a name after it. A pair spanning a separator may be mis-paired, so then none gets it.
tagged=$(printf '%s\n' "$gwords" | sed -E -e '/^[^`]*(`[^`]*`[^`]*)*`[^`;&|()]*[;&|()][^`]*`/!s/`([^`]*)`/`\1;`/g' -e "s/(git[[:space:]]+)tag((${tagshow})*(${taglist}([[:space:]=;&|)]|\$)|[[:space:]]*(\$|[;&|)])))/\\1ok\\2/g") || tagged=$gwords
if has "$tagged" "${lead}git[[:space:]]+tag([[:space:];&|()<>\`]|\$)"; then
  deny "This agent is read-only: \`git tag\` only to list or verify. List with \`git tag -l '<pattern>'\`, keep \`-l\` first (\`-n\` or \`--points-at\` alone does not make a later name safe), and report any tag the fix needs."
fi

if has "$gwords" "${lead}gh[[:space:]]+((workflow[[:space:]]+(run|enable|disable)|run[[:space:]]+(rerun|cancel|delete)|release[[:space:]]+(create|edit|delete|delete-asset|upload)|label[[:space:]]+(create|edit|delete|clone)|(secret|variable)[[:space:]]+(set|delete|remove)|cache[[:space:]]+delete|repo[[:space:]]+(create|delete|edit|rename|archive|unarchive|fork|sync))([[:space:];&|)]|$)|repo[[:space:]]+set-default([[:space:]]+(-u|--unset|[^-[:space:];&|][^[:space:];&|]*))*[[:space:]]*($|[;&|)]))"; then
  deny "This agent is read-only: no gh command that changes workflows, runs, releases, labels, secrets, variables, caches or a repo. Read with \`gh <group> list\`, or \`gh <group> view\` for a workflow, run, release or repo, pick a repo per command with \`-R owner/repo\`, and report what needs changing."
fi

word='([^[:space:];&|]*/)?(node|nodejs|bun|deno|tsx|ts-node|python[0-9.]*|perl|ruby)'
flags='([[:space:]]+-([^m[:space:]][^[:space:]]*|m[^[:space:]]+)([[:space:]]+[^-[:space:];&|<./][^[:space:];&|./]*)?)*'
py='([^[:space:];&|]*/)?python[0-9.]*'
both="$words"$'\n'"$nwords"
if has "$both" "${lead}${word}${flags}[[:space:]]+(-[a-z]*[ep]|--eval|--print|eval([^[:alnum:]-]|$))" ||
  has "$both" "${lead}${py}${flags}[[:space:]]+-[a-z]*c" ||
  has "$both" "${lead}([^[:space:];&|]*/)?php${flags}[[:space:]]+-[a-z]*r" ||
  has "$both" "${lead}${word}${flags}([[:space:]]+run${flags})?[[:space:]]+(-([[:space:]]|$)|/dev/stdin|/dev/fd/|<\()" ||
  has "$both" "${lead}${word}${flags}[[:space:]]*<<" ||
  has "$both" "\|[[:space:];]*${wrap}${word}([[:space:]]+-)?[[:space:]]*($|[;&|)}])"; then
  deny "This agent is read-only: no inline or piped script for node, tsx, ts-node, python, perl, ruby, php, bun or deno. Run a script file, or read with cat, jq or rg."
fi

# Formatters and fixers rewrite repo files, so no path makes them safe.
bin='([^[:space:];&|]*/)?'
args='[[:space:]]+([^;&|]*[[:space:]])?'
end='([[:space:];&|)}=,]|$)'
ver='(@[^[:space:];&|]*)?'
pmopts="([[:space:]]+(${valued}|-[^[:space:];&|]*))*"
pm="${lead}(pnpm|npm|yarn|bun)${pmopts}[[:space:]]+(run${pmopts}[[:space:]]+)?"
if has "$gwords" "${lead}${bin}biome${ver}${args}--(write|fix|apply|apply-unsafe)${end}" ||
  has "$gwords" "${lead}${bin}prettier${ver}${args}(--write|-w)${end}" ||
  has "$gwords" "${lead}${bin}eslint${ver}${args}--fix${end}" ||
  has "$gwords" "${lead}[^[:space:];&|/]*:(fix|write)${end}" ||
  has "$gwords" "${lead}${bin}nx${ver}${args}([^[:space:];&|]*:(fix|write)|--(write|fix))${end}" ||
  has "$gwords" "${pm}lint(:[^[:space:];&|]*)?${args}--(write|fix)${end}" ||
  has "$gwords" "${pm}test(:[^[:space:];&|]*)?${args}(-u|--update|--updatesnapshot)${end}" ||
  has "$gwords" "${lead}${bin}(vitest|jest)${ver}${args}(-u|--update|--updatesnapshot)${end}"; then
  deny "This agent is read-only: no formatter, fixer or snapshot update. Run the check form (\`biome check .\`, \`prettier --check .\`, \`pnpm lint\`, \`pnpm test\`) and report what it flags."
fi

# Commands that write through a flag or by default. Same temporary-directory rule as a redirect; `-`, /dev/null, /dev/stdout and /dev/stderr write no file.
if ! write=$(printf '%s\n' "$stripped" | tr ';&|(`' '\n\n\n\n\n' | awk "$intmp"'
  function check(t) { gsub(/["\x27\\]/, "", t); if (t !~ /^(-|\/dev\/(null|stdout|stderr)|(\/private)?\/tmp)\)*$/ && !intmp(t)) bad = 1 }
  function val(j, re,   v) { v = $j; sub(re, "", v); return v != "" ? v : $(j + 1) }
  {
    i = 1
    shell = 0
    while (i <= NF && ($i ~ /^(env|command|exec|sudo|nohup|time|nice|xargs|timeout|if|elif|then|do|else|while|until|bash|sh|zsh|eval|!|[{])$/ || $i ~ /^([0-9]+[smhd]?|[A-Za-z_][A-Za-z0-9_]*=.*)$/ || (i > 1 && $i ~ /^-/))) {
      if ($i ~ /^[a-z]+$/) w = $i
      if ($i ~ /^(bash|sh|zsh)$/) shell = 1
      else if (shell && $i ~ /^([-+][a-zA-Z]*[oO]|--(rcfile|init-file))$/) i++
      else if ((w == "timeout" && $i == "-s") || (w == "xargs" && $i == "-I")) i++
      i++
    }
    for (j = 1; j < i; j++) if ($j == "command" && $(j + 1) ~ /^-[vV]$/) next
    tool = $i
    sub(/.*\//, "", tool)
    bad = 0
    if (tool == "dd") {
      for (j = i + 1; j <= NF; j++) if ($j ~ /^of=/) check(substr($j, 4))
    } else if (tool == "sort") {
      for (j = i + 1; j <= NF; j++) {
        if ($j ~ /^--output(=|$)/) check(val(j, "^--output=?"))
        else if ($j ~ /^-[bdfgiMhnRrVcCmsuz]*o/) check(val(j, "^-[bdfgiMhnRrVcCmsuz]*o"))
      }
    } else if (tool == "curl") {
      f = "^-[sSLfkvqIiNgGJRjlnpaBMZ#012346]*"
      for (j = i + 1; j <= NF; j++) {
        if ($j ~ /^--(output|dump-header|cookie-jar|trace|trace-ascii)(=|$)/) check(val(j, "^--[a-z-]+=?"))
        else if ($j ~ /^--remote-name(-all)?$/ || $j ~ f "O") bad = 1
        else if ($j ~ f "[ocD]") check(val(j, f "[ocD]"))
      }
    } else if (tool == "gh") {
      if ($(i + 1) ~ /^(run|release)$/ && $(i + 2) == "download") {
        tool = "gh " $(i + 1) " download"
        dest = 0
        for (j = i + 3; j <= NF; j++) if ($j ~ /^(-[DO]|--(dir|output))/) { dest = 1; check(val(j, "^(-[DO]|--(dir|output)=?)")) }
        if (!dest) bad = 1
      }
    } else if (tool == "wget") {
      dest = 0
      for (j = i + 1; j <= NF; j++) {
        if ($j ~ /^(--spider|--version|--help)$/) dest = 1
        else if ($j ~ /^--(output-document|directory-prefix)(=|$)/) { dest = 1; check(val(j, "^--[a-z-]+=?")) }
        else if ($j ~ /^-[a-zA-Z]*[OP]/) { dest = 1; check(val(j, "^-[a-zA-Z]*[OP]")) }
        else if ($j ~ /^--(output|append)-(file|output)(=|$)/) check(val(j, "^--[a-z-]+=?"))
        else if ($j ~ /^-[a-zA-Z]*[oa]/) check(val(j, "^-[a-zA-Z]*[oa]"))
      }
      if (!dest) bad = 1
    } else if (tool == "tar") {
      x = 0; out = 0; dir = ""
      for (j = i + 1; j <= NF; j++) {
        if ($j ~ /^(--extract|--get)$/ || $j ~ /^-[a-zA-Z]*x[a-zA-Z]*$/ || (j == i + 1 && $j ~ /^[a-zA-Z]*x[a-zA-Z]*$/)) x = 1
        if ($j == "--to-stdout" || $j ~ /^-[a-zA-Z]*O[a-zA-Z]*$/ || (j == i + 1 && $j ~ /^[a-zA-Z]*O[a-zA-Z]*$/)) out = 1
        if ($j ~ /^--directory(=|$)/) dir = val(j, "^--directory=?")
        else if ($j ~ /^-[a-zA-Z]*C/) dir = val(j, "^-[a-zA-Z]*C")
      }
      if (x && !out) check(dir)
    } else if (tool == "unzip") {
      lists = 0; dir = ""
      for (j = i + 1; j <= NF; j++) {
        if ($j ~ /^-d/) dir = val(j, "^-d")
        else if ($j ~ /^-[a-zA-Z]*[lvtpczZh]/) lists = 1
      }
      if (!lists) check(dir)
    } else if (tool == "git") {
      k = i + 1
      while ($k ~ /^-/) k++
      sc = $k
      tool = "git " sc " --output"
      if (sc ~ /^(archive|diff|log|show)$/)
        for (j = k + 1; j <= NF; j++) {
          if ($j ~ /^--output(=|$)/) check(val(j, "^--output=?"))
          else if (sc == "archive" && $j ~ /^-o/) check(val(j, "^-o"))
        }
    }
    if (bad) { print tool; exit 1 }
  }'); then
  deny "This agent is read-only: ${write:-this command} would write a file outside a temporary directory. Send the output to stdout, or to a literal path under /tmp with no \`..\`, no \`\$(...)\` and no variable other than \`\$TMPDIR\`: \`curl -o /tmp/f\`, never \`curl -O\`, and \`gh run download -D /tmp/d\`."
fi

if has "$cmd" "${segment_start}(curl|wget|http|https|xh)[[:space:]]([^;&|]*[[:space:]])?(-X[[:space:]]*(POST|PUT|PATCH|DELETE)|--request[[:space:]=]+(POST|PUT|PATCH|DELETE)|-d[[:space:]=]*[^[:space:]]|--data[a-z-]*|-F[[:space:]]*[^[:space:]]|--form[a-z-]*|-T[[:space:]]|--upload-file|--post-data|--post-file|--method[[:space:]=]+(POST|PUT|PATCH|DELETE))"; then
  deny "This agent is read-only: no request that sends data (POST, PUT, PATCH, DELETE, form or file upload)."
fi

# Redirects: /dev/null, file descriptors and temporary directories without `..` are fine, any other target writes a file.
# A `>` inside quotes is text (`rg 'Promise<void>'`, `jq '.a > 1'`), unless a shell re-reads the string, or a quote in a comment can pair with one on a later line.
scan=$cmd
probe=$cmd
# The first argument is no option, so an `x.sh` that is itself a shell gets no `-c`.
script="^[[:alnum:]_./-]+\\.sh[ ]+${literal}${literals}[ ]*\$"
# `walk`: one line of page commands, jq, sleep and short assignments, with literal or `$var` arguments; `eval` runs JavaScript in the page.
ref='\$[[:alpha:]_][[:alnum:]_]*'
pagecmd='orca browser (back|capture|click|console|dblclick|eval|fill|find|focus|forward|get|goto|hover|is|keypress|network|reload|scroll|scrollintoview|select|set|snapshot|tab|type|viewport|wait)'
walkpart="(([[:alpha:]][[:digit:]]*|page)=[[:alnum:]][[:alnum:]_.:-]*|(${pagecmd}|jq|sleep)([ ]+(2?>/dev/null|--[[:lower:]][[:lower:]-]*|-[[:alnum:]]+|${ref}|\"${ref}\"|${literal}))*)"
walk="^${walkpart}([ ]*(;|\\||&&)[ ]*${walkpart})*[ ]*\$"
if [ "$plain" = 1 ]; then probe=
elif [[ $cmd != *$'\n'* && $cmd =~ $script ]]; then probe=${cmd#*.sh}
elif [[ $cmd != *$'\n'* && $cmd =~ $walk ]]; then probe=; fi
if ! has "$probe" '(^|[^[:alnum:]_])(bash|sh|zsh|eval)[[:space:]]' && ! { [[ $cmd == *$'\n'* ]] && has "$probe" "#.*[\"']"; }; then
  scan=$(printf '%s\n' "$cmd" | awk '{
    out = ""
    for (i = 1; i <= length($0); i++) {
      c = substr($0, i, 1)
      if (c == "\\" && q != "\x27") { out = out c substr($0, ++i, 1); continue }
      if (q == "") { if (c == "\"" || c == "\x27") q = c }
      else if (c == q) q = ""
      else if (c == ">") continue
      out = out c
    }
    print out
  } END { exit q != "" }') || scan=$cmd
fi
set -f
IFS=$'\n'
for target in $(printf '%s' "$scan" | grep -Eo '[0-9]*>>?[[:space:]]*[^[:space:];&|)]*' | sed -E 's/^[0-9]*>>?[[:space:]]*//'); do
  target=${target//[\"\'\\]/}
  case "$target" in
    .. | ../* | */../* | */..) deny "This agent is read-only: a redirect to $target leaves the temporary directory through \`..\`. Redirect to a path under a temporary directory with no \`..\`." ;;
    ..*) deny "This agent is read-only: a redirect writes the file $target. Send the output to stdout." ;;
    '' | '&'* | /dev/null | /tmp/* | /private/tmp/* | /var/folders/* | '$TMPDIR'* | '${TMPDIR}'*) ;;
    *) deny "This agent is read-only: a redirect writes $target. Write only under a temporary directory." ;;
  esac
done

exit 0
