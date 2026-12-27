# The Castle model — Tribunal record

Added 2026-12-26.
The model stands in `castle-model/`: `CASTLE-SPEC.md` states the intended behavior in prose, `CASTLE.tla` states it in TLA+, `CASTLE.cfg` fixes the finite instance.
The properties are SOL's Castle list, CST-P01 to CST-P12, one named invariant each in the specification.

## The instrument

The reference instrument is Java TLC, run from the Tribunal experiment environment: `tla2tools.jar` on the bundled Temurin JRE 21, at `~/workspace/blood-deep-dive/tribunal-experiment/`.
The court's Blood port (sTLA+) exists in the same experiment environment, but its differential against TLC stands **unrun**: the historical attempt was OOM-killed, and no differential result stands.
No sTLA+ result is claimed anywhere in this record.
Every number below is Java TLC's.

## The finite instance

| Bound | Value |
|---|---|
| Claimants | 2 (either may submit through several claim slots: Sybil multiplicity) |
| Claim slots | 4 |
| Emission slots | 2 (a failed emission's slot may be reused for a retry) |
| Inbounds | 2 |
| Refund slots | 2 |
| Amounts | every amount is 1 unit |
| Per-account ration (CST-P04) | 2 units |
| Season cap (CST-P05) | 3 units |
| Dispenser balance | starts at 2, at most 3 |
| Delayed Reserve | at most 1 unit in transit |
| Governance | one change, version 0 to version 1 |
| Evidence | levels 0 to 2; an outage opens a gap; clearing a gap resets evidence to 0 |
| Season phase | open, closing (authorization-close), closed (settlement-close) |

A claim's destination is its owner's account, fixed at submission; CST-P03 judges that no emission can restate it.
TLC checks the model under symmetry over the five constant sets (claimants, claim slots, emission slots, inbounds, refund slots — disjoint model values, no action names a particular one), so it explores one canonical representative of each orbit.
Every invariant is symmetric in the five sets, so a violating state and its permutations stand or fall together: the verdict stands over the whole space, and the distinct-state count below is the canonical-representative count.

## The clean run

One complete, uninterrupted TLC run (`runs/clean.out`): seed 1920261605404760762, fp 3, 4 workers, checkpoints every 10 minutes.

- **Result: no error found.** All thirteen invariants (TypeOK and CST-P01 to CST-P12) hold over the whole explored space.
- 51,798,097 states generated; 6,784,560 distinct states found; 0 left on queue.
- Depth of the complete state graph search (diameter): 37.
- Wall time: 1 h 54 min on this machine.
- TLC's own fingerprint-collision estimates for the run: 1.7E-5 (calculated, optimistic), 3.0E-7 (based on the actual fingerprints). The verdict carries that residue, as every TLC verdict does.

Process note, for the record: an earlier attempt at this run was interrupted by a machine runtime restart at depth 23 (3,717,268 distinct states, no violation seen), and its checkpoint was discarded rather than recovered, because a first recovery attempt with mismatched seed/fingerprint settings had already advanced the checkpoint files.
The numbers above are from the single fresh run named here, started after the discard. Nothing from the interrupted attempt is counted.

## The properties

**Verdict: Proved** over the explored state space of the finite instance above, for each of the twelve.

| Property | Statement | Invariant |
|---|---|---|
| CST-P01 | One claim cannot authorize multiple bounty payments. | `CSTP01` |
| CST-P02 | One inbound cannot authorize excessive or duplicate refunds. | `CSTP02` |
| CST-P03 | A bounty cannot change its authorized destination. | `CSTP03` |
| CST-P04 | Account ration cannot be exceeded. | `CSTP04` |
| CST-P05 | Global authorized bounty amount cannot exceed the season cap. | `CSTP05` |
| CST-P06 | Internal transfers cannot create external payout authority. | `CSTP06` |
| CST-P07 | Closed season cannot authorize new claims. | `CSTP07` |
| CST-P08 | Pending emissions retain their reserved allowance. | `CSTP08` |
| CST-P09 | Governance change invalidates outdated control assumptions. | `CSTP09` |
| CST-P10 | A confirmed breach cannot return silently to OPEN. | `CSTP10` |
| CST-P11 | Incomplete evidence cannot produce WALL HELD. | `CSTP11` |
| CST-P12 | Season closure preserves outstanding refund liabilities. | `CSTP12` |

CST-P06 stands as an accounting equality: the season authorization counter always equals the sum over authorized and settled claims, so an internal transfer that minted authority would break the equality with no claim behind it.
CST-P08 stands as the per-account form of the same shape: the reservation counter always equals the sum over that account's authorized and settled claims, and a pending emission's claim stands authorized, so its allowance stands counted for as long as the emission stands pending.
CST-P07, CST-P09, and CST-P11 stand over defect flags, in the house style of the mandate model's `bad` variable: the action body records the defect, a guard in the sound model makes the recording unreachable, and the invariant names the flag.

## The mutant battery

Twelve mutants, generated by `make_mutants.py` from the committed specification text, one per property.
Each removes or weakens exactly the guard that enforces its property; the generator aborts if an anchor does not match, so a silent no-op mutant cannot enter the battery.
**Result: 12 of 12 caught**, each by the invariant its guard exists to hold (`runs/mutant-*.out`).

| Mutant | Guard removed or weakened | Caught by | States generated to the counterexample |
|---|---|---|---|
| m01-two-payments-one-claim | Emit's single-live-emission guard | CSTP01 | 923 |
| m02-duplicate-refund | AuthorizeRefund's one-refund-per-inbound guard | CSTP02 | 1,030 |
| m03-free-destination | Emit binds the emission's destination to the claim's; the mutant chooses it freely | CSTP03 | 256 |
| m04-no-ration | AuthorizeClaim's ration guard | CSTP04 | 20,180 |
| m05-no-season-cap | AuthorizeClaim's season-cap guard | CSTP05 | 753,246 |
| m06-refill-mints-authority | ReleaseReserve also raises the season authorization counter with no claim behind it | CSTP06 | 262 |
| m07-authorize-after-close | AuthorizeClaim's season-open guard | CSTP07 | 701 |
| m08-settle-releases-reserve | SettleBounty also releases the claim's reservation | CSTP08 | 1,282 |
| m09-stale-governance-emit | Emit's governance-version guard | CSTP09 | 1,144 |
| m10-reopen-after-breach | ReopenWall's breach-latch guard | CSTP10 | 527 |
| m11-held-on-thin-evidence | DeclareHeld's complete-evidence guard | CSTP11 | 55 |
| m12-settle-refund-after-close | SettleRefund's settlement-close guard | CSTP12 | 19,590 |

One plumbing note, disclosed in full: in m07, m09, and m11, the defect-flag update is also rewritten from the disjunctive form (`bad' = bad \/ cond`) to the semantically identical IF form (`bad' = IF cond THEN TRUE ELSE bad`, the mandate model's house form).
With the guard removed, TLC's successor enumeration cannot assign the flag from the disjunctive form and errors "successor state is not completely specified"; the IF form enumerates.
The rewrite changes no semantics — the two forms are the same boolean function — and the guard removal is the mutation in each case.
The generator carries the same note at each of the three sites.

## What this record does not claim

- The verdicts are exhaustive over the finite instance named above, and over nothing else. They are evidence about the specification as modeled in `CASTLE.tla`.
- No verdict here judges any Hook's code. The Castle Hooks were not read into this model line by line, and implementation correctness — restricted or unrestricted — is not claimed.
- No verdict here authorizes a spell, a signer, or a transaction.
- The sTLA+ differential stands unrun. If it is ever run, its result stands in this record beside TLC's, or the disagreement stands named here.
