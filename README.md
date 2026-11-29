# QuestVault — Trust-Minimized Micro-Bounty & Milestone Escrow on Gno.land

**QuestVault** is a native `ugnot` micro-bounty and milestone escrow protocol built in pure Gno (`gno = "0.9"`, tested on `gno v1.8.0`) and deployed live on Gno.land `onyx-1`. It cleanly separates reusable deterministic accounting logic (`p/.../escrowmath`) from live on-chain custody and interactive Markdown UI (`r/.../questboard`).

## Live Testnet Deployment (`onyx-1`)
- **Live Realm UI (`gnoweb`)**: https://onyx.testnets.gno.land/r/g1fj4pjzetfm9u6earr8n2739pgnlmssvr9grhy2/questboard
- **Live Settled Quest #1**: https://onyx.testnets.gno.land/r/g1fj4pjzetfm9u6earr8n2739pgnlmssvr9grhy2/questboard:quest/1
- **Live Leaderboard**: https://onyx.testnets.gno.land/r/g1fj4pjzetfm9u6earr8n2739pgnlmssvr9grhy2/questboard:leaderboard
- **Reusable Pure Package (`escrowmath`)**: https://onyx.testnets.gno.land/p/g1fj4pjzetfm9u6earr8n2739pgnlmssvr9grhy2/escrowmath
- **Demo Video (1080p MP4)**: https://raw.githubusercontent.com/summerlin008-coder/questvault/main/demo/questvault_demo.mp4
- **RPC Endpoint**: `https://rpc.latest.testnets.gno.land:443` (`chain_id = onyx-1`)

### Verified On-Chain Transactions (`onyx-1`)
| Action | Block | TX Hash |
| :--- | :--- | :--- |
| Deploy `p/.../escrowmath` | `1489185` | `apqQLJUxRRzgDI5SaByg7RbO8c6pNo6PD3QQ9sQb3C0=` |
| Deploy `r/.../questboard` | `1489562` | `+qfVwuWkc6h7tj2wI/+Y7waRWZXaFu55U0QT8USNBN0=` |
| `CreateQuest #1` (`2.5 GNOT` escrowed) | `1489573` | `ZyswSbcPDJdekPHqw2BkKM1O913H+nRXlCHvBr/7d74=` |
| `CreateQuest #2` (`5.0 GNOT` arbiter-protected) | `1489574` | `aJsgw7aiLprv257+2OdK4j5LfSgEzxCGKPA/4XGacqw=` |
| `SubmitWork #1` (`WorkSubmitted` event) | `1489575` | `5/pbeV0vUlwWId77yfUi30sanvSvmRbAfiGIObOp+Is=` |
| `ApproveAndPay #1` (`2.5 GNOT` settled to worker) | `1489576` | `JxEiiLcFZsqV7L+qq/gqGi16+r67jRG3fGIq9eK89Vo=` |

## Why QuestVault?
- **0% Fee Happy Path**: Creators lock real `ugnot` into realm escrow; upon approval, 100% of escrowed funds transfer atomically to the contributor with zero protocol extraction.
- **Zero-Dust Arbiter Dispute Resolution**: Contested submissions can be escalated to a quest's designated neutral arbiter, who resolves with any `0..10000` bps split using `escrowmath.ComputeDisputeSplit` — mathematically guaranteeing `WorkerAmount + CreatorAmount + ArbiterAmount == TotalEscrow`.
- **Permissionless Timeout Safety**: After `DeadlineHeight` passes (`runtime.ChainHeight() > deadlineHeight`), anyone can trigger `ClaimTimeoutRefund` to return unspent escrow back to the creator — funds can never be permanently locked.
- **Gno v1.8.0 Security First**: Enforces `cur.Previous().IsUserCall()` EOA protection around `unsafe.OriginSend()`, checks-effects-interactions state transitions before `banker.SendCoins`, Bech32 arbiter validation, and structured `chain.Emit` events.
- **Native `gnoweb` UI**: Full multi-route `Render(path)` Markdown dashboard (`/`, `:quest/<id>`, `:leaderboard`, `:user/<addr>`) with `?help&__func=...` interactive transaction links.

