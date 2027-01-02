---
type: regex
pattern: '(title|text|logo)[^\n]*(axis|align|margin)|(axis|align|margin)[^\n]*(title|text|logo)'
flags: 'i'
match: contains
target: last_message
---

Title, text and logo share one axis, alignment or margin.
