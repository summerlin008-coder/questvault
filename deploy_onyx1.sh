#!/usr/bin/env bash
set -euo pipefail

# Generic, reproducible deployment script for Gno.land onyx-1 testnet.
# Usage:
#   GNO_KEY_NAME=mykey GNO_ADDR=g1... ./deploy_onyx1.sh
# Optional: set GNO_KEY_PASSWORD_FILE to pass keystore password non-interactively.

GNOKEY="${GNOKEY:-gnokey}"
REMOTE="${GNO_REMOTE:-https://rpc.latest.testnets.gno.land:443}"
CHAIN_ID="${GNO_CHAIN_ID:-onyx-1}"
KEY_NAME="${GNO_KEY_NAME:-summer_gno}"
ADDR="${GNO_ADDR:-g1fj4pjzetfm9u6earr8n2739pgnlmssvr9grhy2}"
ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"

run_gnokey() {
  if [ -n "${GNO_KEY_PASSWORD_FILE:-}" ] && [ -f "$GNO_KEY_PASSWORD_FILE" ]; then
    local pw
    pw=$(grep '^KEY_PASSWORD=' "$GNO_KEY_PASSWORD_FILE" | cut -d= -f2-)
    printf "%s\n" "$pw" | "$GNOKEY" "$@" -insecure-password-stdin
  else
    "$GNOKEY" "$@"
  fi
}

echo "=== 1. Checking $CHAIN_ID balance for $ADDR ==="
"$GNOKEY" query "bank/balances/$ADDR" -remote "$REMOTE"

echo "=== 2. Deploying p/$ADDR/escrowmath ==="
run_gnokey maketx addpkg \
  -pkgpath "gno.land/p/$ADDR/escrowmath" \
  -pkgdir "$ROOT_DIR/p/escrowmath" \
  -gas-fee "1000000ugnot" \
  -gas-wanted "15000000" \
  -chainid "$CHAIN_ID" \
  -remote "$REMOTE" \
  -broadcast \
  "$KEY_NAME"

echo "=== 3. Deploying r/$ADDR/questboard ==="
run_gnokey maketx addpkg \
  -pkgpath "gno.land/r/$ADDR/questboard" \
  -pkgdir "$ROOT_DIR/r/questboard" \
  -gas-fee "2000000ugnot" \
  -gas-wanted "42000000" \
  -chainid "$CHAIN_ID" \
  -remote "$REMOTE" \
  -broadcast \
  "$KEY_NAME"

echo "=== 4. Seeding live Quest #1 on $CHAIN_ID ==="
run_gnokey maketx call \
  -pkgpath "gno.land/r/$ADDR/questboard" \
  -func "CreateQuest" \
  -args "Build Lightweight Onyx-1 Event Streamer" \
  -args "Create a zero-dependency CLI that listens to QuestVault QuestCreated and QuestSettled events on onyx-1 RPC and outputs JSONL." \
  -args "https://github.com/summerlin008-coder/questvault" \
  -args "" \
  -args "0" \
  -args "50000" \
  -send "2500000ugnot" \
  -gas-fee "1000000ugnot" \
  -gas-wanted "10000000" \
  -chainid "$CHAIN_ID" \
  -remote "$REMOTE" \
  -broadcast \
  "$KEY_NAME"

echo "=== 5. Verifying live Render() on $CHAIN_ID ==="
"$GNOKEY" query "vm/qrender" -data "gno.land/r/$ADDR/questboard:" -remote "$REMOTE"
