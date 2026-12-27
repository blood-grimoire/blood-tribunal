---------------------------- MODULE CASTLE ----------------------------
(***************************************************************************)
(* The Bloodhook Castle integration model, in TLA+.                        *)
(*                                                                         *)
(* The Castle stands modeled as an integration system, not as one Hook.    *)
(* Four role accounts stand in the model: the Gatehouse admits claims,     *)
(* the Dispenser pays bounties and refunds under a ration, the Keep        *)
(* refills the Dispenser through the Delayed Reserve, and the Delayed      *)
(* Reserve holds funds in transit so a refill is never instant authority.  *)
(*                                                                         *)
(* A claim, once accepted, carries an authorization. The authorization     *)
(* creates no payment by itself: an emission is created later, and the     *)
(* emission settles, fails, or stays pending. A pending emission retains   *)
(* its reserved allowance against both the per-account ration and the      *)
(* season cap, for as long as it stands pending.                           *)
(*                                                                         *)
(* Season shutdown stands in two points. Authorization-close ends new      *)
(* authorizations. Settlement-close ends settlements. The two points are   *)
(* separate actions, and outstanding refund liabilities survive both.      *)
(*                                                                         *)
(* The model is small on purpose. Two claimants (either may act as a       *)
(* Sybil crowd through multiple claim slots), four claim slots, two        *)
(* emission slots, two inbounds, two refund slots. Every amount is 1       *)
(* unit. The per-account ration is 2. The season cap is 3. Governance      *)
(* changes once, version 0 to version 1. Evidence stands at levels 0..2.   *)
(* Every variable ranges over a finite set, so the state space is finite   *)
(* and TLC explores it whole. The result is evidence about this finite     *)
(* model of the specification. The result is not a claim about any Hook's  *)
(* code.                                                                   *)
(*                                                                         *)
(* Three properties (CST-P07, CST-P09, CST-P11) stand stated over defect   *)
(* flags, in the house style of the mandate model's "bad" variable: the    *)
(* action body records the defect, and a guard in the sound model makes    *)
(* the recording unreachable. A mutant that removes the guard makes the    *)
(* recording reachable, and the invariant names the catcher.               *)
(***************************************************************************)
EXTENDS Integers, FiniteSets, TLC

CONSTANTS Claimants, ClaimIds, EmIds, InIds, RefIds

RATION == 2
SEASONCAP == 3

VARIABLES phase, govVer, gap, evidence, wall, breachLatched,
          badLate, badGov, badEvidence,
          claims, emis, inbounds, refs,
          reservedAcct, seasonAuth, bal, reserve,
          refundLiab, liabAtClose

vars == << phase, govVer, gap, evidence, wall, breachLatched,
           badLate, badGov, badEvidence,
           claims, emis, inbounds, refs,
           reservedAcct, seasonAuth, bal, reserve,
           refundLiab, liabAtClose >>

Claim == [owner: Claimants \cup {0}, dest: Claimants \cup {0}, amt: 0..1,
          state: {"none", "submitted", "authorized", "settled"},
          ver: 0..1]

Emission == [claim: ClaimIds \cup {0}, dest: Claimants \cup {0},
             amt: 0..1, ver: 0..1,
             state: {"none", "pending", "settled", "failed"}]

Inbound == [amt: 0..1, state: {"none", "arrived"}]

Refund == [inbound: InIds \cup {0}, amt: 0..1,
           state: {"none", "pending", "settled"}]

TypeOK ==
    /\ phase \in {"open", "closing", "closed"}
    /\ govVer \in 0..1
    /\ gap \in BOOLEAN
    /\ evidence \in 0..2
    /\ wall \in {"open", "held"}
    /\ breachLatched \in BOOLEAN
    /\ badLate \in BOOLEAN
    /\ badGov \in BOOLEAN
    /\ badEvidence \in BOOLEAN
    /\ claims \in [ClaimIds -> Claim]
    /\ emis \in [EmIds -> Emission]
    /\ inbounds \in [InIds -> Inbound]
    /\ refs \in [RefIds -> Refund]
    /\ reservedAcct \in [Claimants -> 0..4]
    /\ seasonAuth \in 0..6
    /\ bal \in 0..3
    /\ reserve \in 0..1
    /\ refundLiab \in 0..2
    /\ liabAtClose \in 0..2

Init ==
    /\ phase = "open"
    /\ govVer = 0
    /\ gap = FALSE
    /\ evidence = 0
    /\ wall = "open"
    /\ breachLatched = FALSE
    /\ badLate = FALSE
    /\ badGov = FALSE
    /\ badEvidence = FALSE
    /\ claims = [i \in ClaimIds |-> [owner |-> 0, dest |-> 0,
                                     amt |-> 0, state |-> "none", ver |-> 0]]
    /\ emis = [e \in EmIds |-> [claim |-> 0, dest |-> 0, amt |-> 0,
                                ver |-> 0, state |-> "none"]]
    /\ inbounds = [n \in InIds |-> [amt |-> 0, state |-> "none"]]
    /\ refs = [r \in RefIds |-> [inbound |-> 0, amt |-> 0, state |-> "none"]]
    /\ reservedAcct = [c \in Claimants |-> 0]
    /\ seasonAuth = 0
    /\ bal = 2
    /\ reserve = 0
    /\ refundLiab = 0
    /\ liabAtClose = 0

(***************************************************************************)
(* Claims and bounty emissions.                                            *)
(***************************************************************************)

SubmitClaim(i, owner) ==
    /\ claims[i].state = "none"
    /\ phase = "open"
    /\ claims' = [claims EXCEPT ![i] = [owner |-> owner, dest |-> owner,
                                        amt |-> 1, state |-> "submitted",
                                        ver |-> 0]]
    /\ UNCHANGED << phase, govVer, gap, evidence, wall, breachLatched,
                    badLate, badGov, badEvidence, emis, inbounds, refs,
                    reservedAcct, seasonAuth, bal, reserve,
                    refundLiab, liabAtClose >>

