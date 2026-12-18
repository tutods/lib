import { pluginReact } from '@rsbuild/plugin-react';
import { defineConfig } from '@rslib/core';

export default defineConfig({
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
    },
  ],
  output: {
    target: 'web',
    cleanDistPath: true,
    minify: false,
  },
  plugins: [pluginReact()],
});
