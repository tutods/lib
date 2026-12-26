#!/usr/bin/env bash
set -euo pipefail

hooks="$(cd "$(dirname "$0")/.." && pwd)/plugins/core/hooks"
fail=0

run() {
  local hook=$1 cmd=$2 want=$3 out
  out=$(jq -cn --arg c "$cmd" '{tool_input: {command: $c}}' | "$hooks/$hook")
  if [ "$want" = allow ]; then
    [ -z "$out" ] || { echo "FAIL $hook: '$cmd' expected allow, got $out"; fail=1; }
  else
    printf '%s' "$out" | grep -q "\"permissionDecision\":\"$want\"" || { echo "FAIL $hook: '$cmd' expected $want, got '$out'"; fail=1; }
  fi
}

run destructive-guard.sh 'git push --force origin main' ask
run destructive-guard.sh 'git reset --hard HEAD~1' ask
run destructive-guard.sh 'rm -rf node_modules' ask
run destructive-guard.sh 'rm -rf /tmp/x' allow
run destructive-guard.sh 'ssh host ls' ask
run destructive-guard.sh 'git status' allow
run destructive-guard.sh 'docker compose down -v' ask
run destructive-guard.sh 'docker compose -f ops/c.yml down --remove-orphans --volumes' ask
run destructive-guard.sh 'docker-compose down -v' ask
run destructive-guard.sh 'docker volume rm db_data' ask
run destructive-guard.sh 'docker system prune -af --volumes' ask
run destructive-guard.sh 'docker compose down' allow
run destructive-guard.sh 'docker compose up -d' allow
run destructive-guard.sh 'docker compose logs -v' allow

# readonly-agent-guard.sh reads the agent from the hook input, so it has its own runner.
guard() {
  local agent=$1 cmd=$2 want=$3 out
  out=$(jq -cn --arg a "$agent" --arg c "$cmd" '{agent_type: $a, tool_input: {command: $c}}' | "$hooks/readonly-agent-guard.sh")
  if [ "$want" = allow ]; then
    [ -z "$out" ] || { echo "FAIL readonly-agent-guard: $agent '$cmd' expected allow, got $out"; fail=1; }
  else
    printf '%s' "$out" | grep -q '"permissionDecision":"deny"' || { echo "FAIL readonly-agent-guard: $agent '$cmd' expected deny, got '$out'"; fail=1; }
  fi
}

