# Redwood Xiaomi apps

Prebuilt stock Xiaomi apps to include in custom ROM builds, kept apart from
redwood-miuicamera so the device tree can pick them
one by one.

### Supported devices
* Poco X5 Pro 5g (redwood)

### How to use?

* Clone this repo to `vendor/xiaomi/redwood-xiaomiapps`
* Inherit it from `device.mk` in device tree:

  ```
  # Xiaomi apps
  $(call inherit-product-if-exists, vendor/xiaomi/redwood-xiaomiapps/common.mk)
  ```

### Apps

| App | Package | Source | Patches |
| --- | --- | --- | --- |
| MiuiScanner | `com.xiaomi.scanner` | nezha OS4.0.0.10.XPAMIXM, 13.2204.30 | `patches/MiuiScanner/` |
| MIUISoundRecorder | `com.android.soundrecorder` | nezha OS4.0.0.10.XPAMIXM, ported from the renoir repo | `patches/MIUISoundRecorder/` |

The scanner opens the QR results of the camera, so the camera needs it.
It is installed as an ordinary system app.

The sound recorder is a privileged app and replaces the Lineage Recorder. Its
privapp allowlist is `configs/permissions/privapp-permissions-miuisoundrecorder.xml`
and `common.mk` installs it, so add a new privileged permission there when the
app starts requesting one.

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
