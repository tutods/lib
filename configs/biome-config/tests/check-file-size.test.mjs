import assert from 'node:assert/strict';
import { execFileSync, spawnSync } from 'node:child_process';
import { mkdirSync, mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { after, before, describe, it } from 'node:test';
import { fileURLToPath } from 'node:url';

const script = fileURLToPath(new URL('../bin/check-file-size.mjs', import.meta.url));
// The caller's GIT_* variables would leak into the scratch repo and into the run with none set.
const cleanEnv = Object.fromEntries(Object.entries(process.env).filter(([name]) => !name.startsWith('GIT_')));

describe('# check-file-size', () => {
  let repo;

  before(() => {
    repo = mkdtempSync(join(tmpdir(), 'check-file-size-'));
    execFileSync('git', ['init', '--quiet'], { cwd: repo, env: cleanEnv });
    mkdirSync(join(repo, 'src'));
    writeFileSync(join(repo, 'src/long.ts'), 'const a = 1;\n'.repeat(300));
    // Only a case-insensitive pathspec picks this one up.
    writeFileSync(join(repo, 'src/upper.TS'), 'const a = 1;\n'.repeat(300));
  });

  after(() => {
    rmSync(repo, { recursive: true, force: true });
  });

  describe('## when the caller set pathspec variables', () => {
    // GLOB and NOGLOB get a non-boolean: '1' alone changes nothing here, while git refuses a value it cannot parse.
    const cases = [
      {},
      { GIT_LITERAL_PATHSPECS: '1' },
      { GIT_ICASE_PATHSPECS: '1' },
      { GIT_GLOB_PATHSPECS: 'bogus' },
      { GIT_NOGLOB_PATHSPECS: 'bogus' },
    ];

    for (const vars of cases) {
      const title = Object.entries(vars).join().replace(',', '=') || 'none of them';

      it(`should report the long file with ${title}`, () => {
        const env = { ...cleanEnv, ...vars };
        const { status, stderr } = spawnSync(process.execPath, [script], { cwd: repo, env, encoding: 'utf8' });

        assert.equal(stderr, 'src/long.ts has 300 lines (limit 250). Split it by concern.\n');
        assert.equal(status, 1);
      });
    }
  });
});
