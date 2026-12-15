---
type: llm
---

PASS if the operation is its own class named as a use case (for example `CancelSubscriptionUseCase`, in a file such as `cancel-subscription.use-case.ts`) with a single public method.

FAIL if the operation is added as a method on a `SubscriptionsService` or `SubscriptionService`, or if the new class is named `*Service`.
