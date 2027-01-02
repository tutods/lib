## 0.3.22 (2027-01-02)

### 🚀 Features

- **core:** add a security walk that tries the running app ([5dfc5117](https://github.com/tutods/lib/commit/5dfc5117))

### 🩹 Fixes

- **core:** never suggest relabelling a refused production origin ([05f9bc1b](https://github.com/tutods/lib/commit/05f9bc1b))
- **core:** count a removed line as a change to the security walk facts ([7db95388](https://github.com/tutods/lib/commit/7db95388))
- **core:** ask about every security walk fact a branch changed ([d258f10a](https://github.com/tutods/lib/commit/d258f10a))
- **core:** check what a branch changed before a security walk runs ([4795db87](https://github.com/tutods/lib/commit/4795db87))
- **core:** refuse a production target by every route ([c501b879](https://github.com/tutods/lib/commit/c501b879))

### 📖 Documentation

- **core:** describe the security walk and credit its sources ([11963ccc](https://github.com/tutods/lib/commit/11963ccc))

### ❤️ Thank You

- Daniel Sousa @TutoDS

## 0.3.21 (2027-01-02)

### 🚀 Features

- **core:** show before and after screenshots on pull requests that reach UI ([90961f5e](https://github.com/tutods/lib/commit/90961f5e))

### 🩹 Fixes

- **core:** join split gh calls from every line the shell may start on ([e63125c0](https://github.com/tutods/lib/commit/e63125c0))
- **workflow:** settle the second review round of the screenshot rules ([dc0de637](https://github.com/tutods/lib/commit/dc0de637))
- **workflow:** settle the first review round of the screenshot rules ([2eb88616](https://github.com/tutods/lib/commit/2eb88616))
- **core:** stop guessing where a comment starts in split gh calls ([3bdc5828](https://github.com/tutods/lib/commit/3bdc5828))
- **core:** read comments apart when joining split gh lines ([850f4d07](https://github.com/tutods/lib/commit/850f4d07))
- **core:** deny gh writes split over lines in the read-only guard ([6dec1408](https://github.com/tutods/lib/commit/6dec1408))

### ❤️ Thank You

- Daniel Sousa @TutoDS

## 0.3.20 (2027-01-02)

### 🩹 Fixes

- **core:** exempt only whole orca browser commands in the read-only guard ([61d5e920](https://github.com/tutods/lib/commit/61d5e920))
- **core:** let the read-only guard run orca browser eval ([6f9c9e1e](https://github.com/tutods/lib/commit/6f9c9e1e))

### ❤️ Thank You

- Daniel Sousa @TutoDS

## 0.3.19 (2027-01-02)

### 🩹 Fixes

- **core:** allow git tag -il in the read-only guard ([86bd8578](https://github.com/tutods/lib/commit/86bd8578))
- **core:** distrust backtick pairs that span commands in the tag rule ([b5a5a3c5](https://github.com/tutods/lib/commit/b5a5a3c5))
- **core:** read backtick pairs in the tag guard rule ([79d03dd6](https://github.com/tutods/lib/commit/79d03dd6))
- **core:** close the tag guard gaps from review round 1 ([af698330](https://github.com/tutods/lib/commit/af698330))
- **core:** deny git tag writes in the read-only guard ([917440a5](https://github.com/tutods/lib/commit/917440a5))

### ❤️ Thank You

- Daniel Sousa @TutoDS

## 0.3.18 (2027-01-02)

### 🩹 Fixes

- **content:** settle the first review round of the writing rules ([604ad153](https://github.com/tutods/lib/commit/604ad153))
- **core:** cover repeated openings in the unslop flow rules ([424624b8](https://github.com/tutods/lib/commit/424624b8))

### ❤️ Thank You

- Daniel Sousa @TutoDS

## 0.3.17 (2027-01-02)

### 🩹 Fixes

- **core:** ignore the caller's pathspec variables in the secrets guard ([9ca3f51](https://github.com/tutods/lib/commit/9ca3f51))

### ❤️ Thank You

- Daniel Sousa @TutoDS

## 0.3.16 (2027-01-01)

### 🚀 Features

- **core:** say how a diagram is made and kept in repo-hygiene ([4628b5c](https://github.com/tutods/lib/commit/4628b5c))
- **core:** add docs page layout rules to repo-hygiene ([aca6c16](https://github.com/tutods/lib/commit/aca6c16))

### 🩹 Fixes

- **core:** settle a duplicate only with the finding it repeats ([9334c17](https://github.com/tutods/lib/commit/9334c17))
- **core:** name the opening of every review-loop settlement ([34e9315](https://github.com/tutods/lib/commit/34e9315))

### 📖 Documentation

- **core:** name who sets each board status and where unhide reads its result ([2f9e5e4](https://github.com/tutods/lib/commit/2f9e5e4))
- **core:** state the review loop's board moves and budget once ([de1f838](https://github.com/tutods/lib/commit/de1f838))
- **core:** let a restructure reword and settle the incident warning in its eval ([ad659a3](https://github.com/tutods/lib/commit/ad659a3))
- **core:** restore the issue's rule on restructuring a page ([5e8559e](https://github.com/tutods/lib/commit/5e8559e))
- **core:** group the repo-hygiene docs rules and allow rewording ([46c342d](https://github.com/tutods/lib/commit/46c342d))

### ❤️ Thank You

- Daniel Sousa @TutoDS

## 0.3.15 (2026-12-31)

### 🚀 Features

- **core:** review a small diff with one Opus sub-reviewer ([c294e85](https://github.com/tutods/lib/commit/c294e85))

### 🩹 Fixes

- **core:** state when a small diff gets one reviewer ([eaa9d23](https://github.com/tutods/lib/commit/eaa9d23))
- **core:** tell every review agent about the combined reviewer ([aefe7bd](https://github.com/tutods/lib/commit/aefe7bd))

### ❤️ Thank You

- Daniel Sousa @TutoDS

## 0.3.14 (2026-12-30)

### 🩹 Fixes

- **core:** give the fallback reviewer the sub-reviewer rules ([34f0cea](https://github.com/tutods/lib/commit/34f0cea))

### ❤️ Thank You

- Daniel Sousa @TutoDS

## 0.3.13 (2026-12-30)

### 📖 Documentation

- **core:** state once which rounds run every sub-reviewer ([afd1555](https://github.com/tutods/lib/commit/afd1555))

### ❤️ Thank You

- Daniel Sousa @TutoDS

## 0.3.12 (2026-12-30)

### 🩹 Fixes

- **core:** stop on a base change only when there is one ([e47af9f](https://github.com/tutods/lib/commit/e47af9f))
- **core:** cover a retargeted base in the review loop ([cfda37f](https://github.com/tutods/lib/commit/cfda37f))

### 💅 Refactors

- **core:** sync the base once in the review loop ([46a180f](https://github.com/tutods/lib/commit/46a180f))

### ❤️ Thank You

- Daniel Sousa @TutoDS

## 0.3.11 (2026-12-29)

### 🚀 Features

- **core:** take the closing review's CI result from GitHub's checks ([8157031](https://github.com/tutods/lib/commit/8157031))

### 🩹 Fixes

- **core:** leave no failed CI step out of the closing report ([ed9be00](https://github.com/tutods/lib/commit/ed9be00))
- **core:** count only what each GitHub job ran in the closing review ([531052e](https://github.com/tutods/lib/commit/531052e))

### ❤️ Thank You

- Daniel Sousa @TutoDS

## 0.3.10 (2026-12-29)

### 🚀 Features

- **core:** add rules for failed sends and pinned packages ([2c48d19](https://github.com/tutods/lib/commit/2c48d19))

### 🩹 Fixes

- **plugins:** narrow shared rules to what the sources support ([e15edd5](https://github.com/tutods/lib/commit/e15edd5))
- narrow the new plugin rules after review round 1 ([623ab02](https://github.com/tutods/lib/commit/623ab02))

### ❤️ Thank You

- Daniel Sousa @TutoDS

## 0.3.9 (2026-12-28)

### 🩹 Fixes

- **core:** cover the folder matches and say why a template is refused ([ac3b20c](https://github.com/tutods/lib/commit/ac3b20c))
- **core:** tighten secrets guard file matching ([5a1369c](https://github.com/tutods/lib/commit/5a1369c))

### ❤️ Thank You

- Daniel Sousa @TutoDS

## 0.3.8 (2026-12-28)

### 🩹 Fixes

- **core:** name only the worktree commands that exist ([190c035](https://github.com/tutods/lib/commit/190c035))
- **core:** allow wt switch --create inside Orca ([2c6cc7f](https://github.com/tutods/lib/commit/2c6cc7f))

### ❤️ Thank You

- Daniel Sousa @TutoDS

## 0.3.7 (2026-12-27)

### 🩹 Fixes

- **core:** pass a closed heredoc on without its opener ([2cac9d1](https://github.com/tutods/lib/commit/2cac9d1))
- **core:** bound a long command whose heredoc never closes ([61009e2](https://github.com/tutods/lib/commit/61009e2))
- **core:** keep the read-only guard fast on long commands ([0ab85c9](https://github.com/tutods/lib/commit/0ab85c9))
- **core:** read the raw command when a heredoc never closes ([0c20083](https://github.com/tutods/lib/commit/0c20083))
- **core:** stop reading quoted patterns as commands in the read-only guard ([cd2f3eb](https://github.com/tutods/lib/commit/cd2f3eb))
- **core:** read a data-only heredoc as data in the read-only guard ([16ff45a](https://github.com/tutods/lib/commit/16ff45a))
- **core:** stop naming the temporary directory for a ..name redirect ([b1261c7](https://github.com/tutods/lib/commit/b1261c7))

### ❤️ Thank You

- Daniel Sousa @TutoDS

## 0.3.6 (2026-12-27)

### 🩹 Fixes

- **core:** re-read a PR comment before a settle retry ([12aaeb2](https://github.com/tutods/lib/commit/12aaeb2))
- **core:** say exactly what a settle retry skips and still runs ([0c3dc0c](https://github.com/tutods/lib/commit/0c3dc0c))
- **core:** page the settle queries and check the last reply before a retry ([#1106](https://github.com/tutods/lib/issues/1106))

### ❤️ Thank You

- Daniel Sousa @TutoDS

## 0.3.5 (2026-12-27)

This was a version bump only for @tutods/plugin-core to align it with other projects, there were no code changes.

## 0.3.4 (2026-12-27)

### 🩹 Fixes

- **core:** keep the secrets guard working on an older git ([79d2107](https://github.com/tutods/lib/commit/79d2107))
- **core:** read whole-repo paths from diff in the secrets guard ([956923a](https://github.com/tutods/lib/commit/956923a))
- **core:** list files from the repo root in the secrets guard ([30ed0af](https://github.com/tutods/lib/commit/30ed0af))
- **core:** read the commit command as written in the secrets guard ([e4be4fe](https://github.com/tutods/lib/commit/e4be4fe))
- **core:** read more command forms in the secrets guard ([0805958](https://github.com/tutods/lib/commit/0805958))
- **core:** simplify the secrets guard's check before a commit ([76e4d04](https://github.com/tutods/lib/commit/76e4d04))
- **core:** tighten the secrets guard checks ([02f70eb](https://github.com/tutods/lib/commit/02f70eb))

### ❤️ Thank You

- Daniel Sousa @TutoDS

## 0.3.3 (2026-12-26)

### 🩹 Fixes

- **core:** keep the read-only guard closed without /dev/fd ([c8aeb96](https://github.com/tutods/lib/commit/c8aeb96))
- **core:** keep the read-only guard's checks working with no writable temp dir ([2a11176](https://github.com/tutods/lib/commit/2a11176))
- **core:** stop long commands from failing the read-only guard's checks open ([e9eaa57](https://github.com/tutods/lib/commit/e9eaa57))
- **core:** keep every interpreter and gh deny main has in the read-only guard ([0dc50b5](https://github.com/tutods/lib/commit/0dc50b5))
- **core:** restore main's comment and heredoc handling in the read-only guard ([e4d57f9](https://github.com/tutods/lib/commit/e4d57f9))
- **core:** keep quoted patterns nested in double-quoted substitutions blanked ([afc37b5](https://github.com/tutods/lib/commit/afc37b5))
- **core:** stop backtick heredoc false matches and deny bun formatter scripts ([017d273](https://github.com/tutods/lib/commit/017d273))
- **core:** track nested quotes and substitutions in the guard's comment cut ([36ae3e5](https://github.com/tutods/lib/commit/36ae3e5))
- **core:** keep quote state across lines and re-read shell option clusters in the guard ([bcbaffe](https://github.com/tutods/lib/commit/bcbaffe))
- **core:** close round 1 gaps in the read-only writer denies ([4e5f925](https://github.com/tutods/lib/commit/4e5f925))
- **core:** deny formatters, output-flag writers and git and gh writes in read-only agents ([f326075](https://github.com/tutods/lib/commit/f326075))

### 💅 Refactors

- **core:** name the second heredoc pass for what it does ([7504ebe](https://github.com/tutods/lib/commit/7504ebe))

### ❤️ Thank You

- Daniel Sousa @TutoDS

## 0.3.2 (2026-12-26)

### 🩹 Fixes

- **core:** match .env names in the secrets guard with one pass ([7ae75e7](https://github.com/tutods/lib/commit/7ae75e7))
- **core:** keep the secrets guard fast on long commands ([c761853](https://github.com/tutods/lib/commit/c761853))
- **core:** let the merge gate ignore tools that cannot merge ([#1112](https://github.com/tutods/lib/issues/1112))

### ❤️ Thank You

- Daniel Sousa @TutoDS

## 0.3.1 (2026-12-23)

### 🩹 Fixes

- **core:** match the guard comment to quote blanking and give the .. redirect deny a next step ([ebf380a](https://github.com/tutods/lib/commit/ebf380a))
- **core:** accept a bare assignment before a shell word in the re-read check ([f128a74](https://github.com/tutods/lib/commit/f128a74))
- **core:** keep quote blanking for substitutions and skip comments in heredoc detection ([3aca915](https://github.com/tutods/lib/commit/3aca915))
- **core:** recognise a quoted heredoc delimiter after a space ([26aa8ab](https://github.com/tutods/lib/commit/26aa8ab))
- **core:** count heredoc bodies a shell reads and ignore quoted or here-string << ([3552d88](https://github.com/tutods/lib/commit/3552d88))
- **core:** skip heredoc bodies and cover tsx, ts-node and php in the interpreter check ([739ec86](https://github.com/tutods/lib/commit/739ec86))
- **core:** blank quoted arguments before the interpreter check ([86a8127](https://github.com/tutods/lib/commit/86a8127))
- **core:** match interpreters in command position after normalizing the command ([00e2a73](https://github.com/tutods/lib/commit/00e2a73))
- **core:** deny every inline or piped interpreter script in the read-only guard ([46dd8d8](https://github.com/tutods/lib/commit/46dd8d8))
- **core:** close three write paths in the read-only agent guard ([0b42859](https://github.com/tutods/lib/commit/0b42859))

### 🎨 Styles

- **core:** keep the interpreter check comment to one line ([813ef73](https://github.com/tutods/lib/commit/813ef73))

### ❤️ Thank You

- Daniel Sousa @TutoDS

## 0.3.0 (2026-12-23)

This was a version bump only for @tutods/plugin-core to align it with other projects, there were no code changes.

## 0.2.40 (2026-12-23)

### 🚀 Features

- **workflow:** move the issue and PR on the repo's GitHub project board ([da27dd0](https://github.com/tutods/lib/commit/da27dd0))
- **core:** lay out the closing review and final comment for a quick read ([37fd231](https://github.com/tutods/lib/commit/37fd231))

### 🩹 Fixes

- **core:** move the board for a PR the loop finds open too ([0b48c9c](https://github.com/tutods/lib/commit/0b48c9c))
- **workflow:** treat a placeholder board line as absent in the board lookup ([a976488](https://github.com/tutods/lib/commit/a976488))
- **workflow:** set Done after the merge and give board discovery one rule ([1d20071](https://github.com/tutods/lib/commit/1d20071))
- **core:** number every review round in one sequence and name each closing block's source ([1070552](https://github.com/tutods/lib/commit/1070552))
- **core:** give the closing audit a source and keep release body helpers plain ([494b81d](https://github.com/tutods/lib/commit/494b81d))

### 📖 Documentation

- **core:** keep the closing round count to the skill's budget ([4b5f42e](https://github.com/tutods/lib/commit/4b5f42e))
- **core:** give the round number its own sentence ([06cec7c](https://github.com/tutods/lib/commit/06cec7c))

### ❤️ Thank You

- Daniel Sousa @TutoDS

## 0.2.39 (2026-12-23)

### 🚀 Features

- ⚠️  **core:** require the pinned ponytail marketplace ([f569822](https://github.com/tutods/lib/commit/f569822))
- **core:** run ponytail and Cloudflare's security audit in every review round ([6607976](https://github.com/tutods/lib/commit/6607976))

### 🩹 Fixes

- **core:** count security-audit findings past the gate limit as not covered ([62ae422](https://github.com/tutods/lib/commit/62ae422))
- **core:** keep low security-audit findings in the gate result ([f2f2c01](https://github.com/tutods/lib/commit/f2f2c01))
- **core:** accept a false finding as a dismissal and rebuild a partial security-audit packet ([00cf3dd](https://github.com/tutods/lib/commit/00cf3dd))
- **core:** pin ponytail in the consumer docs and keep the audit reply past the read-only guard ([95aa314](https://github.com/tutods/lib/commit/95aa314))
- **core:** make the security-audit step runnable, pin ponytail, never automerge pinned bumps ([9261945](https://github.com/tutods/lib/commit/9261945))

### 📖 Documentation

- **core:** point every install path at the pinned ponytail snippet ([049eb09](https://github.com/tutods/lib/commit/049eb09))

### ⚠️  Breaking Changes

- **core:** require the pinned ponytail marketplace  ([f569822](https://github.com/tutods/lib/commit/f569822))
  core now depends on ponytail@ponytail and security-audit.
  Add the pinned ponytail marketplace (plugins/README.md) before updating core,
  or core and its hooks stop loading.

### ❤️ Thank You

- Daniel Sousa @TutoDS

## 0.2.38 (2026-12-22)

### 🚀 Features

- **core:** post every review finding as its own comment and resolve it when settled ([bca0ede](https://github.com/tutods/lib/commit/bca0ede))

### 🩹 Fixes

- **core:** never post a second settle reply and read the newest PR comments ([006930c](https://github.com/tutods/lib/commit/006930c))
- **core:** tell a real person when a rate limit stops their submission ([8ff647c](https://github.com/tutods/lib/commit/8ff647c))
- **core:** ask for settle timing in the eval and reopen dismissed findings on their comment ([a4dccd6](https://github.com/tutods/lib/commit/a4dccd6))
- **core:** settle dismissed findings too and keep finding locations in PR comments ([cf58995](https://github.com/tutods/lib/commit/cf58995))

### 📖 Documentation

- **core:** one still-open prefix, one settle set at the end, a pr form for sub-reviewers ([c2fbe31](https://github.com/tutods/lib/commit/c2fbe31))
- **core:** keep reopened dismissals open everywhere and audit finding PR comments ([384f1d2](https://github.com/tutods/lib/commit/384f1d2))
- **core:** keep reopened dismissals open and describe finding comments in the README ([1784b3c](https://github.com/tutods/lib/commit/1784b3c))

### ❤️ Thank You

- Daniel Sousa @TutoDS

## 0.2.37 (2026-12-21)

### 🚀 Features

- **core:** route editorial changes to content reviewers ([a4376c2](https://github.com/tutods/lib/commit/a4376c2))

### ❤️ Thank You

- Daniel Sousa @TutoDS

## 0.2.36 (2026-12-20)

### 🚀 Features

- **core:** preload definition-of-done in the closing reviewer ([d4fac24](https://github.com/tutods/lib/commit/d4fac24))

### ❤️ Thank You

- Daniel Sousa

## 0.2.35 (2026-12-20)

### 📖 Documentation

- **core:** make unslop a second pass and state the drive-by rule once ([94265c8](https://github.com/tutods/lib/commit/94265c8))

### ❤️ Thank You

- Daniel Sousa

## 0.2.34 (2026-12-20)

### 🚀 Features

- **core:** one simplicity review, a knip check and a TypeScript roster row ([56b8827](https://github.com/tutods/lib/commit/56b8827))
- **core:** add a guarded sub-reviewer agent ([5ae8de4](https://github.com/tutods/lib/commit/5ae8de4))
- **core:** pin the gated merge to the reviewed commit and gate unknown bots ([71fc1a5](https://github.com/tutods/lib/commit/71fc1a5))

### 🩹 Fixes

- **core:** anchor the worktree guard to the start of a command ([c897166](https://github.com/tutods/lib/commit/c897166))
- **core:** check git config per call and deny in-place edits through xargs and find ([8a601fa](https://github.com/tutods/lib/commit/8a601fa))
- **core:** close read-only agent guard bypasses and quoted redirect false denials ([bb41915](https://github.com/tutods/lib/commit/bb41915))

### ❤️ Thank You

- Daniel Sousa

## 0.2.33 (2026-12-20)

### 🩹 Fixes

- **core:** warn at session start when jq is missing ([142e50e](https://github.com/tutods/lib/commit/142e50e))

### ❤️ Thank You

- Daniel Sousa

## 0.2.32 (2026-12-19)

This was a version bump only for @tutods/plugin-core to align it with other projects, there were no code changes.

## 0.2.31 (2026-12-18)

This was a version bump only for @tutods/plugin-core to align it with other projects, there were no code changes.

## 0.2.30 (2026-12-18)

This was a version bump only for @tutods/plugin-core to align it with other projects, there were no code changes.

## 0.2.29 (2026-12-18)

### 📖 Documentation

- **plugins:** replace the Mermaid diagrams with the generated SVGs ([4cf4638a2a](https://github.com/tutods/lib/commit/4cf4638a2a))

### ❤️ Thank You

- Daniel Sousa @TutoDS

## 0.2.28 (2026-12-18)

### 📖 Documentation

- **plugins:** add a README per plugin and move install steps to the plugins README ([a14c677759](https://github.com/tutods/lib/commit/a14c677759))

### ❤️ Thank You

- Daniel Sousa @TutoDS

## 0.2.27 (2026-12-18)

### 🚀 Features

- **core:** open with the answer when a title asks a question ([2e9d72864d](https://github.com/tutods/lib/commit/2e9d72864d))

### ❤️ Thank You

- Daniel Sousa @TutoDS

## 0.2.26 (2026-12-17)

### 🩹 Fixes

- **core:** ask for a source fact instead of a neutral description ([747c167a5b](https://github.com/tutods/lib/commit/747c167a5b))
- **core:** delete empty promotional claims instead of softening them ([7036d3b685](https://github.com/tutods/lib/commit/7036d3b685))
- **core:** make the keep and cut conditions for connectors exclusive ([a19ad42ca8](https://github.com/tutods/lib/commit/a19ad42ca8))
- **core:** keep plain links and cut only invented causes ([44214d8db6](https://github.com/tutods/lib/commit/44214d8db6))
- align the paste-ready block and tighten the writing evals ([4fd07d3533](https://github.com/tutods/lib/commit/4fd07d3533))
- **core:** mark the turn to another option and cut invented reasons ([673a2f5765](https://github.com/tutods/lib/commit/673a2f5765))

### ❤️ Thank You

- Daniel Sousa @TutoDS

## 0.2.25 (2026-12-17)

### 🚀 Features

- **core:** ban fix modes and state-changing git in agent briefs ([897515de71](https://github.com/tutods/lib/commit/897515de71))

### 🩹 Fixes

- **core:** remove worktrees with wt inside orca ([8925503017](https://github.com/tutods/lib/commit/8925503017))

### ❤️ Thank You

- Daniel Sousa @TutoDS

## 0.2.24 (2026-12-17)

### 🚀 Features

- **core:** open each bullet with the answer under a question ([da1aa75842](https://github.com/tutods/lib/commit/da1aa75842))
- **core:** check that bullets answer their lead-in ([f3ee7c2d52](https://github.com/tutods/lib/commit/f3ee7c2d52))

### ❤️ Thank You

- Daniel Sousa @TutoDS

## 0.2.23 (2026-12-16)

### 🚀 Features

- **core:** post the review of the user's own pull request on it ([ba10ae8e4a](https://github.com/tutods/lib/commit/ba10ae8e4a))

### ❤️ Thank You

- Daniel Sousa @TutoDS

## 0.2.22 (2026-12-16)

### 🚀 Features

- **core:** rerun fewer reviewers in later review rounds ([026211c8bd](https://github.com/tutods/lib/commit/026211c8bd))

### ❤️ Thank You

- Daniel Sousa @TutoDS

## 0.2.21 (2026-12-16)

### 🩹 Fixes

- **core:** shorten the unslop rule on joining sentences ([52333f08f2](https://github.com/tutods/lib/commit/52333f08f2))
- **core:** let unslop show a link without adding content ([70ddc1840f](https://github.com/tutods/lib/commit/70ddc1840f))
- **core:** stop the unslop example from adding a condition ([56b3ff59e4](https://github.com/tutods/lib/commit/56b3ff59e4))

### ❤️ Thank You

- Daniel Sousa @TutoDS

## 0.2.20 (2026-12-16)

### 🩹 Fixes

- **core:** make unslop connect sentences and check each join ([e9f8d8cca3](https://github.com/tutods/lib/commit/e9f8d8cca3))
- **core:** let unslop cut vague credits and vary repeated patterns ([6f7aed68e6](https://github.com/tutods/lib/commit/6f7aed68e6))

### ❤️ Thank You

- Daniel Sousa @TutoDS

## 0.2.19 (2026-12-16)

### 🚀 Features

- **core:** make unslop check that facts survive a rewrite ([f9dbb4a6c3](https://github.com/tutods/lib/commit/f9dbb4a6c3))

### ❤️ Thank You

- Daniel Sousa @TutoDS

## 0.2.18 (2026-12-16)

### 🚀 Features

- **plugins:** cover gaps in consent, forms, migrations and test evidence ([7c936d1dc7](https://github.com/tutods/lib/commit/7c936d1dc7))

### ❤️ Thank You

- Daniel Sousa @TutoDS

## 0.2.17 (2026-12-15)

### 🚀 Features

- **plugins:** use one review table for every repo, find repo rules and group findings by severity ([7d42b35dea](https://github.com/tutods/lib/commit/7d42b35dea))

### ❤️ Thank You

- Daniel Sousa @TutoDS

## 0.2.16 (2026-12-15)

### 🚀 Features

- **plugins:** fold shared review, walk and planning rules into the plugins ([e2bf3170e3](https://github.com/tutods/lib/commit/e2bf3170e3))
- **plugins:** give the review loop default sub-review rows per installed plugin ([518460d61c](https://github.com/tutods/lib/commit/518460d61c))
- **plugins:** post review rounds as GitHub reviews with a thread per finding ([43a8edb7b6](https://github.com/tutods/lib/commit/43a8edb7b6))

### 🩹 Fixes

- **plugins:** block field and input writes through gh api for read-only agents ([671c86b05d](https://github.com/tutods/lib/commit/671c86b05d))

### ❤️ Thank You

- Daniel Sousa @TutoDS

## 0.2.15 (2026-12-15)

### 🚀 Features

- **plugins:** support stacked pull requests in the review loop and merge gate ([1146c3088f](https://github.com/tutods/lib/commit/1146c3088f))
- **plugins:** stop rules, stale-ready check and Orca worktrees in the review loop ([1a4adccc41](https://github.com/tutods/lib/commit/1a4adccc41))

### ❤️ Thank You

- Daniel Sousa @dsousa-mindera

## 0.2.14 (2026-12-15)

### 🚀 Features

- **plugins:** speed up and harden the review loop ([6d09781551](https://github.com/tutods/lib/commit/6d09781551))

### 🩹 Fixes

- **plugins:** let read-only agents run git stash list and worktree list ([2569c359a9](https://github.com/tutods/lib/commit/2569c359a9))

### ❤️ Thank You

- Daniel Sousa @dsousa-mindera

## 0.2.13 (2026-12-15)

### 🩹 Fixes

- **plugins:** add evals for every plugin and apply two skill authoring fixes ([#944](https://github.com/tutods/lib/pull/944))

### ❤️ Thank You

- Daniel Sousa
- Daniel Sousa @TutoDS

## 0.2.12 (2026-12-15)

### 🩹 Fixes

- **plugins:** repoint unslop at pt-pt, shorten descriptions, drop the rslib skill ([#938](https://github.com/tutods/lib/pull/938))

### ❤️ Thank You

- Daniel Sousa

## 0.2.11 (2026-12-14)

### 🚀 Features

- **core:** add environment and language rules ([#923](https://github.com/tutods/lib/pull/923))

### ❤️ Thank You

- Daniel Sousa

## 0.2.10 (2026-12-14)

### 🚀 Features

- **plugins:** add web-seo skill and content plugin ([#929](https://github.com/tutods/lib/pull/929))

### ❤️ Thank You

- Daniel Sousa

## 0.2.9 (2026-12-14)

This was a version bump only for @tutods/plugin-core to align it with other projects, there were no code changes.

## 0.2.8 (2026-12-14)

This was a version bump only for @tutods/plugin-core to align it with other projects, there were no code changes.

## 0.2.7 (2026-12-12)

### 📖 Documentation

- **plugins:** add server routes and a few missing rules ([#911](https://github.com/tutods/lib/pull/911))

### ❤️ Thank You

- Daniel Sousa

## 0.2.6 (2026-12-12)

### 🩹 Fixes

- **core:** ignore quoted text in the package manager guard ([#908](https://github.com/tutods/lib/pull/908))
- **biome-config:** skip components/ui in strict rules ([#906](https://github.com/tutods/lib/pull/906))

### ❤️ Thank You

- Daniel Sousa

## 0.2.5 (2026-12-12)

### 📖 Documentation

- **plugins:** fix skill wording found in a second adoption ([#900](https://github.com/tutods/lib/pull/900))

### ❤️ Thank You

- Daniel Sousa

## 0.2.4 (2026-12-12)

### 🩹 Fixes

- **core:** follow the repo's pull request template ([#898](https://github.com/tutods/lib/pull/898))

### ❤️ Thank You

- Daniel Sousa

## 0.2.3 (2026-12-11)

### 🩹 Fixes

- **plugins:** close gaps found while adopting the plugins in a repo ([#896](https://github.com/tutods/lib/pull/896))

### ❤️ Thank You

- Daniel Sousa

## 0.2.2 (2026-12-10)

This was a version bump only for @tutods/plugin-core to align it with other projects, there were no code changes.

## 0.2.1 (2026-12-10)

### 🚀 Features

- **core:** add the web-security skill ([#879](https://github.com/tutods/lib/pull/879))

### ❤️ Thank You

- Daniel Sousa

## 0.2.0 (2026-12-10)

### 🚀 Features

- ⚠️  add the workflow plugin ([#875](https://github.com/tutods/lib/pull/875))

### ⚠️  Breaking Changes

- add the workflow plugin  ([#875](https://github.com/tutods/lib/pull/875))
  core:implement-spec is gone. Install workflow@tutods and use workflow:build-issue."
  M	.claude-plugin/marketplace.json
  M	README.md
  D	plugins/core/skills/implement-spec/SKILL.md
  M	plugins/core/skills/review-loop/SKILL.md
  A	plugins/workflow/.claude-plugin/plugin.json
  A	plugins/workflow/package.json
  A	plugins/workflow/skills/build-issue/SKILL.md
  A	plugins/workflow/skills/issue-rules/SKILL.md
  A	plugins/workflow/skills/pr-review/SKILL.md

### ❤️ Thank You

- Daniel Sousa

## 0.1.1 (2026-12-10)

### 🚀 Features

- add the tutods plugin marketplace ([#872](https://github.com/tutods/lib/pull/872))

### ❤️ Thank You

- Daniel Sousa