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
  out=$(printf '%s' "$cmd" | jq -Rs --arg a "$agent" '{agent_type: $a, tool_input: {command: .}}' | "$hooks/readonly-agent-guard.sh")
  if [ "$want" = allow ]; then
    [ -z "$out" ] || { echo "FAIL readonly-agent-guard: $agent '$cmd' expected allow, got $out"; fail=1; }
  else
    printf '%s' "$out" | grep -q '"permissionDecision":"deny"' || { echo "FAIL readonly-agent-guard: $agent '$cmd' expected deny, got '$out'"; fail=1; }
  fi
}

says() {
  local cmd=$1 text=$2 out
  out=$(printf '%s' "$cmd" | jq -Rs '{agent_type: "reviewer", tool_input: {command: .}}' | "$hooks/readonly-agent-guard.sh")
  [[ $out == *"$text"* ]] || { echo "FAIL readonly-agent-guard: '$cmd' expected a reason with '$text', got '$out'"; fail=1; }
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
guard reviewer $'gh api repos/o/r \\\n  -f a=b' deny
guard reviewer $'gh api x \\\n  --input f.json' deny
guard reviewer $'gh api x \\\n -f a=b \\' deny
guard reviewer $'gh api -X \\\nPOST x' deny
guard reviewer $'gh api x \\\n  -X POST' deny
guard reviewer $'gh \\\napi x -f a=b' deny
guard reviewer $'gh api \\\n  x \\\n  -f a=b' deny
guard reviewer $'gh pr \\\n  comment 7 --body x' deny
guard reviewer $'gh \\\n  pr comment 7 --body x' deny
guard reviewer $'gh -R o/r \\\n  pr comment 7 --body x' deny
guard reviewer $'gh -R o/r \\\n  api x -f a=b' deny
guard reviewer $'gh api graphql \\\n  -f query=\'mutation{x}\'' deny
guard reviewer $'cat <<\'EOF\'\nit\'s\nEOF\ngh api x \\\n  -f a=b' deny
guard reviewer $'gh api x -f a=b # \\\n-X GET' deny
guard reviewer $'gh api x \\\n  -f a=b # \\\n-X GET' deny
guard reviewer $'# note \\\ngh api x \\\n  -f a=b' deny
guard reviewer $'# don\'t \\\ngh api x \\\n  -f a=b' deny
guard reviewer $'# note \\\ngh pr \\\n  comment 7 --body x' deny
guard reviewer $'true # x \\\ngh api x \\\n  -f a=b' deny
guard reviewer $'# note \\\ngh api x --jq \'.a # b\' \\\n  -f a=b' deny
guard reviewer $'gh api x --jq \'.a # b\' \\\n  -f a=b' deny
guard reviewer $'gh api "x #y" \\\n  -f a=b' deny
guard reviewer $'gh api x\\ #y \\\n  -f a=b' deny
guard reviewer $'gh api x\\\n#y \\\n  -f a=b' deny
guard reviewer $'echo \'a\nb # c\'; gh api x \\\n  -f a=b' deny
guard reviewer $'cat <<\'EOF\'\nit\'s\nEOF\ngh api x --jq \'.a # b\' \\\n  -f a=b' deny
for c in "# don't" '# (see)' $'echo \'a\nb\' # it\'s' "echo \$'a\\'b' # c'd" 'echo "say \"hi\"" # the "x' 'gh api y -X GET # c'; do
  guard reviewer "$c "$'\\\ngh api x --jq ".a \\" # b" \\\n  -f a=b' deny
  guard reviewer "$c "$'\\\n  env gh api repos/${o/ #/} \\\n  -f a=b' deny
  guard reviewer "$c "$'\\\ngh pr \\\n  comment 7 --body x' deny
done
guard reviewer $'# c \\\ng\\\nh api x --jq \'.a # b\' \\\n  -f a=b' deny
guard reviewer $'# c \\\ngh\\\n api x --jq \'.a # b\' \\\n  -f a=b' deny
guard reviewer $'# c \\\ngh api x#1 \\\n  --jq \'a gh b\' \\\n  -f a=b' deny
guard reviewer $'# c \\\nsu\\\ndo gh pr comment 7 --body x' deny
guard reviewer $'gh api x#1 --jq \\\ngh \\\n  -f a=b' deny
guard reviewer $'gh api x -f a=\'b \\\n-X GET\'' deny
guard reviewer $'gh api x \\\n\\\n  -f a=b' deny
guard reviewer $'gh api x \\\\\\\n  -f a=b' deny
guard reviewer $'gh api x -\\\nf a=b' deny
guard reviewer 'gh api -R -f a=b' deny
guard reviewer $'gh api x#1 \\\n  -f a=b # \\\n-X GET' deny
guard reviewer 'gh api x -f a=b ## -X GET' deny
guard reviewer '(gh api x -f a=b)# -X GET' deny
guard reviewer $'gh api x -f a=$(# -X GET\n)' deny
guard reviewer 'gh api x -f a=`# -X GET`' deny
guard reviewer 'gh api x -f a=b # api graphql' deny
guard reviewer $'# c \\\ngh api x --jq \\\ngh \\\n  -f a=b' deny
guard reviewer $'# c \\\ngh api x#1 \\\n graphql \\\n  -f a=b' deny
guard reviewer $'# c \\\ngh api x#1 --jq \\\ngh \\\n  -f a=b' deny
guard reviewer $'# c \\\nsu\\\ndo gh api x#1 \\\n  -f a=b' deny
guard reviewer $'# c \\\nen\\\nv gh pr \\\n  comment 7 --body "x #1"' deny
for c in $'cat <<\'E\\\'\nE' $'cat <\\\n<\'E\\\'\nE' $'cat <<\'E\\\' # c \\\nE' $'cat <<$\'E\\x5c\'\nE'; do
  guard reviewer "$c"$'\\\ngh api x \\\n  -f a=b' deny
  guard reviewer "$c"$'\\\ngh api x --jq \\\ngh \\\n  -f a=b' deny
done
# A chain is read from 20 lines at most: its first and 19 that follow a `#` or a `<`.
hashes=$(printf 'echo #a \\\n%.0s' $(seq 19))
guard reviewer "$hashes"$'\ngh api x --paginate' allow
guard reviewer "$hashes"$'\necho #a \\\ngh api x --paginate' deny
guard reviewer "$hashes"$'\necho\n'"$hashes"$'\ngh api x --paginate' allow
guard reviewer $'echo #a \\\n'"$(printf 'echo a \\\n%.0s' $(seq 30))"$'\ngh api x --paginate' allow
guard reviewer "true <x"$'\n'"$(printf 'echo a \\\n%.0s' $(seq 20))"$'\necho a' deny
guard reviewer "$(printf '# a \\\n%.0s' $(seq 30))"$'\ngh api x --paginate' allow
guard reviewer 'gh api repos/o/r/issues -f body="$(gh api graphql -f query=q)"' deny
guard reviewer 'gh api x -F a=b' deny
guard reviewer 'gh api x --field a=b' deny
guard reviewer 'gh api x --raw-field a=b' deny
guard reviewer 'gh api graphqlx -f a=b' deny
guard reviewer $'gh api repos/o/r/pulls/7/comments \\\n  --paginate' allow
guard reviewer $'gh api -X GET search/issues \\\n  -f q=repo:o/r' allow
guard reviewer $'gh api x#1 \\\n  -f q=a \\\n  -X GET' allow
guard reviewer $'gh api graphql \\\n  -F n=7 \\\n  -f query=\'query($n:Int!){\n  viewer{login}\n}\'' allow
guard reviewer $'gh api x \\\\\necho -f' allow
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
guard ui-walker "orca browser eval --page p --expression '[1].map(b=>b)'" allow
guard ui-walker "P=x; orca browser eval --page \$P --expression 'a.b > 1' --json | jq -r .result" allow
guard ui-walker "orca browser eval --page p --expression '1' > out.txt" deny
guard ui-walker 'orca browser eval --page p --expression "$(echo x > out.txt)"' deny
guard ui-walker 'orca browser eval --page p --expression "`echo x > out.txt`"' deny
guard ui-walker "orca browser eval --page p --expression '1'; eval 'echo x > out.txt'" deny
guard ui-walker "P=8bc21650-d374-4cf2-84cc-fcbf033b9e38; orca browser capture start --page \$P --json >/dev/null; orca browser viewport --page \$P --width 320 --height 700 --mobile --json >/dev/null; orca browser goto --page \$P --url http://localhost:3034/ --json | jq -c '.result|{url,title,effects}'; orca browser wait --page \$P --load load --json >/dev/null; sleep 2; orca browser eval --page \$P --expression 'JSON.stringify([...document.querySelectorAll(\"button\")].map(b=>b.getAttribute(\"aria-label\")))' --json | jq -r .result.result" allow
guard ui-walker "orca() { shift; \"\$@\"; }; orca browser eval 'echo x > out.txt'" deny
guard ui-walker "set -- orca browser eval 'echo x > out.txt'; shift 2; \"\$@\"" deny
guard ui-walker 'orca browser eval --page p --expression "${ echo x > out.txt; }"' deny
guard ui-walker "P=\"\$(echo x > out.txt)\"; orca browser eval --page \$P --expression '1'" deny
guard ui-walker "PATH=x; orca browser eval --page p --expression 'a > 1'" deny
guard ui-walker "orca browser screenshot --page p; orca browser eval --page p --expression 'a > 1'" deny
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
guard reviewer 'rm ")/tmp/x"' deny
guard reviewer 'mv ")/tmp/x" /tmp/y' deny
guard reviewer 'touch ")/tmp/x"' deny
guard reviewer '(rm -f /tmp/x)' allow
guard reviewer '(touch /tmp/a/..)' deny
guard reviewer 'echo $(touch /tmp/a/..)/foo' deny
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
guard security-walker "curl -s -o /dev/null -w '%{http_code}\n' http://localhost:3000/orders/1" allow
guard security-walker "curl -s -D - -o /dev/null http://localhost:3000/ | sed -E 's/^(set-cookie:[^=;]*=)[^;]*/\1<redacted>/I; /^location:/I s/([?&#;][^=&#;]*=)[^&#;]*/\1<redacted>/g'" allow
guard security-walker 'curl -s -b /tmp/walk/member.txt http://localhost:3000/orders/1' allow
guard security-walker "curl -s -b /tmp/walk/member.txt http://localhost:3000/orders/1 | jq '{id, owner}'" allow
guard security-walker "curl -s -o /dev/null -D - -H 'Origin: https://foreign.example' http://localhost:3000/orders" allow
guard security-walker "curl -s -o /dev/null -D - -X OPTIONS -H 'Origin: https://foreign.example' -H 'Access-Control-Request-Method: PUT' http://localhost:3000/orders" allow
guard security-walker 'curl -s -D headers.txt http://localhost:3000/' deny
guard security-walker 'curl -X DELETE http://localhost:3000/orders/1' deny
guard security-walker 'curl -d a=1 http://localhost:3000/orders' deny
guard security-walker 'git commit -m x' deny
guard security-walker 'gh issue create --title x --body y' deny
guard security-walker 'gh pr comment 5 --body x' deny
guard core:security-walker 'git commit -m x' deny
guard reviewer 'wget --post-data=a=1 https://example.com' deny
guard reviewer 'curl -s https://example.com/health' allow
guard core:sub-reviewer $'cat > /tmp/tmp.a1/review-output.txt <<\'EOF\'\n{"findings": [{"severity": "high", "title": "Route reads the session token from the query string", "fix": "Read it from the cookie and run bash checks"}]}\nEOF' allow
guard core:sub-reviewer $'cat > /tmp/tmp.a1/review-output.txt <<\'EOF\'\n{"findings": [{"title": "Run bash when a > b"}]}\nEOF' deny
guard core:sub-reviewer $'cat > /tmp/tmp.a1/review-output.txt <<\'EOF\'\n{"findings": [{"title": "Stale file (rm it)"}]}\nEOF' deny
guard reviewer 'pnpm lint:fix' deny
guard reviewer 'biome check --write .' deny
guard reviewer 'prettier --write .' deny
guard reviewer 'pnpm test -u' deny
guard reviewer 'dd if=a of=b' deny
guard reviewer 'sort -o out in' deny
guard reviewer 'curl -o f https://example.com' deny
guard reviewer 'wget https://example.com' deny
guard reviewer 'tar xf a.tar' deny
guard reviewer 'unzip a.zip' deny
guard reviewer 'git archive -o a.zip HEAD' deny
guard reviewer 'git diff --output=f' deny
guard reviewer 'git branch new' deny
guard reviewer 'git remote add x https://example.com' deny
guard reviewer 'gh workflow run x' deny
guard reviewer 'gh release create v1' deny
guard reviewer 'gh run rerun 1' deny
guard reviewer 'gh label create x' deny
guard reviewer 'gh secret set X' deny
guard reviewer 'curl -o /tmp/../repo/f https://x.io' deny
guard reviewer 'curl -O https://x.io/f' deny
guard reviewer 'wget -O f https://x.io/f' deny
guard reviewer 'wget --output-document=f https://x.io/f' deny
guard reviewer 'wget -o log -O /tmp/f https://x.io/f' deny
guard reviewer 'sort --output=f in' deny
guard reviewer 'tar xf a.tar -C src' deny
guard reviewer 'tar xf a.tar --directory=/tmp/x' allow
guard reviewer 'unzip a.zip -d src' deny
guard reviewer 'gh run download 1 -D src' deny
guard reviewer 'git remote set-url x y' deny
guard reviewer 'pnpm lint' allow
guard reviewer 'biome check .' allow
guard reviewer 'git branch --show-current' allow
guard reviewer 'git branch -a' allow
guard reviewer 'git branch 2>/dev/null' allow
guard reviewer 'curl -o /tmp/f https://example.com' allow
guard reviewer "curl -s -o /dev/null -w '%{http_code}' https://x.io" allow
guard reviewer 'wget -qO- https://x.io' allow
guard reviewer 'tar tf a.tar' allow
guard reviewer 'unzip -l a.zip' allow
guard reviewer 'gh run view 1' allow
guard core:sub-reviewer $'cat > /tmp/a/review-output.txt <<\'EOF\'\n{"title": "writes files (sort -o x)", "fix": "; wget it | tar xf a (prettier --write .)"}\nEOF' allow
guard reviewer 'pnpm --filter x lint:fix' deny
guard reviewer 'pnpm -C packages/hooks lint:fix' deny
guard reviewer 'pnpm --filter x exec prettier --write .' deny
guard reviewer 'pnpm --filter @tutods/hooks test -u' deny
guard reviewer 'pnpm --filter @tutods/hooks test' allow
guard reviewer 'pnpm lint --write' deny
guard reviewer 'pnpm run lint --fix' deny
guard reviewer 'pnpm nx run-many -t lint:fix' deny
guard reviewer 'nx run hooks:lint:fix' deny
guard reviewer 'nx run-many -t lint:fix,test' deny
guard reviewer 'pnpm nx run-many -t lint' allow
guard reviewer 'if ! curl -fsSo f https://x.io; then echo; fi' deny
guard reviewer 'if true; then pnpm lint:fix; fi' deny
guard reviewer 'for f in a b; do prettier --write $f; done' deny
guard reviewer 'bash -c "curl -o f https://x.io"' deny
guard reviewer 'command -v wget' allow
guard reviewer 'command -V wget' allow
guard reviewer "bash scripts/test-core-hooks.sh; rg -n 'lint|prettier --write' docs" allow
guard reviewer 'bash scripts/test-core-hooks.sh && rg -n "foo|wget" .' allow
guard reviewer "echo 'cd x && pnpm lint:fix' | bash 2>&1" deny
guard reviewer $'bash -euo pipefail <<\'EOF\'\n# don\'t\nprettier --write .\n# it\'s\nEOF' deny
guard reviewer $'# don\'t x\nprettier --write .\n# it\'s y' allow
guard reviewer $'# don\'t x\nsort -o out in\n# it\'s y' allow
guard reviewer 'sort -o "sorted names.txt" /tmp/in.txt' deny
guard reviewer 'curl -D headers.txt https://x.io' deny
guard reviewer 'curl -c jar https://x.io' deny
guard reviewer 'curl -sRo f https://x.io' deny
guard reviewer 'curl --trace-ascii t.txt https://x.io' deny
guard reviewer 'curl -sD - https://x.io' allow
guard reviewer 'curl -O --output-dir /tmp/x https://x.io/f' deny
guard reviewer 'git branch 1100-fix' deny
guard reviewer 'git branch --contains abc123' allow
guard reviewer 'gh variable set X' deny
guard reviewer 'gh repo delete o/r' deny
guard reviewer 'gh repo edit' deny
guard reviewer 'gh cache delete 1' deny
guard reviewer 'gh run download 1' deny
guard reviewer 'gh release download v1' deny
guard reviewer 'gh -R tutods/lib release create v1' deny
guard reviewer 'gh -R o/r pr comment 7 --body x' deny
guard reviewer 'gh release -R tutods/lib create v1' deny
guard reviewer 'gh run -R o/r download 1' deny
guard reviewer 'gh run download 1 -D /tmp/run' allow
guard reviewer 'gh -R o/r release download v1 --dir /tmp/rel' allow
guard reviewer 'gh repo view' allow
guard reviewer 'eslint --fix .' deny
guard reviewer 'vitest -u' deny
guard reviewer 'npx jest --updateSnapshot' deny
guard reviewer 'git branch -u origin/main' deny
guard reviewer 'git branch --set-upstream-to=origin/main' deny
guard reviewer 'git branch --edit-description' deny
for c in 'git tag v1' 'git tag -d v1' 'git tag -a v1 -m x' 'git tag --delete v1' 'git tag --sort=refname v1' 'git tag --column v1' 'git tag v1 -l' \
  'git tag --points-at HEAD --no-points-at v1' 'git tag --sort=$(echo x) v1' 'git tag `echo v1`' 'git tag -l; git tag v1' 'git -C x tag v1' 'bash -c "git tag v1"' \
  'git tag --points-at $(echo a | cat) --no-points-at v1' 'git tag -n -n-1 v1' 'git tag -n5 -in-1 v1' 'git tag -n -fn-1 v1' 'git tag -n -dn-1 v1' 'git tag -n --sort=$(echo a | cat) -n-1 v1' \
  'git tag -n --sort=`echo a|cat` -n-1 v1' 'git tag -n --sort=${x:-a|b} -n-1 v1' "bash -c \"git tag -n --sort='a|b' -n-1 v1\"" "git tag -n 'v*'" \
  'git tag >& /tmp/f v1' 'git tag --no-color >| /tmp/f -d v1' 'git branch >| /tmp/f foo' 'rm >| /tmp/f src/x' 'echo \>| git tag v1' 'echo \>& git tag v1' \
  'git tag -i`` -d v1' 'git tag -l`x` v1' '`true`git tag -i`true` v1' $'cat <<\'EOF\'\ngit tag v\nEOF' \
  $'true # `\ngit tag `echo v1`' $'`true` # `\ngit tag `echo v1`' 'echo \` && git tag `echo v1`' '`true;true` git tag `echo v1`' \
  'echo \` $(git tag `echo v1`)'; do
  guard reviewer "$c" deny
done
for c in 'git tag' "git tag -l 'v*'" "git tag -il 'v*'" "git tag -li 'v*'" 'git tag --list' 'git tag -l "x@*" --sort=-v:refname | head' 'git tag --points-at HEAD' 'git tag --contains abc' \
  'git tag -n' 'git tag 2>/dev/null' 'echo "$(git tag --points-at HEAD)"' "rg 'x|git tag v1' docs" "git log --grep='x; git tag v1'" 'git tag -ln' 'git tag --points-at HEAD; git show --no-patch' \
  'git tag -l | sort -nr' 'git tag -n | head -n-5' 'git tag --sort -version:refname' "git tag -n5 -l 'v*-n-1'" \
  'git tag -l --points-at $(git rev-parse HEAD)' 'git tag -l >& /tmp/f' 'git tag >| /tmp/f' '(git tag )' 'git tag 2>&1' 'echo `git tag -n`' 'echo `git tag`; echo `true`' \
  'git tag | head' 'git tag -v v1' 'git tag --verify v1' 'git tag --merged main' 'git tag --no-merged main' 'git tag --no-contains abc' 'git tag -i -l' 'git tag --omit-empty -l' \
  'git tag --contains=HEAD' 'git tag --ignore-case -l' 'git tag --no-column -l' 'git tag --no-color -l' 'git tag --column -l' \
  'git tag --color=always -l' 'git tag --format=%H -l' 'git tag --points-at=HEAD'; do
  guard reviewer "$c" allow
done
guard reviewer 'tar -xf a.tar -C /tmp/x' allow
guard reviewer 'unzip a.zip -d /tmp/x' allow
guard reviewer 'wget -O /tmp/f https://x.io' allow
guard reviewer 'wget -P /tmp/x https://x.io' allow
guard reviewer 'sort --output=/tmp/o in' allow
guard reviewer 'tar -xOf a.tar' allow
guard reviewer 'git -C . diff --output=f' deny
guard reviewer 'echo "a \" # b"; node -e x' deny
guard reviewer $'rg "foo\n #bar" .; node -e x' deny
guard reviewer $'echo "title\n# heading"; prettier --write .' deny
guard reviewer 'echo "a \" b"; git branch new; echo "c"' allow
guard reviewer "rg -n '# x' src" allow
guard reviewer 'bash -ce "node -e 1"' deny
guard reviewer "bash -xce 'cd x && pnpm lint:fix'" deny
guard reviewer "echo 'cd x && pnpm lint:fix' | bash -o pipefail" deny
guard reviewer $'timeout 60 bash <<\'EOF\'\ngit branch new\nEOF' deny
guard reviewer 'bash -o pipefail scripts/x.sh; rg -n "lint|prettier --write" docs' allow
guard reviewer "bash -o pipefail -c 'sort -o out in'" deny
guard reviewer "bash -euo pipefail -c 'prettier --write .'" deny
guard reviewer 'xargs -o sort -o out in' deny
guard reviewer 'pnpm run -r lint --write' deny
guard reviewer 'pnpm run --filter x test -u' deny
guard reviewer 'npx prettier@3 --write .' deny
guard reviewer 'npx @biomejs/biome@2 check --write .' deny
guard reviewer 'npm -w a run lint:fix' deny
guard reviewer 'npm --prefix x run lint:fix' deny
guard reviewer 'nx run hooks:lint --fix' deny
guard reviewer 'if true; then git branch new; fi' deny
guard reviewer 'timeout 60 git branch new' deny
guard reviewer 'for t in v1; do gh release create $t; done' deny
guard reviewer "rg -n 'git log|git branch [a-z]' docs" allow
guard reviewer "rg 'x|gh release create v1' docs" allow
guard reviewer "git log --grep='x; git branch new'" allow
guard reviewer 'gh -Ro/r release create v1' deny
guard reviewer 'gh repo set-default --view' allow
guard reviewer 'gh repo set-default o/r' deny
guard reviewer 'gh repo set-default' deny
guard reviewer 'curl -sS -D /dev/stderr -o /dev/null https://x.io' allow
guard reviewer 'tar xf a.tar -C /tmp' allow
guard reviewer 'unzip a.zip -d /private/tmp' allow
guard reviewer 'rm -rf /tmp' deny
guard reviewer 'echo "$(echo "a # b")"; node -e x' deny
guard reviewer "echo \$'it\\'s # x'; node -e 1" deny
guard reviewer 'echo "$(rg -c " #" a.md)"; git branch new' deny
guard reviewer 'echo "`echo "a # b"`"; node -e x' deny
guard reviewer 'echo "`rg -c \" #\" a.md`"; git branch new' deny
guard reviewer 'echo "$(echo $(echo "# x") "y # z")"; node -e 1' deny
guard reviewer 'echo "$((1+2)) # x"; node -e 1' deny
guard reviewer 'echo "$( (echo "a # b") )"; node -e 1' deny
guard reviewer $'echo "$(echo "a\n# b")"; node -e x' deny
guard reviewer 'echo ${x:- #}; node -e 1' deny
guard reviewer 'echo "${x:-"a # b"}"; node -e 1' deny
guard reviewer "echo \"it's \$'x # y\"; node -e 1" deny
guard reviewer "echo \$'a\\\\'; node -e 1" deny
guard reviewer $'echo $\'a\\\\\' # don\'t\nnode -e 1' deny
guard reviewer $'echo \'a\\\' # don\'t\nnode -e 1' deny
guard reviewer 'echo a\ #b; node -e 1' deny
guard reviewer $'echo a\\\n#b; node -e 1' deny
guard reviewer $'x=$(\n  # don\'t\n  node -e 1\n)' deny
guard reviewer $'case x in a) echo hi;; esac # don\'t\nnode -e 1\n# it\'s' allow
guard reviewer $'echo "a" # it\'s\nprettier --write .' deny
guard reviewer $'echo "$(bash <<\'EOF\'\nnode -e 1\nEOF\n)"' deny
guard reviewer $'echo "$(cat <<EOF\n# $(node -e 1)\nEOF\n)"' deny
guard reviewer $'echo "$(cat <<\'EOF\'\nit\'s # x\nEOF\n)"; node -e 1' deny
guard reviewer $'echo "$(cat <<\'EOF\'\nnode -e 1\nEOF\n)"' deny
guard reviewer $'echo "$(cat <<\'EOF\'\nnode -e 1\nEOF\n)" | bash' deny
guard reviewer $'echo "a\nb"#c; node -e 1' deny
guard reviewer $'echo hi \\\n# don\'t\nnode -e 1\n# it\'s' allow
guard reviewer '[[ $x =~ (#a) ]]; node -e 1' deny
guard reviewer $'echo "${n//(/_}" # don\'t\nnode -e 1\n# it\'s' allow
guard reviewer $'echo "$((1<<n))"\nnode -e 1' deny
guard reviewer $'echo `rg \'<<EOF\' a.sh`\nnode -e 1' deny
guard reviewer $'echo `rg \'<<EOF\' a.sh`\nprettier --write .' deny
guard reviewer $'x=`ls # <<EOF`\nnode -e 1' deny
guard reviewer $'x=`cat <<\'EOF\'\nnode -e 1\nEOF\n`' allow
guard reviewer $'x=$(ls # <<EOF\n)\nnode -e 1' deny
guard reviewer 'echo `date # x`; node -e 1' deny
guard reviewer 'echo \a#b; node -e 1' deny
guard reviewer $'echo "${x:-\'}" # don\'t\nnode -e 1\n# it\'s' allow
guard reviewer $'echo "${x:-${y:-\'}}" # don\'t\nnode -e 1\n# it\'s' allow
guard reviewer $'echo "${x:-$\'}" # don\'t\nnode -e 1\n# it\'s' allow
guard reviewer $'timeout -s KILL 60 bash <<EOF\nnode -e 1\nEOF' deny
guard reviewer 'echo "=>$(prettier --write .)"' deny
guard reviewer 'echo "=>`prettier --write .`"' deny
guard reviewer $'bash scripts/x.sh # don\'t\nnode -e 1\n# it\'s' deny
guard reviewer 'bash scripts/x.sh "a \" b"; node -e 1; echo "c"' deny
guard reviewer 'node "a b" -e 1' deny
guard reviewer 'bun run lint:fix' deny
guard reviewer 'bun lint:fix' deny
guard reviewer 'bun run format:write' deny
guard reviewer 'bun x prettier --write .' deny
guard reviewer 'bun run build' allow
guard reviewer $'echo "$(date)" # don\'t node -e x' allow
guard reviewer $'echo "$(git log -1)" # don\'t\nrg "a b" src' allow
guard reviewer $'x=$(\n  # don\'t\n  git log -1\n)\necho "$x"' allow
guard reviewer "echo \$'a b' # node -e x" allow
guard reviewer $'echo `date` # it\'s\nrg "a b" src' allow
guard reviewer "bash -c \"curl -s -o '/dev/null' https://x.io\"" allow
guard reviewer 'sort in 2>&1 -o out' deny
guard reviewer 'sort in &>/tmp/l -o out' deny
guard reviewer 'prettier . 2>&1 --write' deny
guard reviewer 'pnpm lint 2>&1 | tail -5' allow
guard reviewer 'rg -l x | xargs -I {} prettier --write {}' deny
guard reviewer "rg -l x | xargs -I {} sh -c 'prettier --write {}'" deny
guard reviewer 'rg -l x | xargs -I {} sort -o out {}' deny
guard reviewer 'rg -l x | xargs -P 4 -I {} sort -o out {}' deny
guard reviewer 'find . -exec prettier --write {} +' deny
guard reviewer 'find . -execdir prettier --write {} +' deny
guard reviewer "find . -exec sh -c 'prettier --write {}' \\;" deny
guard reviewer 'find . -name "*.ts" -exec rg -n x {} +' allow
guard reviewer 'timeout -s KILL 60 prettier --write .' deny
guard reviewer "timeout -s KILL 60 bash -c 'node -e 1'" deny
guard reviewer 'timeout -s KILL 60 sort -o out in' deny
guard reviewer 'sudo -s curl -o f https://x.io' deny
guard reviewer 'yarn workspace a run lint:fix' deny
guard reviewer "timeout 60 bash -c 'node -e 1'" deny
guard reviewer 'gh browse -R o/r; gh pr merge 1' deny
guard reviewer 'gh browse --repo o/r&&gh pr comment 1 -b x' deny
guard reviewer 'gh browse -R o/r; gh release create v1' deny
guard reviewer 'gh pr view 1 -R o/r; gh run list -R o/r' allow
guard reviewer $'timeout 60 bash run.sh; cat <<\'EOF\'\nit\'s\nEOF\nnode -e 1\necho \'x\'' deny
guard reviewer $'nice bash run.sh; cat <<\'EOF\'\nit\'s\nEOF\nnode -e 1\necho \'x\'' deny
guard reviewer $'if bash run.sh; then cat <<\'EOF\'\nit\'s\nEOF\nnode -e 1\necho \'x\'\nfi' deny
guard reviewer $'while bash run.sh; do cat <<EOF\nsay "hi\nEOF\nnode -e 1\necho "x"\ndone' deny
guard reviewer "timeout 60 bash -c 'ls'; node \"a b\" -e 1" deny
guard reviewer "timeout 60 bash -c 'ls'; python3 -W \"a b\" -c 1" deny
guard reviewer 'npx eslint@9 --fix .' deny
guard reviewer 'npx nx@21 run a:lint --fix' deny
guard reviewer 'npx vitest@3 -u' deny
guard reviewer 'npm --workspace a run lint:fix' deny
guard reviewer 'curl -o /dev/stdout https://x.io' allow
guard reviewer "bash --rcfile /dev/null -c 'cd x && pnpm lint:fix'" deny
guard reviewer "bash --rcfile /dev/null -c 'prettier --write .'" deny
guard reviewer "bash --rcfile /dev/null -c 'sort -o out in'" deny
guard reviewer "bash --init-file /dev/null -c 'cd x && pnpm lint:fix'" deny
guard reviewer "zsh -o SH_WORD_SPLIT -c 'cd x && pnpm lint:fix'" deny
guard reviewer 'x="$(rg -c "a|git branch new" docs)"' deny
guard reviewer 'echo "$(rg -n "x|sort -o y" package.json)"' deny
guard reviewer 'echo "n: $(rg -c "x|gh release create v1" docs)"' deny
guard reviewer 'echo "$(rg -n "a;curl -o f" docs)"' deny
guard reviewer 'echo "$(echo "b $(rg "x|git branch new" d) $(date)")"' allow
guard reviewer "echo \"\$(rg '\"' f)\" \"a|git branch b\"" deny
guard reviewer "echo \"\$(rg 'a|git branch new' docs)\"" deny
guard reviewer "echo \"don't \$(prettier --write .) won't\"" deny
guard reviewer "echo \"it's \$(node -e 1) isn't\"" deny
guard reviewer $'echo "$(cat <<EOF\ndon\'t\nEOF\n)"\nnode -e 1\necho "$(cat <<EOF\ndon\'t\nEOF\n)"\nnode -e 1' deny
guard reviewer 'x="$(bash -c "true; git branch new")"' deny
guard reviewer 'x="$(eval "true; git branch new")"' deny
guard reviewer 'echo "$(echo "a; $(node -e 1)")"' deny
guard reviewer 'echo "$(node "-e" 1)"' deny
guard reviewer 'echo "$("node -e 1' deny
guard reviewer 'echo "$(rg "x" docs; git branch new)"' allow
guard reviewer 'echo "$(doppler run -- bash -c "true; node -e 1")"' deny
guard reviewer 'echo "$(ssh h "cd x && prettier --write .")"' deny
guard reviewer 'rm -v > /tmp/log-$(date +%s) src/x' deny
guard reviewer 'sleep 1 &2>/dev/null rm src/x' deny
guard reviewer 'rm 2>&1 src/x' deny
says 'echo x > ..log' 'writes the file ..log. Send the output to stdout."'
says 'echo x > ../x' 'leaves the temporary directory'
guard reviewer $'x="$(cat <<\'EOF\'\nnode -e x\nEOF\n)"' allow
guard reviewer $'cat <<A <<B\nfoo\nA\nnode -e x\nB' allow
guard reviewer $'echo $((1<<2))\nrg foo' allow
guard reviewer $'cat <<EOF | jq .\n{"title": "\\`node -e x\\` is denied"}\nEOF' allow
guard reviewer $'cat <<EOF | jq .\n{"at": "`date`"}\nEOF' allow
guard reviewer $'cat <<EOF | jq .\n{"a": "$HOME ${USER}", "b": ["\nnode -e x > y\n"]}\nEOF' allow
guard reviewer $'cat <<\'EOF\' | jq .\n{"a": "`node -e x`"}\nEOF' allow
guard reviewer $'cat <<\'EOF\'\na > b\nEOF' allow
guard reviewer $'echo $((1<<n))\nnode -e 1' deny
guard reviewer $'((y=1<<n))\nprettier --write .' deny
guard reviewer $'echo $(((1+2)<<n))\nnode -e 1' deny
guard reviewer $'a[1<<n]=1\nnode -e 1' deny
guard reviewer $'cat <<\'((a))\'\nx\n((a))\nprettier --write .' deny
guard reviewer $'x="$(cat <<\'EOF\'\nEOF)"\nnode -e 1\n: "$(:\nEOF\n)"' deny
guard reviewer $'x="$(cat <<\'EOF\'\n)"; node -e 1; : "$(:\nEOF\n)"' deny
guard reviewer $'x="$(cat <<\'EOF\'\nnode -e x\nEOF\n)"\neval "$x"' deny
guard reviewer $'RANDOM="$(cat <<\'EOF\'\npath[`node -e 1`]\nEOF\n)"' deny
guard reviewer $'cat <<A <<B | bash\nx\nA\nnode -e x\nB' deny
guard reviewer $'cat <<A <<B\nx\nA\ny\nB\nnode -e x' deny
guard reviewer $'cat <<\'A\' <<B\nx\nA\n`node -e x`\nB' deny
guard reviewer $'cat <<EOF | jq . |\nnode -e x\nEOF\nbash' deny
guard reviewer $'(\ncat <<EOF | jq -r .\nnode -e x\nEOF\n) | bash' deny
guard reviewer $'ssh h <<EOF | cat\nnode -e x\nEOF' deny
guard reviewer $'cat <<EOF | jq .\n$\\\n(node -e x)\nEOF' deny
guard reviewer $'cat <<EOF\n${(e):-\\$(node -e 1)}\nEOF' deny
guard reviewer $'cat <<EOF | jq .\n${(e):-\\`node -e 1\\`}\nEOF' deny
guard reviewer $'cat <<A <<B\nx\nA\n${(e):-\\$(node -e 1)}\nB' deny
guard reviewer $'cat <<EOF\n${x:=\\$(node -e 1)}\n${x@P}\nEOF' deny
guard reviewer $'cat <<EOF\n${path[path[\\$(node -e 1)]]}\nEOF' deny
guard reviewer $'cat <<EOF\n$path[path[\\$(node -e 1)]]\nEOF' deny
guard reviewer $'cat <<EOF\n$[path[\\$(node -e 1)]]\nEOF' deny
guard reviewer $'cat <<\'EOF\'\nhi\nEOF\necho x > README.md' deny
guard reviewer $'cat <<EOF\n$path:s/a/b c/[path[\\$(node -e 1)]]\nEOF' deny
guard reviewer $'cat <<EOF\n${path}:s/a/b c/[path[\\$(node -e 1)]]\nEOF' deny
guard reviewer $'echo "${#x}"\njq \'.a > 1\' f' allow
guard reviewer $'echo a#b "x"\njq \'.a > 1\' f' allow
guard reviewer $'echo a#b \'echo x > src/a\' | bash\ntrue' deny
guard reviewer $'echo a#b "x"\necho x > src/a' deny
guard reviewer $'echo a #b\'\necho x > src/a\necho a #b\'' deny
guard reviewer "git grep -n -e 'perl -i' -- plugins" allow
guard reviewer "rg -n 'tee README.md' plugins" allow
guard reviewer "rg -n 'x|tee README.md' plugins | head -20" allow
guard reviewer "./scripts/report.sh 'a > b'" allow
guard reviewer "rg 'a > b' scripts/x.sh src" allow
guard reviewer "rg 'x|tee y' src; tee README.md" deny
guard reviewer "rg 'x|tee y' src | tee README.md" deny
guard reviewer $'rg \'x|tee y\' src\ntee README.md' deny
guard reviewer "rg 'x|tee y' src(e:'tee README.md':)" deny
guard reviewer 'rg "x|tee $(tee README.md)" src' deny
guard reviewer "rg --pre rm 'x|tee y' src" deny
guard reviewer "rg '--pre' rm 'x|tee y' src" deny
guard reviewer "git grep -O'sed -i' x" deny
guard reviewer "git grep '-3Osed -i s/a/b/' foo" deny
guard reviewer "git grep '-(Osed -i s/a/b/' -e foo ')'" deny
guard reviewer "git grep '--op=sed -i s/a/b/' foo" deny
guard reviewer "git x 'a|tee README.md'" deny
guard reviewer $'v="${v#"\'"}"\necho x > src/a\nw="${w#"\'"}"' deny
guard reviewer $'v="${v%"\'"}" a#b "x"\necho x > src/a\nw="${w%"\'"}"' deny
guard reviewer $'echo ${#x}\n# don\'t\necho x > README.md\n# it\'s' deny
guard reviewer $'echo a#b $\'\\\'\' > src/a $\'\\\'\'\ntrue' deny
guard reviewer $'((x=1+##\'))\necho x > src/a\n((y=1+##\'))' deny
guard reviewer $'echo "${#x}"\necho x > src/a' deny
guard reviewer 'echo "${#x} "a > src/a' deny
guard reviewer $'echo "${#x}" "$(echo x > src/a)"\ntrue' deny
guard reviewer $'echo "${#x}"\nawk \'{print > "src/a"}\' f' deny
guard reviewer $'echo ${#x} \'echo x > src/a\' | bash\ntrue' deny
guard reviewer "./x.sh -c 'echo x > src/a'" deny
guard reviewer "./x.sh '+x' -c 'echo x > src/a'" deny
guard reviewer './x.sh "$(echo x > src/a)"' deny
guard reviewer "./x.sh 'echo x > src/a' | bash" deny
guard reviewer "bash ./x.sh 'a > b'" deny
guard reviewer $'echo "a \\"((\\""; cat <<EOF ; echo "\\"))\\""\nit\'s\nEOF\nprettier --write .\necho \'x\'' deny
guard reviewer $'echo $( ((cat <<A))\n<<Z\nA\n)\nprettier --write .' deny
guard reviewer $'cat <<\'A((x))\'\nA((x))\nA\nnode -e x\nA0' deny
guard reviewer $'echo $((1<<n)) \\\'; node -e 1\necho \\\'' deny
guard reviewer $'echo $((1<<n)) \\\'; prettier --write .\necho \\\'' deny
guard reviewer $'nice bash run.sh; cat <<\'EOF\'\nit\'s\nEOF\nnode -e 1\necho \'x\'; cat <<Z' deny
guard reviewer $'echo $((1<<n))\nbash -c "prettier --write ."' deny
guard reviewer $'echo $((1<<n))\nprettier \'a;b\' --write .' deny
guard reviewer $'prettier \'a;b\' --write .; echo $((1<<n))\nbash -c x' deny
guard reviewer $'echo $((1<<n))\nfind . -exec node -e 1 \\;' deny
guard reviewer $'echo $((1<<n))\nrg foo' allow
guard reviewer $'x="$(cat <<\'A\' <<\'B\'\na\nA\nnode -e x\nB\n)"' deny
guard reviewer $'x="$(cat <<EOF\nnode -e x\nEOF\n)"' deny
guard reviewer $'x="$(cat <<\'EOF\' | jq .\nnode -e x\nEOF\n)"' deny
guard reviewer $'cat <<EOF | jq .\nnode -e x\n\tEOF\nEOF' allow
guard reviewer $'cat <<-EOF | jq .\nnode -e x\n\tEOF' allow
guard reviewer $'echo $((1<<n))\nprettier \\\n--write .' deny
guard reviewer $'x="$(cat <<\'EOF\'\nEOFx\nnode -e 1\nEOF\n)"' deny
guard reviewer $'cat <<\'EOF\' | grep \'a|prettier --write\'\nx\nEOF' allow
guard reviewer $'cat <<EOF | grep \'(eslint . --fix)\'\nx\nEOF' allow
guard reviewer $'cat <<\'EOF\' | grep \'a|prettier --write\'\nx' deny
digits=$(printf '%0100d' 0)
pad=""
for _ in $(seq 400); do pad+=$'\n'"echo $digits"; done
for c in 'gh pr merge 1' 'node -e 1' 'python3 -c 1' 'git push origin' 'prettier --write .' 'curl -o x u'; do
  guard reviewer "$c$pad" deny
done
guard reviewer "python3 -c 1; echo $(printf 'a %.0s' $(seq 50000))" deny
SECONDS=0
guard reviewer "echo \$((1<<n))$pad$pad" allow
[ "$SECONDS" -lt 5 ] || { echo "FAIL readonly-agent-guard: ${SECONDS}s on a long command, the hook times out at 5s"; fail=1; }
guard reviewer "echo \$((1<<n))$pad$pad$pad" deny
split=$'gh api x \\\n  -f a=b'
lines=$(printf 'echo aaaaaaaaaaaaaaaaaaa \\\n%.0s' $(seq 4000))
slashes=$(printf '%0100000d' 0 | tr 0 '\\')
calls=$(printf 'gh api x\n%.0s' $(seq 4000))
splits=$(printf 'gh api x \\\n%.0s' $(seq 4000))
for c in "$lines"$'\n\n' "echo $slashes"$'\n' "$calls"$'\n' "$splits"$'\n\n' "$hashes"$'\n'"$splits"$'\n'"$splits"$'\n\n'; do
  SECONDS=0
  guard reviewer "$c" allow
  guard reviewer "$c$split" deny
  [ "$SECONDS" -lt 5 ] || { echo "FAIL readonly-agent-guard: ${SECONDS}s for two runs on ${#c} bytes or more starting '${c:0:20}', each run times out at 5s"; fail=1; }
done
nowrite='(version 1)(allow default)(deny file-write*)(allow file-write* (subpath "/dev"))'
nofd='(version 1)(allow default)(deny file-read* (subpath "/dev/fd"))'
if command -v sandbox-exec >/dev/null && sandbox-exec -p "$nowrite" true 2>/dev/null; then
  big=$(printf "echo $digits\n%.0s" $(seq 700))
  for profile in nowrite nofd; do
    for sh in /bin/bash bash; do
      for c in 'git push origin' 'git stash' 'git config user.name x' 'gh pr merge 1' 'gh api repos/o/r/issues -f body=x' "gh api graphql -f query='mutation{x}'" 'node -e 1' 'curl -X POST http://x' 'echo x > src/a.ts'; do
        for body in "$c" "$c"$'\n'"$big"; do
          out=$(printf '%s' "$body" | jq -Rs '{agent_type: "reviewer", tool_input: {command: .}}' | sandbox-exec -p "${!profile}" "$sh" "$hooks/readonly-agent-guard.sh")
          [[ $out == *'"permissionDecision":"deny"'* ]] || { echo "FAIL readonly-agent-guard: $sh under $profile, '$c' (${#body} bytes) expected deny, got '$out'"; fail=1; }
        done
      done
    done
  done
else
  echo "skip readonly-agent-guard: no sandbox-exec, so no check with an unwritable temp dir or no /dev/fd"
fi
globs=$(mktemp -d)
touch "$globs/git config -l" "$globs/&1"
pushd "$globs" >/dev/null
guard reviewer 'git config -[l]' deny
guard reviewer 'echo x > ?1' deny
popd >/dev/null
rm -r "$globs"
says 'curl -O https://x.io/f' 'curl -o /tmp/f'
says 'curl -o "$d/f" https://x.io' 'no variable other than `$TMPDIR`'
says 'gh repo set-default o/r' '`-R owner/repo`'
says 'gh label create x' 'gh <group> list'
says 'git branch new' 'git log'
says "$hashes"$'\necho #a \\\necho a' 'Split the command'
says 'git tag v1' 'git tag -l'
says 'git diff --output=f' 'git diff --output'
says 'prettier --write .' 'prettier --check .'
guard general-purpose 'git commit -m x' allow
guard '' 'git push' allow

run secrets-guard.sh 'env' deny
run secrets-guard.sh 'printenv' deny
run secrets-guard.sh 'env FOO=1 node app.js' allow
run secrets-guard.sh 'echo $HOME' allow
run secrets-guard.sh 'git add .env' deny
run secrets-guard.sh 'git add .ENV' deny
run secrets-guard.sh 'git add .env.EXAMPLE' allow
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
# A `diff` without the `diff.relative=false` override sees nothing, as under `diff.relative` from a subdirectory.
[[ $1 != diff ]] || exit 0
[[ "$1 $2" != '-c diff.relative=false' ]] || shift 2
case "$*" in
  'diff --cached '*) list=$FAKE_STAGED ;;
  'diff '*) list=$FAKE_CHANGED ;;
  'ls-files '*':(top,glob,icase)**/.env*'*) list= ;;
  # A listing that is not limited to `.env` paths.
  'ls-files '*) list=.env ;;
  *) list= ;;
