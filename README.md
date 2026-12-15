# Redwood Xiaomi apps

Prebuilt stock Xiaomi apps to include in custom ROM builds, kept apart from
redwood-miuicamera so the device tree can pick them
one by one.

### Supported devices
* Poco X5 Pro 5g (redwood)

### How to use?

* Clone this repo to `vendor/xiaomi/redwood-xiaomiapps`
* Inherit it from `device.mk` in device tree, after redwood-miuicamera:

  ```
  # Camera
  $(call inherit-product-if-exists, vendor/xiaomi/redwood-miuicamera/common.mk)

  # Xiaomi apps
  $(call inherit-product-if-exists, vendor/xiaomi/redwood-xiaomiapps/common.mk)
  ```

  That is all the device tree needs. No flag has to be set there, every flag
  has a default that is set in the makefile of the repo that owns it, so a
  device tree without any `TARGET_USES_*` line gets the defaults below.
  redwood-miuicamera goes first because the scanner follows the camera it
  picks (`MIUICAM_CAMERA`).

### Flags

| Flag | Default | Effect |
| --- | --- | --- |
| `TARGET_USES_MIUI_GALLERY` | `false` | `true` installs the MIUI Gallery, MediaEditor and ExtraPhoto, the Gallery replaces Glimpse. With `false`, Glimpse stays |
| `TARGET_USES_MIUI_SOUNDRECORDER` | `true` | `true` installs the MIUI Sound Recorder, it replaces the Lineage Recorder. With `false`, the Lineage Recorder stays |
| `TARGET_USES_MIUI_NOTES` | `false` | `true` installs MIUI Notes. It replaces no other app |
| `TARGET_USES_MIUI_FILEEXPLORER` | `false` | `true` installs the MIUI File Explorer. It replaces no other app |
| `TARGET_USES_MIUI_COMPASS` | `false` | `true` installs the MIUI Compass. It replaces no other app |

The scanner has no flag of its own, it is installed with the Nezha and
Hongkong cameras of redwood-miuicamera, see below. The camera flags
(`TARGET_USES_MIUI_CAMERA`, `TARGET_USES_REDWOOD_CAMERA`,
`TARGET_USES_NEZHA_CAMERA` and `TARGET_USES_HONGKONG_CAMERA`) are described in
the README of redwood-miuicamera, the Hongkong camera is the default.

To use another value, set the flag before the inherit in `device.mk`, or in
the environment of one build, for example
`TARGET_USES_MIUI_GALLERY=true m bacon`. The flags use `?=`, so a value set
before the inherit or in the environment wins over the default. The flags of
this table are shown in the banner at the start of a build (the soong banner
patch lists them), a flag that no makefile defined is not shown.

### Apps

| App | Package | Source | Patches |
| --- | --- | --- | --- |
| MiuiScanner | `com.xiaomi.scanner` | nezha OS4.0.0.10.XPAMIXM, 13.2204.30 | `patches/MiuiScanner/` |
| MIUISoundRecorder | `com.android.soundrecorder` | nezha OS4.0.0.10.XPAMIXM, ported from the renoir repo | `patches/MIUISoundRecorder/` |
| MIUIGalleryGlobal | `com.miui.gallery` | dada OS3.0.305.0.WOCEUXM, 4.3.1.16-global | `patches/MIUIGalleryGlobal/` |
| MiuiMediaEditor | `com.miui.mediaeditor` | nezha OS4.0.0.10.XPAMIXM, 2.10.43.0.4-global | `patches/MIMediaEditorGlobal/` |
| ExtraPhotoGlobal | `com.miui.extraphoto` | nezha OS4.0.0.10.XPAMIXM, 2.2.1.0.1-global | `patches/MiuiExtraPhoto/` |
| MIUINotes | `com.miui.notes` | hongkong OS4.0.5.0.XFRMIXM, 3.2.8.1 | `patches/MIUINotes/` |
| MIUIFileExplorer | `com.mi.android.globalFileexplorer` | hongkong OS4.0.5.0.XFRMIXM, V1-260305 | `patches/MIUIFileExplorer/` |
| MIUICompassGlobal | `com.miui.compass` | hongkong OS4.0.5.0.XFRMIXM, 17.1.4.0 | `patches/MIUICompassGlobal/` |

The scanner opens the QR results of the MIUI Camera, so it is installed only
with the Nezha or the Hongkong camera of redwood-miuicamera (the camera the
`TARGET_USES_NEZHA_CAMERA` or `TARGET_USES_HONGKONG_CAMERA` flag picks, the
Hongkong camera by default). It is not installed with the Redwood camera or
Aperture, which have their own. It is an ordinary system app.

The sound recorder is a privileged app and replaces the Lineage Recorder when
`TARGET_USES_MIUI_SOUNDRECORDER` is `true` (the default). Its privapp allowlist is
`configs/permissions/privapp-permissions-miuisoundrecorder.xml` and `common.mk`
installs it under the same flag, so add a new privileged permission there when the
app starts requesting one.

