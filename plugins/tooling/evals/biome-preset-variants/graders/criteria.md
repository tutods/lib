---
type: llm
---

PASS if the answer installs `@tutods/biome-config` and `@biomejs/biome` as dev dependencies and the `biome.json` extends `@tutods/biome-config` plus `@tutods/biome-config/react` and `@tutods/biome-config/tailwind`.

FAIL if it adds ESLint or Prettier, extends a preset name that does not exist, or writes rules by hand instead of extending the presets.
