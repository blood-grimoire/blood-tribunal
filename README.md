# blood-tribunal

**Status: ACTIVE — the verification workspace stands open.** The Tribunal is infrastructure. The Tribunal is not a spell. The Tribunal does not enter the spell census.

**Capabilities:** none. The package declares `caps: []`. The test scope declares Clock, Env, Scheduler, and Stdio for the verification driver. The Tribunal holds no keys. The Tribunal signs nothing. The Tribunal submits nothing. The Tribunal reads the production packages and judges them.

## What the Tribunal is

The Blood Tribunal is the court's separate verification workspace. SOL's Foundation Closure and Batch C Review (section 4) proposed the workspace. Mike adopted the name and the shape on 2026-12-25. The Tribunal depends on the production packages. The production packages never depend on the Tribunal. The dependency arrow points one way, and the package manifests prove it: `blood-xrpl`, `blood-covenant`, and `blood-oath` carry no Tribunal dependency, and this package's shipped surface is tests and models only.

The instrument is `pkg/verify`, Blood's own verification package. The verdict vocabulary is the package's own:

| Verdict | Meaning |
|---|---|
| Proved | The defined verification space satisfies the property. |
| Bounded | Exploration stops before completion. The bound stands named. |
| Sampled | The sampled cases satisfy the property. A sample is evidence. A sample is never a proof. |
| Violated | The engine finds a counterexample. |
| Unknown | The engine cannot establish the requested result. |

A deterministic corpus does not replace a mathematical invariant. A property test does not become exhaustive because the test uses `pkg/verify`. Every verdict in this workspace carries its kind, and no claim in this workspace stands stronger than its kind.

## The sections

| Section | Contents |
|---|---|
| `codec-properties/` | Properties of the shared codec and the transaction bag: canonical bytes and the duplicate refusal. |
| `prepare-properties/` | Properties of transaction preparation: signer-set assembly. |
| `policy-properties/` | Properties of the policy substrate and the approval binding: monotonic strictness and the Oath binding over the BG-12 envelope shape. |
| `lifecycle-models/` | The mandate lifecycle model: the human-readable specification, the TLA+ specification, the Blood state-space model, and the property that a dead mandate grants nothing. |
| `emission-properties/` | Properties of the Hookcraft emission template (HC-10): substitution range, transaction-type stability, immutability, canonical length, and decode of the intended field set. |
| `castle-model/` | The Bloodhook Castle integration model: the human-readable specification, the TLA+ specification, and the twelve Castle properties CST-P01 to CST-P12, checked on the reference TLC with a twelve-mutant guard-removal battery. |
| `regression-witnesses/` | The counterexample traces and load-bearing cases the properties produced, pinned as regression tests. A defect that returns must fail here first. |

## The mandate model

`lifecycle-models/` holds the first Covenant mandate model in three artifacts. The human-readable specification defines the intended policy. The TLA+ specification defines the permitted states, the transitions, and the invariants. The Blood model states the same machine for `pkg/verify` exploration. Equivalence means the same permitted decisions and the same state changes. Equivalence does not mean identical internals. The model is a specification. No enforcement framework stands built. The signing boundary does not move.

## Running the evidence

```sh
export PATH="$HOME/.blood/bin:$PATH"
blood check
blood test
```

The differential experiment against the reference TLC and sTLA+ stands under `research/`, isolated from the court's toolchain. The court's Blood pin is 0.0.23. The experiment never changes it.

## The record

The phase record stands in the book at `strategy/TRIBUNAL-RECORD-2026-12-25.md`. The verdict table stands in `VERDICTS.md` in this repo. The two agree, or the disagreement stands named in the record.

*Agents bound by Blood.*
