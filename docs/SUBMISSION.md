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
- [x] Live deployment link on Onyx testnet: https://onyx.testnets.gno.land/r/g1j5538t8vcqxtezgeemvmewlt08cgk9mn3tm3q3/pinjamkit — addpkg tx `RnQfxuRwkkNVxRmL1kfZ1QpYVDOKS6RAWaregkIxQXo=` (height 1837342), enabled by package approver, board renders with both demo items and settlements
- [ ] Demo video (register → borrow → return → confirm; show gnoweb board
      and the settlement summary, plus a damage-dispute resolve)
- [x] Tx hashes from the on-chain demo run 14 Dec 2026 (funding borrower: `j4SMdz8fLMIkUsPHfGmCtJq1LclbSOLHfsL8ewYc7m0=` height 1837326; funding inspector: `KMR6pNofCpijFuf9XNy72ZUsDsSGPP1JeIL2nuNK9dQ=` height 1841235).
      Item #1 clean: register `8Nn+zVUto8ZREs0Lg/zEP1K98ODl+5XsDC3JbfSgRLo=`, borrow `yTZlWhxMmD+CleCz00NAGxEaaJc1Ngf9S/J8YCxR34A=`, return `Ec6Bkk6sTfVOTvQczckWgPe6ablori30kMG+XZtuHfo=`, confirm `OO9BdLow58vrhT51j/lVcY78EnRej8fswcnQss8ReCo=` (owner 300,000 / refund 5,000,000 ugnot).
      Item #2 damage dispute: register `EVFrrXNQXCoSngGjqa96CMU24ZA+v4cj/rN0YflYGLA=`, borrow `juXH3fBS2bE4Uod+KYKkNd1ksrs4/48j9xXUtGHjZE4=`, return `8j56d6st3U0ma1zaRGvFiU+mqRB92czyYf8NIm6Ezz4=`, claim 500,000 `zygVQVrTQouiwdWEGc1x2+Up+nVxS8j3Es/bV134ubM=`, inspector resolve 300,000 `PMZbCw3WEKLyeCh2LNpwkQCplZu0iTs1UungmQSuinA=` (owner 400,000 / refund 1,700,000 ugnot). `HeldUgnot()` back to 0.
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