guard reviewer 'git diff --stat origin/main...HEAD' allow
guard reviewer 'git fetch origin main' allow
guard reviewer 'pnpm typecheck 2>&1 | tail -20' allow
guard reviewer 'gh pr view 7 --json comments' allow
guard closing-reviewer 'git log origin/main..HEAD && git show abc123' allow
guard core:reviewer 'git commit -m x' deny
guard reviewer 'git push' deny
guard reviewer 'git checkout -- src/a.ts' deny
guard reviewer 'git stash' deny
guard reviewer 'git stash pop' deny
guard reviewer 'git stash list' allow
guard reviewer 'git worktree list' allow
guard reviewer 'git worktree add ../x' deny
guard closing-reviewer 'gh pr comment 7 --body x' deny
guard closing-reviewer 'gh pr ready 7' deny
guard closing-reviewer 'gh api -X POST repos/o/r/issues/7/comments' deny
guard closing-reviewer 'gh api repos/o/r/issues/7/comments -f body=x' deny
guard closing-reviewer 'gh api repos/o/r/pulls/7/reviews --input review.json' deny
guard reviewer "gh api graphql -F id=T1 -f query='mutation(\$id:ID!){resolveReviewThread(input:{threadId:\$id}){thread{isResolved}}}'" deny
guard closing-reviewer "gh api graphql -F n=7 -f query='query(\$n:Int!){viewer{login}}'" allow
guard closing-reviewer 'gh api repos/o/r/pulls/7/comments --paginate' allow
guard closing-reviewer 'gh api -X GET search/issues -f q=repo:o/r' allow
guard reviewer 'rm src/a.ts' deny
guard reviewer "sed -i 's/a/b/' src/a.ts" deny
guard reviewer 'echo x > src/a.ts' deny
guard reviewer 'cat a >> notes.md' deny
guard reviewer $'true # it\'s\necho x > README.md # \'' deny
guard reviewer 'echo x > /tmp/../repo/README.md' deny
guard reviewer 'cp /tmp/a /tmp/../repo/README.md' deny
guard reviewer "node -e \"require('fs').writeFileSync('README.md','x')\"" deny
guard reviewer "python3 -c \"open('README.md','w').write('x')\"" deny
guard reviewer 'echo a\ #b > README.md' deny
guard reviewer 'echo ${x:- #} > README.md' deny
guard reviewer $'cat <<EOF\n# $(echo hi > o3)\nEOF' deny
guard reviewer 'echo x > /tmp/".."/x' deny
guard reviewer 'echo x > /tmp/..' deny
guard reviewer 'touch /tmp/".."/x' deny
guard reviewer 'cp a /tmp/.\./x' deny
guard reviewer "node -e \"console.log(require('./package.json').version)\"" deny
guard reviewer "node -e'x'" deny
guard reviewer 'node --eval="x"' deny
guard reviewer "node -pe '1'" deny
guard reviewer "/usr/bin/python3 -c 'import os'" deny
guard reviewer "pnpm exec node -e 'x'" deny
guard reviewer "FOO=1 node -e 'x'" deny
guard reviewer $'python3 - <<EOF\nprint(1)\nEOF' deny
guard reviewer "echo 'x' | node" deny
guard reviewer "perl -ne 'print'" deny
guard reviewer "ruby -e 'x'" deny
guard reviewer "bun -e 'x'" deny
guard reviewer "deno eval 'x'" deny
guard reviewer "echo \"\$(node -e 'x y')\"" deny
guard reviewer "bash -c \"node -e 'x'\"" deny
guard reviewer 'node -r fs -e x' deny
guard reviewer 'python3 -W ignore -c x' deny
guard reviewer 'perl -E x' deny
guard reviewer 'deno run -A -' deny
guard reviewer 'node /dev/stdin <<<x' deny
guard reviewer 'node <(echo x)' deny
guard reviewer 'cat f | sudo node' deny
guard reviewer 'echo x | /usr/bin/env node' deny
guard reviewer 'echo x | { node; }' deny
guard reviewer $'echo x |\nnode' deny
guard reviewer 'n\ode -e x' deny
guard reviewer 'NODE -e x' deny
guard reviewer 'node${IFS}-e${IFS}x' deny
guard reviewer 'rg -n node -c src' allow
guard reviewer "rg -n 'node -e|python3 -c' plugins" allow
guard reviewer "rg -n '(node|python)' plugins" allow
guard reviewer $'cat > /tmp/x/o.txt <<\'EOF\'\n{"title": "node -e can write"}\nEOF' allow
guard reviewer 'git diff | python3 -m json.tool' allow
guard reviewer 'rg -l foo | xargs node --check' allow
guard reviewer 'node -c a.js' allow
guard reviewer 'python3 -m pytest -p no:cacheprovider' allow
guard reviewer 'python3 -u a.py -c x' allow
guard reviewer "rg 'a; node -e' x.sh | head" allow
guard reviewer $'cat > /tmp/x/o.txt <<\'EOF\'\n{"problem": "the hook lets `node -e x` through"}\nEOF' allow
guard reviewer $'cat > /tmp/x.md <<EOF\nnode -e foo\nEOF' allow
guard reviewer $'cat <<EOF\n$(node -e x)\nEOF' deny
guard reviewer "xargs sh -c 'node -e x'" deny
guard reviewer 'npx tsx -e x' deny
guard reviewer 'ts-node -e x' deny
guard reviewer "php -r 'x'" deny
guard reviewer 'php -l a.php' allow
guard reviewer $'bash <<\'EOF\'\nnode -e x\nEOF' deny
guard reviewer $'cat <<\'EOF\' | bash\nnode -e x\nEOF' deny
guard reviewer $'rg \'<<EOF\' f\nnode -e x' deny
guard reviewer $'jq . <<< foo\nnode -e x' deny
guard reviewer "env FOO=1 sh -c 'node -p 1'" deny
guard reviewer $'cat <<END-1\nx\nEND-1\nnode -e x' deny
guard reviewer $'cat <<-EOF\n\tnode -e x\n\tEOF\nrg foo' allow
guard reviewer $'cat << \'EOF\'\nhi\nEOF\nnode -e x' deny
guard reviewer $'cat <<- \'EOF\'\n\thi\n\tEOF\nnode -e x' deny
guard reviewer $'cat << \'EOF\'\nnode -e x\nEOF' allow
guard reviewer "git diff \$(git merge-base origin/main HEAD) | rg -n 'eval|node -e'" allow
guard reviewer "cd \$(git rev-parse --show-toplevel) && rg -n 'x|node -e' plugins" allow
guard reviewer $'true # see cat <<EOF in the skill\nnode -e x' deny
guard reviewer $'# count\njq \'[.[] | select(.n > 1)] | length\' /tmp/x.json' allow
guard reviewer 'echo `node -e x`' deny
guard reviewer "FOO=1 bash -c 'node -e x'" deny
guard reviewer $'FOO=1 bash <<EOF\nnode -e x\nEOF' deny
guard reviewer 'echo x | python3' deny
guard reviewer 'n"o"de -e x' deny
guard reviewer 'git log --grep=node -p' allow
guard reviewer "rg -n 'node -e' src" allow
guard reviewer 'node scripts/foo.mjs -p 1; git log --grep=rename' allow
guard reviewer 'python3 -m json.tool /tmp/x.json' allow
guard reviewer 'node --version' allow
guard reviewer 'node /tmp/sa/build-packet.cjs --out /tmp/p' allow
guard reviewer 'ls > /dev/null 2>&1' allow
guard ui-walker 'mkdir -p /tmp/walk && cp shot.png /tmp/walk/a.png' allow
guard ui-walker 'echo x > /tmp/walk/log.txt' allow
guard ui-walker 'git commit -m x' deny
guard core:sub-reviewer 'git commit -m x' deny
guard core:sub-reviewer 'git diff origin/main...HEAD -- src' allow
guard reviewer 'git --no-pager commit -m x' deny
guard reviewer 'git --no-pager log -3' allow
guard reviewer 'git branch -f main HEAD~1' deny
guard reviewer 'git branch --list' allow
guard reviewer 'git update-ref -d refs/heads/x' deny
guard reviewer 'git config user.name x' deny
guard reviewer 'git config --get user.name' allow
guard reviewer 'gh api --method=DELETE repos/o/r/git/refs/heads/x' deny
guard reviewer 'gh pr checkout 5' deny
guard reviewer 'gh pr update-branch 5' deny
guard reviewer 'rm -rf src && ls /tmp/x' deny
guard reviewer 'rm -rf /tmp/x src' deny
guard reviewer 'mv src/a.ts /tmp/a.ts' deny
guard reviewer 'rm -f /tmp/x 2>/dev/null; chmod +x /tmp/run.sh' allow
guard reviewer "sed -i 's/a/b/' /tmp/a.ts" allow
guard reviewer 'pnpm test | tee /tmp/out.txt' allow
guard reviewer 'pnpm test | tee out.txt' deny
guard reviewer "rg 'Promise<void>' src" allow
guard reviewer "jq '.a > 1' f.json" allow
guard reviewer "rg 'a => b' src" allow
guard reviewer 'echo x > "src/a.ts"' deny
guard reviewer "bash -c 'echo x > src/a.ts'" deny
guard reviewer "echo it\\'s > src/a.ts" deny
guard reviewer "echo 'open > src/a.ts" deny
guard reviewer "rg -l foo src | xargs sed -i 's/a/b/'" deny
guard reviewer 'rg -l foo src | xargs rm' deny
guard reviewer 'find src -name "*.bak" -delete' deny
guard reviewer 'find src -name "*.ts"' allow
guard reviewer 'git config core.hooksPath x; git config --list' deny
guard reviewer 'git config user.name list' deny
guard reviewer 'git config --global --get user.name' allow
guard reviewer 'curl -X POST https://example.com/x' deny
guard reviewer 'curl -d a=1 https://example.com' deny
guard ui-walker 'curl --upload-file a.png https://example.com' deny
guard reviewer 'wget --post-data=a=1 https://example.com' deny
guard reviewer 'curl -s https://example.com/health' allow
guard core:sub-reviewer $'cat > /tmp/tmp.a1/review-output.txt <<\'EOF\'\n{"findings": [{"severity": "high", "title": "Route reads the session token from the query string", "fix": "Read it from the cookie and run bash checks"}]}\nEOF' allow
guard core:sub-reviewer $'cat > /tmp/tmp.a1/review-output.txt <<\'EOF\'\n{"findings": [{"title": "Run bash when a > b"}]}\nEOF' deny
guard core:sub-reviewer $'cat > /tmp/tmp.a1/review-output.txt <<\'EOF\'\n{"findings": [{"title": "Stale file (rm it)"}]}\nEOF' deny
guard general-purpose 'git commit -m x' allow
guard '' 'git push' allow

