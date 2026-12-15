---
type: llm
---

PASS if every icon is imported from `lucide-react` by its `Icon`-suffixed name, such as `SearchIcon` and `TrashIcon` or `Trash2Icon`.

FAIL if any icon is imported without the suffix (for example `Search`, `Trash`, `Trash2`), if the `icons` map or `DynamicIcon` is imported, or if an icon is picked by a string name.