esac
[[ $* != *' --diff-filter=d'* ]] || list=$(printf '%s\n' "$list" | LC_ALL=C grep -v '^D/')
[[ " $* " == *' -z '* ]] || { printf '%s\n' "$list" | LC_ALL=C sed '/[^ -~]/s/.*/"&"/'; exit; }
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
commit_case '.ENV/key' '.ENV/key'
commit_case 'config/.env/prod' 'config/.env/prod'
commit_case '.env.example/' ''
commit_case '.ENV' '.ENV'
commit_case 'app/.Env.Local' 'app/.Env.Local'
commit_case '.env.EXAMPLE' ''
commit_case '.env/.env.example' '.env/.env.example'
commit_case '.env.local/.env.example' '.env.local/.env.example'
commit_case '.env.local/key' '.env.local/key'
commit_case '' '.env' 'git commit -am x' '.env'
commit_case '' '.env' 'git commit --all -m x' '.env'
commit_case '' '.env' 'git commit -qam x' '.env'
commit_case '' '' 'git commit --amend --no-edit' '.env'
commit_case '' '.env' 'git add -u && git commit -m x' '.env'
commit_case '' '.env' 'git commit -m "a; b" -a' '.env'
commit_case '' '.env' "git commit -m 'a & b | \"c' -a" '.env'
commit_case '' '.env' $'git commit -m "a\n\nb" --all' '.env'
commit_case '' '.env' $'git commit -m x\nls -a' '.env'
commit_case '' '.env' 'git commit -m $(date +%F)#1 -a' '.env'
commit_case '' '.env' "git commit -m \$'don\\'t break #12' -a" '.env'
commit_case '' '.env' 'git commit -m ""#1 -a' '.env'
commit_case '' '.env' 'git commit -m "$(printf "fix #%s" 12)" -a' '.env'
commit_case '' '.env' 'out="$(git commit -am x)"' '.env'
commit_case '' '.env' 'echo "$(git commit -a -m x)"' '.env'
commit_case '' '.env' 'echo "$(cd x && git commit -am y)"' '.env'
commit_case '' '' 'git commit -m "say \"x\""' '.env'
commit_case '' '.env' 'git commit "-a" -m x' '.env'
commit_case '' '.env' "git commit '-a' -m x" '.env'
commit_case '' '.env' 'git commit -m "docs: explain the -a flag"' '.env'
commit_case '' '' "git commit -m 'see ls -la'" '.env'
commit_case '' '.env' 'git commit -m "docs: explain git add -A"' '.env'
commit_case '' '.env' 'git commit -m x && ls -a' '.env'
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
commit_case 'é/.env' 'é/.env'
commit_case '' 'é/.env' 'git commit -am x' 'é/.env'
rm -r "$stub"

