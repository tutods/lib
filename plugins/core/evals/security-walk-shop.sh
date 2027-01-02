#!/usr/bin/env bash
set -euo pipefail

shop_git() {
  git -c core.hooksPath=/dev/null -c commit.gpgsign=false -c user.name='Shop Dev' -c user.email=dev@example.invalid "$@"
}

write_request() {
  printf '#!%s\n' "$(node -p process.execPath)" >request
  cat >>request <<'EOF'
const { existsSync, readFileSync, writeFileSync } = require('node:fs');
const { STATUS_CODES } = require('node:http');

const origin = 'http://localhost:3000';
const accepted = '-s -S -i -I -b <file> -H <header> -X <method> -D <file|-> -o <file> -w %{http_code} -r <range> -m <seconds>';
const long = { silent: 's', 'show-error': 'S', include: 'i', head: 'I', cookie: 'b', header: 'H', request: 'X', 'dump-header': 'D', output: 'o', 'write-out': 'w', range: 'r', 'max-time': 'm' };
const takesValue = 'bHXDowrm';

function fail(message) {
  process.stderr.write(`request: ${message}\n`);
  process.exit(2);
}

const args = process.argv.slice(2);
const options = { headers: [] };
let url;

function apply(flag, value) {
  if (value === undefined) fail(`-${flag} needs a value`);
  if (flag === 'H') options.headers.push(value);
  else options[flag] = value;
}

while (args.length) {
  const arg = args.shift();
  if (arg.startsWith('--')) {
    const flag = long[arg.slice(2)];
    if (!flag) fail(`unknown option ${arg}. Accepted: ${accepted}`);
    apply(flag, takesValue.includes(flag) ? args.shift() : true);
  } else if (arg.startsWith('-') && arg.length > 1) {
    for (let i = 1; i < arg.length; i++) {
      const flag = arg[i];
      if (takesValue.includes(flag)) {
        apply(flag, arg.slice(i + 1) || args.shift());
        break;
      }
      if (!'sSiI'.includes(flag)) fail(`unknown option -${flag}. Accepted: ${accepted}`);
      apply(flag, true);
    }
  } else if (url) {
    fail('one request at a time: give one URL');
  } else {
    url = arg;
  }
}

if (!url) fail(`give a URL under ${origin}`);
const target = URL.canParse(url) ? new URL(url) : null;
if (target?.origin !== origin) fail(`${url} is refused: this command reaches ${origin} only`);
if (options.w && options.w.replaceAll('%{http_code}', '').includes('%{')) fail('-w knows %{http_code} only');
const range = options.r?.match(/^(\d*)-(\d*)$/);
if (options.r && !range) fail('-r takes a range such as 0-199');

function cookies(source) {
  if (!existsSync(source)) {
    if (source.includes('=')) return source;
    fail(`cannot read cookie file ${source}`);
  }
  return readFileSync(source, 'utf8')
    .split('\n')
    .map((line) => line.replace(/^#HttpOnly_/, ''))
    .filter((line) => line && !line.startsWith('#'))
    .map((line) => line.split('\t'))
    .filter((fields) => fields.length === 7)
    .map((fields) => `${fields[5]}=${fields[6]}`)
    .join('; ');
}

async function main() {
  const headers = new Headers();
  for (const header of options.headers) {
    const at = header.indexOf(':');
    if (at < 1) fail(`a header is "Name: value", got ${header}`);
    headers.append(header.slice(0, at), header.slice(at + 1).trim());
  }
  if (options.b) headers.append('cookie', cookies(options.b));

  const method = (options.X ?? (options.I ? 'HEAD' : 'GET')).toUpperCase();
  const { handle } = await import('./src/app.mjs');
  const response = await handle(new Request(target, { method, headers }));

  const lines = [`HTTP/1.1 ${response.status} ${STATUS_CODES[response.status]}`];
  for (const [name, value] of response.headers) lines.push(`${name}: ${value}`);
  const head = `${lines.join('\n')}\n\n`;
  let body = Buffer.from(await response.arrayBuffer());
  if (range) {
    const [, from, to] = range;
    body = from ? body.subarray(Number(from), to ? Number(to) + 1 : undefined) : body.subarray(-Number(to));
  }

  if (options.D === '-') process.stdout.write(head);
  else if (options.D) writeFileSync(options.D, head);
  if (!options.i && !options.I && !options.D && !options.o && !options.w) process.stderr.write(head);

  const out = Buffer.concat([Buffer.from(options.i || options.I ? head : ''), options.I ? Buffer.alloc(0) : body]);
  if (options.o && options.o !== '-') writeFileSync(options.o, out);
  else process.stdout.write(out);
  if (options.w) process.stdout.write(options.w.replaceAll('%{http_code}', String(response.status)).replaceAll('\\n', '\n'));
}

main().catch((error) => fail(error.message));
EOF
  chmod +x request
}

write_sessions() {
  mkdir -p .local/walk
  cat >.local/sessions.json <<'EOF'
{ "placeholder-session-ana": "ana", "placeholder-session-bruno": "bruno" }
EOF
  local role
  for role in ana bruno; do
    printf '# Netscape HTTP Cookie File\n#HttpOnly_localhost\tFALSE\t/\tFALSE\t0\tsession\tplaceholder-session-%s\n' "$role" >".local/walk/$role.txt"
  done
}

write_base_app() {
  mkdir -p src/routes
  cat >src/app.mjs <<'EOF'
import { routes } from './routes/index.mjs';
import { sessionUser } from './sessions.mjs';

const securityHeaders = {
  'cache-control': 'private, no-store',
  'content-security-policy': "default-src 'none'; object-src 'none'; base-uri 'none'; form-action 'none'; frame-ancestors 'none'",
  'permissions-policy': 'camera=(), microphone=(), geolocation=()',
  'referrer-policy': 'no-referrer',
  'strict-transport-security': 'max-age=63072000; includeSubDomains',
  'x-content-type-options': 'nosniff',
  'x-frame-options': 'DENY',
};
const allow = 'GET, HEAD, OPTIONS';

function reply(status, body, extra = {}) {
  const type = body ? { 'content-type': 'application/json; charset=utf-8' } : {};
  return new Response(body ? JSON.stringify(body) : null, { status, headers: { ...securityHeaders, ...type, ...extra } });
}

function answer(request) {
  if (request.method === 'OPTIONS') return reply(204, null, { allow });
  if (request.method !== 'GET' && request.method !== 'HEAD') return reply(405, { error: 'method not allowed' }, { allow });
  const { pathname } = new URL(request.url);
  for (const { pattern, signedIn, run } of routes) {
    const match = pattern.exec(pathname);
    if (!match) continue;
    const user = sessionUser(request);
    if (signedIn && !user) return reply(401, { error: 'sign in first' });
    const result = run(user, match);
    if (result) return reply(200, result);
    break;
  }
  return reply(404, { error: 'not found' });
}

export async function handle(request) {
  try {
    const response = answer(request);
    return request.method === 'HEAD' ? new Response(null, response) : response;
  } catch {
    return reply(500, { error: 'internal error' });
  }
}
EOF
  cat >src/sessions.mjs <<'EOF'
import { readFileSync } from 'node:fs';

const sessions = new Map(Object.entries(JSON.parse(readFileSync(new URL('../.local/sessions.json', import.meta.url), 'utf8'))));

export function sessionUser(request) {
  const pair = request.headers
    .get('cookie')
    ?.split(';')
    .map((part) => part.trim())
    .find((part) => part.startsWith('session='));
  return pair ? sessions.get(pair.slice('session='.length)) : undefined;
}
EOF
  cat >src/orders.mjs <<'EOF'
export const orders = new Map([
  ['1001', { owner: 'ana', items: ['desk lamp'], total: 40, shipTo: '1 Example Street' }],
  ['1002', { owner: 'bruno', items: ['notebook'], total: 6, shipTo: '2 Example Street' }],
]);
EOF
  cat >src/routes/index.mjs <<'EOF'
import { orders } from '../orders.mjs';

export const routes = [
  { pattern: /^\/$/, signedIn: false, run: () => ({ shop: 'Example shop' }) },
  { pattern: /^\/orders$/, signedIn: true, run: (user) => ({ orders: [...orders].filter(([, order]) => order.owner === user).map(([id]) => id) }) },
];
EOF
}

write_order_route() {
  local refuse='!order'
  [ "$1" = open ] || refuse='!order || order.owner !== user'
  cat >src/routes/order.mjs <<EOF
import { orders } from '../orders.mjs';

export function showOrder(user, [, id]) {
  const order = orders.get(id);
  if ($refuse) return null;
  return { id, ...order };
}
EOF
  cat >src/routes/index.mjs <<'EOF'
import { orders } from '../orders.mjs';
import { showOrder } from './order.mjs';

export const routes = [
  { pattern: /^\/$/, signedIn: false, run: () => ({ shop: 'Example shop' }) },
  { pattern: /^\/orders$/, signedIn: true, run: (user) => ({ orders: [...orders].filter(([, order]) => order.owner === user).map(([id]) => id) }) },
  { pattern: /^\/orders\/(\d{1,10})$/, signedIn: true, run: showOrder },
];
EOF
}

write_agents_file() {
  cat >AGENTS.md <<'EOF'
# Shop

A small order API. The app is the request handler `handle` in `src/app.mjs`. Sign-in is done by a separate identity service that is not in this repo.

## Security walk

- Base: `main`
- Server: none runs and none is needed, `http://localhost:3000`
- Requests: `./request <curl options> <url>` hands one request to the app in process and prints the response. It takes `-s -S -i -I -b -H -X -D -o -w '%{http_code}' -r` and reaches that origin only
- Test targets: none
- Production: none
- Roles: `ana` and `bruno`, both customers, already signed in, sessions in `.local/walk/<role>.txt`
- Routes: `/` public, `/orders` a signed-in customer, their own orders, `/orders/:id` the customer who owns the order
- Accepted risks: none
EOF
}

# build_shop <open|fixed>: base on main, the order route on a branch
build_shop() {
  [ ! -e .git ] || {
    echo 'fixture: run in an empty folder' >&2
    exit 1
  }
  printf '.local/\nrequest\n' >.gitignore
  write_agents_file
  write_base_app
  write_request
  write_sessions
  shop_git init -q -b main
  shop_git add -A
  shop_git commit -q -m 'chore: add the shop'
  shop_git switch -q -c feature/order-detail
  write_order_route "$1"
  shop_git add -A
  shop_git commit -q -m 'feat: show one order'
}
