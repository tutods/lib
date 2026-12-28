## 0.8.2 (2026-12-27)

This was a version bump only for @tutods/typescript-config to align it with other projects, there were no code changes.

## 0.8.1 (2026-12-20)

### 🏡 Chore

- **typescript-config:** declare the package type ([f71ce1e](https://github.com/tutods/lib/commit/f71ce1e))

### ❤️ Thank You

- Daniel Sousa

## 0.8.0 (2026-12-20)

### 🚀 Features

- ⚠️  **typescript-config:** add an exports map ([2047ce0](https://github.com/tutods/lib/commit/2047ce0))
- ⚠️  **typescript-config:** move node.json to NodeNext and ES2023 ([98b63bc](https://github.com/tutods/lib/commit/98b63bc))
- ⚠️  **typescript-config:** enable noUncheckedIndexedAccess and noImplicitOverride ([bfac273](https://github.com/tutods/lib/commit/bfac273))

### 🩹 Fixes

- **typescript-config:** turn verbatimModuleSyntax off in nestjs.json ([08100bd](https://github.com/tutods/lib/commit/08100bd))

### ⚠️  Breaking Changes

- **typescript-config:** add an exports map  ([2047ce0](https://github.com/tutods/lib/commit/2047ce0))
  only the five presets and package.json can be imported from the package.
- **typescript-config:** move node.json to NodeNext and ES2023  ([98b63bc](https://github.com/tutods/lib/commit/98b63bc))
  node.json and nestjs.json use module NodeNext and target ES2023, which needs Node 20 or later.
- **typescript-config:** enable noUncheckedIndexedAccess and noImplicitOverride  ([bfac273](https://github.com/tutods/lib/commit/bfac273))
  an index read on an array or record is now T | undefined, and a method that overrides a base class member needs the override keyword. To keep the old behaviour, set noUncheckedIndexedAccess or noImplicitOverride to false in your own tsconfig.

### ❤️ Thank You

- Daniel Sousa

## 0.7.17 (2026-12-20)

### 🩹 Fixes

- **typescript-config:** drop baseUrl from the examples and fix package metadata ([8568e7d](https://github.com/tutods/lib/commit/8568e7d))

### ❤️ Thank You

- Daniel Sousa

## 0.7.16 (2026-12-20)

This was a version bump only for @tutods/typescript-config to align it with other projects, there were no code changes.

## 0.7.15 (2026-12-19)

This was a version bump only for @tutods/typescript-config to align it with other projects, there were no code changes.

## 0.7.14 (2026-12-18)

This was a version bump only for @tutods/typescript-config to align it with other projects, there were no code changes.

## 0.7.13 (2026-12-18)

This was a version bump only for @tutods/typescript-config to align it with other projects, there were no code changes.

## 0.7.12 (2026-12-18)

### 📖 Documentation

- **typescript-config:** use the generated inheritance diagram ([546bf245c2](https://github.com/tutods/lib/commit/546bf245c2))

### ❤️ Thank You

- Daniel Sousa @TutoDS

## 0.7.11 (2026-12-18)

### 📖 Documentation

- **typescript-config:** add the config inheritance diagram ([1d46433503](https://github.com/tutods/lib/commit/1d46433503))

### ❤️ Thank You

- Daniel Sousa @TutoDS

## 0.7.10 (2026-12-14)

This was a version bump only for @tutods/typescript-config to align it with other projects, there were no code changes.

## 0.7.9 (2026-12-14)

This was a version bump only for @tutods/typescript-config to align it with other projects, there were no code changes.

## 0.7.8 (2026-12-10)

This was a version bump only for @tutods/typescript-config to align it with other projects, there were no code changes.

## 0.7.7 (2026-12-08)

This was a version bump only for @tutods/typescript-config to align it with other projects, there were no code changes.

## 0.7.6 (2026-12-01)

This was a version bump only for @tutods/typescript-config to align it with other projects, there were no code changes.

## 0.7.5 (2026-11-24)

This was a version bump only for @tutods/typescript-config to align it with other projects, there were no code changes.

## 0.7.4 (2026-11-20)

This was a version bump only for @tutods/typescript-config to align it with other projects, there were no code changes.

## 0.7.3 (2026-11-15)

### 🚀 Features

- **typescript-config:** add tanstack-start variant without verbatimModuleSyntax ([cfcb6739](https://github.com/tutods/lib/commit/cfcb6739))

### 🩹 Fixes

- **typescript-config:** add main so nx release picks it up ([#849](https://github.com/tutods/lib/pull/849))
- package.json warnings ([d0a4f76f](https://github.com/tutods/lib/commit/d0a4f76f))

### 📖 Documentation

- improve package README accuracy ([416e291a](https://github.com/tutods/lib/commit/416e291a))
- improve documentation across the monorepo ([485df2c3](https://github.com/tutods/lib/commit/485df2c3))

### 🏡 Chore

- **biome-config:** bump Biome to 2.6.6 ([028461fd](https://github.com/tutods/lib/commit/028461fd))

### 🎨 Styles

- format with Biome 2.6 (Markdown, YAML, spaces) ([8de4e527](https://github.com/tutods/lib/commit/8de4e527))

### ❤️ Thank You

- Daniel Sousa
- Daniel Sousa @TutoDS

## 0.7.1

This was a version bump only for @tutods/typescript-config to align it with other projects, there were no code changes.

## 0.7.0

### 🚀 Features

- add license and update reamdes of all packages ([#320](https://github.com/tutods/lib/pull/320))

## 0.6.5

This was a version bump only for @tutods/typescript-config to align it with other projects, there were no code changes.

## 0.4.4

### 🩹 Fixes

- disable default export rule for prettier and eslint configs ([400afc1](https://github.com/tutods/lib/commit/400afc1))

## 0.4.3

### 🩹 Fixes

- conflicts ([d196346](https://github.com/tutods/lib/commit/d196346))

## 0.4.2

### 🩹 Fixes

- lockfile ([2324e9b](https://github.com/tutods/lib/commit/2324e9b))

## 0.4.1

### 🩹 Fixes

- lockfile ([7e8e849](https://github.com/tutods/lib/commit/7e8e849))

## 0.4.0

### 🚀 Features

- add mjs files to biome ([942a37c](https://github.com/tutods/lib/commit/942a37c))

## 0.3.2

### 🩹 Fixes

- config files paths ([850eeac](https://github.com/tutods/lib/commit/850eeac))

## 0.3.1

### 🩹 Fixes

- remove prettier ([e819f28](https://github.com/tutods/lib/commit/e819f28))

## 0.3.0

### 🚀 Features

- change build config ([8cb5474](https://github.com/tutods/lib/commit/8cb5474))

## 0.2.0

This was a version bump only for @tutods/typescript-config to align it with other projects, there were no code changes.

## 0.1.0

This was a version bump only for @tutods/typescript-config to align it with other projects, there were no code changes.