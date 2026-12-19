# TanStack Query

- The request function and its `queryOptions` share one file in the feature's `api/` folder, with no `react` import, so a loader or server code can import them. `useQuery` and `useMutation` wrappers live in the feature's `hooks/` folder.
- Each feature has one hierarchical key factory. No ad-hoc key arrays.

```ts
const userKeys = {
  all: ['users'] as const,
  list: (filters: UserFilters) => [...userKeys.all, 'list', filters] as const,
  detail: (id: string) => [...userKeys.all, 'detail', id] as const,
};
```

- Each query is defined once with `queryOptions`. Hooks and loaders both use it, so they share one cache entry. A hook adds behaviour by spreading it: `useQuery({ ...userDetailOptions(id), enabled })`.
- Server cache lives in TanStack Query only, never copied into a store.
- A mutation hook accepts `UseMutationOptions` minus `mutationKey` and `mutationFn`, not custom callback props. It invalidates the feature's keys first, then forwards to the caller's `onSuccess`.

## With TanStack Router

- A loader calls `context.queryClient.ensureQueryData(options)`, so preloading on intent warms data and not only code.
- Set `loaderDeps` to the search params the query reads.
- With router `defaultPreloadStaleTime: 0`, the query `staleTime` controls reuse.
