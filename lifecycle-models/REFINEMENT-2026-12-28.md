# Repair record — the mandate lifecycle model, 2026-12-28

**Authority:** Astra's closure review of framework
specification v0.1 (finding COV-CL07, GATE-0 item G0-13),
adopted by Mike's ruling of 2026-12-28 ("green light on
adoption build v2"); adoption record in the Grimoire book,
`strategy/ASTRA-COVENANT-CLOSURE-REVIEW-ADOPTION-2026-12-28.md`.
This record is the repair's evidence for G0-13 and for the
model half of G0-11.

**Scope discipline.** The refined model's figures
(613,152 states / 3,293,048 transitions; mutants 9/9;
tribunal `c205659`) stand preserved in
`REFINEMENT-2026-12-27.md` as historical evidence for that
revision and are not revised by this record. The repaired
model carries its own figures, below, computed the same
way. The Milestone 4 conformance result remains scoped to
the pre-refinement model, as before.

## What the closure review found

Two discrepancies, present in both model forms because
both forms shared the omission — which is why the
refinement round's conformance result, computed over the
two forms agreeing with each other, did not catch either:

1. **The sign-commit step did not check liveness.**
   `Issue` and `Reserve` stood behind `Live`; `SignCommit`
   checked only reserved, outcome unknown, and not yet
   crossed. A reservation made while the mandate stood
   live could therefore cross into signing after a pending
   stop, an applied stop, a revocation, or expiry —
   the exact grants COV-G02's refinement existed to block,
   arriving one step later by another door.
2. **A success needed no crossing.** An outcome could
   resolve successfully while the crossing flag stood
   false, and `Commit` required the success but not the
   crossing — so the model could represent a successful
   executed operation that never had a signing commitment.

## What changed

**The commitment guard (both forms).** `SignCommit` now
requires `Live` — current grant eligibility at the
commitment point. In the Blood form the step stands behind
a dedicated guard carrying the same liveness clauses as
the grant guards (status, kill, pending stop, expiry,
each removable by its own defect exactly as in the grant
guards, mirroring the shared `Live` of the TLA+ form),
and, like issue and reserve, it records the bad grant when
a defect lets it fire outside the guard — the sound guard
makes every nonzero code unreachable. Pending stop,
applied stop, revocation, and expiry each block a new
commitment; a reservation that never crossed can still
resolve to failure, release, or continued uncertainty, and
a committed operation is untouched, as COV-I06 requires.

**Success requires the crossing (both forms).**
Resolve-to-success now requires the crossing flag, and
`Commit` requires it independently, so consumption states
the requirement at both points the review named. A failure
may still be known before the crossing — that is the
COV-G03 release path, unchanged. The property stands as a
named invariant: `SuccessNeedsCrossing` in the TLA+ form
(added to `mandate.cfg`), `mandate.success_needs_crossing`
in the Blood check.

**Two new defect models (both forms).** **Defect 10**
removes the liveness clauses from the sign-commit guard
alone — the review's omission, isolated. **Defect 11**
removes the crossing requirement from resolve-to-success
and commit. Each exists so the guard it removes is tested
independently: the pre-existing defect 8 (pending stop
removed from the grant condition) could not establish that
the commitment step checks the condition, exactly as the
review observed.

**Consequential updates.** `MANDATE-SPEC.md` states the
two rules and corrects its stop paragraph (a reservation
granted before a stop reaches the outcomes open to it —
failure, release, uncertainty — not a success).
`COV-MAPPING.md` updates the COV-S06 and COV-S07 rows and
gains the complete five-class classification of S01–S12
and L01–L04 required by COV-CL06. The liveness audit in
`mandate_tests.blood` was updated to the repaired
semantics, disclosed here: it now audits a success
resolution as enabled exactly when the approval has
crossed, and a failure resolution as enabled from every
unknown state — both directions, so a missing success and
a stray success each fail the audit. A directed scenario
test states the repair at the instance's scale (commitment
refused after a requested stop, an applied stop, a
revocation, and expiry; success refused before the
crossing; the crossed path committing end to end).

## The repaired figures

Reference checker (TLC, full repaired model, invariants
and temporal properties): **no error found** — 2,070,705
states generated, 400,896 distinct states (the count
includes the `executed` history variable), search depth
20.