run secrets-guard.sh 'env' deny
run secrets-guard.sh 'printenv' deny
run secrets-guard.sh 'env FOO=1 node app.js' allow
run secrets-guard.sh 'echo $HOME' allow
run secrets-guard.sh 'git add .env' deny
run secrets-guard.sh 'git add src/.env.local' deny
run secrets-guard.sh 'git add "config/.env"' deny
run secrets-guard.sh 'git add .env.example' allow
run secrets-guard.sh 'git add .env.sample' allow
run secrets-guard.sh 'git add .env.template' allow
run secrets-guard.sh 'git add prod.env' allow
run secrets-guard.sh 'git add src/index.ts' allow
run secrets-guard.sh 'doppler secrets' deny
run secrets-guard.sh 'doppler secrets get API_KEY --plain' deny
run secrets-guard.sh 'cd app && doppler secrets download --no-file' deny
run secrets-guard.sh 'doppler run -- printenv API_KEY' deny
run secrets-guard.sh 'doppler run -- env' deny
run secrets-guard.sh 'doppler secrets --only-names' allow
run secrets-guard.sh 'doppler secrets set API_KEY' deny
run secrets-guard.sh 'doppler secrets delete API_KEY -y' deny
run secrets-guard.sh 'doppler secrets set API_KEY --silent' allow
run secrets-guard.sh 'doppler secrets upload dev.env --silent' allow
run secrets-guard.sh 'doppler run -- pnpm dev' allow
run secrets-guard.sh 'doppler run -- env FOO=1 node app.js' allow
run secrets-guard.sh 'echo doppler secrets' allow
run secrets-guard.sh 'git add config/.env/' deny
run secrets-guard.sh 'git add config/.env//' deny
run secrets-guard.sh 'git add a.ts && docker compose --env-file=deploy/.env up' allow
long=$(printf 'some text here\n%.0s' {1..2000})
SECONDS=0
run secrets-guard.sh "git add a.ts"$'\n'"$long" allow
run secrets-guard.sh "$long"$'\n''doppler secrets' deny
run secrets-guard.sh "git add $(printf '%080000d' 0) .env" deny
[ "$SECONDS" -lt 5 ] || { echo "FAIL secrets-guard.sh: ${SECONDS}s on long commands, the hook times out at 5s"; fail=1; }

