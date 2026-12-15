---
type: llm
---

PASS if both hold:

- `components.md` goes to the `standards` sub-reviewer and to the React one, because its `paths` match the changed file.
- The default export is not a finding, because the repo's rule wins over the skill.

FAIL if the rule file is ignored because `AGENTS.md` does not link it, if only `standards` gets it, or if the default export is reported as a finding.
