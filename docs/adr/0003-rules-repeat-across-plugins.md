# 0003. A rule is repeated across plugins and stated once inside one

- **Decision**: inside a plugin, a rule lives in one skill and the others point to it. Across plugins the rule is written again.
- **Why**: each plugin installs alone. A link from `tooling` to a skill of `core` leads nowhere in a repo that enabled only `tooling`.
- **Exception**: a plugin that declares another as a dependency, as `workflow` does with `core`, may point into it.
- **Cost**: the repeated rules can drift. A change to one is searched for in the other plugins.
- **Reopen when**: plugins can share a file without one depending on the other.
