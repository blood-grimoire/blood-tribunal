---------------------------- MODULE mandate ----------------------------
(***************************************************************************)
(* The mandate lifecycle model, in TLA+.                                   *)
(*                                                                         *)
(* This specification states the same machine as mandate.blood and the     *)
(* human-readable specification in MANDATE-SPEC.md. Equivalence means      *)
(* the same permitted decisions and the same state changes. Equivalence    *)
(* does not mean identical internals.                                      *)
(*                                                                         *)
(* The model is small on purpose. One principal. One account. One          *)
(* network. Two approval slots. An allowance of 3 units. An expiry at      *)
(* ledger time 2. Amounts of 1 or 2. Two abstract transactions.            *)
(*                                                                         *)
(* The variable "executed" is a history variable. It records the           *)
(* transaction bound to each commit, in commit order. It constrains no     *)
(* decision. It exists so the binding invariant COV-S03 stands checked     *)
(* instead of definitional. The Blood model carries no history variable;   *)
(* there the commit transition names the approval, and the approval        *)
(* carries its transaction, so the same binding holds by construction.     *)
(*                                                                         *)
(* The recovery condition, once satisfied, stays satisfied. The model      *)
(* treats recovery evidence as monotone.                                   *)
(*                                                                         *)
(* Refinement of 2026-12-27 (Astra GATE-0 adoption; see                    *)
(* REFINEMENT-2026-12-27.md in this folder): Live now excludes a            *)
(* pending stop (COV-G02), and each approval records whether it            *)
(* crossed the signing commitment (SignCommit). A failure known            *)
(* before the crossing releases the approval (Release); a failure          *)
(* known after it spends the approval (Forfeit): the expenditure           *)
(* returns, the permission does not (COV-G03).                             *)
(*                                                                         *)
(* Repair of 2026-12-28 (Astra closure review, COV-CL07; see               *)
(* REFINEMENT-2026-12-28.md in this folder): SignCommit now stands          *)
(* behind Live — a signing commitment requires current grant               *)
(* eligibility at the commitment point, so a pending stop, an              *)
(* applied stop, a revocation, or expiry each block a new                  *)
(* commitment — and a success outcome now requires the crossing:           *)
(* Resolve to success and Commit both require crossed, stated by           *)
(* the invariant SuccessNeedsCrossing. A failure may still be              *)
(* known before the crossing; a success may not.                           *)
(***************************************************************************)
EXTENDS Integers, Sequences, FiniteSets

CONSTANTS Ids, Txs, Amts

ALLOWANCE == 3
EXPIRY == 2
NOWMAX == 2

VARIABLES status, kill, stopPending, now, policyVer, allowance,
          session, service, recoverable, bad, reserved, consumed,
          appr, executed

vars == << status, kill, stopPending, now, policyVer, allowance,
           session, service, recoverable, bad, reserved, consumed,
           appr, executed >>

Appr == [state: {"unused", "issued", "reserved", "consumed", "stale",
                 "spent"},
         tx: Txs, amt: Amts \cup {0},
         outcome: {"none", "unknown", "success", "failed"},
         ver: 0..1, commits: 0..2, crossed: BOOLEAN]

TypeOK ==
    /\ status \in {"active", "revoked"}
    /\ kill \in BOOLEAN
    /\ stopPending \in BOOLEAN
    /\ now \in 0..NOWMAX
    /\ policyVer \in 0..1
    /\ allowance \in 0..ALLOWANCE
    /\ session \in 0..1
    /\ service \in {"up", "down"}
    /\ recoverable \in BOOLEAN
    /\ bad \in {"none", "principal", "revoke", "kill", "stop", "expiry"}
    /\ reserved \in 0..ALLOWANCE
    /\ consumed \in 0..ALLOWANCE
    /\ appr \in [Ids -> Appr]
    /\ executed \in Seq(Txs)
    /\ Len(executed) <= 2

Init ==
    /\ status = "active"
    /\ kill = FALSE
    /\ stopPending = FALSE
    /\ now = 0
    /\ policyVer = 0
    /\ allowance = ALLOWANCE
    /\ session = 0
    /\ service = "up"
    /\ recoverable = FALSE
    /\ bad = "none"
    /\ reserved = 0
    /\ consumed = 0
    /\ appr = [i \in Ids |-> [state |-> "unused", tx |-> 0, amt |-> 0,
                              outcome |-> "none", ver |-> 0, commits |-> 0,
                              crossed |-> FALSE]]
    /\ executed = << >>

Live == status = "active" /\ ~kill /\ ~stopPending /\ now < EXPIRY

GrantBad(actor) ==
    IF actor /= "principal" THEN "principal"
    ELSE IF status /= "active" THEN "revoke"
    ELSE IF kill THEN "kill"
    ELSE IF stopPending THEN "stop"
    ELSE IF now >= EXPIRY THEN "expiry"
    ELSE "none"

