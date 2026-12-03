# Tasks

Status is recorded as of 2026-12-03. Reconfirm open items against STATE and the branch before editing.

| Priority | Status | Work and acceptance |
| --- | --- | --- |
| High | Unverified on device | Verify upgrade from v2/v3 with representative inventory, shopping entries, settings and restock history on Android. Confirm profile defaults, JSON and SQLite restore after restart, and that a rejected import preserves the active database. |
| High | Unverified on device | Test Android folder selection and persisted access after reboot, background scheduling, mixed JSON/DB rotation, revoked access, and notification scheduling after restore. Verify behaviors separately from the desktop SQLite and simulated provider checks. |
| High | Open distribution question | Confirm branding permission or plan distinct branding and application ID before public distribution, consistent with TRADEMARK.md. Verify signing certificates and version codes for each intended upgrade path. No approval or compatibility is established here. |
| Medium | Local work observed | The feature branch worktree contained a rewritten README and six real Flutter fixture captures under `assets/screenshots/fork/`. Inspect status and preserve them. Publishing those changes is a separate task unless authorized. |
| Medium | Open model question | Decide whether to retain raw measured pre-refill quantities or use a richer inference model. Current records retain item-state JSON and inferred rates. Any change needs a documented migration/backup contract and tests for missing measurements, stockouts and same-day refills. |
| Low | CI maintenance | Review the runner's Node 20 deprecation annotation for pinned checkout/java actions. If changed, verify workflows on their intended branches with artifact packaging intact. |

Current tests do not establish physical-device behavior. No additional device defect has been confirmed.
