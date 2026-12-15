# Composition

Composition is the default way to vary a component. Reach for a prop only for a plain value such as a label, a size or a disabled state.

## Boolean props

- A boolean that switches which elements render (`isEditing`, `isThread`, `withFooter`) is a missing variant. Each one doubles the states the component must handle.
- Replace it with explicit variant components that compose the same parts.

Incorrect, the booleans pick the children:

```tsx
<Composer isThread isEditing={false} channelId={channelId} />
```

Correct, each variant names what it renders:

```tsx
function ThreadComposer({ channelId }: ThreadComposerProps) {
  return (
    <Composer>
      <ComposerInput />
      <AlsoSendToChannel channelId={channelId} />
      <ComposerSubmit />
    </Composer>
  );
}
```

## Compound components

- A component with several coordinated parts exports the parts (`Tabs`, `TabsList`, `TabsTrigger`, `TabsPanel`) and shares state through one context. The caller arranges the parts.
- The parts read a typed hook that throws outside its provider.
- The provider is the only place that knows how the state is stored. Parts see `state`, `actions` and derived `meta`, so `useState` can become a reducer or a store without touching a part.
- State that a sibling outside the frame needs moves into the provider, not into a ref or an effect that syncs it upward.

## Children and slots

- Pass elements as `children` or as a named slot prop that takes a node (`footer={<Actions />}`). No `renderHeader()` style props.
- A render function is right only when the parent supplies data the child needs, such as a list item or a narrowed value.
- Wrap to extend. A new look or behaviour for one screen is a wrapper around the shared component, not a new prop on it.

## React 19

Skip on React 18 or earlier.

- `ref` is a normal prop. No `forwardRef` in new code.
- Read context with `use(Context)`, which may sit after an early return. `<Context value>` replaces `<Context.Provider value>`.
