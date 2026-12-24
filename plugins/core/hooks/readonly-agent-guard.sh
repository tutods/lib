#!/usr/bin/env bash
# PreToolUse(Bash): the read-only review agents (reviewer, sub-reviewer, closing-reviewer, ui-walker) never change the repo or the PR. Their "never edits" rule is prose; this makes it a block.
# Needs `agent_type` in the hook input. Without it (main session, or a Claude Code that does not send the field) every command is allowed, so check in a live run that the field arrives. No `set -e`: every failure path must exit 0.
set -uo pipefail

input=$(cat) || exit 0
agent=$(printf '%s' "$input" | jq -r '.agent_type // ""' 2>/dev/null) || exit 0
case "${agent##*:}" in
  reviewer | sub-reviewer | closing-reviewer | ui-walker) ;;
  *) exit 0 ;;
esac

cmd=$(printf '%s' "$input" | jq -r '.tool_input.command // ""' 2>/dev/null) || exit 0
[ -n "$cmd" ] || exit 0

deny() {
  jq -cn --arg r "$1" \
    '{hookSpecificOutput: {hookEventName: "PreToolUse", permissionDecision: "deny", permissionDecisionReason: $r}}' 2>/dev/null
  exit 0
}

segment_start='(^|[;&|(`]|\$\()[[:space:]]*((env|command|sudo|nohup|time)[[:space:]]+)*'

# Global options dropped so the patterns below see `git <subcommand>`, the same way destructive-guard.sh does it.
gitopts='s/(^|[^[:alnum:]_-])git([[:space:]]+(-[Cc][[:space:]]+[^[:space:]]+|--no-pager|--(git-dir|work-tree)(=|[[:space:]]+)[^[:space:]]+))+/\1git/g'
gitcmd=$(printf '%s' "$cmd" | sed -E "$gitopts") || gitcmd=$cmd
ghopts='s/(^|[^[:alnum:]_-])gh([[:space:]]+[a-z][a-z-]*)?([[:space:]]+(-R[=[:space:]]*|--repo(=|[[:space:]]+))[^[:space:]]+)+/\1gh\2/g'
ghcmd=$(printf '%s' "$cmd" | sed -E "$ghopts") || ghcmd=$cmd
redirects='s/[0-9]*>&[0-9-]+//g;s/&?[0-9]*>>?[[:space:]]*[^[:space:];&|(`]*//g'

if printf '%s' "$gitcmd" | grep -Eq "${segment_start}git[[:space:]]+(add|am|apply|branch[[:space:]]+(-[dDmMcCf]|--(delete|move|copy|force))|checkout|cherry-pick|clean|commit|merge|mv|pull|push|rebase|reset|restore|revert|rm|switch|tag[[:space:]]+[^-]|update-ref)([[:space:]]|$)"; then
  deny "This agent is read-only: no git command that changes the working tree, the index, a branch or a remote."
fi

# `git stash` alone saves, `git stash list` and `git worktree list` read.
if printf '%s' "$gitcmd" | grep -Eq "${segment_start}git[[:space:]]+(stash([[:space:]]*($|[;&|)])|[[:space:]]+(push|pop|apply|drop|clear|save|create|store)([[:space:]]|$))|worktree[[:space:]]+(add|remove|move|prune|lock|unlock|repair)([[:space:]]|$))"; then
  deny "This agent is read-only: no git command that changes the working tree, the index, a branch or a remote."
fi

while IFS= read -r call; do
  [ -n "$call" ] || continue
  printf '%s' "$call" | grep -Eq "git[[:space:]]+config([[:space:]]+--(global|local|system|worktree))*[[:space:]]+(--get[a-z-]*|--list|-l|get|list)([[:space:]]|$)" ||
    deny "This agent is read-only: git config only with --get or --list right after config."
done <<EOF
$(printf '%s' "$gitcmd" | grep -Eo "${segment_start}git[[:space:]]+config([[:space:]][^;&|]*)?")
EOF

if printf '%s' "$ghcmd" | grep -Eq "${segment_start}gh[[:space:]]+(pr[[:space:]]+(checkout|comment|create|edit|lock|merge|ready|close|reopen|review|unlock|update-branch)|issue[[:space:]]+(comment|create|edit|close)|api[[:space:]]+[^;&|]*(-X|--method)[[:space:]=]*(POST|PUT|PATCH|DELETE))"; then
  deny "This agent is read-only: the conductor posts to the pull request, never a reviewer or walker."
