# Refinement record — the mandate lifecycle model, 2026-12-27

**Authority:** Astra's GATE-0 review of the Covenant
framework (COV-G01, COV-G02, COV-G03), adopted by Mike's
ruling of 2026-12-27 ("adopt and spec green light");
adoption record in the Grimoire book,
`strategy/ASTRA-COVENANT-GATE-0-ADOPTION-2026-12-27.md`.
This record is GATE-0 item G0-13's evidence.

**Scope discipline.** The Milestone 4 transition-conformance
result (160,992 states / 853,864 transitions; state,
transition, and per-action digests equal; mutants 7/7) was
computed on the model **before** this refinement and stands
scoped to that model. Nothing in this record revises it.
The refined model carries its own figures, below, computed
the same way.

## What changed

**COV-G02 — a pending stop blocks grants (model updated,
both forms).** Astra's recommendation, adopted: a durably
accepted emergency-stop request immediately blocks new
signing authorizations; administrative completion follows.
`Live` in `mandate.tla` and `m_live` in `mandate.blood` now
exclude a pending stop. The bad-grant discipline names the
grant `stop` (TLA+ string; Blood code 5), ordered after
kill and before expiry. `Issue` and `Reserve` are the only
grant transitions and both stand behind the guard in both
forms.

**COV-G03 — the single-use refinement (model updated, both
forms).** Astra's conservative semantics, adopted:
restoring unused economic allowance and restoring permission
to execute are separate decisions. Each approval now carries
a **crossed** flag (TLA+ record field; Blood approval-word
bit 12), set by a new **sign-commit** step that stands
enabled while an approval is reserved with an unknown
outcome. `Release` now requires a failed outcome **and** no
crossing. A new **forfeit** step handles the failed outcome
after the crossing: the approval moves to a new terminal
state, **spent** (TLA+ state; Blood `AP_SPENT` = 5), the
reservation returns, and the approval never stands issued
again. Two new invariants state the discipline:
`CrossingDiscipline` (an issued approval never carries the
crossing) and `SpentIsFailedCrossed` (a spent approval is
always failed and crossed), checked in both forms (Blood
name: `mandate.crossing_discipline`).

**COV-G01 — no model change.** The model's `Live` speaks of
mandate state only. Principal authentication, service
availability, durable-store availability, and session
conditions are framework grant conditions, enforced outside
the model and specified in the framework specification
(COV-ATH-02). No verdict of this case is cited as proof of
those controls.

**Consequential updates.** The canonical conformance
encoding gains the crossed field (approval words carry
seven fields), the `spent` state (5), the `stop` bad-grant
code (5), and two action classes (17 total: `Forfeit`,
`SignCommit` added). `MANDATE-SPEC.md` and `COV-MAPPING.md`
are updated in place. Two new defect models join the seven:
**defect 8** removes the pending-stop clause (both forms);
**defect 9** makes the forfeit step restore the approval to
issued under a standing crossing (both forms).

## The refined figures

Reference checker (TLC, full refined model, invariants and
temporal properties): **no error found** — 3,337,113 states
generated, 623,520 distinct states (the count includes the
`executed` history variable), search depth 20.

Canonical extraction (no-history variant, `executed`
projected out, the Milestone 4 method unchanged):
**613,152 states; 3,293,048 transitions; 0 terminal states.**
State digest: sum 15138938549640279024, xor
2758063706140991552 (set fingerprint `382a8ea9…`).
Transition digest: sum 6339510474238094816, xor
2872198640126721024 (set fingerprint `8b409b7f…`).
Per-action digests stand in the extraction
(`conformance/runs/refined-nohist-inv.json` in the Tribunal
experiment environment) and in the Blood conformance test's
asserted constants.

Full-model extraction (with `executed`, projected
identically): **agrees with the no-history extraction
exactly** — state, transition, and terminal digests equal,
and every per-action digest equal (full graph: 623,520
nodes, 3,337,112 edges before projection).

Blood side: the sound model **Proved** at 613,152 states /
3,293,048 edges (P6 assertions, updated in place) — the
counts agree with the reference extraction. The conformance
test asserts the extraction's digests as constants and the
Blood exploration **agrees at state, transition, and
per-action level** (all seventeen action classes; terminal
states 0 on both sides). One environment note, stated
plainly: in a single default-timeout suite run, six of the
nine mutant explorations exceeded the 30-second per-test
default on this VM and were recorded as timeouts, not
verdicts; each of the nine passes individually with a
raised timeout. The timeout is a property of this
machine's limits, and the record claims the individual
runs, not the timed-out batch.

Mutants: the reference checker stops each of the nine
TLA+ mutants on its named invariant — m1–m7 as before;
**m8 (stop-pending grant) on `NoBadGrant`**;
**m9 (forfeit restores) on `CrossingDiscipline`**.
The Blood breaks gate catches all nine defect models at
their named checks (defects test, updated in place:
m8 → `mandate.grant_discipline`, m9 →
`mandate.crossing_discipline`). Counterexample traces for
all nine stand regenerated from the refined model and
replay in the conformance trace tests (m9's trace is five
steps: issue, reserve, sign-commit, resolve-failed, forfeit
— ending at an issued approval whose crossing stands, the
exact shape the discipline forbids). One harness change
stands disclosed: the trace replay's sound-model leg
originally accepted only refusal-by-no-successor; defect
9's step is enabled in both models and differs in where it
lands, so the leg now also accepts departure-by-state at
the defect's step, with every prefix state still required
to match. The mutant leg is unchanged.

## What the deltas mean

The space grew: 160,992 → 613,152 states (×3.81);
853,864 → 3,293,048 transitions (×3.86); depth 18 → 20.
The growth is the refinement's own content, not drift: the
crossed flag doubles the reserved configurations; the spent
state adds a terminal class reachable only through the
crossing; the sign-commit and forfeit steps add transitions
(92,160 each in the reference extraction). One force runs
the other way: the pending-stop guard removes grants the
old model permitted (issue transitions 12,800 → 12,544).
No prior figure is contradicted: the old figures describe
the old model, and this record keeps the two apart.

The sTLA+ differential stands unrun and, per the GATE-0
ruling, DEFERRED — not required at this stage. The Blood
model and the Java TLC reference remain the two instruments
of record.