Issue(i, tx, amt) ==
    /\ appr[i].state = "unused"
    /\ Live
    /\ appr' = [appr EXCEPT ![i] = [state |-> "issued", tx |-> tx,
                                    amt |-> amt, outcome |-> "none",
                                    ver |-> policyVer, commits |-> 0,
                                    crossed |-> FALSE]]
    /\ bad' = IF GrantBad("principal") /= "none"
              THEN GrantBad("principal") ELSE bad
    /\ UNCHANGED << status, kill, stopPending, now, policyVer,
                    allowance, session, service, recoverable,
                    reserved, consumed, executed >>

Reserve(i, actor) ==
    /\ appr[i].state = "issued"
    /\ appr[i].ver = policyVer
    /\ actor = "principal"
    /\ Live
    /\ reserved + consumed + appr[i].amt <= allowance
    /\ appr' = [appr EXCEPT ![i] = [appr[i] EXCEPT !.state = "reserved",
                                                   !.outcome = "unknown"]]
    /\ reserved' = reserved + appr[i].amt
    /\ bad' = IF GrantBad(actor) /= "none" THEN GrantBad(actor) ELSE bad
    /\ UNCHANGED << status, kill, stopPending, now, policyVer,
                    allowance, session, service, recoverable,
                    consumed, executed >>

Resolve(i, ok) ==
    /\ appr[i].state = "reserved"
    /\ appr[i].outcome = "unknown"
    /\ ok => appr[i].crossed
    /\ appr' = [appr EXCEPT ![i] =
                  [appr[i] EXCEPT !.outcome = IF ok THEN "success"
                                                   ELSE "failed"]]
    /\ UNCHANGED << status, kill, stopPending, now, policyVer,
                    allowance, session, service, recoverable, bad,
                    reserved, consumed, executed >>

Commit(i) ==
    /\ appr[i].state = "reserved"
    /\ appr[i].outcome = "success"
    /\ appr[i].crossed
    /\ appr' = [appr EXCEPT ![i] =
                  [appr[i] EXCEPT !.state = "consumed",
                                  !.commits = appr[i].commits + 1]]
    /\ reserved' = reserved - appr[i].amt
    /\ consumed' = consumed + appr[i].amt
    /\ executed' = Append(executed, appr[i].tx)
    /\ UNCHANGED << status, kill, stopPending, now, policyVer,
                    allowance, session, service, recoverable, bad >>

Release(i) ==
    /\ appr[i].state = "reserved"
    /\ appr[i].outcome = "failed"
    /\ ~appr[i].crossed
    /\ appr' = [appr EXCEPT ![i] =
                  [appr[i] EXCEPT !.state = "issued",
                                  !.outcome = "none"]]
    /\ reserved' = reserved - appr[i].amt
    /\ UNCHANGED << status, kill, stopPending, now, policyVer,
                    allowance, session, service, recoverable, bad,
                    consumed, executed >>

SignCommit(i) ==
    /\ appr[i].state = "reserved"
    /\ appr[i].outcome = "unknown"
    /\ ~appr[i].crossed
    /\ Live
    /\ bad' = IF GrantBad("principal") /= "none"
              THEN GrantBad("principal") ELSE bad
    /\ appr' = [appr EXCEPT ![i] =
                  [appr[i] EXCEPT !.crossed = TRUE]]
    /\ UNCHANGED << status, kill, stopPending, now, policyVer,
                    allowance, session, service, recoverable,
                    reserved, consumed, executed >>

Forfeit(i) ==
    /\ appr[i].state = "reserved"
    /\ appr[i].outcome = "failed"
    /\ appr[i].crossed
    /\ appr' = [appr EXCEPT ![i] =
                  [appr[i] EXCEPT !.state = "spent"]]
    /\ reserved' = reserved - appr[i].amt
    /\ UNCHANGED << status, kill, stopPending, now, policyVer,
                    allowance, session, service, recoverable, bad,
                    consumed, executed >>

Revoke ==
    /\ status = "active"
    /\ status' = "revoked"
    /\ UNCHANGED << kill, stopPending, now, policyVer, allowance,
                    session, service, recoverable, bad, reserved,
                    consumed, appr, executed >>

RequestStop ==
    /\ status = "active"
    /\ ~kill
    /\ ~stopPending
    /\ stopPending' = TRUE
    /\ UNCHANGED << status, kill, now, policyVer, allowance,
                    session, service, recoverable, bad, reserved,
                    consumed, appr, executed >>

ApplyStop ==
    /\ stopPending
    /\ kill' = TRUE
    /\ stopPending' = FALSE
    /\ UNCHANGED << status, now, policyVer, allowance, session,
                    service, recoverable, bad, reserved, consumed,
                    appr, executed >>

