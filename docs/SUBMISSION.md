# DoraHacks BUIDL draft — PinjamKit (do not submit yet)

Hackathon: Gnome Tavern (DoraHacks / Gno.land). Deadline 18 Dec 2026 01:00 UTC
(08:00 WIB). Target submit: 17 Dec 2026 evening WIB at the latest.

## Project name

PinjamKit — community tool lending on Gno.land

## Short description

A peer-to-peer equipment lending library as a single Gno realm: list a tool
with a refundable deposit and daily fee, borrowers lock deposit + fee in the
realm, condition evidence is hashed at listing and return, late days and
inspector-assessed damage deduct from the deposit, and a tool never returned
forfeits the deposit after a 7-day grace period. Every ugnot held is
accounted as exactly one active loan, auditable via `HeldUgnot()`.

## What to fill in before submitting

- [x] Public repo URL: https://github.com/finch-aimnozzle/pinjamkit
- [ ] Live deployment link on Onyx testnet: addpkg tx `RnQfxuRwkkNVxRmL1kfZ1QpYVDOKS6RAWaregkIxQXo=` (height 1837342), realm `gno.land/r/g1j5538t8vcqxtezgeemvmewlt08cgk9mn3tm3q3/pinjamkit` — inert, waiting approver enable
- [ ] Demo video (register → borrow → return → confirm; show gnoweb board
      and the settlement summary, plus a damage-dispute resolve)
- [ ] Tx hashes from the on-chain demo run (funding borrower: `j4SMdz8fLMIkUsPHfGmCtJq1LclbSOLHfsL8ewYc7m0=` height 1837326; demo calls pending realm activation)
- [x] Confirm DoraHacks registration for this hackathon on Sohib's account (registered 13 Dec 2026)

## Judging angles

- Technical quality (40%): exact-payment escrow with direct-call envelope
  checks, capped deductions, conservation invariant, 13 unit tests covering
  clean/late/damage/forfeit paths and every authorization rejection.
- User appeal (20%): tool libraries are a real community pattern; the
  gnoweb board needs no frontend or wallet to browse.
- Creativity (20%): physical-world lending with evidence hashes and a named
  inspector, rather than another quest board / prediction market / split tab.
- Documentation and demo (20%): README with worked example, deploy runbook,
  demo script, honest limitations section.
