# Deploy PinjamKit to Onyx testnet

Target: Gno.land testnet Onyx, chain ID `onyx-1`,
RPC `https://rpc.onyx.testnets.gno.land:443`, faucet https://faucet.gno.land.

## Current state (13 Dec 2026)

- Toolchain installed locally: gno / gnokey / gnodev / gnoweb **v1.8.1**.
- `gno test -v .` → 13/13 pass. `gno lint .` → clean.
- Onyx RPC reachable over HTTPS for reads (network `onyx-1`, height
  1,819,057 when checked 13 Dec 2026). Owner
  `g1upsgqczugzxyhvhhcqqka6zf46en4uxq0vc023` and borrower
  `g10xz3jazxkfn9du698cmnjdgqguk0es0ltm008l` are funded with exactly
  100 GNOT each (100,000,000 ugnot, verified on-chain via `auth/accounts`).
- Module path is set to
  `gno.land/r/g1upsgqczugzxyhvhhcqqka6zf46en4uxq0vc023/pinjamkit` and
  tests re-pass 13/13 after the rename.
- **Blocker: transaction broadcast from this VM.** The project owner
  explicitly approved the testnet broadcast on 13 Dec 2026 17:07 WIB, but
  as of that evening this machine's egress gate still stalls TLS to
  `rpc.onyx.testnets.gno.land` (CONNECT succeeds, the TLS handshake then
  times out with zero bytes; `gnokey` fails with "tls: first record does
  not look like a TLS handshake"). The gnoweb host
  `onyx.testnets.gno.land` and the faucet answer normally, and the realm
  page still returns 404, so nothing has been deployed yet. Retry the
  simulate + broadcast below once egress to the RPC host is actually
  open, or run the signing commands from a machine with direct internet.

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