AuthorizeClaim(i) ==
    /\ claims[i].state = "submitted"
    /\ phase = "open"
    /\ reservedAcct[claims[i].owner] + claims[i].amt <= RATION
    /\ seasonAuth + claims[i].amt <= SEASONCAP
    /\ bal >= claims[i].amt
    /\ claims' = [claims EXCEPT ![i] =
                    [claims[i] EXCEPT !.state = "authorized",
                                      !.ver = govVer]]
    /\ reservedAcct' = [reservedAcct EXCEPT
                          ![claims[i].owner] =
                            reservedAcct[claims[i].owner] + claims[i].amt]
    /\ seasonAuth' = seasonAuth + claims[i].amt
    /\ bal' = bal - claims[i].amt
    /\ badLate' = badLate \/ (phase /= "open")
    /\ UNCHANGED << phase, govVer, gap, evidence, wall, breachLatched,
                    badGov, badEvidence, emis, inbounds, refs, reserve,
                    refundLiab, liabAtClose >>

Emit(e, i) ==
    /\ claims[i].state = "authorized"
    /\ emis[e].state \in {"none", "failed"}
    /\ ~\E e2 \in EmIds : emis[e2].claim = i
                            /\ emis[e2].state \in {"pending", "settled"}
    /\ claims[i].ver = govVer
    /\ emis' = [emis EXCEPT ![e] = [claim |-> i, dest |-> claims[i].dest,
                                    amt |-> claims[i].amt,
                                    ver |-> claims[i].ver,
                                    state |-> "pending"]]
    /\ badGov' = badGov \/ (claims[i].ver /= govVer)
    /\ UNCHANGED << phase, govVer, gap, evidence, wall, breachLatched,
                    badLate, badEvidence, claims, inbounds, refs,
                    reservedAcct, seasonAuth, bal, reserve,
                    refundLiab, liabAtClose >>

