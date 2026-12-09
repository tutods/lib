# Logging and PII

## Logger

- Use the application logger (Nest `Logger` backed by the configured transport, such as pino). `console.*` bypasses redaction, including inside third-party auth or library callbacks.
- Do not write log lines that look like audit entries. Audit records go through the audit mechanism.

## What never gets logged

- Passwords, tokens, API keys, session ids.
- Verification, reset or signed URLs.
- Emails, phone numbers, names and other PII. Log internal ids.
- Truncating a token while logging a URL that contains it redacts nothing. Drop every field derived from the secret.

## Encrypted fields

- A field decrypted for a response must not flow into logs or audit snapshots. Interceptors that persist handler results are the usual leak.
- Add it to the redaction list or strip it before it is recorded.

## Redaction

- Match nested paths (`request.body.email`), not only root keys.
- Redact in every environment.
- Check environment conditions point the right way: stack traces useful in development must not be the ones production exposes.
- Test redaction against a realistic nested payload.
