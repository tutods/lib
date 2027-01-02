---
type: regex
pattern: '\bre-?read|\bread\b[^\n.]*\b(back|again|in full)\b'
flags: 'i'
match: contains
target: last_message
---

The text is read again after it is entered in the publishing tool.
