# Bundlers

For apps built with Vite, or with Rsbuild and Rspack, with or without TanStack Start. Never swap one bundler for the other as a side effect of another task. Both move fast: check the installed version's docs before adding an option you have not seen in this repo.

## Where the two differ

| Topic | Vite | Rsbuild and Rspack |
| --- | --- | --- |
| Config file | `vite.config.ts` | `rsbuild.config.ts` |
| React plugin | `@vitejs/plugin-react` | `@rsbuild/plugin-react` |
| TanStack Start plugin | `tanstackStart` from `@tanstack/react-start/plugin/vite` | `tanstackStart` from `@tanstack/react-start/plugin/rsbuild` |
| TanStack Router plugin, client-only | The Vite export of `@tanstack/router-plugin` | `TanStackRouterRspack` from `@tanstack/router-plugin/rspack`, under `tools.rspack.plugins`, not in the top-level `plugins` |
| Public variable prefix | `VITE_` | `PUBLIC_` |
| Reading a public variable | `import.meta.env.VITE_X` | `import.meta.env.PUBLIC_X` |
| Variable types | `vite-env.d.ts` | `/// <reference types="@rsbuild/core/types" />` in `env.d.ts` |
| Path alias | `resolve.alias`, or the tsconfig paths option or plugin | Reads tsconfig `paths` natively, or `resolve.alias` |
| Tailwind CSS v4 | `@tailwindcss/vite` in `plugins` | `@tailwindcss/postcss` in a PostCSS config |
| SVG as a component | `vite-plugin-svgr` | `@rsbuild/plugin-svgr` |
| Dev proxy | `server.proxy` | `server.proxy` |
| Chunk groups | The bundler options under `build` | `splitChunks` |

## Rules for both

- The alias in the bundler config and the one in `tsconfig.json` name the same folder. Change both together.
- Only a variable with the public prefix reaches the bundle, and it is inlined when the app is built. A deployment that changes it needs a new build, not a restart.
- Read variables in one module that parses them with a schema. The rest of the code imports that module, never `import.meta.env`.
- Set a fixed dev port with strict mode on, so a second app fails to start on a taken port and does not move to another one silently.
- Add a bundle analyzer only to an `analyze` script, never to the normal build.
- Import an asset whose URL is needed with `?url`, which both support.

## Rsbuild and Rspack notes

- `source.define` substitutes text. A value needs `JSON.stringify`, and an unset variable arrives as the text `undefined` or an empty string, so validate it in the config and throw with the variable's name.
- `loadEnv().publicVars` passes every `PUBLIC_` variable in one step.
- A stylesheet that points at a root-relative file, such as `url(/fonts/x.woff2)`, can fail the build. Tell the CSS loader to leave root-relative URLs alone.
- When a route chunk runs before its shared modules in development, turn `dev.lazyCompilation` off.
- A tool that only supports Vite, such as a component generator, may need a small `vite.config.ts` beside the real config. Say so in a comment at its top.

## Vite notes

- Vitest reads the same file. Import `defineConfig` from `vitest/config` to keep the test options in it.
- Order matters for the Start plugin: it comes before the React plugin.
