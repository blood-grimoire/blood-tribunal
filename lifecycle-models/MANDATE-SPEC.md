# The mandate model — human-readable specification

This document defines the intended behavior of a Blood Covenant mandate.
The TLA+ specification in `mandate.tla` defines the same behavior in formal form.
The Blood model in `mandate.blood` defines the same behavior for `pkg/verify` exploration.
Equivalence means the same permitted decisions and the same state changes.
Equivalence does not mean identical internals, identical error messages, or identical execution steps.
This document is a specification.
No enforcement framework stands built from it.
No spell changes because of it.
The signing boundary does not move because of it.

## The mandate

A mandate is a bounded grant of execution authority.
One principal holds the mandate.
One account stands under the mandate.
One network bounds the mandate.
The mandate names the operations the principal may request.
An allowance bounds the total authority of the mandate.
The allowance is a cumulative bound.
The bound covers authority in use and authority already spent.

## The parts of the model

| Part | Meaning |
|---|---|
| Principal | The one identity permitted to request execution. |
| Account | The account under the mandate. |
| Network | The permitted ledger. |
| Operations | The permitted transaction types. |
| Allowance | The maximum cumulative expenditure. |
| Reserved | Authority committed to pending operations. |
| Consumed | Authority already used. |
| Expiry | The end of mandate validity. |
| Status | Active, revoked, or expired. |
| Approval identifier | The unique binding that protects against replay. |
| Kill-switch state | Whether new execution is permitted. |

The finite instance fixes the small values.
The allowance is 3 units.
The expiry stands at ledger time 2.
Two approval slots stand open.
Each approval binds one of two abstract transactions.
Each approval carries an amount of 1 or 2 units.
The instance is small so a checker can explore the whole space.
The rules do not depend on the small values.

## Approvals

An approval is a single-use grant for one operation.
The approver issues an approval.
Each approval binds one transaction digest.
Each approval binds one amount.
Each approval binds the policy version in force at issue.
An approval stands in one state at a time.
The states are unused, issued, reserved, consumed, stale, and spent.
A consumed approval is terminal.
A consumed approval never authorizes again.
A spent approval is terminal.
A spent approval never authorizes again.
A stale approval never authorizes.
An approval becomes stale when the policy changes after its issue.

## The lifecycle

The mandate begins active.
The approver issues approvals while the mandate stands live.
The principal reserves an approval to commit its amount to a pending operation.
A reservation is atomic.
The reservation moves the amount from free authority to reserved authority in one step.
The operation then reaches an outcome.
The outcome is unknown until evidence arrives.
A success outcome lets the reservation commit.
A commit moves the amount from reserved authority to consumed authority.
A failure outcome lets the reservation release.
A release returns the amount to free authority and returns the approval to issued.
An unknown outcome restores nothing.
Authority under an unknown outcome stays reserved.
An approval can cross the signing commitment while its outcome stands unknown.
The crossing is a step of its own, and the approval carries the crossing from then on.
A failure that arrives before the crossing releases, as above.
A failure that arrives after the crossing spends the approval instead.
A spend returns the amount to free authority.
A spend never returns the approval.
Restoring an amount and restoring an approval are separate acts.
The crossing itself requires the mandate to stand live at the commitment point.
A stop requested, a stop applied, a revocation, or expiry each prevent a new crossing, exactly as they prevent a new grant.
A success outcome can only follow the crossing.
Failure may be known before the crossing; success may not, because an operation that was never committed to signing has no success to report.
A commit therefore requires both the success outcome and the crossing.
These two rules stand added by the repair of 2026-12-28, on the closure review's finding that the refined model permitted both violations.

## The stops

The operator can revoke the mandate.
Revocation is immediate.
The operator can request the kill switch from any active state.
A requested stop prevents new grants from the moment of the request.
The stop completes as its own later step.
A stop does not reverse an operation that a reservation already committed.
A reservation granted before a stop can still reach the outcomes that remain open to it: a failure, a release, or continued uncertainty.
It cannot newly cross the signing commitment after the stop takes effect, and so it cannot reach a success.
The model distinguishes new authority from authority already committed.
This distinction is a rule of the model, not an accident of it.

## Expiry

Time advances in ticks.
The mandate expires when time reaches the expiry.
Expiry prevents new grants.
Expiry does not reverse a committed reservation.

## Policy change

The operator can change the policy.
A policy change lands only between operations.
No reservation may stand open at a policy change.
Approvals issued under the old policy become stale at the change.
A stale approval needs new authorization under the new policy.
The change never widens an approval.

## Restart, crash, and recovery

A restart clears volatile session state.
A restart never changes reserved authority.
A restart never changes consumed authority.
A restart never changes an approval.
A crash takes the service down and clears the session.
Recovery restores the service when the recovery condition stands satisfied.
The recovery condition, once satisfied, stays satisfied.
The model treats recovery evidence as monotone.
A world where the condition withdraws is a different model.
Recovery restores service only.
Recovery never restores spent authority.

## Trust boundaries and assumptions

The model trusts the approver to issue approvals.
The model trusts the evidence that resolves an outcome.
The model does not define how evidence authenticates.
The model does not define how an approval authenticates at a signing boundary.
The approval envelope of BG-12 defines that binding as a separate requirement.
The model takes no position on cryptography.
The model takes no position on serialization.
Those functions furnish verified inputs to a policy system.
This model establishes one thing only.
Authority cannot expand beyond the mandate.
