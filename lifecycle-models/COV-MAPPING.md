# COV mapping — the mandate model against the addendum requirements

The addendum names twelve safety requirements, COV-S01 to COV-S12, and four liveness requirements, COV-L01 to COV-L04.
This document maps each requirement to the invariant, property, or construction that carries it in the mandate model.
The model stands in two forms.
The Blood form stands in `mandate.blood` and stands checked by `pkg/verify` exploration.
The TLA+ form stands in `mandate.tla` and stands written for the reference TLC.
Equivalence means the same permitted decisions and the same state changes.
A requirement the model cannot yet express stands named as a gap, with the reason.
No requirement stands silently dropped.

## Safety

| Requirement | Carried by | Form |
|---|---|---|
| COV-S01 — a consumed approval cannot execute again | The approval state machine. Consumed is terminal. No transition leaves the consumed state. Commit requires the reserved state. The commits counter stands checked at most 1. | Blood check `COV-S04`, commits clause. TLA+ invariant `SingleConsume`. |
| COV-S02 — reserved plus consumed never exceeds the allowance | The accounting bound. | Blood check `COV-S02`. TLA+ invariant `AllowanceBound`. |
| COV-S03 — the executed transaction equals the approved transaction | The commit transition names the approval. The approval carries its transaction. No transition substitutes a transaction. The TLA+ form records each committed transaction in the `executed` history variable and checks each entry against a consumed approval. | Blood: by construction. TLA+: by construction, and checked by invariant `BoundExecution`. |
| COV-S04 — an approval authorizes at most one execution | The commits counter and the terminal consumed state. | Blood check `COV-S04`. TLA+ invariant `SingleConsume`. |
| COV-S05 — the policy identity consumed at execution equals the identity in force at authorization | The approval binds the policy version at issue. A reservation under a different version refuses. A policy change stales issued approvals and cannot land while a reservation stands open. A reserved approval therefore always stands under the current version. | Blood guard and check `COV-S08`. TLA+ invariant `CurrentPolicyReserved`. Carried at the version level only. See the gaps. |
| COV-S06 — expiry, revocation, and the kill switch prevent new authority, and a committed reservation can complete | Both grant transitions, issue and reserve, stand behind the liveness guard. The guard checks active status, the kill switch, a pending stop, and the clock. A grant outside the guard raises the recorded defect code. Commit, release, and resolve carry no liveness guard, so a reservation granted before a stop can still reach its outcome. The pending-stop clause stands added by the refinement of 2026-12-27. | Blood check `mandate.grant_discipline`. TLA+ invariant `NoBadGrant`. |
| COV-S07 — an unknown outcome never restores authority, and consumed implies success | Reserved authority returns only through a release. A release requires a failed outcome and no signing crossing. A commit requires a success outcome. A failed outcome after the crossing spends the approval instead: the amount returns, the approval does not. The crossing split stands added by the refinement of 2026-12-27. | Blood checks `COV-S07` and `COV-S04`, outcome clause, with `mandate.crossing_discipline`. TLA+ invariants `Accounting` and `ConsumeNeedsSuccess`, with `CrossingDiscipline` and `SpentIsFailedCrossed`. |
| COV-S08 — a policy change cannot widen authority and requires re-authorization | The change requires zero open reservations. The change stales every issued approval. A stale approval never reserves. | Blood check `COV-S08`. TLA+ invariant `CurrentPolicyReserved`. |
| COV-S09 — no agent transition raises the allowance, a limit, an expiry, or a cap | No sound transition writes the allowance after initialization. The defect model adds an agent raise action, and the checker catches it. | Blood check `COV-S09`. TLA+ invariant `AllowanceFixed`. |
| COV-S10 — the network identity binds the authorization | Not carried. See the gaps. | Gap. |
| COV-S11 — a restart or a replay restores no spent or reserved authority | Restart touches only the volatile session variable. Crash clears only the session. Neither transition writes reserved authority, consumed authority, or an approval. The accounting and single-consume invariants stand checked across the full exploration, which includes restart and crash steps. | Blood: construction, netted by checks `COV-S02` and `COV-S04`. TLA+: construction, netted by invariants `Accounting` and `SingleConsume`. |
| COV-S12 — a reservation is atomic | A reservation is one transition. The transition checks the bound and moves the amount in the same step. No intermediate state exists. An interrupted reservation would appear as a state that breaks the bound or the accounting equality, and no such state stands reachable. | Both forms: by construction, netted by the bound and accounting checks. |

