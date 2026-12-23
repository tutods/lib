import { execFileSync } from 'node:child_process';

const base = process.argv[2] ?? 'HEAD~1';
const head = process.argv[3] ?? 'HEAD';
const git = (...args) => execFileSync('git', args, { encoding: 'utf8' });

const read = (ref, path) => {
  try {
    return JSON.parse(git('show', `${ref}:${path}`));
  } catch {
    return null;
  }
};

const bumpOf = (from, to) => {
  if (!from) {
    return 'first release';
  }
  const [a, b] = [from, to].map(v => v.split('.').map(Number));
  if (b[0] !== a[0]) {
    return 'major';
  }
  return b[1] === a[1] ? 'patch' : 'minor';
};

const shipsTo = (dir, pkg) => {
  if (dir.startsWith('plugins/')) {
    return 'Claude Code marketplace';
  }
  return pkg.private ? 'GitHub only' : 'npm';
};

const section = (dir, version) => {
  let log;
  try {
    log = git('show', `${head}:${dir}/CHANGELOG.md`);
  } catch {
    return '';
  }
  const start = log.indexOf(`## ${version} `);
  if (start === -1) {
    return '';
  }
  const end = log.indexOf('\n## ', start + 1);
  return log
    .slice(start, end === -1 ? undefined : end)
    .split('\n')
    .slice(1)
    .join('\n')
    .trim();
};

const rows = git('diff', '--name-only', base, head, '--', ':(glob)*/*/package.json')
  .split('\n')
  .filter(Boolean)
  .map(path => {
    const dir = path.replace(/\/package\.json$/, '');
    const before = read(base, path);
    const after = read(head, path);
    if (!after || before?.version === after.version) {
      return null;
    }
    const notes = section(dir, after.version);
    return {
      name: after.name,
      from: before?.version ?? 'new',
      to: after.version,
      bump: bumpOf(before?.version, after.version),
      breaking: /^### .*Breaking Changes/m.test(notes),
      ships: shipsTo(dir, after),
      notes,
    };
  })
  .filter(Boolean)
  .sort((x, y) => Number(y.breaking) - Number(x.breaking) || x.name.localeCompare(y.name));

const breaking = rows.filter(r => r.breaking);
const toNpm = rows.filter(r => r.ships === 'npm').length;
const out = [`## 🚀 Release: ${rows.length} ${rows.length === 1 ? 'project' : 'projects'}`, ''];

if (breaking.length > 0) {
  out.push('> [!WARNING]');
  for (const r of breaking) {
    const note =
      r.from.startsWith('0.') && r.bump !== 'major'
        ? `, released as a ${r.bump} because Nx lowers bumps on \`0.x\``
        : '';
    out.push(`> **${r.name}** has a breaking change${note}. Its changelog says what consumers must do first.`);
  }
  out.push('');
}

out.push('| Project | Version | Bump | Ships to |', '| --- | --- | --- | --- |');
for (const r of rows) {
  out.push(
    `| \`${r.name}\` | \`${r.from}\` → \`${r.to}\` | ${r.bump}${r.breaking ? ' ⚠️ breaking' : ''} | ${r.ships} |`,
  );
}
out.push('');

const details = rows.flatMap(r => [
  `<details><summary><code>${r.name}</code> ${r.to}</summary>`,
  '',
  r.notes || '_No changelog section found._',
  '',
  '</details>',
  '',
]);

let publishes = '- Publishes nothing to npm; it tags every project above.';
if (toNpm > 0) {
  publishes = `- Publishes ${toNpm} ${toNpm === 1 ? 'package' : 'packages'} to npm and tags every project above.`;
}

const merging = ['### Merging this PR', '', publishes];
if (toNpm < rows.length) {
  merging.push('- Marketplace and GitHub-only projects reach consumers as soon as this lands on `main`.');
}

let body = [...out, ...details, ...merging].join('\n');
if (body.length > 60000) {
  body = [...out, "The changelogs are in each project's `CHANGELOG.md`.", '', ...merging].join('\n');
}

process.stdout.write(`${body}\n`);