SettleBounty(e) ==
    /\ emis[e].state = "pending"
    /\ phase /= "closed"
    /\ emis[e].ver = govVer
    /\ emis' = [emis EXCEPT ![e] = [emis[e] EXCEPT !.state = "settled"]]
    /\ claims' = [claims EXCEPT ![emis[e].claim] =
                    [claims[emis[e].claim] EXCEPT !.state = "settled"]]
    /\ reservedAcct' = [reservedAcct EXCEPT
                          ![claims[emis[e].claim].owner] =
                            reservedAcct[claims[emis[e].claim].owner]
                              - emis[e].amt]
    /\ badGov' = badGov \/ (emis[e].ver /= govVer)
    /\ UNCHANGED << phase, govVer, gap, evidence, wall, breachLatched,
                    badLate, badEvidence, inbounds, refs,
                    seasonAuth, bal, reserve,
                    refundLiab, liabAtClose >>

FailBounty(e) ==
    /\ emis[e].state = "pending"
    /\ emis' = [emis EXCEPT ![e] = [emis[e] EXCEPT !.state = "failed"]]
    /\ UNCHANGED << phase, govVer, gap, evidence, wall, breachLatched,
                    badLate, badGov, badEvidence, claims, inbounds, refs,
                    reservedAcct, seasonAuth, bal, reserve,
                    refundLiab, liabAtClose >>

(***************************************************************************)
(* Inbounds and refunds. One inbound funds at most its own amount, once.   *)
(***************************************************************************)

InboundArrive(n) ==
    /\ inbounds[n].state = "none"
    /\ inbounds' = [inbounds EXCEPT ![n] = [amt |-> 1, state |-> "arrived"]]
    /\ UNCHANGED << phase, govVer, gap, evidence, wall, breachLatched,
                    badLate, badGov, badEvidence, claims, emis, refs,
                    reservedAcct, seasonAuth, bal, reserve,
                    refundLiab, liabAtClose >>

AuthorizeRefund(r, n) ==
    /\ refs[r].state = "none"
    /\ inbounds[n].state = "arrived"
    /\ phase = "open"
    /\ ~\E r2 \in RefIds : refs[r2].inbound = n
                             /\ refs[r2].state \in {"pending", "settled"}
    /\ refs' = [refs EXCEPT ![r] = [inbound |-> n,
                                    amt |-> inbounds[n].amt,
                                    state |-> "pending"]]
    /\ refundLiab' = refundLiab + inbounds[n].amt
    /\ UNCHANGED << phase, govVer, gap, evidence, wall, breachLatched,
                    badLate, badGov, badEvidence, claims, emis, inbounds,
                    reservedAcct, seasonAuth, bal, reserve, liabAtClose >>

SettleRefund(r) ==
    /\ refs[r].state = "pending"
    /\ phase /= "closed"
    /\ refs' = [refs EXCEPT ![r] = [refs[r] EXCEPT !.state = "settled"]]
    /\ refundLiab' = refundLiab - refs[r].amt
    /\ UNCHANGED << phase, govVer, gap, evidence, wall, breachLatched,
                    badLate, badGov, badEvidence, claims, emis, inbounds,
                    reservedAcct, seasonAuth, bal, reserve, liabAtClose >>

(***************************************************************************)
(* Internal transfers. Keep to Delayed Reserve to Dispenser. An internal   *)
(* transfer moves funds inside the Castle. It creates no claim, no         *)
(* authorization, and no external payout authority.                        *)
(***************************************************************************)

Refill ==
    /\ reserve < 1
    /\ reserve' = reserve + 1
    /\ UNCHANGED << phase, govVer, gap, evidence, wall, breachLatched,
                    badLate, badGov, badEvidence, claims, emis, inbounds,
                    refs, reservedAcct, seasonAuth, bal,
                    refundLiab, liabAtClose >>

ReleaseReserve ==
    /\ reserve > 0
    /\ bal < 3
    /\ reserve' = reserve - 1
    /\ bal' = bal + 1
    /\ UNCHANGED << phase, govVer, gap, evidence, wall, breachLatched,
                    badLate, badGov, badEvidence, claims, emis, inbounds,
                    refs, reservedAcct, seasonAuth,
                    refundLiab, liabAtClose >>

(***************************************************************************)
(* Governance, outages, breach, and the two season-close points.           *)
(***************************************************************************)