fi

# `gh api` posts as soon as it carries a field or an input file, with no `-X`. An explicit GET and a GraphQL query stay reads.
while IFS= read -r call; do
  [ -n "$call" ] || continue
  printf '%s' "$call" | grep -Eq '(^|[[:space:]])(-[fF]|--field|--raw-field|--input)' || continue
  printf '%s' "$call" | grep -Eq '(-X|--method)[[:space:]=]*GET' && continue
  if printf '%s' "$call" | grep -Eq 'api[[:space:]]+graphql([[:space:]]|$)' && ! printf '%s' "$call" | grep -iq 'mutation'; then
    continue
  fi
  deny "This agent is read-only: the conductor posts to the pull request, never a reviewer or walker."
done <<EOF
$(printf '%s' "$cmd" | grep -Eo "${segment_start}gh[[:space:]]+api[[:space:]][^;&|]*")
EOF

# A write passes only when the paths it names are under a temporary directory (screenshots, scratch files) and none has `..`. `cp`, `ln` and `install` may read from the repo, so only their last argument counts.
intmp='function intmp(t) { gsub(/["\x27\\)]/, "", t); return t ~ /^(\/tmp\/|\/private\/tmp\/|\/var\/folders\/|\$TMPDIR|\$\{TMPDIR\})/ && t !~ /(^|\/)\.\.(\/|$)/ }'
if ! printf '%s\n' "$cmd" | sed -E "$redirects" | tr ';&|(`' '\n\n\n\n\n' | awk "$intmp"'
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

