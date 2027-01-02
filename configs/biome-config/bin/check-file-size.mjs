#!/usr/bin/env node
import { execFileSync } from 'node:child_process';
import { existsSync, readFileSync } from 'node:fs';

const DEFAULT_EXEMPT =
  '(\\.gen\\.ts|\\.generated\\.ts|\\.d\\.ts|payload-types\\.ts)$|/migrations/|\\(payload\\)|/components/ui/';

function readOption(name, fallback) {
  const index = process.argv.indexOf(name);

  if (index === -1) {
    return fallback;
  }

  return process.argv[index + 1] ?? fallback;
}

function readOptions(name, fallback) {
  const values = process.argv.flatMap((argument, index) =>
    argument === name && process.argv[index + 1] !== undefined ? [process.argv[index + 1]] : [],
  );

  return values.length > 0 ? values : fallback;
}

function countLines(file) {
  const content = readFileSync(file, 'utf8');
  const lines = content.split('\n').length;

  return content.endsWith('\n') ? lines - 1 : lines;
}

const componentLimit = Number(readOption('--component-limit', '150'));
const moduleLimit = Number(readOption('--module-limit', '250'));
const baselinePath = readOption('--baseline', 'scripts/file-size-baseline.txt');
const exempt = new RegExp(readOption('--exempt', DEFAULT_EXEMPT));
const roots = readOptions('--root', ['src']);

function limitFor(file) {
  return file.endsWith('.tsx') ? componentLimit : moduleLimit;
}

const pathspecs = roots.flatMap(root => [`:(glob)${root}/**/*.ts`, `:(glob)${root}/**/*.tsx`]);
// The caller's pathspec variables can change what these pathspecs match, or make git refuse them.
const gitEnv = {
  ...process.env,
  GIT_GLOB_PATHSPECS: '0',
  GIT_ICASE_PATHSPECS: '0',
  GIT_LITERAL_PATHSPECS: '0',
  GIT_NOGLOB_PATHSPECS: '0',
};
const files = execFileSync('git', ['ls-files', '--cached', '--others', '--exclude-standard', '--', ...pathspecs], {
  encoding: 'utf8',
  env: gitEnv,
})
  .split('\n')
  .filter(file => file !== '' && !exempt.test(file) && existsSync(file));

const baseline = existsSync(baselinePath)
  ? readFileSync(baselinePath, 'utf8')
      .split('\n')
      .map(line => line.trim())
      .filter(line => line !== '' && !line.startsWith('#'))
  : [];

const over = files
  .filter(file => countLines(file) > limitFor(file) && !baseline.includes(file))
  .map(file => `${file} has ${countLines(file)} lines (limit ${limitFor(file)}). Split it by concern.`);

const stale = baseline
  .filter(file => !existsSync(file) || countLines(file) <= limitFor(file))
  .map(file => `${file} is in ${baselinePath} but is gone or within the limit. Remove the line.`);

const problems = [...over, ...stale];

problems.forEach(problem => {
  console.error(problem);
});

process.exit(problems.length > 0 ? 1 : 0);
