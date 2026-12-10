# Deployment checklist

- [ ] Compile with the intended solc 0.8.x release.
- [ ] Run `bash scripts/compile.sh` and inspect `build/BatchSender.abi`.
- [ ] Choose an initial `maxBatchSize` between 1 and 500.
- [ ] Deploy `BatchSender` with that constructor value.
- [ ] Confirm `owner()` is the expected deployer account.
- [ ] Fund the contract only when testing `withdraw`.
- [ ] Call `quote` for a sample batch before `disperse`.
- [ ] Test a two-recipient batch on a local chain.
- [ ] Check the `BatchSent` event fields in the explorer.
- [ ] Record the deployed address and compiler version.
- [ ] Lower `maxBatchSize` if block gas limits are tight.
