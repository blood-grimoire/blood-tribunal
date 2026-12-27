# Tribunal verdicts

Every property stands with its verdict kind and its decisive count.
A claim stands no stronger than its verdict kind.
The verdict kinds are Proved, Bounded, Sampled, Violated, and Unknown.
Sampled is evidence, never proof, and stands labeled so wherever it appears.

All verdicts stand over the production code of `blood-xrpl` and the cast spells, at the pins named in the tribunal record.
The court's Blood is 0.0.23.

## Property 1 — field insertion order does not change canonical bytes

**Verdict: Proved** over the permutation space, with a Sampled layer beside it.

- Exhaustive: all 5,040 insertion orders of the seven-field menu Payment produce one serialization, one field encoding, and one signing payload. 5,040 of 5,040 agree.
- Sampled: `verify.check` over drawn field orders, 300 accepted, 0 rejected, 0 masked. Sampled evidence only.

## Property 2 — a duplicate field cannot produce a valid bag

**Verdict: Proved** over the named construction spaces.

- Adder layer: a duplicate add refuses for every held field, on the typed path and the raw path. 15 of 15 refusals.
- Direct layer: hand-built bags that bypass the adders and carry one field twice refuse at transaction validation and never serialize. 112 of 112 cases.

## Property 3 — a stricter policy cannot authorize more

**Verdict: Proved** over the enumerated transaction space.

- The space holds 576 transactions: type, amount, fee, destination, last-ledger-sequence, and signature axes.
- Within-counts match the hand computation from the rule semantics exactly. Base policy 9. Added directive 6. Lowered limit 6. Redundant directive 9.
- Subset violations across the three stricter pairs: 0.
- Control: a malformed policy returns the parse-refusal code, so the harness cannot pass on a policy that never parsed.

## Property 4 — equivalent signer sets assemble identically

**Verdict: Proved** over the subset and assembly spaces, with a Sampled layer beside it.

- Exhaustive: a four-signer universe holds 15 non-empty subsets and 64 ordered assemblies. Each subset yields exactly one serialization across all its orders.
- Combine layer: per-signer blobs combined in all 24 orders equal the direct assembly.
- Sampled: drawn signer sets from a wider universe, 200 accepted, 0 rejected. Sampled evidence only.

## Property 5 — a changed approval artifact cannot satisfy the original binding

**Verdict: Bounded** over the named mutation spaces, with a Sampled layer beside it.

- The property stands at the Oath primitive level, over the BG-12 envelope shape as data. The envelope is a record, not a built framework. Nothing here builds the Covenant framework.
- Field layer: each of the 11 envelope fields mutated alone breaks the binding. 12 of 12 cases, counting the approver-identity case.
- Byte layer: every single-byte flip of the 192-byte binding artifact, under two masks, breaks the binding. 384 of 384.
- Sampled: multi-field mutations, 200 accepted, 0 rejected. Sampled evidence only.
- The bound rests on the collision resistance of the underlying hash. The verdict kind says so: Bounded, not Proved.

## Property 6 — a revoked, expired, or consumed mandate cannot authorize execution

**Verdict: Proved** over the explored state space of the mandate model.

- The sound model explores clean: 160,992 states, 853,864 transitions, depth 18. Every grant stands behind the liveness guard. The defect history stands empty in every reachable state.
- Defect battery: seven mutant models each remove one guard or add one forbidden action. The breaks gate catches all seven, each under the invariant the guard exists to hold. No expiry — caught. No allowance — caught. Commit on any outcome — caught. Grant while revoked — caught. Agent raise — caught. Grant while killed — caught. Stranger grant — caught.
- Directed scenario: an allowance of 3 and two approvals of 2. The first reservation stands. The second refuses.
- Liveness audits, one step at a time over the full explored space of 160,992 states: stop initiation stands enabled in all 26,832 active states. A pending stop completes in all 53,664 pending states. Both outcome resolutions stand enabled at all 47,232 reserved approvals with an unknown outcome. Recovery stands enabled in all 40,248 down and recoverable states. Failures: 0.
- The temporal forms of the liveness requirements stand in the TLA+ specification for the reference TLC. The mapping stands in `lifecycle-models/COV-MAPPING.md`.

## The mandate model and the COV requirements

Fourteen of the sixteen COV requirements stand carried in full.
COV-S05 stands carried at the version level, with the digest level named as belonging to the envelope.
COV-S10 stands named not yet expressible in the small model, with the reason, in the mapping.
The mapping document is the authority for the detail.

## Toolchain state

- `blood check` passes for the whole package.
- `blood test` passes 18 of 18 across the five sections.
- `blood lint` exits clean with one advice standing: `large_copy_struct` on the mandate state, 72 bytes against a 64-byte advisory limit. The state derives `Copy` because the model checker copies states by design. The advice stands accepted, named here, and not silenced by a configuration that did not take effect.

## What the Tribunal does not claim

- No verdict here qualifies the Covenant framework. The framework stands unbuilt.
- No verdict here authorizes a spell, a signer, or a transaction.
- Sampled layers are evidence. They support the exhaustive verdicts. They do not extend them.
- The differential experiment between the reference TLC and sTLA+ stands reported in the tribunal record in the book, with its own result or its own wall.

## Emission-template properties (HC-10, added 2026-12-26)

