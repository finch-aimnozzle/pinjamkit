#!/bin/sh
# PinjamKit demo flow against a deployed realm.
# Prereqs: keys owner/borrower/inspector in gnokey, owner+borrower funded,
# realm deployed at $PKG. See docs/DEPLOY.md.
set -eu

PKG="${PKG:?set PKG=gno.land/r/<owner-g1-address>/pinjamkit}"
REMOTE="${REMOTE:-https://rpc.onyx.testnets.gno.land:443}"
CHAINID="${CHAINID:-onyx-1}"
GNOKEY="${GNOKEY:-gnokey}"
INSPECTOR="${INSPECTOR:?set INSPECTOR=<inspector g1 address>}"
HASH_A="aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
HASH_B="bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb"
GAS="-gas-fee 100000ugnot -gas-wanted 20000000 -chainid $CHAINID -remote $REMOTE"

call() { # key func args... ; extra flags via SEND env
  key="$1"; func="$2"; shift 2
  # shellcheck disable=SC2086
  $GNOKEY maketx call -pkgpath "$PKG" -func "$func" $GAS ${SEND:-} "$@" "$key"
  SEND=""
}

echo "== 1. owner lists a drill: 5 GNOT deposit, 0.1 GNOT/day, max 14 days"
call owner RegisterItem -args "Cordless drill" -args "tools" -args "$HASH_A" \
  -args 5000000 -args 100000 -args 14 -args "$INSPECTOR"

echo "== 2. borrower borrows item 1 for 3 days, attaching exactly 5.3 GNOT"
SEND="-send 5300000ugnot" call borrower Borrow -args 1 -args 3

echo "== 3. borrower marks the return with condition evidence hash"
call borrower MarkReturned -args 1 -args "$HASH_B"

echo "== 4. owner confirms a clean return (damage claim 0)"
call owner ConfirmReturn -args 1 -args 0

echo "== 5. verify: item available again, nothing held"
$GNOKEY query vm/qeval -remote "$REMOTE" -data "$PKG.IsAvailable(1)"
$GNOKEY query vm/qeval -remote "$REMOTE" -data "$PKG.HeldUgnot()"
$GNOKEY query vm/qeval -remote "$REMOTE" -data "$PKG.ItemSummary(1)"
echo "Demo done. Open the realm page on gnoweb to see the settlement summary."