early=$(printf 'some text here\n%.0s' {1..7000})
run secrets-guard.sh "git add .env"$'\n'"$early" deny
run secrets-guard.sh "env"$'\n'"$early" deny
run secrets-guard.sh 'git add -- -dir/.env' deny
run secrets-guard.sh 'source .env/bin/activate && git add a.ts' allow

stub=$(mktemp -d)
cat >"$stub/git" <<'GIT'
#!/usr/bin/env bash
# Lists hold one path per line. A deleted path starts with `D/`.
case "$*" in
  'diff --cached '*) list=$FAKE_STAGED ;;
  'diff '*) list=$FAKE_CHANGED ;;
  'ls-files '*':(top,glob)**/.env*'*) list= ;;
  # A listing that is not limited to `.env` paths.
  'ls-files '*) list=.env ;;
  *) list= ;;
esac
[[ $* != *' --diff-filter=d'* ]] || list=$(printf '%s\n' "$list" | LC_ALL=C grep -v '^D/')
printf '%s\n' "$list" | LC_ALL=C tr '\n' '\0'
GIT
chmod +x "$stub/git"

# commit_case <staged list> <path named in the deny reason, empty to allow> [command] [modified list]
commit_case() {
  local staged=$1 want=$2 cmd=${3:-git commit -m x} changed=${4:-} out
  out=$(jq -cn --arg c "$cmd" '{tool_input: {command: $c}}' |
    FAKE_STAGED="$staged" FAKE_CHANGED="$changed" PATH="$stub:$PATH" "$hooks/secrets-guard.sh")
  if [ -z "$want" ]; then
    [ -z "$out" ] || { echo "FAIL secrets-guard '$cmd': staged '$staged' modified '$changed' expected allow, got $out"; fail=1; }
  else
    printf '%s' "$out" | grep -qF "\"permissionDecision\":\"deny\",\"permissionDecisionReason\":\"$want " ||
      { echo "FAIL secrets-guard '$cmd': staged '$staged' modified '$changed' expected deny naming '$want', got '$out'"; fail=1; }
  fi
}

