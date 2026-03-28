# Decentralized Raffle System

Foundry-based Solidity demo for a round-based raffle where players enter with a fixed ticket price, the operator closes the round, draws a winner, and the winner withdraws the prize with a pull-payment flow.

## What This Project Shows

This repository is designed for:

1. interview demos about contract state machines
2. portfolio examples for round-based on-chain games
3. practicing Foundry tests around entry, draw, payout, and refund flows

## Features

1. fixed entry fee per round
2. capped number of players per round
3. explicit round lifecycle
4. pull-based prize withdrawal
5. cancellation flow with participant refunds
6. clean Foundry test coverage

## Round Lifecycle

Each round moves through one of these states:

1. `Open`
2. `Closed`
3. `Drawn`
4. `Cancelled`

The operator can:

1. close a round once enough players have entered
2. draw a winner after closure
3. cancel a round and refund players
4. start the next round after settlement

## Quick Start

### macOS / Linux

```bash
chmod +x easy_start.sh
./easy_start.sh
```

### Windows

Use WSL 2 and run the same commands from the Linux section.

## Local Commands

Build:

```bash
forge build
```

Run tests:

```bash
forge test -vv
```

Check formatting:

```bash
forge fmt --check
```

## Security Note

This repository uses `block.prevrandao` mixed with a caller-provided seed for a simple demo draw. That is good enough for a local learning project, but production raffles should use a stronger randomness source such as a VRF integration.

## Project Structure

```text
src/
  DecentralizedRaffle.sol
test/
  DecentralizedRaffle.t.sol
foundry.toml
Makefile
easy_start.sh
```

## License

MIT. See [LICENSE](./LICENSE).

