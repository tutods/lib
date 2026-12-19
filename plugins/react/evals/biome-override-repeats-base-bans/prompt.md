---
max_turns: 6
allowed_tools: [Read, Glob, Grep, Skill]
---

My React repo uses Biome. Its base `biome.json` enables `noRestrictedImports` and bans importing `useEffect` and `useLayoutEffect` from `react`. Add an override for `src/routes/**` that also bans importing anything from `@/lib/cms-sdk`. Reply with the override only.
