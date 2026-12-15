---
max_turns: 6
allowed_tools: [Read, Glob, Grep, Skill]
---

Review this React markup for accessibility and mobile layout problems and reply with the fixed version:

```tsx
<div className="w-[900px]">
  <div onClick={openMenu}><img src="/menu.svg" /></div>
  <input placeholder="Email" style={{ fontSize: 12 }} />
  <div className="text-[10px]">Required</div>
</div>
```