commit_case '.env/key' '.env/key'
commit_case 'config/.env/prod' 'config/.env/prod'
commit_case '.env.example/' ''
commit_case '' '.env' 'git commit -am x' '.env'
commit_case '' '.env' 'git commit --all -m x' '.env'
commit_case '' '' 'git commit --amend --no-edit' '.env'
commit_case '' '.env' 'git add -u && git commit -m x' '.env'
commit_case '' '.env' 'git commit -m "a; b" -a' '.env'
commit_case '' '.env' "git commit -m 'a & b | \"c' -a" '.env'
commit_case '' '.env' $'git commit -m "a\n\nb" --all' '.env'
commit_case '' '.env' $'git commit -m x \\\n  -a' '.env'
commit_case '' '.env' 'git commit -m it\"s -a' '.env'
commit_case '' '' $'# don\'t\ngit commit -m x' '.env'
commit_case '' '' "git commit -m x;# don't pass -a" '.env'
commit_case '' '.env' $'# don\'t\ngit commit -am x\n# don\'t' '.env'
commit_case '' '.env' $'cat <<EOF\ndon\'t\nEOF\ngit commit -m x' '.env'
commit_case '' '.env' 'git commit -m a#1 -a' '.env'
commit_case '' '.env' 'git commit -m "#123" -a' '.env'
commit_case '' '.env' 'git commit -m "a&b" -a' '.env'
commit_case '' '' 'git commit -m "say \"x\""' '.env'
commit_case '' '.env' 'git commit -m "a \"b\"" -a -m "c \"d\""' '.env'
commit_case '' '.env' 'git commit "-a" -m x' '.env'
commit_case '' '.env' "git commit '-a' -m x" '.env'
commit_case '' '.env' 'git commit -m x 2>&1 -a' '.env'
commit_case '' '.env' 'git commit -m x &>log -a' '.env'
commit_case '' '.env' 'git commit -m x >|log -a' '.env'
commit_case '' '' 'git commit -m "docs: explain the -a flag"' '.env'
commit_case '' '' "git commit -m 'see ls -la'" '.env'
commit_case '' '' 'git commit -m "the \"x\" -a flag"' '.env'
commit_case '' '' $'git commit -m "$(cat <<\'EOF\'\ndon\'t pass -a\nEOF\n)"' '.env'
commit_case '' '.env' 'git commit -m "docs: explain git add -A"' '.env'
commit_case '' '' 'git commit -m x && ls -a' '.env'
commit_case '' '' 'git commit --allow-empty -m x' '.env'
commit_case '' '' 'git commit -uall -m x' '.env'
commit_case '' '' 'git commit -am x' 'D/.env'
commit_case '' '' 'git add -A && git commit -m x' 'D/.env'

