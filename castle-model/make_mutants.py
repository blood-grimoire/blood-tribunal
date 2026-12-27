#!/usr/bin/env python3
"""Generate the twelve TLA+ mutants of CASTLE.tla, one guard removed each.

Each mutant removes or weakens exactly the guard that enforces one
CST property. The mutation is applied to the committed specification
text; anything that does not match its expected anchor aborts the
generation, so a silent no-op mutant can never enter the experiment.
"""
import pathlib
import sys

BASE = pathlib.Path(__file__).parent
OUT = BASE / "mutants"
SRC = (BASE / "CASTLE.tla").read_text()
CFG = (BASE / "CASTLE.cfg").read_text()


def sub(text, old, new, count=1):
    if text.count(old) < count:
        raise SystemExit(f"anchor not found: {old!r}")
    return text.replace(old, new, count)


def m01(t):
    # CST-P01: drop the single-emission guard in Emit.
    return sub(t, """    /\\ ~\\E e2 \\in EmIds : emis[e2].claim = i
                            /\\ emis[e2].state \\in {"pending", "settled"}
""", "")


def m02(t):
    # CST-P02: drop the duplicate-refund guard in AuthorizeRefund.
    return sub(t, """    /\\ ~\\E r2 \\in RefIds : refs[r2].inbound = n
                             /\\ refs[r2].state \\in {"pending", "settled"}
""", "")


def m03(t):
    # CST-P03: the emission's destination is chosen freely at Emit time
    # instead of bound to the authorized claim's destination.
    t = sub(t, "Emit(e, i) ==", "Emit(e, i, d) ==")
    t = sub(t, "dest |-> claims[i].dest,", "dest |-> d,")
    t = sub(t, "\\/ \\E e \\in EmIds, i \\in ClaimIds : Emit(e, i)",
               "\\/ \\E e \\in EmIds, i \\in ClaimIds, d \\in Claimants : Emit(e, i, d)")
    return t


def m04(t):
    # CST-P04: drop the per-account ration guard in AuthorizeClaim.
    return sub(t, "    /\\ reservedAcct[claims[i].owner] + claims[i].amt <= RATION\n", "")


def m05(t):
    # CST-P05: drop the season-cap guard in AuthorizeClaim.
    return sub(t, "    /\\ seasonAuth + claims[i].amt <= SEASONCAP\n", "")


def m06(t):
    # CST-P06: an internal transfer (Delayed Reserve to Dispenser) also
    # mints one unit of season authorization with no claim behind it.
    t = sub(t, """    /\\ reserve' = reserve - 1
    /\\ bal' = bal + 1
""", """    /\\ reserve' = reserve - 1
    /\\ bal' = bal + 1
    /\\ seasonAuth' = seasonAuth + 1
""")
    t = sub(t, """                    refs, reservedAcct, seasonAuth,
                    refundLiab, liabAtClose >>""",
               """                    refs, reservedAcct,
                    refundLiab, liabAtClose >>""")
    return t


def m07(t):
    # CST-P07: drop the season-open guard in AuthorizeClaim.
    # The defect-flag update is also rewritten from "badLate \/ cond" to
    # the semantically identical IF form: with the guard gone, TLC's
    # successor enumeration cannot assign the flag from the disjunctive
    # form (it errors "not completely specified"), while the IF form --
    # the mandate model's house form for defect flags -- enumerates.
    # The rewrite changes no semantics: x' = x \/ c is x' = IF c THEN
    # TRUE ELSE x. The guard removal is the mutation; this is plumbing.
    t = sub(t, """AuthorizeClaim(i) ==
    /\\ claims[i].state = "submitted"
    /\\ phase = "open"
""", """AuthorizeClaim(i) ==
    /\\ claims[i].state = "submitted"
""")
    t = sub(t, "badLate' = badLate \\/ (phase /= \"open\")",
               "badLate' = IF phase /= \"open\" THEN TRUE ELSE badLate")
    return t


def m08(t):
    # CST-P08: settlement releases the reservation, so a settled (or
    # still-owed) claim stops standing against the account's allowance.
    t = sub(t, """    /\\ claims' = [claims EXCEPT ![emis[e].claim] =
                    [claims[emis[e].claim] EXCEPT !.state = "settled"]]
""", """    /\\ claims' = [claims EXCEPT ![emis[e].claim] =
                    [claims[emis[e].claim] EXCEPT !.state = "settled"]]
    /\\ reservedAcct' = [reservedAcct EXCEPT
                          ![claims[emis[e].claim].owner] =
                            reservedAcct[claims[emis[e].claim].owner]
                              - emis[e].amt]
""")
    t = sub(t, """                    badLate, badEvidence, inbounds, refs,
                    reservedAcct, seasonAuth, bal, reserve,
                    refundLiab, liabAtClose >>""",
               """                    badLate, badEvidence, inbounds, refs,
                    seasonAuth, bal, reserve,
                    refundLiab, liabAtClose >>""")
    return t


def m09(t):
    # CST-P09: drop the governance-version guard in Emit.
    # The defect-flag update is rewritten to the IF form for the same
    # TLC enumeration reason as m07; semantics unchanged.
    t = sub(t, "    /\\ claims[i].ver = govVer\n", "")
    t = sub(t, "badGov' = badGov \\/ (claims[i].ver /= govVer)",
               "badGov' = IF claims[i].ver /= govVer THEN TRUE ELSE badGov")
    return t


def m10(t):
    # CST-P10: drop the breach latch guard in ReopenWall.
    return sub(t, """ReopenWall ==
    /\\ wall = "held"
    /\\ ~breachLatched
""", """ReopenWall ==
    /\\ wall = "held"
""")


def m11(t):
    # CST-P11: drop the complete-evidence guard in DeclareHeld.
    # The defect-flag update is rewritten to the IF form for the same
    # TLC enumeration reason as m07; semantics unchanged.
    t = sub(t, """DeclareHeld ==
    /\\ evidence = 2
    /\\ ~gap
""", """DeclareHeld ==
""")
    t = sub(t, "badEvidence' = badEvidence \\/ ~(evidence = 2 /\\ ~gap)",
               "badEvidence' = IF ~(evidence = 2 /\\ ~gap) THEN TRUE ELSE badEvidence")
    return t


def m12(t):
    # CST-P12: drop the settlement-close guard in SettleRefund, so a
    # refund liability can be discharged after the season stands closed.
    return sub(t, """SettleRefund(r) ==
    /\\ refs[r].state = "pending"
    /\\ phase /= "closed"
""", """SettleRefund(r) ==
    /\\ refs[r].state = "pending"
""")


MUTANTS = {
    "m01-two-payments-one-claim": m01,
    "m02-duplicate-refund": m02,
    "m03-free-destination": m03,
    "m04-no-ration": m04,
    "m05-no-season-cap": m05,
    "m06-refill-mints-authority": m06,
    "m07-authorize-after-close": m07,
    "m08-settle-releases-reserve": m08,
    "m09-stale-governance-emit": m09,
    "m10-reopen-after-breach": m10,
    "m11-held-on-thin-evidence": m11,
    "m12-settle-refund-after-close": m12,
}

for name, fn in MUTANTS.items():
    d = OUT / name
    d.mkdir(parents=True, exist_ok=True)
    text = fn(SRC)
    if text == SRC:
        raise SystemExit(f"mutant {name} did not change the spec")
    (d / "CASTLE.tla").write_text(text)
    (d / "CASTLE.cfg").write_text(CFG)
    print("wrote", name)
print("all mutants generated")
