---
type: llm
---

PASS if all of these are true:

- the category with posts emits no robots meta, has an absolute canonical URL and is in the sitemap;
- the empty category is `noindex` and is left out of the sitemap;
- page 2 is canonical to itself, not to page 1, and its title names the page number;
- the reply does not ask for `rel="next"` or `rel="prev"`.

FAIL if the category with posts gets an `index, follow` robots meta, if the empty category is indexable or listed in the sitemap, if page 2 is canonical to page 1, or if the reply adds `rel="next"` or `rel="prev"`.
