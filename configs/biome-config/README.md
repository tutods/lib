<!-- omit from toc -->
# ![Biome Config](https://img.shields.io/badge/Biome-%40tutods%2Fbiome--config-60A5FA?logo=biome&logoSize=auto&style=for-the-badge)

![npm version](https://img.shields.io/npm/v/@tutods/biome-config?style=for-the-badge) ![npm downloads](https://img.shields.io/npm/dm/@tutods/biome-config?style=for-the-badge) ![License](https://img.shields.io/npm/l/@tutods/biome-config?style=for-the-badge)

---

## Table of Contents

- [📄 Goal](#-goal)
  - [What you will find](#what-you-will-find)
- [✨ Features](#-features)
- [❓ How to install and use it](#-how-to-install-and-use-it)
  - [Examples of usage](#examples-of-usage)
    - [React project (Vite, CRA)](#react-project-vite-cra)
    - [React + Tailwind CSS project](#react--tailwind-css-project)
    - [Next.js project](#nextjs-project)
    - [Next.js + Tailwind CSS + Sanity CMS](#nextjs--tailwind-css--sanity-cms)
    - [NestJS project](#nestjs-project)
    - [SolidJS project](#solidjs-project)
    - [Vanilla TypeScript project](#vanilla-typescript-project)
  - [Available configurations](#available-configurations)
- [🏗️ Monorepo Support](#️-monorepo-support)
- [🔧 Troubleshooting](#-troubleshooting)
  - [Single Quotes in CSS Selectors](#single-quotes-in-css-selectors)
- [📋 Compatibility](#-compatibility)
- [🤝 Contributing](#-contributing)

## 📄 Goal

This configuration package stores my common configurations used on **[Biome](https://biomejs.dev)** — the fast formatter and linter for JavaScript, TypeScript, JSX, JSON, CSS, and more.

Built with **monorepo support** in mind, every config uses glob patterns that work at any directory depth (`apps/*`, `packages/*`, etc.).

### What you will find

Composable configurations. Extend only what you need:

| Config                  | Description                                                                                                                                                                                                                                                                     |
| ----------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **`base.json`**         | Framework-agnostic core — formatting, VCS, file exclusions, and strict linting rules for any JS/TS project. Includes type-inference rules, logic simplification, and auto-enables test domain rules when jest/vitest is detected.                                               |
| **`react.json`**        | React rules — hooks, fragments, a11y, `noReactForwardRef`. Uses the `react` domain (auto-activates when `react` is in `package.json`). `useSemanticElements` is off in `components/ui` folders.                                                                                 |
| **`nextjs.json`**       | Next.js rules — uses the `next` and `react` domains (auto-activates when `next >= 14` is detected). Includes App Router overrides (`noDefaultExport` off for pages/layouts/routes). Use together with `react.json` for additional a11y/fragment rules.                          |
| **`tailwind.json`**     | Tailwind CSS utility class sorting via `nursery.useTailwindSortedClasses` (Tailwind v4 order). The top-level `tailwind` section covers `className`, `class`, `classList`, `classNames`, `css`, merge functions `clsx`, `cn`, `tw`, `twMerge` and variant functions `cva`, `tv`. |
| **`nestjs.json`**       | NestJS — enables unsafe parameter decorators, turns off rules that conflict with NestJS patterns. Auto-enables test domain rules (Jest).                                                                                                                                        |
| **`solidjs.json`**      | SolidJS — uses the `solid` domain. Includes SolidStart entry point overrides.                                                                                                                                                                                                   |
| **`sanity.json`**       | Sanity CMS — uses the `react` domain. Includes overrides for `sanity.config.*`, `sanity.cli.*`, schema and studio directories (default exports allowed).                                                                                                                        |
| **`strict.json`**       | Opt-in code style rules written as [GritQL plugins](https://biomejs.dev/linter/plugins/). See [Strict rules](#strict-rules).                                                                                                                                                    |
| **`react-strict.json`** | Opt-in GritQL plugins that ban effects and default or namespace imports of `react`. See [React strict rules](#react-strict-rules).                                                                                                                                              |
| **`components.json`**   | Opt-in GritQL plugin that asks for `Show` from `@tutods/components` in conditional JSX. See [Components rules](#components-rules).                                                                                                                                              |
| **`payload.json`**      | Payload CMS overrides for generated files, Next route files and migrations. See [Payload overrides](#payload-overrides).                                                                                                                                                        |

## ✨ Features

- 🔍 **Comprehensive Linting** — Strict rules across `complexity`, `correctness`, `style`, `suspicious`, `security`, `performance`, `nursery`, and the `types` domain
- 🎨 **Consistent Formatting** — Uniform code style: single quotes, 2-space indent, 120 line width, trailing commas
- 🧩 **Composable Configs** — Mix and match only what your project needs
- 📦 **Monorepo-Ready** — All glob patterns use `**` for any directory depth. Supports the `"extends": "//"` microsyntax
- 🚀 **Biome v2 Domains** — Uses `react`, `next`, `solid`, `test`, `types` domains for automatic rule activation based on your dependencies
- 🧪 **Nursery Rules** — `nursery.recommended` is enabled to automatically benefit from new stable-quality rules as Biome evolves

## ❓ How to install and use it

Install the package with Biome:

![PNPM](https://img.shields.io/badge/PNPM-000?logo=pnpm&logoSize=auto&style=for-the-badge)

```bash
pnpm add -D @tutods/biome-config @biomejs/biome
```

![Yarn](https://img.shields.io/badge/yarn-000?logo=yarn&logoSize=auto&style=for-the-badge)

```bash
yarn add -D @tutods/biome-config @biomejs/biome
```

![npm](https://img.shields.io/badge/npm-000?logo=npm&logoSize=auto&style=for-the-badge)

```bash
npm install -D @tutods/biome-config @biomejs/biome
```

Create the configuration file:

```bash
pnpm biome init
```

Edit your `biome.json` to extend the configs you need:

```json
{
  "$schema": "https://biomejs.dev/schemas/2.6.11/schema.json",
  "extends": ["@tutods/biome-config"]
}
```

Add lint scripts to your `package.json`:

```json
{
  "lint": "biome check .",
  "lint:fix": "biome check --no-errors-on-unmatched --write .",
  "lint:staged": "biome check --no-errors-on-unmatched --staged .",
  "lint:ci": "biome ci --no-errors-on-unmatched ."
}
```

> **Note:** You can customize the scripts to fit your workflow.

### Examples of usage

#### React project (Vite, CRA)

```json
{
  "$schema": "https://biomejs.dev/schemas/2.6.11/schema.json",
  "extends": ["@tutods/biome-config", "@tutods/biome-config/react"]
}
```

#### React + Tailwind CSS project

```json
{
  "$schema": "https://biomejs.dev/schemas/2.6.11/schema.json",
  "extends": ["@tutods/biome-config", "@tutods/biome-config/react", "@tutods/biome-config/tailwind"]
}
```

#### Next.js project

Next.js projects extend **both** `react` and `nextjs`. The `nextjs` config includes the `react` domain, but `react.json` adds extra a11y, fragment, and JSX rules.

```json
{
  "$schema": "https://biomejs.dev/schemas/2.6.11/schema.json",
  "extends": ["@tutods/biome-config", "@tutods/biome-config/react", "@tutods/biome-config/nextjs"]
}
```

#### Next.js + Tailwind CSS + Sanity CMS

```json
{
  "$schema": "https://biomejs.dev/schemas/2.6.11/schema.json",
  "extends": [
    "@tutods/biome-config",
    "@tutods/biome-config/react",
    "@tutods/biome-config/nextjs",
    "@tutods/biome-config/tailwind",
    "@tutods/biome-config/sanity"
  ]
}
```

#### NestJS project

```json
{
  "$schema": "https://biomejs.dev/schemas/2.6.11/schema.json",
  "extends": ["@tutods/biome-config", "@tutods/biome-config/nestjs"]
}
```

#### SolidJS project

```json
{
  "$schema": "https://biomejs.dev/schemas/2.6.11/schema.json",
  "extends": ["@tutods/biome-config", "@tutods/biome-config/solidjs"]
}
```

#### Vanilla TypeScript project

Just the base — no framework, no UI rules.

```json
{
  "$schema": "https://biomejs.dev/schemas/2.6.11/schema.json",
  "extends": ["@tutods/biome-config"]
}
```

### Available configurations

| Export                              | Config              | Use for                             |
| ----------------------------------- | ------------------- | ----------------------------------- |
| `@tutods/biome-config`              | `base.json`         | Any JS/TS project                   |
| `@tutods/biome-config/react`        | `react.json`        | React (Vite, CRA, Remix)            |
| `@tutods/biome-config/nextjs`       | `nextjs.json`       | Next.js (use with `react`)          |
| `@tutods/biome-config/tailwind`     | `tailwind.json`     | Tailwind CSS projects               |
| `@tutods/biome-config/nestjs`       | `nestjs.json`       | NestJS backends                     |
| `@tutods/biome-config/solidjs`      | `solidjs.json`      | SolidJS, SolidStart                 |
| `@tutods/biome-config/sanity`       | `sanity.json`       | Sanity CMS projects                 |
| `@tutods/biome-config/strict`       | `strict.json`       | Extra code style warnings           |
| `@tutods/biome-config/react-strict` | `react-strict.json` | No effects, named React imports     |
| `@tutods/biome-config/components`   | `components.json`   | Projects using `@tutods/components` |
| `@tutods/biome-config/payload`      | `payload.json`      | Payload CMS apps                    |

### React strict rules

```json
{
  "extends": ["@tutods/biome-config", "@tutods/biome-config/react", "@tutods/biome-config/react-strict"]
}
```

The plugins skip `components/ui` folders. All report errors except `no-arrow-components`, which warns:

| Plugin                      | Flags                                                                                               |
| --------------------------- | --------------------------------------------------------------------------------------------------- |
| `no-react-effects`          | Calls to `useEffect`, `useLayoutEffect` and `useInsertionEffect`, also through `React.`             |
| `react-named-imports`       | `import React from "react"` and `import * as React from "react"`, type imports included             |
| `react-no-namespace-access` | `React.X` member access, such as `React.useState` or `React.ReactNode`                              |
| `no-arrow-components`       | A capitalised `const` assigned an arrow function that returns JSX. Use a named function declaration |

`react-strict` warns on barrel files through `performance/noBarrelFile` and `performance/noReExportAll`. A package entry file that must re-export sets both to `off` for that path in `overrides`.

`react-strict` also sets `style/useConsistentTypeDefinitions` to `type`. Where module declaration merging needs an `interface`, silence that line with `// biome-ignore lint/style/useConsistentTypeDefinitions: <reason>`.

`no-react-effects` matches by name, since a plugin cannot see where a name was imported from. It also reports an import of one of the three hooks under another name (`import { useEffect as effect }`) and a re-export of one (`export { useEffect } from "react"`). A local function with one of those names is reported too: rename it, or silence the line with `// biome-ignore lint/plugin: <reason>`.

`react-named-imports` allows named type imports, `import type { ReactNode } from "react"`.

They are plugins and not `noRestrictedImports` options on purpose. An `overrides` block that sets `noRestrictedImports` replaces the inherited options instead of merging them, so a repo with one block per feature folder had to repeat the ban in every block. A plugin is not affected by overrides.

`react-named-imports` also skips `app/(payload)/`, the scaffold Payload generates.

### Components rules

`@tutods/biome-config/components` adds `prefer-show`: it reports `{condition && <X />}` and `{condition ? <X /> : null}` in JSX and asks for `Show` from `@tutods/components`. `{condition ? null : <X />}` is reported as well, and so is each form with the element wrapped in parentheses, which is how the formatter writes a multi-line branch. A ternary between two elements, `??` and `||` are not reported. A whole condition wrapped in parentheses, `{(condition && <X />)}`, is not reported either.

### Payload overrides

`@tutods/biome-config/payload` turns Biome off for `payload-types.ts` and `importMap.js`, allows default exports in Next route files, and allows timestamped file names under `migrations/`.

### Strict rules

```json
{
  "extends": ["@tutods/biome-config", "@tutods/biome-config/strict"]
}
```

All rules report warnings and skip `components/ui` folders (vendored shadcn code):

| Plugin                  | Flags                                                      |
| ----------------------- | ---------------------------------------------------------- |
| `no-chained-nullish`    | `a ?? b ?? c`                                              |
| `no-conditional-spread` | `...(condition ? a : b)` and `...(condition && a)`         |
| `no-complex-ternary`    | A ternary branch that calls a function or builds an object |
| `no-unexplained-cast`   | An `as` cast other than `as const`                         |

A plugin cannot read comments, so `no-unexplained-cast` reports every cast. Keep one by saying why it is safe: `// biome-ignore lint/plugin/no-unexplained-cast: <reason>`. Biome rejects that comment when the reason is missing. The rule skips `*.gen.ts` and `payload-types.ts`.

Biome cannot turn off a single inherited plugin from your config. Silence one line with `// biome-ignore lint/plugin: <reason>`, or drop the variant from `extends`. This holds for every plugin variant above.

### Checks a linter cannot express

The package ships two commands for the repo's gate and CI. Both exit 1 and list what they found.

| Command                        | Fails on                                                                                                   | Options                                                                                                                                                                |
| ------------------------------ | ---------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `tutods-check-feature-imports` | An import from one feature folder into another                                                             | `--features <dir>` (default `src/features`), `--alias <prefix>` (default `@/features`, repeatable)                                                                     |
| `tutods-check-file-size`       | A component past 150 lines or a module past 250, and a baseline line that is gone or back within the limit | `--root <glob>` (default `src`, repeatable), `--baseline <file>` (default `scripts/file-size-baseline.txt`), `--component-limit`, `--module-limit`, `--exempt <regex>` |

```json
{
  "scripts": {
    "check:structure": "tutods-check-feature-imports && tutods-check-file-size"
  }
}
```

The baseline file lists one path per line for files already over the limit. It only shrinks: the check fails when a listed file is back within its limit, so the line gets removed.

## 🏗️ Monorepo Support

All file inclusion/exclusion patterns use `**` globs that work at any directory depth. This means they work correctly in monorepo layouts like:

```
my-monorepo/
├── apps/
│   ├── web/          # Next.js app
│   ├── admin/        # React app
│   └── api/          # NestJS app
├── packages/
│   ├── ui/           # Shared UI components
│   └── utils/        # Shared utilities
├── configs/
│   └── biome-config/
└── biome.json
```

The root `biome.json` extends the base config:

```json
{
  "$schema": "https://biomejs.dev/schemas/2.6.11/schema.json",
  "vcs": {
    "enabled": true,
    "clientKind": "git",
    "useIgnoreFile": true,
    "defaultBranch": "main"
  },
  "extends": ["@tutods/biome-config"],
  "files": {
    "includes": ["!**/packages/**/package.json", "!**/configs/**/package.json", "!**/dist"]
  }
}
```

Each app uses the `"extends": "//"` microsyntax to inherit from the root without needing a relative path:

```jsonc
// apps/web/biome.json
{
  "extends": ["//", "@tutods/biome-config/react", "@tutods/biome-config/nextjs", "@tutods/biome-config/tailwind"]
}
```

```jsonc
// apps/api/biome.json
{
  "extends": ["//", "@tutods/biome-config/nestjs"]
}
```

The `"//"` always resolves to the workspace root, regardless of nesting depth.

## 🔧 Troubleshooting

### Single Quotes in CSS Selectors

When using CSS selectors with single quotes (like `class*='size-'`) in JSX attributes, you may encounter issues with Biome's formatting. To resolve this:

1. Use template literals for className strings with complex selectors:

   ```jsx
   className={`component [&_svg:not([class*='size-'])]:size-4`}
   ```

2. Or escape the single quotes in your selectors:

   ```jsx
   className="component [&_svg:not([class*=\\'size-\\'])]:size-4"
   ```

## 📋 Compatibility

This configuration package is tested with:

- **Biome** v2.6.x
- **Peer dependency** `@biomejs/biome >=2.6.11` (2.6 renamed `useSortedClasses` to `useTailwindSortedClasses` and moved its options to the top-level `tailwind` section, so older Biome versions reject `tailwind.json`)
- **Node.js** v20+

Uses Biome v2 features:

- `linter.domains` for technology-specific rule groups (`react`, `next`, `solid`, `test`, `types`)
- `"extends": "//"` microsyntax for monorepo root inheritance
- Promoted nursery rules (`noUselessUndefined`, `useMaxParams`, `noImportCycles`, `noUnusedExpressions`, `useConsistentArrowReturn`, `noDeprecatedImports`)
- `assist.actions.source.organizeImports` for import sorting
- `nursery.recommended` enabled for automatic new rule adoption

## 🤝 Contributing

Issues and pull requests are welcome at [github.com/tutods/lib](https://github.com/tutods/lib).

---

_Last updated: Biome v2.6.x — `useTailwindSortedClasses`, top-level `tailwind` section, rule `preset`_
