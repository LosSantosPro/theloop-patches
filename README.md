# theloop-patches

Local LineageOS 23.2 patches for the **theloop** (rainx) smart speaker port.

These live in a separate repo from the main device tree because:

1. Some target projects (notably `frameworks/base`) have upstream LineageOS
   history containing files >100 MB that GitHub refuses to accept on a fork.
   Exporting the per-device changes as patches lets us publish them without
   rewriting the full repo history.
2. Several of these changes are defensive hardening for the theloop that we
   chose not to upstream to LineageOS. Keeping them here makes it clear they
   are theloop-local.

## Repos with a real fork

Most theloop-local changes live directly on forks, applied via the
`theloop.xml` local_manifest in the main tree:

- `LosSantosPro/android_packages_apps_AudioFX`
- `LosSantosPro/android_packages_apps_FMRadio`
- `LosSantosPro/android_frameworks_native`
- `LosSantosPro/android_packages_modules_Bluetooth`
- `LosSantosPro/android_build`
- `LosSantosPro/android_system_core`
- `LosSantosPro/android_system_update_engine`

Those are pulled automatically by `repo sync`.

## Patches in this repo

- `frameworks_base/` — defensive fixes in `frameworks/base` that cannot be
  shipped via a fork because GitHub rejects the repo size. Applied on top
  of upstream `LineageOS/android_frameworks_base lineage-23.2`.

## Usage

After a fresh `repo sync` of your lineage23 tree, run:

```bash
./apply-patches.sh ~/lineage23
```

The script is idempotent. It checks each patch's `Change-Id` against the
target project's HEAD and skips anything already applied, so you can rerun
it safely.

To refresh the patch files from a newer local branch, re-run
`/tmp/create_patches_repo.sh` on the dev host.
