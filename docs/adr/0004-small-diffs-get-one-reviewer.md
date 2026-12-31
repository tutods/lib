# 0004. A small diff gets one reviewer on Opus

- **Decision**: a branch of 200 changed lines or fewer that reaches no security trigger is reviewed by one `combined` sub-reviewer on Opus, in place of one Sonnet agent per concern.
- **Why**: every agent pays for its own copy of the instructions, rules and diff before it reads a line of code. On a small diff that costs more than the review.
- **Unchanged**: the concerns covered, the independent check of `blocker` and `major` findings, the gate and the closing review.
- **Risk**: one agent covering many concerns can go shallow on some. The closing review reads the whole diff blind, so what it finds that the rounds missed is the measure.
- **Reopen when**: about ten small pull requests have run this way. Go back if their closing reviews find more missed `blocker` or `major` problems than before.