GovChange ==
    /\ govVer = 0
    /\ govVer' = 1
    /\ UNCHANGED << phase, gap, evidence, wall, breachLatched,
                    badLate, badGov, badEvidence, claims, emis, inbounds,
                    refs, reservedAcct, seasonAuth, bal, reserve,
                    refundLiab, liabAtClose >>

Outage ==
    /\ ~gap
    /\ gap' = TRUE
    /\ UNCHANGED << phase, govVer, evidence, wall, breachLatched,
                    badLate, badGov, badEvidence, claims, emis, inbounds,
                    refs, reservedAcct, seasonAuth, bal, reserve,
                    refundLiab, liabAtClose >>

ClearGap ==
    /\ gap
    /\ gap' = FALSE
    /\ evidence' = 0
    /\ UNCHANGED << phase, govVer, wall, breachLatched,
                    badLate, badGov, badEvidence, claims, emis, inbounds,
                    refs, reservedAcct, seasonAuth, bal, reserve,
                    refundLiab, liabAtClose >>

CollectEvidence ==
    /\ ~gap
    /\ evidence < 2
    /\ evidence' = evidence + 1
    /\ UNCHANGED << phase, govVer, gap, wall, breachLatched,
                    badLate, badGov, badEvidence, claims, emis, inbounds,
                    refs, reservedAcct, seasonAuth, bal, reserve,
                    refundLiab, liabAtClose >>

DeclareHeld ==
    /\ evidence = 2
    /\ ~gap
    /\ wall' = "held"
    /\ badEvidence' = badEvidence \/ ~(evidence = 2 /\ ~gap)
    /\ UNCHANGED << phase, govVer, gap, evidence, breachLatched,
                    badLate, badGov, claims, emis, inbounds,
                    refs, reservedAcct, seasonAuth, bal, reserve,
                    refundLiab, liabAtClose >>

ConfirmBreach ==
    /\ ~breachLatched
    /\ breachLatched' = TRUE
    /\ wall' = "held"
    /\ UNCHANGED << phase, govVer, gap, evidence,
                    badLate, badGov, badEvidence, claims, emis, inbounds,
                    refs, reservedAcct, seasonAuth, bal, reserve,
                    refundLiab, liabAtClose >>

ReopenWall ==
    /\ wall = "held"
    /\ ~breachLatched
    /\ wall' = "open"
    /\ UNCHANGED << phase, govVer, gap, evidence, breachLatched,
                    badLate, badGov, badEvidence, claims, emis, inbounds,
                    refs, reservedAcct, seasonAuth, bal, reserve,
                    refundLiab, liabAtClose >>

AuthClose ==
    /\ phase = "open"
    /\ phase' = "closing"
    /\ UNCHANGED << govVer, gap, evidence, wall, breachLatched,
                    badLate, badGov, badEvidence, claims, emis, inbounds,
                    refs, reservedAcct, seasonAuth, bal, reserve,
                    refundLiab, liabAtClose >>

SettleClose ==
    /\ phase = "closing"
    /\ phase' = "closed"
    /\ liabAtClose' = refundLiab
    /\ UNCHANGED << govVer, gap, evidence, wall, breachLatched,
                    badLate, badGov, badEvidence, claims, emis, inbounds,
                    refs, reservedAcct, seasonAuth, bal, reserve,
                    refundLiab >>

Next ==
    \/ \E i \in ClaimIds, o \in Claimants :
         SubmitClaim(i, o)
    \/ \E i \in ClaimIds : AuthorizeClaim(i)
    \/ \E e \in EmIds, i \in ClaimIds : Emit(e, i)
    \/ \E e \in EmIds : SettleBounty(e)
    \/ \E e \in EmIds : FailBounty(e)
    \/ \E n \in InIds : InboundArrive(n)
    \/ \E r \in RefIds, n \in InIds : AuthorizeRefund(r, n)
    \/ \E r \in RefIds : SettleRefund(r)
    \/ Refill
    \/ ReleaseReserve
    \/ GovChange
    \/ Outage
    \/ ClearGap
    \/ CollectEvidence
    \/ DeclareHeld
    \/ ConfirmBreach
    \/ ReopenWall
    \/ AuthClose
    \/ SettleClose

Spec == Init /\ [][Next]_vars