One naming note stands on the record.
The Blood model checks the consume-side clauses of COV-S04 and COV-S07 under the single invariant name `COV-S04`.
The TLA+ form separates the clauses as `SingleConsume` and `ConsumeNeedsSuccess`.
The clauses checked are the same.
The names differ.

## Liveness

| Requirement | Carried by | Form |
|---|---|---|
| COV-L01 — a stop can be initiated from every reachable active state | The request-stop guard is exactly the requirement condition: active, not killed, no stop pending. The Blood audit walks every explored state and counts zero failures. The audit counts stand in the tribunal record. | Blood: enabledness audit over the full explored space. TLA+: by construction of the `RequestStop` guard. |
| COV-L02 — a stop, once initiated and fairly scheduled, takes effect | The apply-stop transition is the only step that clears a pending stop, and it sets the kill switch. | Blood: one-step audit over the explored space. TLA+: property `StopLive` under weak fairness on `ApplyStop`. |
| COV-L03 — an unknown outcome eventually resolves under fairness | Both resolve transitions stand enabled from every reserved state with an unknown outcome. | Blood: one-step audit over the explored space. TLA+: property `OutcomeLive` under weak fairness on `Resolve`. |
| COV-L04 — the service recovers when every recovery condition stands satisfied | The recover transition stands enabled from every down state with the recovery condition satisfied. The model treats the recovery condition as monotone. A satisfied condition does not withdraw. | Blood: one-step audit over the explored space. TLA+: property `RecoveryLive` under weak fairness on `Recover`, with the monotonicity assumption stated in the specification. |

The Blood form audits liveness one step at a time over the explored space.
The Blood form does not check temporal properties.
The TLA+ form carries the temporal properties.
The tribunal record states which checker ran which form.

## The refinement of 2026-12-27

Astra's GATE-0 review named three differences between this model and the framework it specifies, COV-G01 to COV-G03.
The adoption of that review refined the model.
The full record stands in `REFINEMENT-2026-12-27.md` in this folder.

COV-G01 stands a framework obligation, not a model change.
The model's `Live` condition speaks of mandate state only.
Principal authentication, service availability, durable-store availability, and session conditions stand enforced by the framework, outside the model.
No verdict of this case stands cited as proof of those controls.

COV-G02 stands adopted into the model.
A durably accepted stop request blocks new grants at once.
The liveness guard in both forms excludes a pending stop, and the bad-grant discipline names the grant `stop`.
Defect 8 removes the clause, in both forms, and the checker catches the removal.

COV-G03 stands adopted into the model.
Each approval carries a crossing flag, set by the sign-commit step while its outcome stands unknown.
A failure before the crossing releases the approval.
A failure after the crossing spends it, through the forfeit step: the amount returns, the approval never does.
Defect 9 makes the forfeit step restore the approval under a standing crossing, in both forms, and the crossing discipline catches it.

The conformance result of Milestone 4 stands scoped to the model before this refinement.
The refined model carries its own figures, in the refinement record.

## Gaps

**COV-S10 stands not yet expressible in the small model.**
The model holds one network by construction.
The network is a constant of the instance, not a variable.
A second network would double the instance to state a property whose content is the same checks under a second index.
The binding of network identity into the approval artifact does not stand open.
Property 5 of the tribunal binds the network identity as a field of the approval envelope, and a mutation of that field breaks the binding.
The lifecycle model itself carries no network variable.
A two-network instance is future work, and the requirement stands open until that instance stands checked.

**COV-S05 stands carried at the version level only.**
The model binds a policy version, a small integer.
The requirement names an authenticated policy digest.
The model takes no position on cryptography, by design.
Digest identity belongs to the approval envelope of BG-12.
Property 5 binds the policy identifier and its digest as envelope fields, and mutations of either field break the binding.
The lifecycle half of COV-S05 — no execution under a version other than the version at authorization — stands carried in full.

**The model speaks only of its own parts.**
Authentication of the approver, authentication of outcome evidence, and the signing boundary stand outside the model.
The human-readable specification states those assumptions.
A framework that implements this model must still satisfy FQ-01 to FQ-08 and the SUB battery of the framework requirements record.
This model is a specification.
Nothing in this folder enforces it.
