# Roblox ProcessReceipt idempotency example

A small, tested Luau reference for handling `MarketplaceService.ProcessReceipt` so a developer product is **granted once**, even when Roblox calls the callback again.

MIT licensed. Free to copy into your game.

## The rule it shows

1. Look up the player's **loaded, locked** data. If there is none, return `NotProcessedYet`; Roblox will ask again.
2. If the `PurchaseId` is not in the data's `Receipts` list, grant the product and add the id **in the same data you save**.
3. Save. Return `PurchaseGranted` only when the save succeeded. Save even when the id was already there, because the earlier save may have failed.

## Files

- `src/Receipts.luau`: the logic, with no Roblox services (testable)
- `src/init.server.luau`: how to wire it into `ProcessReceipt`; replace the stand-in data layer and save with yours
- `tests/receipts.luau`: tests for a double call, a failed save, an unknown product, a leaving player, a lost lock, and the id limit

## Run the tests

```
rokit install
lune run tests/receipts
```

## Learn more

- Guide: [Roblox ProcessReceipt and Game Pass guide](https://kelvarionworks.com/roblox/monetization-processreceipt-and-gamepass-guide/)
- Debugging duplicates: [Fix duplicate purchase grants and session lock bugs](https://kelvarionworks.com/roblox/fix-roblox-duplicate-purchase-grants-and-session-lock-bugs/)
- A fuller, ready-made version with saves, purchases and tests: [MonetizeSafe on the Creator Store](https://create.roblox.com/store/asset/125332396455898) ($24.99)

This sample is not a data layer. It does not load, lock or save data; your data layer must give it loaded, locked data and a save that reports success.