(***************************************************************************)
(* Symmetry. The five constant sets carry disjoint values in CASTLE.cfg,   *)
(* and no action names a particular claimant, slot, inbound, or refund.    *)
(* TLC therefore checks one canonical representative of each orbit under   *)
(* permuting any of the five sets. The verdict stands over the whole       *)
(* space: a violating state and its permutations stand or fall together,   *)
(* because every invariant is itself symmetric in the five sets.           *)
(***************************************************************************)

Perms == Permutations(ClaimIds) \cup Permutations(EmIds)
           \cup Permutations(Claimants) \cup Permutations(InIds)
           \cup Permutations(RefIds)

(***************************************************************************)
(* Safety invariants. CST-P01 .. CST-P12, one invariant per property.      *)
(***************************************************************************)

RECURSIVE SumClaims(_, _)
SumClaims(S, st) ==
    IF S = {} THEN 0
    ELSE LET i == CHOOSE x \in S : TRUE
         IN (IF claims[i].state = st THEN claims[i].amt ELSE 0)
            + SumClaims(S \ {i}, st)

RECURSIVE SumClaimsFor(_, _, _)
SumClaimsFor(S, c, st) ==
    IF S = {} THEN 0
    ELSE LET i == CHOOSE x \in S : TRUE
         IN (IF claims[i].state = st /\ claims[i].owner = c
             THEN claims[i].amt ELSE 0)
            + SumClaimsFor(S \ {i}, c, st)

AuthAmt == SumClaims(ClaimIds, "authorized") + SumClaims(ClaimIds, "settled")

\* CST-P01: one claim cannot authorize multiple bounty payments.
CSTP01 == \A i \in ClaimIds :
            Cardinality({e \in EmIds : emis[e].claim = i
                            /\ emis[e].state \in {"pending", "settled"}}) <= 1

\* CST-P02: one inbound cannot authorize excessive or duplicate refunds.
CSTP02 == /\ \A n \in InIds :
               Cardinality({r \in RefIds : refs[r].inbound = n
                             /\ refs[r].state \in {"pending", "settled"}}) <= 1
          /\ \A r \in RefIds :
               refs[r].state \in {"pending", "settled"}
                 => refs[r].amt <= inbounds[refs[r].inbound].amt

\* CST-P03: a bounty cannot change its authorized destination.
CSTP03 == \A e \in EmIds :
            emis[e].state \in {"pending", "settled", "failed"}
              => emis[e].dest = claims[emis[e].claim].dest

\* CST-P04: account ration cannot be exceeded.
CSTP04 == \A c \in Claimants : reservedAcct[c] <= RATION

\* CST-P05: global authorized bounty amount cannot exceed the season cap.
CSTP05 == seasonAuth <= SEASONCAP

\* CST-P06: internal transfers cannot create external payout authority.
\* The season authorization counter equals the sum over authorized claims,
\* always. An internal transfer that minted authority would break the
\* equality without any claim behind it.
CSTP06 == seasonAuth = AuthAmt

\* CST-P07: a closed season cannot authorize new claims.
CSTP07 == badLate = FALSE

\* CST-P08: pending emissions retain their reserved allowance.
\* The per-account reservation counter equals the sum over that account's
\* authorized and settled claims, always. A pending emission's claim
\* stands authorized, so its allowance stands counted. A settlement or a
\* failure that released the reservation early would break the equality.
CSTP08 == \A c \in Claimants :
            reservedAcct[c] = SumClaimsFor(ClaimIds, c, "authorized")
                              + SumClaimsFor(ClaimIds, c, "settled")

\* CST-P09: a governance change invalidates outdated control assumptions.
\* No emission is created or settled under a stale governance version.
CSTP09 == badGov = FALSE

\* CST-P10: a confirmed breach cannot return silently to OPEN.
CSTP10 == breachLatched => wall = "held"

\* CST-P11: incomplete evidence cannot produce WALL HELD.
CSTP11 == badEvidence = FALSE

\* CST-P12: season closure preserves outstanding refund liabilities.
CSTP12 == phase = "closed" => refundLiab = liabAtClose

=============================================================================