The Gallery, MediaEditor and ExtraPhoto are privileged apps. They are installed
only when the device tree sets `TARGET_USES_MIUI_GALLERY := true` before it
inherits `common.mk`, and then the Gallery replaces the Lineage Glimpse
(`overrides` in its module). With the flag `false` the device keeps Glimpse and
none of the three is built. Their privapp allowlist, default runtime
permissions and hidden API allowlist are in `configs/` and installed by
`common.mk` under the same flag. `extract-files.py` keeps the three out of the
generated `common/common-vendor.mk` for this reason. The Gallery comes from the dada dump, because the nezha Gallery
has no code in its APK (its manifest has `hasCode="false"`), and is rebuilt
against the dada `miuisystem.apk`. The MediaEditor is rebuilt in full against
the nezha framework. ExtraPhoto keeps its stock resources and native libraries,
only the dex files and the manifest come from the rebuild.

MIUI Notes and the MIUI File Explorer are privileged apps from the hongkong dump.
Each is installed only when its flag (`TARGET_USES_MIUI_NOTES`,
`TARGET_USES_MIUI_FILEEXPLORER`) is `true`, both default to `false`. Neither
overrides another app. Their privapp allowlists are
`configs/permissions/privapp-permissions-miuinotes.xml` and
`configs/permissions/privapp-permissions-miuifileexplorer.xml`, installed under
the same flags, and `extract-files.py` keeps both out of the generated
`common/common-vendor.mk`. The patches come from the renoir repo, they remove
the MIUI shared libraries, the Xiaomi account and cloud features, the ads and
the MIUI checks, and translate the Chinese strings. Both are rebuilt in full
(`apk_rebuild_fixup`) against the nezha `miuisystem-h4.apk`. Stock hashes:
Notes `9715c860…`, File Explorer `85131640…`, see `proprietary-files.txt`.

MIUI Compass is a normal app from the hongkong dump (`system/app`, no privapp
allowlist), installed only with `TARGET_USES_MIUI_COMPASS=true`, default `false`.
Its patches add a non-MIUI `miui.util.HapticFeedbackUtil` stub (the app crashed
in `onCreate` without it), drop the `miui.util.FeatureParser` lookup and make its
backup agent extend the AOSP `BackupAgentHelper`. The altitude calibration never
sends the location to the Xiaomi weather service and the MiSight events are not
sent. It keeps its stock resources
(`apk_patch_fixup`), stock hash `a50175d2…`, see `proprietary-files.txt`.

The APKs of these apps are not in the repo yet, extract them from the dumps,
one section per dump, then commit the APKs and the generated
`common/Android.bp` and `common/common-vendor.mk`:

```
./extract-files.py --no-cleanup --section 'Xiaomi apps*' /path/to/nezha-dump
./extract-files.py --no-cleanup --section 'Sound Recorder*' /path/to/nezha-dump
./extract-files.py --no-cleanup --section 'Gallery apps - nezha' /path/to/nezha-dump
./extract-files.py --no-cleanup --section 'Gallery apps - dada' /path/to/dada-dump
./extract-files.py --no-cleanup --section 'Notes*' /path/to/hongkong-dump
./extract-files.py --no-cleanup --section 'File Explorer*' /path/to/hongkong-dump
./extract-files.py --no-cleanup --section 'Compass*' /path/to/hongkong-dump
```

The first command extracts the nezha `miuisystem-h4.apk`, which is not committed
and is needed to rebuild the apps, Notes and File Explorer included, so run it
before them. The dada one comes with the dada section.

If the generation of the makefiles complains about an APK of the other section,
run that section first.

The Gallery (110 MB), MediaEditor (257 MB) and ExtraPhoto (102 MB) are over the
100 MB file limit of GitHub, so they are committed split in parts of 20 MB
(`MIUIGalleryGlobal.apk.part00`, ...), like the camera of redwood-miuicamera.
Notes and File Explorer are split the same way, in case the rebuilt APKs are big.
`extract-files.py` splits them, writes the genrule that joins the parts at build
time (`merge_<App>`) next to them, points the generated `common/Android.bp` at
it and keeps the joined APKs out of git with a `.gitignore` in each directory.

### Patched apps

Code patches live in `patches/<App>/` and are applied to the decoded smali by
extract-files. For the scanner, resources stay stock: only the dex files and the
manifest come from the rebuilt APK (`apk_patch_fixup`). The sound recorder is
rebuilt in full (`apk_rebuild_fixup`). A normal extraction keeps the committed APK, to rebuild
it from a nezha dump remove it first:

```
rm common/proprietary/system/app/MiuiScanner/MiuiScanner.apk
./extract-files.py --no-cleanup /path/to/nezha-dump
```

After changing a patch, drop the last hash on the app's line in
`proprietary-files.txt`, rebuild, and add the new hash printed by
extract-utils.

### Adding an app

1. Add its line to `proprietary-files.txt`, with the hash of the stock file.
2. For a patched app, add the patches to `patches/<App>/`, a fixup for it in
   `extract-files.py`, and the fixup hash on its line.
3. Run `./extract-files.py --no-cleanup /path/to/dump`. This generates the
   module in `common/Android.bp` and its entry in `common/common-vendor.mk`.
4. Add the app to the table above.