The Hookcraft emission template stands as data in `emission-properties/`: the 238-byte Payment template the five emitting Hooks (transfusion, bloodbank, valve, toll, vigil) build and patch before `emit`, modeled as the donor bytes generated from the structured spec (`template-spec.json` beside each Hook's source; five-stage verification in the book at `hookcraft/cookbook/template-verification.md`).

The stated space for T1 to T4: every permitted substitution field (6 fields: FirstLedgerSequence, LastLedgerSequence, Amount, Fee, Account, Destination) crossed with four corpus values per field standing at the edges of each value shape (24 single substitutions), each checked byte by byte over all 238 positions, plus the fully substituted template applying all six in sequence. T5 adds the donor: 26 decodes.

### T1 — every permitted substitution stays within its assigned field's byte range

**Verdict: Proved** over the stated space.

- 24 of 24 substitutions: bytes outside the field's value range unchanged at every position; bytes inside equal the substituted value exactly.

### T2 — substitution cannot change the transaction type

**Verdict: Proved** over the stated space.

- Bytes 0..3 (header 0x12, value 0x0000 = Payment) unchanged in 24 of 24 substitutions and in the fully substituted template.

### T3 — immutable fields cannot change under any permitted substitution

**Verdict: Proved** over the stated space.

- 174 immutable positions (field headers, TransactionType, Flags, Sequence, SigningPubKey, and the host-written EmitDetails tail) byte-equal to the donor in 24 of 24 substitutions and in the fully substituted template.

### T4 — serialized lengths stay canonical after substitution

**Verdict: Proved** over the stated space.

- Total length 238 and every field header at its spec offset in 24 of 24 substitutions and in the fully substituted template.

### T5 — every generated template decodes to its intended field set

**Verdict: Proved** over the stated space.

- 26 of 26 decodes: the canonical field region (bytes 0..122) decodes under blood-xrpl's Xahau profile to exactly ten fields, TransactionType Payment, a 20-byte Destination, and a re-encode that returns the region bytes exactly.
- The EmitDetails tail (bytes 122..238) does not decode as a field: it is a counting-pattern placeholder the host overwrites through `etxn_details`. T5 judges the field region. The validated emitted transaction, tail included, stands judged by stage 5 of the book's template verification, not here.

### Toolchain state for this section

- `blood check` passes for the whole package, this section included.
- `blood test` passes 23 of 23 across the six sections (18 standing, 5 new).

## Castle integration properties (CST-P01 to CST-P12, added 2026-12-26)

The Bloodhook Castle stands modeled as an integration system in `castle-model/`: the human-readable specification, the TLA+ specification, and the record.
Four role accounts (Gatehouse, Dispenser, Keep, Delayed Reserve), claimants with Sybil multiplicity through multiple claim slots, claims and their authorizations, bounty and refund emissions with asynchronous settlement, refills, governance changes, outages, a breach latch, and season shutdown with authorization-close and settlement-close as separate points.

The instrument is Java TLC from the Tribunal experiment environment.
The court's Blood port (sTLA+) exists in the same environment, but its differential against TLC stands unrun — the historical attempt was OOM-killed — and no sTLA+ result is claimed here.

The finite instance: 2 claimants, 4 claim slots, 2 emission slots, 2 inbounds, 2 refund slots, every amount 1 unit, ration 2, season cap 3, one governance change, evidence levels 0 to 2.
TLC checks the model under symmetry over the five constant sets and explores one canonical representative of each orbit; every invariant is symmetric in the five sets, so the verdict stands over the whole space.

**Verdict: Proved** over the explored state space of the finite instance, for each of the twelve properties.

- The clean model explores clean: 51,798,097 states generated, 6,784,560 distinct states, depth 37. No invariant violated. TLC's fingerprint-collision estimates for the run: 1.7E-5 optimistic, 3.0E-7 actual.
- Mutant battery: twelve guard-removal mutants, one per property. All twelve caught, each under the invariant its guard exists to hold. CST-P01 caught at 923 states generated, CST-P02 at 1,030, CST-P03 at 256, CST-P04 at 20,180, CST-P05 at 753,246, CST-P06 at 262, CST-P07 at 701, CST-P08 at 1,282, CST-P09 at 1,144, CST-P10 at 527, CST-P11 at 55, CST-P12 at 19,590.
- The properties: CST-P01 one claim, one bounty payment. CST-P02 one inbound, no excessive or duplicate refunds. CST-P03 a bounty cannot change its authorized destination. CST-P04 the account ration cannot be exceeded. CST-P05 authorized bounties cannot exceed the season cap. CST-P06 internal transfers cannot create external payout authority. CST-P07 a closed season cannot authorize new claims. CST-P08 pending emissions retain their reserved allowance. CST-P09 a governance change invalidates outdated control assumptions. CST-P10 a confirmed breach cannot return silently to OPEN. CST-P11 incomplete evidence cannot produce WALL HELD. CST-P12 season closure preserves outstanding refund liabilities.
- The verdicts are evidence about the specification as modeled. No verdict here judges any Hook's code, and no implementation correctness is claimed.
- The full record, the bounds, the instrument note, and one disclosed plumbing rewrite in three mutants stand in `castle-model/CASTLE-RECORD.md`.
