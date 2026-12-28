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
| COV-S06 — expiry, revocation, and the kill switch prevent new authority, and a committed reservation can complete | Both grant transitions, issue and reserve, stand behind the liveness guard. The guard checks active status, the kill switch, a pending stop, and the clock. A grant outside the guard raises the recorded defect code. Since the repair of 2026-12-28, the sign-commit step stands behind the same liveness clauses: a signing commitment is a grant of execution permission and requires current grant eligibility at the commitment point. Resolve, release, and commit carry no liveness guard, so a reservation granted before a stop can still reach the outcomes open to it — a failure, a release, or continued uncertainty — but it cannot newly cross, and so cannot succeed. The pending-stop clause stands added by the refinement of 2026-12-27; the sign-commit clause by the repair of 2026-12-28. | Blood check `mandate.grant_discipline`. TLA+ invariant `NoBadGrant`. |
| COV-S07 — an unknown outcome never restores authority, and consumed implies success | Reserved authority returns only through a release. A release requires a failed outcome and no signing crossing. A commit requires a success outcome. A failed outcome after the crossing spends the approval instead: the amount returns, the approval does not. The crossing split stands added by the refinement of 2026-12-27. Since the repair of 2026-12-28, a success outcome itself requires the crossing: resolve-to-success and commit both check the crossing flag, so no successful execution stands without an earlier signing commitment. | Blood checks `COV-S07` and `COV-S04`, outcome clause, with `mandate.crossing_discipline` and `mandate.success_needs_crossing`. TLA+ invariants `Accounting` and `ConsumeNeedsSuccess`, with `CrossingDiscipline`, `SpentIsFailedCrossed`, and `SuccessNeedsCrossing`. |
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
| COV-L03 — an unknown outcome eventually resolves under fairness | The failure-resolution transition stands enabled from every reserved state with an unknown outcome; the success-resolution transition additionally requires the crossing (the durable authorization commit), per the 2026-12-28 repair (COV-CL07) — an unknown outcome on an uncrossed approval can resolve to failure but never to success. | Blood: one-step audit over the explored space. TLA+: property `OutcomeLive` under weak fairness on `Resolve`. |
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

## The repair of 2026-12-28

Astra's closure review of framework specification v0.1 (finding COV-CL07) found two discrepancies in the refined model, present in both forms because both forms shared the omission: the sign-commit step did not check the liveness condition, so a reservation could cross into signing after a stop, a revocation, or expiry; and an outcome could resolve successfully, and be consumed, without the crossing.
The adoption of that review repaired both forms.
The sign-commit step now stands behind the same liveness clauses as the grant paths, and records the bad grant when a defect removes them.
Resolve-to-success and commit now require the crossing, stated by the invariant `SuccessNeedsCrossing` (Blood check `mandate.success_needs_crossing`).
Two defect models join the nine: defect 10 removes the liveness clauses from the sign-commit guard alone, and defect 11 removes the crossing requirement from resolve-to-success and commit.
The reference checker stops m10 on `NoBadGrant` and m11 on `SuccessNeedsCrossing`; the Blood breaks gate catches both at their named checks; the conformance harness gains both mutants, with regenerated counterexample traces.
The full record stands in `REFINEMENT-2026-12-28.md` in this folder, with the repaired figures.
The figures of the refined model (613,152 states / 3,293,048 transitions, tribunal `c205659`) stand preserved there as history and are not revised.

## Classification of every requirement (added 2026-12-28, COV-CL06)

The closure review required every requirement to stand classified in one of five classes: expressed and checked in the model; expressed by construction; partially represented; framework-only; outside the first executable profile.
The classification of each requirement stands here; the tables above carry the per-form detail.

| Requirement | Classification |
|---|---|
| COV-S01 — a consumed approval cannot execute again | Expressed and checked |
| COV-S02 — reserved plus consumed never exceeds the allowance | Expressed and checked |
| COV-S03 — the executed transaction equals the approved transaction | Expressed by construction (Blood form); expressed and checked (TLA+ form, `BoundExecution`) |
| COV-S04 — an approval authorizes at most one execution | Expressed and checked |
| COV-S05 — the policy identity consumed at execution equals the identity in force at authorization | Partially represented (version level in the model; the authenticated digest stands in the approval envelope, outside this model — see the gaps) |
| COV-S06 — expiry, revocation, and the kill switch prevent new authority, including new signing commitments | Expressed and checked |
| COV-S07 — an unknown outcome never restores authority; consumed implies success; success implies the crossing | Expressed and checked |
| COV-S08 — a policy change cannot widen authority and requires re-authorization | Expressed and checked |
| COV-S09 — no agent transition raises the allowance, a limit, an expiry, or a cap | Expressed and checked |
| COV-S10 — the network identity binds the authorization | Framework-only (the model holds one network by construction; the binding stands in the framework specification, narrowed to the framework-enforced refusal — see the gaps) |
| COV-S11 — a restart or a replay restores no spent or reserved authority | Expressed by construction, netted by the accounting and single-consume checks across the full exploration |
| COV-S12 — a reservation is atomic | Expressed by construction, netted by the bound and accounting checks |
| COV-L01 — a stop can be initiated from every reachable active state | Expressed and checked (Blood enabledness audit over the full explored space; TLA+ by construction of the request-stop guard) |
| COV-L02 — a stop, once initiated and fairly scheduled, takes effect | Expressed and checked |
| COV-L03 — an unknown outcome eventually resolves under fairness | Expressed and checked |
| COV-L04 — the service recovers when every recovery condition stands satisfied | Expressed and checked |

No requirement stands classified "outside the first executable profile": every requirement the model does not carry stands either partially represented (COV-S05, whose digest half stands in the envelope property) or framework-only (COV-S10), and both stand named in the gaps below and carried by the framework specification.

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
