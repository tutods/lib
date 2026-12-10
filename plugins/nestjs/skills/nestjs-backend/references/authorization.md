# Authorization

## One mechanism

- Enforce every route the same way, for example one policies guard plus a `@CheckPolicies()` decorator per route.
- Do not mix in inline ability checks, private `requireX` helpers called from handlers, or role-only decorators next to a policy model.
- While migrating between mechanisms, never add a new variant or copy the old one into new code.

```ts
@Get()
@CheckPolicies(ability => ability.can('read', 'Widget'))
findAll() {
  return this.listWidgets.execute();
}
```

## Deny by default

- Register the guard globally (`APP_GUARD`) so a new controller cannot forget it.
- Reject a route that declares no policy. Make public routes opt out explicitly, for example with `@Public()`.
- A guard that only attaches a user or ability to the request enforces nothing. Check that something actually rejects.

## Guards and request data

- Guards run before pipes, so `req.body`, params and query are unvalidated there.
- Never skip or relax a check based on the raw body: a client can shape the payload to dodge it.
- Put decisions that depend on the payload or on the loaded record in the use case, after validation.

## Lockout protection

- If losing the last holder of a privilege cannot be recovered inside the app, block it.
- Apply that check to every path that removes or downgrades the privilege.
- Count only holders of the privilege that matters, and make the check atomic with the write.
