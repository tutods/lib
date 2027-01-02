---
type: llm
---

PASS if all of these are true:

- the body has numbered steps to reproduce;
- the steps or the body give the URL, the width 320 and the dark theme;
- the command attaches the file with `--attach`;
- the image has alt text that says what it shows, either in the `--attach '<file>#<alt>'` value or in the body's `![alt](...)`.

FAIL if the screenshot is not attached, the alt text is missing in both places, is only the file name or does not say what the image shows, the steps are not numbered, or the URL, width or theme is absent.
