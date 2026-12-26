# Security notes

- `disperse` uses `call` with all available gas. Reentrancy is limited because state updates happen after the transfer loop; a recipient could call back into `disperse` with new funds.
- `withdraw` sends the full balance and is owner-only.
- `transferOwnership` rejects the zero address.
- `setMaxBatchSize` is capped at 500 to keep loops bounded.
- `quote` and `preview` are view helpers and do not move funds.
- `batchDigest` is not a signature scheme. It is only a bookkeeping hash.
- Always test with small amounts on a local chain first.
