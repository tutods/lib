#!/usr/bin/env bash
# Installs the packed packages in an empty project, as a consumer would, then imports each from Node and typechecks one file against the shipped types. Run after `pnpm build`.
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

for pkg in components hooks utils; do
  (cd "$root/packages/$pkg" && pnpm pack --pack-destination "$work" >/dev/null)
done

cd "$work"
printf '{"name":"consumer","private":true,"type":"module"}\n' >package.json
npm install --silent --no-audit --no-fund ./*.tgz react react-dom @types/react

cat >use.tsx <<'EOF'
import { Show } from '@tutods/components';
import { useMediaQuery } from '@tutods/hooks';
import { slugify } from '@tutods/utils';

export function Consumer() {
  const wide = useMediaQuery('(min-width: 60rem)');
  return <Show when={wide}>{slugify('Hello world')}</Show>;
}
EOF
printf '{"compilerOptions":{"strict":true,"noEmit":true,"jsx":"react-jsx","module":"esnext","moduleResolution":"bundler","skipLibCheck":true},"files":["use.tsx"]}\n' >tsconfig.json

"$root/node_modules/.bin/tsc" -p .
node --input-type=module -e "
for (const name of ['components', 'hooks', 'utils']) {
  const mod = await import('@tutods/' + name);
  if (Object.keys(mod).length === 0) throw new Error(name + ' exports nothing');
}
"
echo "consumer check passed"