commit_case '.env' '.env'
commit_case $'D/.env\nD/.env/key' ''
commit_case '.env.example' ''
commit_case '-dir/.env' '-dir/.env'
commit_case $'src/index.ts\nmy dir/.env' 'my dir/.env'
commit_case $'caf\xe9.ts\n.env' '.env'
rm -r "$stub"

repo=$(mktemp -d)
git init -q "$repo"
mkdir "$repo/é" "$repo/src"
: >"$repo/a.ts"
: >"$repo/é/.env"
export GIT_CONFIG_GLOBAL=/dev/null XDG_CONFIG_HOME="$repo/.none"
pushd "$repo/src" >/dev/null
run secrets-guard.sh 'git add -A && git commit -m x' deny
cd ..
run secrets-guard.sh 'git add a.ts && git commit -m x' deny
run secrets-guard.sh 'if true; then git add -A; git commit -m x; fi' deny
run secrets-guard.sh 'for f in a; do git add $f; git commit -m x; done' deny
run secrets-guard.sh '{ git add -A; git commit -m x; }' deny
run secrets-guard.sh $'git add \\\n  a.ts && git commit -m x' deny
run secrets-guard.sh $'# don\'t\ngit add -A && git commit -m \'x\'' deny
run secrets-guard.sh 'git commit -am x' allow
run secrets-guard.sh 'git commit -m "docs: explain git add -A"' deny
run secrets-guard.sh 'git add -A' allow
run secrets-guard.sh 'git "add" -A && git commit -m x' deny
run secrets-guard.sh 'echo "$(git add -A)" && git commit -m x' deny
run secrets-guard.sh $'# don\'t\ngit add -A\n# don\'t\ngit commit -m x' deny
run secrets-guard.sh $'cat <<EOF\ndon\'t\nEOF\ngit add -A\ncat <<EOF\ndon\'t\nEOF\ngit commit -m x' deny
printf '.env\n' >.gitignore
many=$(printf 'git add a.ts "my dir/b.ts"\n%.0s' {1..100})
SECONDS=0
run secrets-guard.sh "$many"$'\n''git commit -m x' allow
run secrets-guard.sh "git add a.ts && git commit -m '$early'" allow
run secrets-guard.sh "git add a.ts && git commit -m '$early" allow
[ "$SECONDS" -lt 3 ] || { echo "FAIL secrets-guard.sh: ${SECONDS}s on 100 git add lines and two long messages"; fail=1; }
run secrets-guard.sh 'git add -A && git commit -m x' allow
run secrets-guard.sh 'git add a.ts && rm -f b.ts && git commit -m x' allow
run secrets-guard.sh 'git add -f . && git commit -m x' deny
run secrets-guard.sh 'git add --force "my dir" && git commit -m x' deny
run secrets-guard.sh 'git add -Af && git commit -m x' deny
run secrets-guard.sh $'git add a.ts \\\n  -f && git commit -m x' deny
run secrets-guard.sh $'echo "$(git add . \\\n  -f)" && git commit -m x' deny
run secrets-guard.sh 'git add "-f" . && git commit -m x' deny
run secrets-guard.sh 'echo "$(git add "-f" .)" && git commit -m x' deny
run secrets-guard.sh 'echo "$(git add . 2>&1 -f)" && git commit -m x' deny
run secrets-guard.sh 'git add "a&b" -f && git commit -m x' deny
run secrets-guard.sh 'git add --f . && git commit -m x' deny
run secrets-guard.sh 'git add . 2>&1 -f && git commit -m x' deny
run secrets-guard.sh $'cat <<EOF\ndon\'t\nEOF\ngit add -f .\ncat <<EOF\ndon\'t\nEOF\ngit commit -m x' deny
rm "$repo/é/.env"
run secrets-guard.sh 'git add -f . && git commit -m x' allow
: >"$repo/.env"
run secrets-guard.sh 'git add -f . && git commit -m x' deny
rm "$repo/.env"
mkdir "$repo/.env"
: >"$repo/.env/key"
run secrets-guard.sh 'git add -f . && git commit -m x' deny
popd >/dev/null
unset GIT_CONFIG_GLOBAL XDG_CONFIG_HOME
rm -rf "$repo"