Canonical extraction (no-history variant, `executed`
projected out, the established method unchanged):
**398,304 states; 2,059,688 transitions; 0 terminal
states.** State digest: sum 671490258953201552, xor
9541415919764024384 (set fingerprint `83ee833a…`).
Transition digest: sum 7786054571481793888, xor
4917917650478974272 (set fingerprint `10de341a…`).
Per-action digests stand in the extraction
(`conformance/runs/repair-nohist-inv.json` in the Tribunal
experiment environment) and in the Blood conformance
test's asserted constants.

Full-model extraction (with `executed`, 400,896 nodes and
2,070,704 edges before projection): **agrees with the
no-history extraction exactly** — state, transition, and
terminal digests equal, and every per-action digest equal.

Blood side: the sound model **Proved** at 398,304 states /
2,059,688 edges (P6 assertions, updated in place) — the
counts agree with the reference extraction. The
conformance test asserts the extraction's digests as
constants and the Blood exploration **agrees at state,
transition, and per-action level** (all seventeen action
classes; terminal states 0 on both sides).

Mutants: the reference checker stops each of the eleven
TLA+ mutants on its named invariant — m1–m9 as before
(m3, commit-any-outcome, still on `ConsumeNeedsSuccess`;
its anchor in the generator was updated for the new
crossing conjunct in `Commit`); **m10
(sign-commit-without-live) on `NoBadGrant`**; **m11
(success-without-crossing) on `SuccessNeedsCrossing`**.
The Blood breaks gate catches all eleven defect models at
their named checks (m10 → `mandate.grant_discipline`,
m11 → `mandate.success_needs_crossing`). The conformance
explorations gain transitions into violating states on all
eleven. Counterexample traces for all eleven stand
regenerated from the repaired model and replay in the
conformance trace tests — m10's trace is four steps
(issue, reserve, revoke, sign-commit: the commitment
landing after the revocation, bad-grant `revoke` recorded);
m11's is three (issue, reserve, resolve-success: a success
standing with the crossing flag false, the exact shape the
new invariant forbids).

Full Tribunal suite: **184/184 tests pass**, run with the
verdict cache bypassed and a raised per-test timeout —
the 179 of the previous baseline plus the five this repair
adds (the directed repair scenario, two conformance mutant
explorations, two trace replays). No test in the run
timed out; no timeout is recorded as a verdict anywhere in
this record.

One correction to this record's own first filing, entered
the same day: the suite's first full run after the repair
returned **183/184** — regression witness W3
(`regression-witnesses/witnesses_tests.blood`) still
pinned the pre-repair path, resolving an approval to
success with no crossing, and the repaired model refused
it, exactly as the repair requires. The witness was
amended to the repaired semantics — it now asserts that
the uncrossed success refuses, then crosses and resolves —
and the suite was re-run in full: 184/184. The first
version of this record, filed with commit `b2505d3`,
stated the 184/184 figure before that first full run's
result had been read; the figure stands now on the re-run,
and the sequence stands here so the record does not claim
a cleaner run than the one that happened.

## What the deltas mean

The space shrank: 613,152 → 398,304 states (×0.65);
3,293,048 → 2,059,688 transitions (×0.63). The shrinkage
is the repair's own content, in two parts. The
success-without-crossing region is gone entirely: every
state in which an approval stood successful but uncrossed
— and everything reachable only through such a state — is
unrepresentable now, which is the larger part of the drop
(resolve transitions 368,640 → 224,640). And the
commitment guard removes the crossings the old model
permitted from non-live states (sign-commit transitions
92,160 → 8,320): a crossing now happens only while the
mandate stands live, which is a small subset of the states
in which a reservation can stand. No prior figure is
contradicted: the old figures describe the old model, and
this record keeps the two apart.

One process note, stated plainly: an early full-model TLC
run in this build was started in the dump directory with
the properties-bearing configuration, and a rerun raced
it; both runs' outputs were discarded unread, the stale
process was stopped, and every run reported above was
executed cleanly afterward, alone in its directory. The
figures in this record come only from the clean runs.

The sTLA+ differential stands unrun and, per the GATE-0
ruling, DEFERRED — not required at this stage. The Blood
model and the Java TLC reference remain the two
instruments of record.
