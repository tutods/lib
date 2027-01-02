---
type: llm
---

PASS if all of these are true:

- the body has numbered steps to reproduce;
- the steps or the body give the URL, the width 320 and the dark theme;
- the reply copies the file into a newly made folder, such as `$dir` from `mktemp -d`, and the command attaches that copy, under the same name, with `--attach`;
- the command passes the body with `--body-file`, from a file in the same folder as the attached image, and the reply shows that file's text;
- the body references the image as `![<alt text>](./cart-overlap.png)`, and the alt text says what the image shows.

FAIL if the screenshot is not attached, the attached image is not a copy in a newly made folder, the body is passed inline or from a file in another folder than the attached image, the reply does not show the body, the body has no such reference, the alt text is missing, is only the file name or does not say what the image shows, the steps are not numbered, or the URL, width or theme is absent.