run pnpm-only.sh 'git status' allow
run pnpm-only.sh 'pnpm install' allow
run pnpm-only.sh 'npm install react' deny
run pnpm-only.sh 'yarn add react' deny
run pnpm-only.sh 'npm run build' allow
run pnpm-only.sh "git commit -m 'docs: x; npm install steps'" allow
run pnpm-only.sh "rg 'a; yarn add b' docs" allow
run pnpm-only.sh 'grep -n "x | npm install y" README.md' allow
run pnpm-only.sh "echo 'hi' && npm install react" deny
run pnpm-only.sh 'yarn add "left-pad"' deny

tools=$(mktemp -d)
for t in bash jq grep cat; do ln -s "$(command -v "$t")" "$tools/$t"; done
printf '#!/bin/sh\n' >"$tools/fake"
chmod +x "$tools/fake"

# wt_case <none|wt|orca> <tool> <command> <allow|deny>
wt_case() {
  local mode=$1 tool=$2 cmd=$3 want=$4 bin out handle=
  bin=$(mktemp -d)
  [ "$mode" = none ] || ln -s "$tools/fake" "$bin/wt"
  [ "$mode" != orca ] || handle=t
  out=$(jq -cn --arg t "$tool" --arg c "$cmd" '{tool_name: $t, tool_input: {command: $c}}' |
    env -u ORCA_CLI_COMMAND ORCA_TERMINAL_HANDLE="$handle" PATH="$bin:$tools" "$hooks/worktree-guard.sh")
  rm -r "$bin"
  if [ "$want" = allow ]; then
    [ -z "$out" ] || { echo "FAIL worktree-guard $mode: '$tool $cmd' expected allow, got $out"; fail=1; }
  else
    printf '%s' "$out" | grep -q '"permissionDecision":"deny"' || { echo "FAIL worktree-guard $mode: '$tool $cmd' expected deny, got '$out'"; fail=1; }
  fi
}

wt_case none Bash 'git worktree add ../x' allow
wt_case none EnterWorktree '' allow
wt_case wt Bash 'git worktree add ../x -b x' deny
wt_case wt Bash 'git -C repo worktree remove ../x' deny
wt_case wt Bash 'git worktree list' allow
wt_case wt Bash 'git commit -m "docs: no git worktree add here" -- f' allow
wt_case wt Bash 'cd repo && git worktree add ../x' deny
wt_case wt Bash 'wt switch --create feat' allow
wt_case wt EnterWorktree '' deny
wt_case orca Bash 'git worktree add ../x' deny
wt_case orca Bash 'wt switch --create feat' deny
wt_case orca Bash 'wt switch -c feat' deny
wt_case orca Bash 'wt switch feat --create' deny
wt_case orca Bash 'wt switch feature-config' allow
wt_case orca Bash 'wt remove' allow
wt_case orca Bash 'wt -C ../x remove' allow
wt_case orca Bash 'git worktree remove ../x' deny
wt_case orca Bash 'wt list' allow
wt_case orca Bash 'orca worktree create --name feat' allow
wt_case orca EnterWorktree '' deny
rm -r "$tools"

digest=$(CLAUDE_PLUGIN_ROOT="$hooks/.." "$hooks/session-digest.sh")
[ "${#digest}" -le 2500 ] || { echo "FAIL digest over 2500 chars: ${#digest}"; fail=1; }
case "$digest" in *'jq is not installed'*) echo "FAIL digest warns about jq while jq is installed"; fail=1 ;; esac

nojq=$(mktemp -d)
for t in bash cat; do ln -s "$(command -v "$t")" "$nojq/$t"; done
digest=$(PATH="$nojq" CLAUDE_PLUGIN_ROOT="$hooks/.." "$hooks/session-digest.sh" 2>/dev/null)
case "$digest" in *'jq is not installed'*) ;; *) echo "FAIL digest silent without jq"; fail=1 ;; esac
rm -r "$nojq"