# A tripwire for mistakes, not a sandbox: an inline, stdin or piped interpreter script is denied in command position; a quoted argument with spaces or shell metacharacters is blanked unless a shell re-reads it, and a heredoc body counts only when a shell reads it or, unquoted, for its substitutions.
code=$(printf '%s\n' "$cmd" | awk '
  delim != "" {
    line = $0
    if (strip) sub(/^\t+/, "", line)
    if (line == delim) { delim = ""; next }
    if (feed || (!quoted && $0 ~ /\$\(|`/)) print
    next
  }
  {
    bare = ""
    line = ""
    if (!cont) ws = 1
    cont = 0
    n = length($0)
    for (i = 1; i <= n; i++) {
      c = substr($0, i, 1)
      t = substr(st, length(st))
      if (c == "\\" && t != "s") {
        if (i == n) { cont = 1; line = line c; break }
        e = substr($0, ++i, 1)
        if (e != "\"" && e != "\x27") line = line c e
        if (t !~ /[sad]/) bare = bare c e
        ws = 0
        continue
      }
      if (c == "#" && ws && t ~ /^p?$/) break
      line = line c
      two = substr($0, i, 2)
      if (t ~ /[sad]/) {
        if (keep) bare = bare c
        if (c == (t == "d" ? "\"" : "\x27")) {
          st = substr(st, 1, length(st) - 1)
          if (t != "a" && st ~ /d/) line = substr(line, 1, length(line) - 1) "\002"
          keep = 0
          ws = 0
          continue
        }
        if (t != "d") continue
        if (two == "$(" || two == "${") {
          st = st (two == "$(" ? "p" : "B")
          line = line substr(two, 2)
          bare = bare two
          i++
        } else if (c == "`") {
          st = st "k"
          bare = bare c
        }
        continue
      }
      if (t == "k") {
        if (c == "`") { st = substr(st, 1, length(st) - 1); ws = 0 }
        continue
      }
      ws = c ~ /[[:space:];&|]/
      if (two == "$\x27" && t != "B") {
        st = st "a"
        line = line "\x27"
        bare = bare "$_"
        i++
        continue
      }
      if (c == "\"" || (c == "\x27" && t != "B")) {
        keep = bare ~ /<<-?[[:space:]]*$/
        if (st ~ /d/) line = substr(line, 1, length(line) - 1) "\001"
        st = st (c == "\"" ? "d" : "s")
        bare = bare (keep ? c : "_")
        continue
      }
      bare = bare c
      if (two == "${") {
        st = st (t == "B" ? "B" : "b")
        line = line "{"
        bare = bare "{"
        i++
      } else if (c == "(" && (t !~ /[bB]/ || substr($0, i - 1, 1) == "$")) st = st "p"
      else if (c == ")" && t == "p") st = substr(st, 1, length(st) - 1)
      else if (c == "}" && t ~ /[bB]/) st = substr(st, 1, length(st) - 1)
      else if (c == "`") st = st "k"
    }
    gsub(/\(\([^)]*\)\)/, "_", bare)
    print line
  }
  match(bare, /(^|[^<])<<-?[[:space:]]*["\x27]?[A-Za-z_][A-Za-z0-9_.-]*/) {
    d = substr(bare, RSTART, RLENGTH)
    sub(/^[^<]*<</, "", d)
    strip = d ~ /^-/
    sub(/^-?[[:space:]]*/, "", d)
    quoted = d ~ /^["\x27]/
    gsub(/["\x27]/, "", d)
    delim = d
    feed = st ~ /d/ || bare ~ /(^|[;&|({`]|\$\()[[:space:]]*((((sudo|env|xargs|command|exec|nohup|time|timeout|nice|if|elif|then|else|do|while|until|!)[[:space:]]+|[A-Za-z_][A-Za-z0-9_]*=[^[:space:]]*[[:space:]]+)(-[sIk][[:space:]]+[^-[:space:]][^[:space:]]*[[:space:]]+|-[^[:space:]]*[[:space:]]+|[0-9]+[smhd]?[[:space:]]+|[A-Za-z_][A-Za-z0-9_]*=[^[:space:]]*[[:space:]]+)*)*)([^[:space:]]*\/)?(bash|sh|zsh|eval)([[:space:]]|$)/ || substr(bare, RSTART + RLENGTH) ~ /\|/
  }') || code=$cmd
code=$(printf '%s' "$code" | sed -E 's/[[:space:]]-exec(dir)?[[:space:]]/; /g') || code=$cmd
reread=0
printf '%s' "$code" | grep -Eq '(^|[;&|({`]|\$\()[[:space:]]*((((sudo|env|xargs|command|exec|nohup|time|timeout|nice|if|elif|then|else|do|while|until|!)[[:space:]]+|[A-Za-z_][A-Za-z0-9_]*=[^[:space:]]*[[:space:]]+)(-[sIk][[:space:]]+[^-[:space:]][^[:space:]]*[[:space:]]+|-[^[:space:]]*[[:space:]]+|[0-9]+[smhd]?[[:space:]]+|[A-Za-z_][A-Za-z0-9_]*=[^[:space:]]*[[:space:]]+)*)*)([^[:space:]]*/)?((bash|sh|zsh)([[:space:]]+([-+][a-zA-Z]*[oO][[:space:]]+[A-Za-z_]+|--(rcfile|init-file)[[:space:]]+[^[:space:]]+|[-+][^[:space:]]*))*([[:space:]]*($|[;&|)<]|[0-9]*>)|[[:space:]]+-[a-zA-Z]*[cs][a-zA-Z]*([[:space:]]|$)|[[:space:]][^;&|]*<)|eval([[:space:]]|$))' && reread=1
cased=$(printf '%s' "$code" | sed -E -e ':a' -e '/\\$/N; s/\\\n//; ta' | tr '\n' ';' | awk -v reread="$reread" '{
  shell = $0 ~ /(^|[^[:alnum:]_-])((bash|sh|zsh)[[:space:]]+(-[^[:space:]]*[[:space:]]+)*-[a-zA-Z]*c|ssh[[:space:]])/
  while (match($0, /\001[^\001\002]*\002/)) {
    s = substr($0, RSTART + 1, RLENGTH - 2)
    if (!reread && !shell && s ~ /[[:space:];&|()<>]/ && s !~ /\$\(|`/) s = "_"
    gsub(/["\x27]/, "", s)
    $0 = substr($0, 1, RSTART - 1) s substr($0, RSTART + RLENGTH)
  }
  gsub(/[\001\002]/, "")
  out = ""
  for (i = 1; i <= length($0); i++) {
    c = substr($0, i, 1)
    if (c == "\"" || c == "\x27") {
      j = index(substr($0, i + 1), c)
      if (j == 0) { out = out substr($0, i + 1); break }
      s = substr($0, i + 1, j - 1)
      if (reread || s !~ /[[:space:];&|()<>]/ || (c == "\"" && s ~ /\$\(|`/)) out = out s
      else out = out "_"
      i += j
      continue
    }
    if (c != "\\") out = out c
  }
  print out
}' | sed -E 's/\$\{?IFS\}?/ /g') || cased=$cmd
words=$(printf '%s' "$cased" | tr '[:upper:]' '[:lower:]') || words=$cmd
valued='(--filter|--dir|--prefix|(--)?workspace|--rcfile|--init-file|-[a-z]*o|-[fcwisk])[[:space:]]+[^[:space:];&|]+'
wrap="[[:space:]({]*(((/[^[:space:]]*/)?(env|command|exec|sudo|nohup|time|nice|xargs|npx|bunx|bun|x|pnpm|yarn|npm|dlx|run|timeout|bash|sh|zsh|eval|if|elif|then|else|do|while|until|!)|[0-9]+[smhd]?|[a-z_]+=[^[:space:]]*|${valued}|-[^[:space:]]*)[[:space:]]+)*"
lead="(^|[;&|({\`]|\\\$\\()${wrap}"
stripped=$(printf '%s\n' "$cased" | sed -E -e "$redirects" -e "$gitopts" -e "$ghopts") || stripped=$cased
gwords=$(printf '%s' "$stripped" | tr '[:upper:]' '[:lower:]') || gwords=$words

if printf '%s' "$gwords" | grep -Eq "${lead}git[[:space:]]+(branch(([[:space:]]+(-q|--quiet|-v|-vv|-t|--track(=[a-z]+)?|--no-track|--create-reflog))*[[:space:]]+[^-[:space:];&|<>()#\`]|[^;&|]*[[:space:]](-u|--set-upstream-to|--unset-upstream|--edit-description))|remote([[:space:]]+(-v|--verbose))*[[:space:]]+(add|remove|rm|rename|set-url|set-head|set-branches|prune)([[:space:];&|)]|$))"; then
  deny "This agent is read-only: no git branch or remote change. Pass the commit or ref straight to \`git log\`, \`git diff\` or \`git show\`, list with \`git branch -a\` or \`git remote -v\`, and report any change the fix needs."
fi

if printf '%s' "$gwords" | grep -Eq "${lead}gh[[:space:]]+((workflow[[:space:]]+(run|enable|disable)|run[[:space:]]+(rerun|cancel|delete)|release[[:space:]]+(create|edit|delete|delete-asset|upload)|label[[:space:]]+(create|edit|delete|clone)|(secret|variable)[[:space:]]+(set|delete|remove)|cache[[:space:]]+delete|repo[[:space:]]+(create|delete|edit|rename|archive|unarchive|fork|sync))([[:space:];&|)]|$)|repo[[:space:]]+set-default([[:space:]]+(-u|--unset|[^-[:space:];&|][^[:space:];&|]*))*[[:space:]]*($|[;&|)]))"; then
  deny "This agent is read-only: no gh command that changes workflows, runs, releases, labels, secrets, variables, caches or a repo. Read with \`gh <group> list\`, or \`gh <group> view\` for a workflow, run, release or repo, pick a repo per command with \`-R owner/repo\`, and report what needs changing."
fi

word='([^[:space:];&|]*/)?(node|nodejs|bun|deno|tsx|ts-node|python[0-9.]*|perl|ruby)'
flags='([[:space:]]+-([^m[:space:]][^[:space:]]*|m[^[:space:]]+)([[:space:]]+[^-[:space:];&|<./][^[:space:];&|./]*)?)*'
py='([^[:space:];&|]*/)?python[0-9.]*'
if printf '%s' "$words" | grep -Eq "${lead}${word}${flags}[[:space:]]+(-[a-z]*[ep]|--eval|--print|eval([^[:alnum:]-]|$))" ||
  printf '%s' "$words" | grep -Eq "${lead}${py}${flags}[[:space:]]+-[a-z]*c" ||
  printf '%s' "$words" | grep -Eq "${lead}([^[:space:];&|]*/)?php${flags}[[:space:]]+-[a-z]*r" ||
  printf '%s' "$words" | grep -Eq "${lead}${word}${flags}([[:space:]]+run${flags})?[[:space:]]+(-([[:space:]]|$)|/dev/stdin|/dev/fd/|<\()" ||
  printf '%s' "$words" | grep -Eq "${lead}${word}${flags}[[:space:]]*<<" ||
  printf '%s' "$words" | grep -Eq "\|[[:space:];]*${wrap}${word}([[:space:]]+-)?[[:space:]]*($|[;&|)}])"; then
  deny "This agent is read-only: no inline or piped script for node, tsx, ts-node, python, perl, ruby, php, bun or deno. Run a script file, or read with cat, jq or rg."
fi

# Formatters and fixers rewrite repo files, so no path makes them safe.
bin='([^[:space:];&|]*/)?'
args='[[:space:]]+([^;&|]*[[:space:]])?'
end='([[:space:];&|)}=,]|$)'
ver='(@[^[:space:];&|]*)?'
pmopts="([[:space:]]+(${valued}|-[^[:space:];&|]*))*"
pm="${lead}(pnpm|npm|yarn|bun)${pmopts}[[:space:]]+(run${pmopts}[[:space:]]+)?"
if printf '%s' "$gwords" | grep -Eq "${lead}${bin}biome${ver}${args}--(write|fix|apply|apply-unsafe)${end}" ||
  printf '%s' "$gwords" | grep -Eq "${lead}${bin}prettier${ver}${args}(--write|-w)${end}" ||
  printf '%s' "$gwords" | grep -Eq "${lead}${bin}eslint${ver}${args}--fix${end}" ||
  printf '%s' "$gwords" | grep -Eq "${lead}[^[:space:];&|/]*:(fix|write)${end}" ||
  printf '%s' "$gwords" | grep -Eq "${lead}${bin}nx${ver}${args}([^[:space:];&|]*:(fix|write)|--(write|fix))${end}" ||
  printf '%s' "$gwords" | grep -Eq "${pm}lint(:[^[:space:];&|]*)?${args}--(write|fix)${end}" ||
  printf '%s' "$gwords" | grep -Eq "${pm}test(:[^[:space:];&|]*)?${args}(-u|--update|--updatesnapshot)${end}" ||
  printf '%s' "$gwords" | grep -Eq "${lead}${bin}(vitest|jest)${ver}${args}(-u|--update|--updatesnapshot)${end}"; then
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

if printf '%s' "$cmd" | grep -Eq "${segment_start}(curl|wget|http|https|xh)[[:space:]]([^;&|]*[[:space:]])?(-X[[:space:]]*(POST|PUT|PATCH|DELETE)|--request[[:space:]=]+(POST|PUT|PATCH|DELETE)|-d[[:space:]=]*[^[:space:]]|--data[a-z-]*|-F[[:space:]]*[^[:space:]]|--form[a-z-]*|-T[[:space:]]|--upload-file|--post-data|--post-file|--method[[:space:]=]+(POST|PUT|PATCH|DELETE))"; then
  deny "This agent is read-only: no request that sends data (POST, PUT, PATCH, DELETE, form or file upload)."
fi

# Redirects: /dev/null, file descriptors and temporary directories without `..` are fine, any other target writes a file.
# A `>` inside quotes is text (`rg 'Promise<void>'`, `jq '.a > 1'`), unless a shell re-reads the string, or a quote in a comment can pair with one on a later line.
scan=$cmd
if ! printf '%s' "$cmd" | grep -Eq '(^|[^[:alnum:]_])(bash|sh|zsh|eval)[[:space:]]' && ! { [[ $cmd == *$'\n'* ]] && printf '%s\n' "$cmd" | grep -Eq "#.*[\"']"; }; then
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
while IFS= read -r target; do
  target=${target//[\"\'\\]/}
  case "$target" in
    ..* | */../* | */..) deny "This agent is read-only: a redirect to $target leaves the temporary directory through \`..\`. Redirect to a path under a temporary directory with no \`..\`." ;;
    '' | '&'* | /dev/null | /tmp/* | /private/tmp/* | /var/folders/* | '$TMPDIR'* | '${TMPDIR}'*) ;;
    *) deny "This agent is read-only: a redirect writes $target. Write only under a temporary directory." ;;
  esac
done < <(printf '%s' "$scan" | grep -Eo '[0-9]*>>?[[:space:]]*[^[:space:];&|)]*' | sed -E 's/^[0-9]*>>?[[:space:]]*//')

exit 0
