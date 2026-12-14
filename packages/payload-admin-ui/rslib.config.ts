import { pluginReact } from '@rsbuild/plugin-react';
import { defineConfig } from '@rslib/core';

export default defineConfig(({ env }) => {
  const isDev = env === 'development';

  return {
    source: {
      entry: {
        index: './src/index.ts',
      },
    },
    lib: [
      {
        format: 'esm',
        dts: true,
        autoExtension: false,
        // Every export is a client component, and bundling drops the per-file directive.
        banner: { js: "'use client';" },
      },
    ],
    output: {
      target: 'web',
      cleanDistPath: true,
      minify: !isDev,
      sourceMap: isDev,
    },
    plugins: [pluginReact()],
  };
});