repo=$(mktemp -d)
git init -q "$repo"
mkdir "$repo/é" "$repo/src"
: >"$repo/a.ts"
: >"$repo/é/.env"
export GIT_CONFIG_GLOBAL=/dev/null XDG_CONFIG_HOME="$repo/.none"
pushd "$repo/src" >/dev/null
run secrets-guard.sh 'git add -A && git commit -m x' deny
# The caller's pathspec variables must not change the answer. The commit message names the setting in a FAIL line.
for var in LITERAL GLOB NOGLOB ICASE; do
  for val in 1 bogus; do
    export "GIT_${var}_PATHSPECS=$val"
    run secrets-guard.sh "git add -A && git commit -m $var=$val" deny
    unset "GIT_${var}_PATHSPECS"
  done
done
cd ..
run secrets-guard.sh 'git add a.ts && git commit -m x' deny
run secrets-guard.sh 'if true; then git add -A; git commit -m x; fi' deny
run secrets-guard.sh 'for f in a; do git add $f; git commit -m x; done' deny
run secrets-guard.sh '{ git add -A; git commit -m x; }' deny
run secrets-guard.sh $'git add \\\n  a.ts && git commit -m x' deny
run secrets-guard.sh 'git commit -am x' allow
run secrets-guard.sh 'git commit -m "docs: explain git add -A"' deny
run secrets-guard.sh 'git add -A' allow
run secrets-guard.sh 'git "add" -A && git commit -m x' deny
printf '.env\n' >.gitignore
many=$(printf 'git add a.ts "my dir/b.ts"\n%.0s' {1..100})
SECONDS=0
run secrets-guard.sh "$many"$'\n''git commit -m x' allow
run secrets-guard.sh "git add a.ts && git commit -m '$early'" allow
run secrets-guard.sh "git commit -m '$early'" allow
[ "$SECONDS" -lt 3 ] || { echo "FAIL secrets-guard.sh: ${SECONDS}s on 100 git add lines and two long messages"; fail=1; }
run secrets-guard.sh $'git add a.ts\nrm -f b.ts\ngit commit -m x' allow
run secrets-guard.sh 'git add . &>log -f && git commit -m x' deny
run secrets-guard.sh 'git add . >|log -f && git commit -m x' deny
run secrets-guard.sh 'git add -A && git commit -m x' allow
run secrets-guard.sh 'git add a.ts && rm -f b.ts && git commit -m x' allow
run secrets-guard.sh 'git add -f . && git commit -m x' deny
run secrets-guard.sh 'git add --force "my dir" && git commit -m x' deny
run secrets-guard.sh 'git add -Af && git commit -m x' deny
run secrets-guard.sh $'git add a.ts \\\n  -f && git commit -m x' deny
run secrets-guard.sh $'echo "$(git add . \\\n  -f)" && git commit -m x' deny
run secrets-guard.sh 'git add "-f" . && git commit -m x' deny
run secrets-guard.sh 'git add --f . && git commit -m x' deny
run secrets-guard.sh 'git add . 2>&1 -f && git commit -m x' deny
rm "$repo/é/.env"
run secrets-guard.sh 'git add -f . && git commit -m x' allow
: >"$repo/.env"
run secrets-guard.sh 'git add -f . && git commit -m x' deny
rm "$repo/.env"
mkdir "$repo/.env"
: >"$repo/.env/key"
run secrets-guard.sh 'git add -f . && git commit -m x' deny
cd .env
run secrets-guard.sh 'git add -f key && git commit -m x' deny
cd ..
rm -r .env
: >.ENV
run secrets-guard.sh 'git add -f . && git commit -m x' deny
rm .ENV
mkdir .ENV
: >.ENV/key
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
wt_case orca Bash 'wt switch --create feat' allow
wt_case orca Bash 'wt remove' allow
wt_case orca Bash 'wt -C ../x remove' allow
wt_case orca Bash 'git worktree remove ../x' deny
wt_case orca Bash 'wt list' allow
wt_case orca Bash 'orca worktree create --name feat' allow
wt_case orca EnterWorktree '' deny

# Orca without wt: neither text may name it.
for hook in worktree-guard.sh session-digest.sh; do
  out=$(printf '{"tool_name":"EnterWorktree"}' |
    env -u ORCA_CLI_COMMAND ORCA_TERMINAL_HANDLE=t PATH="$tools" CLAUDE_PLUGIN_ROOT="$hooks/.." "$hooks/$hook")
  case "$out" in
    *'wt switch'* | *'wt -C'*) echo "FAIL $hook: names wt when it is not installed"; fail=1 ;;
    *'orca worktree create'*) ;;
    *) echo "FAIL $hook: no orca create command without wt"; fail=1 ;;
  esac
done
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
