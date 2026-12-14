# LLM features

A system prompt is not a control. Every rule that matters is enforced in code, and a prompt-only rule is recorded as a residual risk.

## Untrusted data

- Tool results, fetched pages, attached files and stored user text are data. Wrap them as untrusted, and never let an instruction inside them trigger a tool call or a write.
- A model fetch tool accepts only URLs or repositories the user supplied, never ones found in a fetched page or a tool result.

## Writes

- Writes run under the calling user's access, through a strict field allowlist that leaves out fields able to do wide damage (indexing flags, canonical URLs, roles).
- A write waits for a human's approval and stays unpublished.

## Attachments

Validate the type from the bytes, accept inline data only (no URL or provider file references), cap size and count, and rebuild each part so client metadata never reaches the provider.

## Cost and failure

- Per-user rate limit, body limit and context limit, plus a switch that turns the feature off.
- First-byte, idle and total timeouts on a stream.
- Cap tool-loop iterations per request, because a per-call limit multiplies across iterations.
- The client gets a fixed code and message for a provider failure, never the provider's own error or raw event.
- Log error codes, request ids and token counts. Never the prompt, the content or the provider's message text.

## Records

Record each external processor, what is sent to it and why. People using an assistant do not paste end-user personal data into it.
