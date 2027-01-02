import { mkdirSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';

const out = join('docs', 'diagrams');
const sans = 'ui-sans-serif, system-ui, -apple-system, "Segoe UI", sans-serif';
const mono = 'ui-monospace, SFMono-Regular, Menlo, monospace';

const style = `
    .paper { fill: #f5f5f5; }
    .box { fill: #ffffff; stroke: #2d3142; stroke-width: 1; }
    .store { fill: #ececec; stroke: #4f5d75; stroke-width: 1; }
    .focal { fill: #f6e7e2; stroke: #bf4520; stroke-width: 1.2; }
    .ghost { fill: #f0f0f0; stroke: #8a8f9c; stroke-width: 1; stroke-dasharray: 4 3; }
    .group { fill: none; stroke: #bfc0c0; stroke-width: 1; stroke-dasharray: 4 3; }
    .line { fill: none; stroke: #4f5d75; stroke-width: 1; }
    .dashed { stroke-dasharray: 5 4; }
    .link { stroke: #2e5aa8; }
    .head { fill: #4f5d75; }
    .head-link { fill: #2e5aa8; }
    .name { fill: #2d3142; font: 600 14px ${sans}; }
    .sub { fill: #4f5d75; font: 400 11px ${sans}; }
    .eyebrow { fill: #5a6580; font: 500 10px ${mono}; letter-spacing: 0.14em; }
    .label { fill: #5a6580; font: 400 10px ${mono}; letter-spacing: 0.06em; }
    .accent { fill: #bf4520; }
    .label-link { fill: #2e5aa8; }
    @media (prefers-color-scheme: dark) {
      .paper { fill: #2d3142; }
      .box { fill: #393e53; stroke: #f5f5f5; }
      .store { fill: #343a4e; stroke: #bfc0c0; }
      .focal { fill: #4a3f47; stroke: #f08a59; }
      .ghost { fill: #313649; stroke: #949eb2; }
      .group { stroke: #5f667c; }
      .line { stroke: #bfc0c0; }
      .link { stroke: #739fdf; }
      .head { fill: #bfc0c0; }
      .head-link { fill: #739fdf; }
      .name { fill: #f5f5f5; }
      .sub { fill: #bfc0c0; }
      .eyebrow, .label { fill: #949eb2; }
      .accent { fill: #f08a59; }
      .label-link { fill: #739fdf; }
    }`;

const esc = text => text.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;');

/** Lays nodes out left to right on one row. */
function row(y, items, { x0 = 24, w = 204, gap = 32, h = 64 } = {}) {
  const nodes = {};
  items.forEach(([id, name, sub, kind], index) => {
    nodes[id] = { x: x0 + index * (w + gap), y, w, h, name, sub, kind };
  });
  return nodes;
}

function anchor(node, side, offset = 0) {
  const cx = node.x + node.w / 2;
  const cy = node.y + node.h / 2;
  if (side === 'l') {
    return [node.x, cy + offset];
  }
  if (side === 'r') {
    return [node.x + node.w, cy + offset];
  }
  if (side === 't') {
    return [cx + offset, node.y];
  }
  return [cx + offset, node.y + node.h];
}

/** Orthogonal route: straight when aligned, one bend across axes, two bends otherwise. */
function route(edge, nodes) {
  if (edge.pts) {
    return edge.pts;
  }
  const fs = edge.fs ?? 'r';
  const ts = edge.ts ?? 'l';
  const [sx, sy] = anchor(nodes[edge.from], fs, edge.fo);
  const [ex, ey] = anchor(nodes[edge.to], ts, edge.tO);
  const fromHorizontal = fs === 'l' || fs === 'r';
  const toHorizontal = ts === 'l' || ts === 'r';
  if (fromHorizontal && toHorizontal) {
    if (sy === ey) {
      return [
        [sx, sy],
        [ex, ey],
      ];
    }
    const mid = edge.mid ?? (sx + ex) / 2;
    return [
      [sx, sy],
      [mid, sy],
      [mid, ey],
      [ex, ey],
    ];
  }
  if (!(fromHorizontal || toHorizontal)) {
    if (sx === ex) {
      return [
        [sx, sy],
        [ex, ey],
      ];
    }
    const mid = edge.mid ?? (sy + ey) / 2;
    return [
      [sx, sy],
      [sx, mid],
      [ex, mid],
      [ex, ey],
    ];
  }
  if (fromHorizontal) {
    return [
      [sx, sy],
      [ex, sy],
      [ex, ey],
    ];
  }
  return [
    [sx, sy],
    [sx, ey],
    [ex, ey],
  ];
}

const length = ([ax, ay], [bx, by]) => Math.abs(ax - bx) + Math.abs(ay - by);

function toward([px, py], [qx, qy], distance) {
  const total = length([px, py], [qx, qy]);
  return [px + ((qx - px) * distance) / total, py + ((qy - py) * distance) / total];
}

function pathData(points) {
  let d = `M${points[0].join(' ')}`;
  for (let index = 1; index < points.length - 1; index++) {
    const corner = points[index];
    const radius = Math.min(8, length(points[index - 1], corner) / 2, length(corner, points[index + 1]) / 2);
    const before = toward(corner, points[index - 1], radius);
    const after = toward(corner, points[index + 1], radius);
    d += ` L${before.join(' ')} Q${corner.join(' ')} ${after.join(' ')}`;
  }
  return `${d} L${points.at(-1).join(' ')}`;
}

/** Returns the label centre and whether it sits on the line, which then needs a mask. */
function labelSpot(edge, points, width) {
  if (edge.lx !== undefined) {
    return [edge.lx, edge.ly, false];
  }
  let best = 0;
  for (let index = 1; index < points.length - 1; index++) {
    if (length(points[index], points[index + 1]) > length(points[best], points[best + 1])) {
      best = index;
    }
  }
  const [ax, ay] = points[best];
  const [bx, by] = points[best + 1];
  const tooShort = ay === by && Math.abs(ax - bx) < width + 24;
  if (tooShort) {
    return [(ax + bx) / 2, ay - 12, false];
  }
  return [(ax + bx) / 2, (ay + by) / 2, true];
}

function renderEdge(edge, nodes) {
  const points = route(edge, nodes);
  const classes = ['line', edge.dashed && 'dashed', edge.link && 'link'].filter(Boolean).join(' ');
  const marker = edge.link ? 'arrow-link' : 'arrow';
  let svg = `  <path class="${classes}" d="${pathData(points)}" marker-end="url(#${marker})"/>\n`;
  if (edge.label) {
    const width = Math.ceil((edge.label.length * 6.6 + 14) / 4) * 4;
    const [x, y, masked] = labelSpot(edge, points, width);
    const labelClass = edge.link ? 'label label-link' : 'label';
    if (masked) {
      svg += `  <rect class="paper" x="${x - width / 2}" y="${y - 8}" width="${width}" height="16"/>\n`;
    }
    svg += `  <text class="${labelClass}" x="${x}" y="${y + 3.5}" text-anchor="middle">${esc(edge.label)}</text>\n`;
  }
  return svg;
}

function renderNode(node) {
  const cx = node.x + node.w / 2;
  const cy = node.y + node.h / 2;
  const rx = node.kind === 'pill' || node.kind === 'pill-focal' ? node.h / 2 : 6;
  const kind = { pill: 'store', 'pill-focal': 'focal' }[node.kind] ?? node.kind ?? 'box';
  let svg = `  <rect class="${kind}" x="${node.x}" y="${node.y}" width="${node.w}" height="${node.h}" rx="${rx}"/>\n`;
  const nameY = node.sub ? cy - 4 : cy + 5;
  svg += `  <text class="name" x="${cx}" y="${nameY}" text-anchor="middle">${esc(node.name)}</text>\n`;
  if (node.sub) {
    svg += `  <text class="sub" x="${cx}" y="${cy + 16}" text-anchor="middle">${esc(node.sub)}</text>\n`;
  }
  return svg;
}

function renderGroup(group) {
  const width = Math.ceil((group.label.length * 7.6 + 16) / 4) * 4;
  return (
    `  <rect class="group" x="${group.x}" y="${group.y}" width="${group.w}" height="${group.h}" rx="8"/>\n` +
    `  <rect class="paper" x="${group.x + 16}" y="${group.y - 8}" width="${width}" height="16"/>\n` +
    `  <text class="eyebrow" x="${group.x + 24}" y="${group.y + 4}">${esc(group.label)}</text>\n`
  );
}

function render(name, diagram) {
  const { w = 960, h, title, desc, nodes, edges = [], groups = [], notes = [] } = diagram;
  const marker = (id, cls) =>
    `    <marker id="${id}" markerWidth="8" markerHeight="6" refX="7" refY="3" orient="auto"><polygon class="${cls}" points="0 0, 8 3, 0 6"/></marker>\n`;
  return (
    `<svg width="${w}" height="${h}" viewBox="0 0 ${w} ${h}" xmlns="http://www.w3.org/2000/svg" role="img" aria-labelledby="${name}-title ${name}-desc">\n` +
    `  <title id="${name}-title">${esc(title)}</title>\n` +
    `  <desc id="${name}-desc">${esc(desc)}</desc>\n` +
    `  <style>${style}\n  </style>\n` +
    `  <defs>\n${marker('arrow', 'head')}${marker('arrow-link', 'head-link')}  </defs>\n` +
    `  <rect class="paper" width="100%" height="100%" rx="8"/>\n` +
    groups.map(renderGroup).join('') +
    notes
      .map(
        note =>
          `  <text class="eyebrow${note.accent ? ' accent' : ''}" x="${note.x}" y="${note.y}">${esc(note.text)}</text>\n`,
      )
      .join('') +
    edges.map(edge => renderEdge(edge, nodes)).join('') +
    Object.values(nodes).map(renderNode).join('') +
    '</svg>\n'
  );
}

const chain = (ids, extra = {}) => ids.slice(1).map((to, index) => ({ from: ids[index], to, ...extra }));

const diagrams = {
  'repo-map': {
    h: 400,
    title: 'How tutods/lib reaches your projects',
    desc: 'Configs and packages are released to npm, plugins are listed in the tutods marketplace, and your projects consume both. The Renovate preset and the lefthook check are read straight from GitHub.',
    groups: [{ x: 24, y: 64, w: 280, h: 312, label: 'TUTODS/LIB' }],
    nodes: {
      configs: { x: 48, y: 96, w: 232, h: 64, name: 'configs/', sub: 'Biome, TS, Renovate, lefthook' },
      packages: { x: 48, y: 192, w: 232, h: 64, name: 'packages/', sub: 'React components' },
      plugins: { x: 48, y: 288, w: 232, h: 64, name: 'plugins/', sub: 'skills, agents, hooks' },
      npm: { x: 432, y: 144, w: 200, h: 64, name: 'npm', sub: '@tutods/* packages', kind: 'store' },
      market: { x: 432, y: 288, w: 200, h: 64, name: 'tutods marketplace', sub: 'read from GitHub', kind: 'store' },
      apps: { x: 736, y: 216, w: 200, h: 64, name: 'Your projects', sub: 'same setup everywhere', kind: 'focal' },
    },
    edges: [
      {
        pts: [
          [164, 96],
          [164, 32],
          [836, 32],
          [836, 216],
        ],
        dashed: true,
        link: true,
        label: 'RENOVATE, LEFTHOOK',
      },
      { from: 'configs', to: 'npm', tO: -12, mid: 332, label: 'NX RELEASE', lx: 384, ly: 150 },
      { from: 'packages', to: 'npm', tO: 12, mid: 332, label: 'NX RELEASE', lx: 384, ly: 202 },
      { from: 'plugins', to: 'market', label: 'LISTED IN' },
      { from: 'npm', to: 'apps', tO: -12, mid: 672, label: 'PNPM ADD', lx: 706, ly: 222 },
      { from: 'market', to: 'apps', tO: 12, mid: 672, label: 'INSTALL', lx: 706, ly: 274 },
    ],
  },

  'ship-flow': {
    h: 240,
    title: 'How a change ships',
    desc: 'A pull request merges to main, a release pull request opens with versions and changelogs, and merging it publishes to npm, pushes git tags and creates one GitHub release.',
    notes: [
      { x: 24, y: 68, text: 'AUTOMATIC' },
      { x: 600, y: 68, text: 'YOU DECIDE', accent: true },
    ],
    nodes: {
      ...row(
        88,
        [
          ['pr', 'Pull request', 'Conventional Commit title'],
          ['main', 'Merge to main', 'type picks the version'],
          ['rpr', 'Release PR opens', 'versions and changelogs'],
          ['merge', 'Merge release PR', 'after you review it', 'focal'],
        ],
        { w: 160 },
      ),
      npm: { x: 800, y: 40, w: 136, h: 64, name: 'npm publish', sub: 'with provenance', kind: 'store' },
      tags: { x: 800, y: 136, w: 136, h: 64, name: 'Git tags', sub: 'one GitHub release', kind: 'store' },
    },
    edges: [
      ...chain(['pr', 'main', 'rpr', 'merge']),
      { from: 'merge', to: 'npm', mid: 776 },
      { from: 'merge', to: 'tags', mid: 776 },
    ],
  },

  'contributing-flow': {
    h: 264,
    title: 'The path of a change',
    desc: 'Branch from main, change and build, commit through the lefthook checks, open a pull request, pass CI, merge to main, and the release pull request opens by itself.',
    nodes: {
      ...row(32, [
        ['branch', 'Branch from main', 'feature/, fix/, docs/'],
        ['change', 'Change and build', 'pnpm build, pnpm lint'],
        ['commit', 'Commit', 'Biome, commitlint, no .env'],
        ['pr', 'Pull request', 'Conventional Commit title'],
      ]),
      ...row(168, [
        ['ci', 'CI', 'build, Biome, title, plugin checks'],
        ['merge', 'Merge to main', 'with a merge commit'],
        ['release', 'Release PR', 'opens by itself', 'store'],
      ]),
    },
    edges: [
      ...chain(['branch', 'change', 'commit', 'pr']),
      { from: 'pr', to: 'ci', fs: 'b', ts: 't' },
      ...chain(['ci', 'merge', 'release']),
    ],
  },

  labels: {
    h: 328,
    title: 'Who applies which labels',
    desc: 'The Renovate preset, the pull request title check, the release PR workflow and the Biome schema sync label pull requests. The triage skills label issues.',
    notes: [
      { x: 24, y: 28, text: 'APPLIED BY' },
      { x: 640, y: 28, text: 'LANDS ON' },
    ],
    nodes: {
      renovate: { x: 24, y: 40, w: 280, h: 40, name: 'Renovate preset' },
      title: { x: 24, y: 96, w: 280, h: 40, name: 'PR title check' },
      release: { x: 24, y: 152, w: 280, h: 40, name: 'Release PR workflow' },
      sync: { x: 24, y: 208, w: 280, h: 40, name: 'Biome schema sync' },
      triage: { x: 24, y: 264, w: 280, h: 40, name: 'Triage skills' },
      pr: {
        x: 640,
        y: 40,
        w: 296,
        h: 208,
        name: 'Pull request',
        sub: 'type, dependency and release labels',
        kind: 'store',
      },
      issue: { x: 640, y: 264, w: 296, h: 40, name: 'Issue', kind: 'store' },
    },
    edges: [
      { from: 'renovate', to: 'pr', tO: -84 },
      { from: 'title', to: 'pr', tO: -28 },
      { from: 'release', to: 'pr', tO: 28 },
      { from: 'sync', to: 'pr', tO: 84 },
      { from: 'triage', to: 'issue' },
    ],
  },

  'release-flow': {
    h: 296,
    title: 'The release flow',
    desc: 'A push to main runs release-pr.yaml, which runs nx release, force-pushes release/next and opens the release pull request. Merging it runs release.yaml, which publishes to npm, pushes version tags and creates one GitHub release.',
    notes: [
      { x: 24, y: 28, text: 'RELEASE-PR.YAML' },
      { x: 24, y: 172, text: 'RELEASE.YAML' },
    ],
    nodes: {
      ...row(40, [
        ['push', 'Push to main', 'packages, configs or plugins'],
        ['nx', 'nx release', '--skip-publish'],
        ['next', 'release/next', 'version commit, force-pushed'],
        ['rpr', 'Release PR', 'opened or updated'],
      ]),
      ...row(184, [
        ['merge', 'Merge the release PR', 'after you review it', 'focal'],
        ['npm', 'npm publish', 'build, provenance, latest tag', 'store'],
        ['tags', 'Version tags', 'packages, configs, plugins', 'store'],
        ['gh', 'GitHub release', 'one per run', 'store'],
      ]),
    },
    edges: [
      ...chain(['push', 'nx', 'next', 'rpr']),
      { from: 'rpr', to: 'merge', fs: 'b', ts: 't', mid: 136 },
      ...chain(['merge', 'npm', 'tags', 'gh']),
    ],
  },

  'release-jobs': {
    h: 232,
    title: 'Jobs in release.yaml',
    desc: 'build-and-publish runs first, tag runs only when it succeeds, and github-releases runs only after tag. A failed publish leaves no tags and no release.',
    nodes: {
      ...row(32, [
        ['publish', 'build-and-publish', 'npm publish with provenance'],
        ['tag', 'tag', 'annotated version tags'],
        ['gh', 'github-releases', 'one GitHub release'],
      ]),
      none: { x: 24, y: 144, w: 204, h: 64, name: 'Nothing else runs', sub: 'no tags, no release', kind: 'ghost' },
    },
    edges: [
      { from: 'publish', to: 'tag', label: 'OK' },
      { from: 'tag', to: 'gh', label: 'OK' },
      { from: 'publish', to: 'none', fs: 'b', ts: 't', dashed: true, label: 'FAILS' },
    ],
  },

  'typescript-config-tree': {
    w: 560,
    h: 312,
    title: 'TypeScript config inheritance',
    desc: 'react.json and node.json extend base.json. tanstack-start.json extends react.json, and nestjs.json extends node.json.',
    nodes: {
      base: { x: 180, y: 24, w: 200, h: 56, name: 'base.json', sub: 'strict defaults', kind: 'focal' },
      react: { x: 40, y: 128, w: 200, h: 56, name: 'react.json', sub: 'apps and libraries' },
      node: { x: 320, y: 128, w: 200, h: 56, name: 'node.json', sub: 'apps and packages' },
      start: { x: 40, y: 232, w: 200, h: 56, name: 'tanstack-start.json', sub: 'TanStack Start apps' },
      nest: { x: 320, y: 232, w: 200, h: 56, name: 'nestjs.json', sub: 'NestJS backends' },
    },
    edges: [
      { from: 'base', to: 'react', fs: 'b', ts: 't', fo: -40 },
      { from: 'base', to: 'node', fs: 'b', ts: 't', fo: 40 },
      { from: 'react', to: 'start', fs: 'b', ts: 't' },
      { from: 'node', to: 'nest', fs: 'b', ts: 't' },
    ],
  },

  'plugin-map': {
    h: 344,
    title: 'How the plugins relate',
    desc: 'workflow depends on core and on the external mattpocock-skills marketplace. core depends on the external ponytail marketplace and on security-audit, the Cloudflare skill this marketplace lists at a pinned commit. The review loop in core runs the react UI walk and picks extra sub-reviews from the other installed plugins.',
    nodes: {
      workflow: { x: 24, y: 136, w: 216, h: 64, name: 'workflow', sub: 'build-issue, issue rules' },
      matt: { x: 372, y: 24, w: 216, h: 64, name: 'mattpocock-skills', sub: 'external marketplace', kind: 'ghost' },
      core: { x: 372, y: 136, w: 216, h: 64, name: 'core', sub: 'conventions, review loop, guards', kind: 'focal' },
      audit: { x: 264, y: 256, w: 200, h: 64, name: 'security-audit', sub: 'Cloudflare, pinned commit' },
      pony: { x: 496, y: 256, w: 200, h: 64, name: 'ponytail', sub: 'external marketplace', kind: 'ghost' },
      react: { x: 720, y: 72, w: 216, h: 64, name: 'react', sub: 'ui-walk' },
      stack: { x: 720, y: 200, w: 216, h: 72, name: 'Stack plugins', sub: 'payload, nestjs, tooling, content…' },
    },
    edges: [
      { from: 'workflow', to: 'core', label: 'DEPENDS ON' },
      { from: 'workflow', to: 'matt', fs: 't', ts: 'l', label: 'DEPENDS ON' },
      { from: 'core', to: 'audit', fs: 'b', ts: 't', fo: -64, tO: 52, label: 'DEPENDS ON' },
      { from: 'core', to: 'pony', fs: 'b', ts: 't', fo: 64, tO: -52, label: 'DEPENDS ON' },
      { from: 'core', to: 'react', dashed: true, fo: -12, mid: 652, label: 'UI WALK', lx: 688, ly: 90 },
      { from: 'core', to: 'stack', dashed: true, fo: 12, mid: 652, label: 'SUB-REVIEWS', lx: 676, ly: 250 },
    ],
  },

  'build-issue-flow': {
    h: 384,
    title: 'A build-issue run',
    desc: 'build-issue checks the spec, branches, plans, claims the issue and builds part by part. It then gates and commits, opens a draft pull request, runs the review loop and the final checks, and asks you for the merge. Once merged, it moves the issue and the pull request to Done, then asks you for the cleanup. A failed review loop, final check or declined merge stops the run.',
    notes: [
      { x: 12, y: 36, text: 'RUNS BY ITSELF' },
      { x: 652, y: 164, text: 'YOU DECIDE', accent: true },
    ],
    nodes: {
      ...row(
        48,
        [
          ['start', 'build-issue', 'issue or spec file', 'pill'],
          ['check', 'Spec checks', 'open, unblocked, free'],
          ['branch', 'Branch', 'from origin/base'],
          ['plan', 'Plan', 'one investigator'],
          ['claim', 'Claim issue', 'set board status'],
          ['build', 'Build', 'part by part'],
        ],
        { x0: 12, w: 136, gap: 24 },
      ),
      ...row(
        176,
        [
          ['gate', 'Gate and commit', 'one commit per part'],
          ['pr', 'Draft PR', 'plan as first comment'],
          ['loop', 'core:review-loop', 'rounds until ready'],
          ['ci', 'Final checks', 'CI green, criteria met'],
          ['merge', 'Approve merge', 'that merge only', 'focal'],
          ['clean', 'Approve cleanup', 'branch, worktrees', 'focal'],
        ],
        { x0: 12, w: 136, gap: 24 },
      ),
      done: { x: 812, y: 296, w: 136, h: 64, name: 'Move to Done', sub: 'issue and PR' },
      stop: { x: 440, y: 296, w: 240, h: 64, name: 'Run stops', sub: 'reports why and what it leaves', kind: 'ghost' },
    },
    edges: [
      ...chain(['start', 'check', 'branch', 'plan', 'claim', 'build']),
      { from: 'build', to: 'gate', fs: 'b', ts: 't', mid: 144 },
      ...chain(['gate', 'pr', 'loop', 'ci', 'merge']),
      { from: 'merge', to: 'done', fs: 'b', ts: 'l', fo: 24 },
      { from: 'done', to: 'clean', fs: 't', ts: 'b' },
      { from: 'loop', to: 'stop', fs: 'b', ts: 't', tO: -60, mid: 268, dashed: true },
      { from: 'ci', to: 'stop', fs: 'b', ts: 't', dashed: true },
      { from: 'merge', to: 'stop', fs: 'b', ts: 't', tO: 60, mid: 268, dashed: true },
    ],
  },

  'review-loop': {
    h: 264,
    title: 'Inside the review loop',
    desc: 'A draft pull request goes through review rounds with fix rounds until a round is clean, then an optional UI walk, a merge of the base branch and a closing review. A not ready verdict gets one more fix and is reviewed again. A second not ready stops with the pull request still a draft.',
    nodes: {
      ...row(
        40,
        [
          ['pr', 'Draft PR', 'opened or reused'],
          ['round', 'Review round', 'core:reviewer'],
          ['walk', 'UI walk', 'if the diff reaches UI'],
          ['base', 'Merge base', 'once per run'],
          ['close', 'Closing review', 'core:closing-reviewer'],
          ['ready', 'Ready', 'gh pr ready', 'pill-focal'],
        ],
        { x0: 12, w: 136, gap: 24 },
      ),
      fix: { x: 172, y: 176, w: 136, h: 64, name: 'Fix round', sub: 'fix, gate, commit, push' },
      refix: { x: 652, y: 176, w: 136, h: 64, name: 'One more fix', sub: 'allowed once' },
      stop: { x: 812, y: 176, w: 136, h: 64, name: 'Stop', sub: 'PR stays a draft', kind: 'ghost' },
    },
    edges: [
      { from: 'pr', to: 'round' },
      { from: 'round', to: 'walk' },
      { from: 'walk', to: 'base' },
      { from: 'base', to: 'close' },
      { from: 'close', to: 'ready' },
      { from: 'round', to: 'fix', fs: 'b', ts: 't', fo: -36, tO: -36, label: 'FINDINGS' },
      { from: 'fix', to: 'round', fs: 't', ts: 'b', fo: 36, tO: 36, label: 'AGAIN' },
      { from: 'close', to: 'refix', fs: 'b', ts: 't', fo: -36, tO: -36, label: 'NOT READY' },
      { from: 'refix', to: 'fix', fs: 'l', ts: 'r', label: 'REVIEWED AGAIN' },
      {
        from: 'close',
        to: 'stop',
        fs: 'b',
        ts: 't',
        fo: 36,
        mid: 144,
        dashed: true,
        label: '2ND TIME',
        lx: 822,
        ly: 130,
      },
    ],
  },

  'core-inside': {
    h: 352,
    title: 'What the core plugin holds',
    desc: 'Skills load when the task matches. The review-loop skill dispatches the reviewer and closing-reviewer agents, and the security-walk skill dispatches the security-walker agent. Hooks run on every call, and one guard keeps all the agents read-only.',
    groups: [
      { x: 24, y: 32, w: 280, h: 296, label: 'SKILLS' },
      { x: 340, y: 32, w: 280, h: 296, label: 'AGENTS' },
      { x: 656, y: 32, w: 280, h: 296, label: 'HOOKS' },
    ],
    nodes: {
      conventions: { x: 48, y: 64, w: 232, h: 64, name: 'Conventions', sub: 'loaded when the task matches' },
      loop: { x: 48, y: 152, w: 232, h: 64, name: 'review-loop', sub: 'runs when you ask', kind: 'focal' },
      walk: { x: 48, y: 240, w: 232, h: 64, name: 'security-walk', sub: 'runs when you ask' },
      reviewer: { x: 364, y: 64, w: 232, h: 64, name: 'reviewer', sub: 'one review round' },
      closing: { x: 364, y: 152, w: 232, h: 64, name: 'closing-reviewer', sub: 'final verdict' },
      walker: { x: 364, y: 240, w: 232, h: 64, name: 'security-walker', sub: 'tries the running app' },
      guards: { x: 680, y: 64, w: 232, h: 64, name: 'Guards', sub: 'run on every call', kind: 'store' },
      digest: { x: 680, y: 152, w: 232, h: 64, name: 'session-digest', sub: 'rules at session start', kind: 'store' },
    },
    edges: [
      { from: 'loop', to: 'closing' },
      { from: 'loop', to: 'reviewer', fo: -16, mid: 322 },
      { from: 'walk', to: 'walker' },
      { from: 'guards', to: 'reviewer', fs: 'l', ts: 'r', dashed: true, label: 'READ-ONLY' },
      {
        from: 'guards',
        to: 'closing',
        dashed: true,
        pts: [
          [680, 96],
          [644, 96],
          [644, 184],
          [596, 184],
        ],
      },
      {
        from: 'guards',
        to: 'walker',
        dashed: true,
        pts: [
          [680, 96],
          [644, 96],
          [644, 272],
          [596, 272],
        ],
      },
    ],
  },

  'workflow-run': {
    h: 264,
    title: 'A build-issue run in short',
    desc: 'build-issue plans, builds part by part, opens a draft pull request and runs the core review loop. You then approve the merge and the cleanup.',
    notes: [{ x: 260, y: 156, text: 'YOU DECIDE', accent: true }],
    nodes: {
      ...row(32, [
        ['start', 'build-issue #123', 'issue or spec file', 'pill'],
        ['plan', 'Plan', 'one investigator'],
        ['build', 'Build', 'part by part, fresh agents'],
        ['pr', 'Draft PR', 'plan as first comment'],
      ]),
      ...row(168, [
        ['loop', 'core:review-loop', 'rounds until ready'],
        ['merge', 'Approve merge', 'that merge only', 'focal'],
        ['clean', 'Approve cleanup', 'branch, worktrees, servers', 'focal'],
      ]),
    },
    edges: [
      ...chain(['start', 'plan', 'build', 'pr']),
      { from: 'pr', to: 'loop', fs: 'b', ts: 't' },
      ...chain(['loop', 'merge', 'clean']),
    ],
  },

  'ui-walk': {
    h: 264,
    title: 'The UI walk',
    desc: 'ui-walk dispatches the ui-walker agent on desktop, then on mobile and tablet. Findings go to a separate fixer and the walk repeats until it is clean.',
    nodes: {
      ...row(
        40,
        [
          ['skill', 'ui-walk', 'the skill'],
          ['desktop', 'ui-walker', 'desktop'],
          ['mobile', 'ui-walker', 'mobile and tablet'],
          ['findings', 'Findings?', 'console, layout, a11y'],
          ['clean', 'Clean', 'walk is done', 'pill-focal'],
        ],
        { x0: 16, w: 160, gap: 32 },
      ),
      fixer: { x: 400, y: 176, w: 160, h: 64, name: 'Separate fixer', sub: 'the walker never edits' },
    },
    edges: [
      ...chain(['skill', 'desktop', 'mobile', 'findings']),
      { from: 'findings', to: 'clean', label: 'NO' },
      { from: 'findings', to: 'fixer', fs: 'b', ts: 'r', label: 'YES' },
      { from: 'fixer', to: 'desktop', fs: 'l', ts: 'b', label: 'WALK AGAIN' },
    ],
  },

  'payload-guards': {
    h: 264,
    title: 'What the payload guards decide',
    desc: 'A tool call that is not a Payload CLI command, a database write or a CMS write runs. One that is runs only when its target is local, and is denied otherwise.',
    nodes: {
      ...row(72, [
        ['call', 'Agent calls a tool', 'Bash or an MCP write'],
        ['kind', 'Payload or CMS write?', 'CLI, database, MCP'],
        ['local', 'Target is local?', 'database or CMS'],
        ['runs', 'Runs', 'call goes through', 'pill'],
      ]),
      denied: { x: 496, y: 176, w: 204, h: 64, name: 'Denied', sub: 'nothing is written', kind: 'focal' },
    },
    edges: [
      { from: 'call', to: 'kind' },
      { from: 'kind', to: 'local', label: 'YES' },
      { from: 'local', to: 'runs', label: 'YES' },
      { from: 'kind', to: 'runs', fs: 't', ts: 't', mid: 32, label: 'NO' },
      { from: 'local', to: 'denied', fs: 'b', ts: 't', label: 'NO' },
    ],
  },

  'content-flow': {
    h: 264,
    title: 'How the content skills combine',
    desc: 'short-video runs claims-check on prices and specifications, then short-copy for the approved lines, and ends in a checked render. pt-pt applies whenever the text is Portuguese.',
    nodes: {
      ...row(40, [
        ['video', 'short-video', 'calls the other skills', 'focal'],
        ['claims', 'claims-check', 'prices and specifications'],
        ['copy', 'short-copy', 'the approved lines'],
        ['render', 'Checked render', 'the finished clip', 'pill'],
      ]),
      pt: { x: 496, y: 176, w: 204, h: 64, name: 'pt-pt', sub: 'European Portuguese rules', kind: 'store' },
    },
    edges: [
      ...chain(['video', 'claims', 'copy', 'render']),
      { from: 'pt', to: 'copy', fs: 't', ts: 'b', dashed: true, label: 'IF PORTUGUESE' },
    ],
  },

  'council-flow': {
    h: 128,
    title: 'How the council runs',
    desc: 'Your question goes to advisors who each see only the question. A blind peer review judges their answers and a chairman gives one recommendation.',
    nodes: row(32, [
      ['question', 'Your question', 'with all the context', 'pill'],
      ['advisors', 'Advisors', 'each sees only the question'],
      ['review', 'Blind peer review', 'answers judged unnamed'],
      ['chair', 'Recommendation', 'from the chairman', 'focal'],
    ]),
    edges: chain(['question', 'advisors', 'review', 'chair']),
  },

  'live-write': {
    h: 128,
    title: 'Every WordPress write is a live write',
    desc: 'The agent opens its own browser tab, backs up what it will change, writes through wp-admin or the Elementor MCP, and verifies the result on the site.',
    nodes: row(32, [
      ['tab', 'Open your own tab', 'never another agent’s'],
      ['backup', 'Back up', 'what you will change'],
      ['write', 'Write', 'wp-admin or Elementor MCP', 'focal'],
      ['verify', 'Verify', 'on the live site'],
    ]),
    edges: chain(['tab', 'backup', 'write', 'verify']),
  },
};

mkdirSync(out, { recursive: true });
for (const [name, diagram] of Object.entries(diagrams)) {
  writeFileSync(join(out, `${name}.svg`), render(name, diagram));
}
process.stdout.write(`${Object.keys(diagrams).length} diagrams written to ${out}\n`);
