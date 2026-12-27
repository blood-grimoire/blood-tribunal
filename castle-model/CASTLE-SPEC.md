# The Castle model — human-readable specification

This document defines the intended behavior of the Bloodhook Castle as an integration system.
The TLA+ specification in `CASTLE.tla` defines the same behavior in formal form.
This document is a specification.
No enforcement framework stands built from it.
No spell changes because of it.
The signing boundary does not move because of it.

## The Castle

The Castle is not one Hook.
The Castle is the integration of role accounts, claimants, authorizations, emissions, governance, and season state, judged as one system.
Four role accounts stand in the model.

| Part | Meaning |
|---|---|
| Gatehouse | The intake role. Claims enter here and stand authorized here. |
| Dispenser | The paying role. Bounties and refunds leave from here, under a per-account ration. |
| Keep | The reserve role. Refills originate here. |
| Delayed Reserve | The transit role. A refill passes through here before it reaches the Dispenser, so a refill is never instant authority. |
| Claimant | An outside account that submits claims. Two stand in the model; either may submit through several claim slots, which is how Sybil multiplicity enters. |
| Claim | A request for a bounty. A claim binds an owner, a destination, and an amount. |
| Authorization | The Gatehouse's acceptance of a claim. An authorization creates no payment by itself. |
| Emission | The transaction an authorization later produces. An emission settles, fails, or stays pending. |
| Inbound | A payment into the Castle. An inbound is the only ground for a refund. |
| Refund | A repayment against one inbound, bounded by that inbound's amount. |
| Governance version | The control version in force. A governance change raises it, and authorizations stamped under an older version carry outdated control assumptions. |
| Evidence | The observation record behind a wall verdict. Levels 0 to 2; an outage opens a gap in it. |
| Breach latch | A confirmed breach. Once latched, the wall cannot return silently to open. |
| Season phase | Open, closing, closed. Authorization-close and settlement-close are separate points. |

## The finite instance

The instance is small so a checker can explore the whole space.
Two claimants. Four claim slots. Two emission slots. Two inbounds. Two refund slots.
Every amount is 1 unit.
A claim's destination is its owner's account, fixed at submission; CST-P03 judges that no emission can restate it.
The per-account ration is 2 units.
The season cap is 3 units.
The Dispenser starts with a balance of 2; the Delayed Reserve holds at most 1 unit in transit.
Governance changes once, version 0 to version 1.
The rules do not depend on the small values.
An exhaustive result over this instance is evidence about this finite model of the specification.
The result is not a claim about any Hook's code.

## Claims, authorizations, emissions

A claimant submits a claim through the Gatehouse while the season stands open.
Authorization checks three bounds before it stamps the claim: the owner's ration, the season cap, and the Dispenser's balance.
Authorization reserves the claim's amount against the owner's ration and against the season cap, and stamps the claim with the governance version in force.
An emission is created later, against an authorized claim, into a free emission slot.
The emission copies the claim's destination and amount; the emission cannot restate them.
An emission settles, fails, or stays pending.
While an emission stands pending, its claim stands authorized, and the reserved allowance stands counted against both the ration and the season cap.
Settlement moves the claim to settled and leaves the reservation counted: the allowance bounds cumulative authority, spent and unspent alike.
Failure leaves the claim authorized and the reservation counted; a fresh emission may retry into a free or failed slot.
A claim carries at most one live emission, pending or settled, at any time.

## Inbounds and refunds

An inbound arrives with an amount.
A refund stands authorized against one inbound, at most that inbound's amount, at most once per inbound across pending and settled refunds.
Authorizing a refund records an outstanding refund liability.
Settling a refund discharges the liability.
A liability recorded before season closure survives closure: settlement-close ends settlements, and the liability stands exactly as it stood at the close.

## Internal transfers

A refill moves funds from the Keep into the Delayed Reserve.
A release moves funds from the Delayed Reserve into the Dispenser.
Both are internal.
Neither creates a claim, an authorization, or any external payout authority.
The season authorization counter always equals the sum over authorized and settled claims, and an internal transfer never moves it.

## Governance, outages, breach, and the wall

A governance change raises the governance version once.
An authorization stamped under an older version cannot emit, and a pending emission stamped under an older version cannot settle.
An outage opens an evidence gap.
Clearing a gap resets the evidence level to zero; evidence is re-collected, never assumed.
Evidence collects only while no gap stands open.
The wall stands declared held only on complete evidence: level 2 and no gap.
A confirmed breach latches.
While the latch stands, the wall stands held; no action returns it silently to open.

## Season shutdown

Shutdown stands in two points.
Authorization-close moves the season from open to closing: no new claim authorizations, no new refund authorizations, settlements still permitted.
Settlement-close moves the season from closing to closed: no settlement of any kind, and the refund liabilities standing at the close stand recorded and preserved.

## The properties

The twelve properties CST-P01 to CST-P12 stand as named invariants in `CASTLE.tla`.
The verdicts and the mutant battery stand in `CASTLE-RECORD.md`.
