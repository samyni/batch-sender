# batch-sender

A small Solidity contract for sending the same ETH amount to many addresses in one transaction. It is written for solc 0.8.x, has no imports, and is meant as a readable learning reference for batch payout flows.

## Quick start

```bash
git clone https://github.com/samyni/batch-sender.git
cd batch-sender
bash scripts/compile.sh
```

The compile script writes `BatchSender.bin` and `BatchSender.abi` into `build/`.

## Function reference

| Function | Inputs | Returns | Notes |
| --- | --- | --- | --- |
| `disperse` | `address[] addresses`, `uint256 amount` | `uint256 total` | Payable; requires `msg.value == addresses.length * amount`. |
| `quote` | `address[] addresses`, `uint256 amount` | `total`, `valid` | View helper for the expected cost. |
| `isBatchValid` | `address[] addresses`, `uint256 amount` | `bool` | Checks count and amount bounds. |
| `preview` | `address[] addresses`, `uint256 amount` | `count`, `total`, `funded` | Shows whether the contract balance covers the batch. |
| `maxAmountPerRecipient` | none | `uint256` | Largest amount supported by the current balance and limit. |
| `batchDigest` | `address[] addresses`, `uint256 amount` | `bytes32` | Stable digest for off-chain bookkeeping. |
| `setMaxBatchSize` | `uint256 newSize` | none | Owner only; valid range is 1 to 500. |
| `withdraw` | `address payable recipient` | none | Owner only; sends any stray balance. |
| `transferOwnership` | `address newOwner` | none | Owner only; zero address is rejected. |

## Script options

| Variable | Default | Purpose |
| --- | --- | --- |
| `SOLC_BIN` | `solc` | Solidity compiler command to run. |
| `OUT_DIR` | `build` | Directory for `.bin` and `.abi` output. |

| Exit code | Meaning |
| --- | --- |
| `0` | Compilation finished. |
| `1` | `solc` is missing from `PATH`. |
| `2` | `solc` rejected the contract. |

## Example

Two recipients at `0.01 ETH` each:

```text
addresses = [0x0000000000000000000000000000000000000001, 0x0000000000000000000000000000000000000002]
amount    = 10000000000000000
total     = 20000000000000000
msg.value = 20000000000000000
event     BatchSent(sender, 2, 10000000000000000, 20000000000000000)
```

If `msg.value` is different, `disperse` reverts with `ValueMismatch(expected, received)` before sending funds.

## Tests

There is no external test framework in this repository. Run the compiler check after edits:

```bash
bash scripts/compile.sh
```

For a manual check, call `quote` first, then call `disperse` with exactly the returned total. Use a local chain and test accounts only.
