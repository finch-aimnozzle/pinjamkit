# Deploy PinjamKit to Onyx testnet

Target: Gno.land testnet Onyx, chain ID `onyx-1`,
RPC `https://rpc.onyx.testnets.gno.land:443`, faucet https://faucet.gno.land.

## Current state (14 Dec 2026)

- Toolchain installed locally: gno / gnokey / gnodev / gnoweb **v1.8.1**.
- `gno test -v .` -> 13/13 pass after the module rename below.
- The original owner/borrower keys (100 GNOT each) could not be used: the
  keybase password was not recorded anywhere. New testnet keys were created
  instead: owner `g1j5538t8vcqxtezgeemvmewlt08cgk9mn3tm3q3` (faucet-funded
  100 GNOT), borrower `g1zfzl3wmvhkus4wedp5zhuj0g95ndtc3l6zywwd` (funded
  10 GNOT by the owner, tx `j4SMdz8fLMIkUsPHfGmCtJq1LclbSOLHfsL8ewYc7m0=`,
  height 1837326; a second faucet drip was IP-rate-limited), inspector
  `g1xmcg0z8vgesdw2463c7czz8zr8rud6mqhnwpcz`.
- Module path: `gno.land/r/g1j5538t8vcqxtezgeemvmewlt08cgk9mn3tm3q3/pinjamkit`.
- **Deploy broadcast succeeded 14 Dec 2026**: simulate OK (gas used
  45,885,138), `addpkg` tx `RnQfxuRwkkNVxRmL1kfZ1QpYVDOKS6RAWaregkIxQXo=`,
  height 1837342. `gnokey` does not use the VM egress proxy, so RPC went
  through a local shim forwarding to the official egress proxy; the egress
  gate itself was not bypassed.
- **Activation done**: Onyx runs the `inert` code-submission policy, so the
  package was parked until a `PkgApprovers` address enabled it. By
  14 Dec 2026 06:08 WIB the realm page
  https://onyx.testnets.gno.land/r/g1j5538t8vcqxtezgeemvmewlt08cgk9mn3tm3q3/pinjamkit
  renders 200 with the PinjamKit board.
- **Demo run on-chain 14 Dec 2026** (inspector first funded 1 GNOT for gas,
  tx `KMR6pNofCpijFuf9XNy72ZUsDsSGPP1JeIL2nuNK9dQ=`, height 1841235):
  - Item #1 "Cordless drill", deposit 5,000,000 / fee 100,000 ugnot/day,
    borrowed 3 days attaching exactly 5,300,000 ugnot, returned clean:
    register `8Nn+zVUto8ZREs0Lg/zEP1K98ODl+5XsDC3JbfSgRLo=` (1841238),
    borrow `yTZlWhxMmD+CleCz00NAGxEaaJc1Ngf9S/J8YCxR34A=` (1841241),
    return `Ec6Bkk6sTfVOTvQczckWgPe6ablori30kMG+XZtuHfo=` (1841243),
    confirm `OO9BdLow58vrhT51j/lVcY78EnRej8fswcnQss8ReCo=` (1841246) —
    `LoanSettled`: ownerPay 300,000, refund 5,000,000, damage 0, late 0.
  - Item #2 "Projector", deposit 2,000,000 / fee 50,000 ugnot/day, borrowed
    2 days attaching 2,100,000 ugnot, owner claimed 500,000 damage,
    inspector assessed 300,000:
    register `EVFrrXNQXCoSngGjqa96CMU24ZA+v4cj/rN0YflYGLA=` (1841249),
    borrow `juXH3fBS2bE4Uod+KYKkNd1ksrs4/48j9xXUtGHjZE4=` (1841251),
    return `8j56d6st3U0ma1zaRGvFiU+mqRB92czyYf8NIm6Ezz4=` (1841254),
    claim `zygVQVrTQouiwdWEGc1x2+Up+nVxS8j3Es/bV134ubM=` (1841255),
    resolve `PMZbCw3WEKLyeCh2LNpwkQCplZu0iTs1UungmQSuinA=` (1841257) —
    `LoanSettled`: ownerPay 400,000 (fee+damage), refund 1,700,000.
  - Verified after: `HeldUgnot()` = 0, `IsAvailable(1/2)` = true, gnoweb
    board shows both items available with their last settlements.

## Steps

1. Create/import keys (owner = deployer, borrower, inspector):

   ```sh
   gnokey add owner
   gnokey add borrower
   gnokey add inspector
   gnokey list   # note the g1... addresses
   ```

2. Fund `owner` and `borrower` from https://faucet.gno.land (Onyx).
   The borrower needs at least deposit + fee for the demo loan
   (5.3 GNOT in `scripts/demo.sh`) plus gas.

3. Set the module path to the deployer namespace in `gnomod.toml`:

   ```toml
   module = "gno.land/r/<owner-g1-address>/pinjamkit"
   gno = "0.9"
   ```

   Re-run tests after the rename (`GNOROOT` set, see README). Note the test
   file's `realmAddr` constant must match the new path for the balance
   assertions, or keep tests on the `dev` path and only rename for deploy —
   packages are immutable, so the deployed path is final.

4. Deploy:

   ```sh
   gnokey maketx addpkg \
     -pkgpath "gno.land/r/<owner-g1-address>/pinjamkit" \
     -pkgdir . \
     -gas-fee 1000000ugnot -gas-wanted 100000000 \
     -max-deposit 20000000ugnot \
     -chainid onyx-1 \
     -remote https://rpc.onyx.testnets.gno.land:443 \
     owner
   ```

   Simulate first with `-simulate only` (it still needs `-gas-wanted`) and
   adjust gas from the simulation rather than trusting the values above.

5. Wait a few seconds for package activation, then verify:
   `https://onyx.testnets.gno.land/r/<owner-g1-address>/pinjamkit`
   should render the PinjamKit board. If it 404s after a minute, check the
   package path on the Onyx gpas service for a refusal reason.

6. Run the demo flow: `scripts/demo.sh` (register → borrow → return →
   confirm clean), then check `HeldUgnot()` returns to 0 and the item page
   shows the settlement summary. Record tx hashes in the submission.