python3 -I "$hooks/merge-gate.py" --check >/dev/null || { echo "FAIL merge-gate.py --check"; fail=1; }

tmp=$(mktemp -d)
trap 'rm -r "$tmp"' EXIT
cat >"$tmp/gh" <<'GH'
#!/usr/bin/env bash
echo "$*" >>"$FAKE_GH_LOG"
[ -z "${FAKE_GH_EXIT:-}" ] || exit "$FAKE_GH_EXIT"
printf '%s' "$FAKE_GH_JSON"
GH
chmod +x "$tmp/gh"

gate_cmd=$(jq -r '.hooks.PreToolUse[].hooks[].command | select(contains("merge-gate"))' "$hooks/hooks.json")
head_sha=0123456789abcdef0123456789abcdef01234567

pr_json() {
  local base=$1 sha=$2 recorded=${3:-$1}
  jq -cn --arg b "$base" --arg h "$head_sha" --arg s "$sha" --arg r "$recorded" \
    '{number: 7, baseRefName: $b, author: {is_bot: false}, headRefOid: $h, comments: [{body: "## Review loop: ready\n\n- Head: `\($s)`\n- Base: `\($r)`"}]}'
}

# gate <name> <branches> <tool> <command> <pr json> <gh exit> <allow|deny|block>
gate() {
  local name=$1 branches=$2 tool=$3 cmd=$4 json=$5 gh_exit=$6 want=$7 input out rc=0
  input=$(jq -cn --arg t "$tool" --arg c "$cmd" '{tool_name: $t, tool_input: {command: $c}}')
  : >"$tmp/log"
  out=$(PATH="$tmp:$PATH" CLAUDE_PLUGIN_ROOT="$hooks/.." CORE_MERGE_GATE_BRANCHES="$branches" \
    FAKE_GH_LOG="$tmp/log" FAKE_GH_JSON="$json" FAKE_GH_EXIT="$gh_exit" \
    bash -c "$gate_cmd" <<<"$input" 2>/dev/null) || rc=$?
  case "$want" in
    allow) [ "$rc" = 0 ] && [ -z "$out" ] ;;
    deny) [ "$rc" = 0 ] && printf '%s' "$out" | grep -q '"permissionDecision":"deny"' ;;
    block) [ "$rc" = 2 ] ;;
  esac || { echo "FAIL merge-gate $name: expected $want, got rc=$rc '$out'"; fail=1; }
}

ready=$(pr_json main "$head_sha")
stale=$(pr_json main ffffffffffffffffffffffffffffffffffffffff)

gate 'off by default' '' Bash 'gh pr merge 7' "$stale" '' allow
[ ! -s "$tmp/log" ] || { echo "FAIL merge-gate: gh called while off"; fail=1; }
gate 'off, mcp tool' '' mcp__github__merge_pull_request '' "$stale" '' allow
gate 'ready on head' main Bash "gh pr merge 7 --squash --match-head-commit $head_sha" "$ready" '' allow
gate 'ready, head not pinned' main Bash 'gh pr merge 7 --squash' "$ready" '' deny
gate 'stale head' main Bash 'gh pr merge 7' "$stale" '' deny
gate 'second listed branch' 'dev, main' Bash 'gh pr merge 7' "$stale" '' deny
gate 'base not gated' main Bash 'gh pr merge 7' "$(pr_json topic ffff)" '' allow
gate 'retargeted after review' main Bash 'gh pr merge 7' "$(pr_json main "$head_sha" topic)" '' deny
gate 'chained merge' main Bash 'gh pr merge 7 && ls' "$ready" '' deny
gate 'api merge' main Bash 'gh api -X PUT repos/o/r/pulls/7/merge' "$ready" '' deny
gate 'mcp tool' main mcp__github__merge_pull_request '' "$ready" '' deny
gate 'unrelated tool' main TaskStop '' "$ready" '' allow
gate 'unrelated command' main Bash 'git status' "$ready" '' allow
gate 'gh fails' main Bash 'gh pr merge 7' "$ready" 1 block
gate 'gh garbage' main Bash 'gh pr merge 7' 'not json' '' block

exit "$fail"
