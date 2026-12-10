import { readdirSync, readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';

const check = process.argv.includes('--check');
const root = 'plugins';
let drift = false;

for (const dir of readdirSync(root, { withFileTypes: true })) {
  if (!dir.isDirectory()) {
    continue;
  }

  const pkgPath = join(root, dir.name, 'package.json');
  const manifestPath = join(root, dir.name, '.claude-plugin', 'plugin.json');
  const { version } = JSON.parse(readFileSync(pkgPath, 'utf8'));
  const source = readFileSync(manifestPath, 'utf8');
  const current = JSON.parse(source).version;

  if (current === version) {
    continue;
  }

  drift = true;
  process.stdout.write(`${manifestPath}: ${current} -> ${version}\n`);
  if (check) {
    continue;
  }

  writeFileSync(manifestPath, source.replace(/("version":\s*)"[^"]*"/, `$1"${version}"`));
}

if (check && drift) {
  process.exit(1);
}