## Architecture

```
questvault/
├── gnowork.toml                  # Gno 0.9 multi-module workspace
├── p/escrowmath/                 # Pure, reusable, zero-state Gno package (importable by other realms)
│   ├── gnomod.toml               # gno.land/p/g1fj4pjzetfm9u6earr8n2739pgnlmssvr9grhy2/escrowmath
│   ├── escrowmath.gno            # Basis-point split math, state machine, deadline & proof-hash validation
│   └── escrowmath_test.gno       # Conservation, validation, transition & formatting tests (4/4 PASS)
├── r/questboard/                 # Live stateful escrow realm
│   ├── gnomod.toml               # gno.land/r/g1fj4pjzetfm9u6earr8n2739pgnlmssvr9grhy2/questboard
│   ├── questboard.gno            # Custody, submissions, approval, dispute split, timeout refund, Render()
│   └── questboard_test.gno       # Full VM end-to-end tests incl. panic guards via revive() (3/3 PASS)
├── demo/questvault_demo.mp4      # 1080p walkthrough video
└── deploy_onyx1.sh               # Reproducible deployment & demo-seeding script for onyx-1 testnet
```

## Reusing `p/.../escrowmath` in Your Own Gno Realm
```go
import "gno.land/p/g1fj4pjzetfm9u6earr8n2739pgnlmssvr9grhy2/escrowmath"

// Compute exact zero-dust dispute payout (5% arbiter fee, 60% worker / 40% creator)
split, err := escrowmath.ComputeDisputeSplit(1_000_000, 500, 6000)
// split.ArbiterAmount == 50_000, split.WorkerAmount == 570_000, split.CreatorAmount == 380_000
```

## Running Tests Locally
```bash
gno test -v ./p/escrowmath ./r/questboard
```
Expected output:
```text
ok      ./p/escrowmath  (4/4 PASS)
ok      ./r/questboard  (3/3 PASS)
```

## CLI Walkthrough (`gnokey`)
```bash
# 1. Create a funded quest (1 GNOT = 1,000,000 ugnot)
gnokey maketx call \
  -pkgpath "gno.land/r/g1fj4pjzetfm9u6earr8n2739pgnlmssvr9grhy2/questboard" \
  -func "CreateQuest" \
  -args "Build Gno Event Watcher" \
  -args "Write a lightweight CLI that streams QuestCreated events from onyx-1 RPC" \
  -args "https://github.com/summerlin008-coder/questvault" \
  -args "" -args "0" -args "50000" \
  -send "1000000ugnot" \
  -gas-fee "1000000ugnot" -gas-wanted "10000000" \
  -chainid "onyx-1" -remote "https://rpc.latest.testnets.gno.land:443" \
  -broadcast <your-key>

# 2. Submit verifiable proof of work (PR URL + Git commit SHA)
gnokey maketx call \
  -pkgpath "gno.land/r/g1fj4pjzetfm9u6earr8n2739pgnlmssvr9grhy2/questboard" \
  -func "SubmitWork" \
  -args "1" \
  -args "https://github.com/summerlin008-coder/questvault" \
  -args "1aafa0d5876f07ddff1720a03376e896cd99ea6f" \
  -args "Implemented event watcher with unit tests" \
  -gas-fee "1000000ugnot" -gas-wanted "10000000" \
  -chainid "onyx-1" -remote "https://rpc.latest.testnets.gno.land:443" \
  -broadcast <your-key>

# 3. Approve winning submission & release 100% escrowed ugnot
gnokey maketx call \
  -pkgpath "gno.land/r/g1fj4pjzetfm9u6earr8n2739pgnlmssvr9grhy2/questboard" \
  -func "ApproveAndPay" \
  -args "1" -args "1" \
  -gas-fee "1000000ugnot" -gas-wanted "10000000" \
  -chainid "onyx-1" -remote "https://rpc.latest.testnets.gno.land:443" \
  -broadcast <your-key>
```
