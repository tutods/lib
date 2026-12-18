<!-- omit from toc -->
# ![TypeScript Config](https://img.shields.io/badge/TypeScript-%40tutods%2Ftypescript--config-3178C6?logo=typescript&logoSize=auto&style=for-the-badge)

![npm version](https://img.shields.io/npm/v/@tutods/typescript-config?style=for-the-badge) ![npm downloads](https://img.shields.io/npm/dm/@tutods/typescript-config?style=for-the-badge) ![License](https://img.shields.io/npm/l/@tutods/typescript-config?style=for-the-badge)

---

## Table of Contents

- [📄 Goal](#-goal)
- [What you will find](#what-you-will-find)
- [✨ Features](#-features)
- [❓ How to install and use it](#-how-to-install-and-use-it)
- [📚 Examples of usage](#-examples-of-usage)
  - [React project](#react-project)
  - [TanStack Start project](#tanstack-start-project)
  - [Node.js project](#nodejs-project)
  - [NestJS project](#nestjs-project)
- [📋 Available configurations](#-available-configurations)

## 📄 Goal

This package provides shared TypeScript configurations for common project types. It standardizes strict compiler settings across projects while keeping each local `tsconfig.json` small.

## What you will find

This package includes TypeScript configurations for:

- **`base.json`**: Base TypeScript configuration with strict type checking and modern ES targets
- **`react.json`**: Configuration optimized for React projects with JSX support
- **`tanstack-start.json`**: `react.json` with `verbatimModuleSyntax` off, as TanStack Start recommends to keep server code out of client bundles
- **`node.json`**: Configuration optimized for Node.js projects
- **`nestjs.json`**: Configuration optimized for NestJS backend applications

## ✨ Features

- 🔍 **Type Safety** - Strict type checking for better code quality
- 🎯 **Project-Specific Configs** - Tailored for different environments
- 🚀 **Easy Integration** - Simple setup with minimal configuration
- 🔄 **Consistent Settings** - Standardized TypeScript settings across projects
- 🛠️ **Best Practices** - Incorporates TypeScript community best practices

## ❓ How to install and use it

Install the package with TypeScript:

![PNPM](https://img.shields.io/badge/PNPM-000?logo=pnpm&logoSize=auto&style=for-the-badge)

```bash
pnpm add -D @tutods/typescript-config typescript
```

![Yarn](https://img.shields.io/badge/yarn-000?logo=yarn&logoSize=auto&style=for-the-badge)

```bash
yarn add -D @tutods/typescript-config typescript
```

![npm](https://img.shields.io/badge/npm-000?logo=npm&logoSize=auto&style=for-the-badge)

```bash
npm install -D @tutods/typescript-config typescript
```

Create a `tsconfig.json` file in your project root and extend the configuration that matches your project.

## 📚 Examples of usage

### React project

```json
{
  "extends": "@tutods/typescript-config/react.json",
  "compilerOptions": {
    "baseUrl": ".",
    "paths": {
      "@/*": ["./src/*"]
    }
  },
  "include": ["src"]
}
```

### TanStack Start project

```json
{
  "extends": "@tutods/typescript-config/tanstack-start.json",
  "compilerOptions": {
    "baseUrl": ".",
    "paths": {
      "@/*": ["./src/*"]
    }
  },
  "include": ["src"]
}
```

### Node.js project

```json
{
  "extends": "@tutods/typescript-config/node.json",
  "compilerOptions": {
    "baseUrl": ".",
    "paths": {
      "@/*": ["./src/*"]
    }
  },
  "include": ["src"]
}
```

### NestJS project

```json
{
  "extends": "@tutods/typescript-config/nestjs.json",
  "compilerOptions": {
    "baseUrl": ".",
    "paths": {
      "@/*": ["./src/*"],
      "@common/*": ["./src/common/*"],
      "@modules/*": ["./src/modules/*"]
    }
  },
  "include": ["src"]
}
```

## 📋 Available configurations

| Config                                          | Use for                                           |
| ----------------------------------------------- | ------------------------------------------------- |
| `@tutods/typescript-config/base.json`           | Shared strict defaults for any TypeScript project |
| `@tutods/typescript-config/react.json`          | React applications and libraries                  |
| `@tutods/typescript-config/tanstack-start.json` | TanStack Start applications                       |
| `@tutods/typescript-config/node.json`           | Node.js applications and packages                 |
| `@tutods/typescript-config/nestjs.json`         | NestJS backend applications                       |

Each config extends its parent in this tree, so you only ever extend one:

![react.json and node.json extend base.json. tanstack-start.json extends react.json and nestjs.json extends node.json](https://raw.githubusercontent.com/tutods/lib/main/docs/diagrams/typescript-config-tree.svg)
