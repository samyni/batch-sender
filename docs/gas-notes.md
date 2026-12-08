# Gas notes

`disperse` is a loop over `address[]`. Each recipient costs one external call and one event log at the batch level.

## Costs

- Base transaction cost: 21000 gas.
- Calldata: 16 gas per non-zero byte, 4 gas per zero byte.
- Each ETH transfer: 9000 gas stipend plus call overhead.
- Cold recipient account: extra 2600 gas for the first transfer.
- Event `BatchSent`: three indexed/data words plus base log cost.

## Practical limits

- The default maximum batch is 500 recipients.
- A batch of 500 unique recipients can exceed a normal block gas limit.
- Keep batches small on public networks and measure on the target chain.
- `setMaxBatchSize` can lower the limit without changing code.

## Safety checks

- `disperse` checks `msg.value` before any transfer.
- A failed transfer reverts the whole batch.
- `withdraw` is owner-only and rejects a zero recipient.

## Reading the numbers

Gas numbers vary by chain, compiler version, and storage warmth. Re-run the compile script after changing the compiler, then measure with a local node.
