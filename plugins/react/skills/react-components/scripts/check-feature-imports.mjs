#!/usr/bin/env node
import { readdirSync, readFileSync, statSync } from 'node:fs';
import { dirname, join, relative, resolve, sep } from 'node:path';

const SOURCE_FILE = /\.(?:[cm]?[jt]sx?)$/;
const SPECIFIER = /(?:\bfrom\s*|\bimport\s*\(\s*|\brequire\s*\(\s*|\bimport\s+)(['"])([^'"\n]+)\1/g;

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

function listSourceFiles(directory) {
  return readdirSync(directory).flatMap(entry => {
    const path = join(directory, entry);

    if (statSync(path).isDirectory()) {
      return entry === 'node_modules' ? [] : listSourceFiles(path);
    }

    return SOURCE_FILE.test(entry) ? [path] : [];
  });
}

function featureOfSpecifier(specifier, file, featuresRoot, aliases) {
  const alias = aliases.find(prefix => specifier.startsWith(`${prefix}/`));

  if (alias !== undefined) {
    return specifier.slice(alias.length + 1).split('/')[0];
  }

  if (!specifier.startsWith('.')) {
    return null;
  }

  const target = relative(featuresRoot, resolve(dirname(file), specifier));

  if (target.startsWith('..') || target === '') {
    return null;
  }

  return target.split(sep)[0];
}

function findViolations(file, featuresRoot, aliases) {
  const owner = relative(featuresRoot, file).split(sep)[0];
  const source = readFileSync(file, 'utf8');

  return Array.from(source.matchAll(SPECIFIER)).flatMap(match => {
    const imported = featureOfSpecifier(match[2], file, featuresRoot, aliases);

    if (imported === null || imported === owner) {
      return [];
    }

    const line = source.slice(0, match.index).split('\n').length;

    return [`${relative(process.cwd(), file)}:${line} imports feature "${imported}" (${match[2]})`];
  });
}

const featuresRoot = resolve(readOption('--features', 'src/features'));
const aliases = readOptions('--alias', ['@/features']);

if (!statSync(featuresRoot, { throwIfNoEntry: false })?.isDirectory()) {
  process.stderr.write(`check-feature-imports: no features folder at ${featuresRoot}\n`);
  process.exit(2);
}

const features = readdirSync(featuresRoot).filter(entry => statSync(join(featuresRoot, entry)).isDirectory());
const violations = features
  .flatMap(feature => listSourceFiles(join(featuresRoot, feature)))
  .flatMap(file => findViolations(file, featuresRoot, aliases));

if (violations.length > 0) {
  process.stderr.write(`${violations.join('\n')}\n`);
  process.stderr.write(
    `check-feature-imports: ${violations.length} cross-feature import(s). Compose features in the route, or promote what both need.\n`,
  );
  process.exit(1);
}

process.stdout.write(`check-feature-imports: ${features.length} feature(s), no cross-feature imports\n`);
