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
- **Activation pending**: Onyx runs the `inert` code-submission policy, so
  the package is parked (`vm/qpkgmeta_json` status `inert`, reason "waiting
  for a package approver to enable it") until a `PkgApprovers` address sends
  `MsgEnablePackage` (the gpao approval daemon). The realm page 404s until
  then. Once live, run the demo flow below and record its tx hashes.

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