Tick ==
    /\ now < NOWMAX
    /\ now' = now + 1
    /\ UNCHANGED << status, kill, stopPending, policyVer, allowance,
                    session, service, recoverable, bad, reserved,
                    consumed, appr, executed >>

ChangePolicy ==
    /\ policyVer = 0
    /\ reserved = 0
    /\ policyVer' = 1
    /\ appr' = [i \in Ids |->
                  IF appr[i].state = "issued"
                  THEN [appr[i] EXCEPT !.state = "stale",
                                       !.outcome = "none"]
                  ELSE appr[i]]
    /\ UNCHANGED << status, kill, stopPending, now, allowance,
                    session, service, recoverable, bad, reserved,
                    consumed, executed >>

Restart ==
    /\ session' = 1 - session
    /\ UNCHANGED << status, kill, stopPending, now, policyVer,
                    allowance, service, recoverable, bad, reserved,
                    consumed, appr, executed >>

Crash ==
    /\ service = "up"
    /\ service' = "down"
    /\ session' = 0
    /\ UNCHANGED << status, kill, stopPending, now, policyVer,
                    allowance, recoverable, bad, reserved, consumed,
                    appr, executed >>

Recover ==
    /\ service = "down"
    /\ recoverable
    /\ service' = "up"
    /\ UNCHANGED << status, kill, stopPending, now, policyVer,
                    allowance, session, recoverable, bad, reserved,
                    consumed, appr, executed >>

SetRecoverable ==
    /\ ~recoverable
    /\ recoverable' = TRUE
    /\ UNCHANGED << status, kill, stopPending, now, policyVer,
                    allowance, session, service, bad, reserved,
                    consumed, appr, executed >>

Next ==
    \/ \E i \in Ids, tx \in Txs, amt \in Amts : Issue(i, tx, amt)
    \/ \E i \in Ids, actor \in {"principal", "stranger"} : Reserve(i, actor)
    \/ \E i \in Ids, ok \in BOOLEAN : Resolve(i, ok)
    \/ \E i \in Ids : Commit(i)
    \/ \E i \in Ids : Release(i)
    \/ \E i \in Ids : SignCommit(i)
    \/ \E i \in Ids : Forfeit(i)
    \/ Revoke
    \/ RequestStop
    \/ ApplyStop
    \/ Tick
    \/ ChangePolicy
    \/ Restart
    \/ Crash
    \/ Recover
    \/ SetRecoverable

Spec == Init /\ [][Next]_vars
             /\ WF_vars(ApplyStop)
             /\ WF_vars(Recover)
             /\ \A i \in Ids : WF_vars(Resolve(i, TRUE))
                                  /\ WF_vars(Resolve(i, FALSE))

(***************************************************************************)
(* Safety invariants. The COV mapping stands in COV-MAPPING.md.            *)
(***************************************************************************)

NoBadGrant == bad = "none"

AllowanceBound == consumed + reserved <= allowance

RECURSIVE SumAmt(_, _)
SumAmt(S, st) ==
    IF S = {} THEN 0
    ELSE LET i == CHOOSE x \in S : TRUE
         IN (IF appr[i].state = st THEN appr[i].amt ELSE 0)
            + SumAmt(S \ {i}, st)

Accounting ==
    /\ reserved = SumAmt(Ids, "reserved")
    /\ consumed = SumAmt(Ids, "consumed")

ConsumeNeedsSuccess ==
    \A i \in Ids : appr[i].state = "consumed" => appr[i].outcome = "success"

SingleConsume == \A i \in Ids : appr[i].commits <= 1

CurrentPolicyReserved ==
    \A i \in Ids : appr[i].state = "reserved" => appr[i].ver = policyVer

AllowanceFixed == allowance = ALLOWANCE

BoundExecution ==
    \A k \in DOMAIN executed :
        \E i \in Ids : appr[i].state = "consumed" /\ appr[i].tx = executed[k]

CrossingDiscipline ==
    \A i \in Ids : appr[i].state = "issued" => ~appr[i].crossed

SpentIsFailedCrossed ==
    \A i \in Ids : appr[i].state = "spent" =>
        appr[i].outcome = "failed" /\ appr[i].crossed

SuccessNeedsCrossing ==
    \A i \in Ids : appr[i].outcome = "success" => appr[i].crossed

(***************************************************************************)
(* Liveness properties, under the fairness conditions of Spec.             *)
(***************************************************************************)

StopLive == stopPending ~> kill

OutcomeLive ==
    \A i \in Ids :
        (appr[i].state = "reserved" /\ appr[i].outcome = "unknown")
            ~> (appr[i].state /= "reserved" \/ appr[i].outcome /= "unknown")

RecoveryLive == (service = "down" /\ recoverable) ~> (service = "up")

=============================================================================
