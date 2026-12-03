# State

Verified repository snapshot on 2026-12-03. The feature tip identifies the source immediately before this documentation commit. Use Git to resolve the current tip.

- Branch for this copy is `feature/location-depletion`.
- Verified feature tip is `21695add50496d7673612770df2d634d9c53cbc8`.
- Implementation for this branch. Storage locations, numeric stock, refill inference, and depletion forecasts. Schema v3. Manual SQLite backups. The scheduled backup and nutrition work is on the combined branch.

## Branch inventory and evidence

| Branch | Verified feature tip | Evidence |
| --- | --- | --- |
| `main` | `e63272d29f91c1d7d3ca01720e5a032db670bdf1` | Source and schema inspected. No new runtime verification attributed to main. |
| `feature/location-depletion` | `21695add50496d7673612770df2d634d9c53cbc8` | [Successful debug build](https://github.com/amanfucci/baly_groceries_tracker/actions/runs/46249385876) |
| `feature/automatic-daily-backup` | `454d7c3c1eff449d4d8697f2b906a4a553c1ec90` | [Successful debug build, analysis and 14 tests](https://github.com/amanfucci/baly_groceries_tracker/actions/runs/46871267641) · [Successful release-mode build](https://github.com/amanfucci/baly_groceries_tracker/actions/runs/46871267702) |

## Completed and checked

- `533e27f` added daily backups, `f067492` merged the location changes, and `454d7c3` added nutrition and JSON interchange. The merge's debug workflow also passed. [Merge build](https://github.com/amanfucci/baly_groceries_tracker/actions/runs/46600726703)
- Prior workspace checks exercised older SQLite snapshots, nutrition estimates and navigation, JSON round trips and restore using desktop SQLite plus a mocked picker, and mixed-format rotation using a simulated Android document provider. These are historical local reports, with no claimed hardware test.
- The rewritten README and six feature screenshots were still local on the combined checkout at handoff. Preserve that worktree. Documentation here does not land those separate edits.
- The local APK build had previously hit workspace disk limits. GitHub Actions subsequently produced APKs. Physical-device behavior and distribution prerequisites remain open in [TASKS.md](TASKS.md).
