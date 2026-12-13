#!/usr/bin/env -S PYTHONPATH=../../../tools/extract-utils python3
#
# SPDX-FileCopyrightText: 2024 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

import os
from tempfile import TemporaryDirectory
from zipfile import ZipFile

from extract_utils.fixups_blob import (
    blob_fixup,
    blob_fixups_user_type,
)
from extract_utils.fixups_lib import (
    lib_fixups,
    lib_fixups_user_type,
)
from extract_utils.main import (
    ExtractUtils,
    ExtractUtilsModule,
)
from extract_utils.tools import apktool_path, java_path
from extract_utils.utils import run_cmd

namespace_imports = []

COMMON_DIR = os.path.join(os.path.dirname(os.path.realpath(__file__)), 'common')
MIUI_FRAMEWORK = os.path.join(
    COMMON_DIR, 'proprietary/system/etc/miui-build/miuisystem-h4.apk'
)


class apk_patch_fixup(blob_fixup):
    """Patch the code of a Xiaomi app, keeping its resources untouched.

    Some apps derive encrypted asset names from their short resource paths,
    which apktool does not preserve, so only the dex files and the manifest
    are taken from the rebuilt APK. The patches of an app live in
    patches/<App>/ and are applied to its decoded smali.
    """

    def apktool_unpack_impl(self, ctx, file, file_path, *args, tmp_dir=None, **kwargs):
        with TemporaryDirectory() as framework:
            run_cmd([java_path, '-jar', apktool_path, 'if', MIUI_FRAMEWORK, '-p', framework])
            run_cmd([java_path, '-jar', apktool_path, 'd', file_path, '-o', tmp_dir,
                     '-f', '-p', framework])

    def apktool_pack_impl(self, ctx, file, file_path, *args, tmp_dir=None, **kwargs):
        with TemporaryDirectory() as work:
            framework = os.path.join(work, 'framework')
            rebuilt = os.path.join(work, 'rebuilt.apk')
            merged = os.path.join(work, 'merged.apk')
            run_cmd([java_path, '-jar', apktool_path, 'if', MIUI_FRAMEWORK, '-p', framework])
            run_cmd([java_path, '-jar', apktool_path, 'b', tmp_dir, '-o', rebuilt,
                     '-p', framework])

            with ZipFile(file_path) as stock, ZipFile(rebuilt) as code:
                replaced = {
                    n for n in code.namelist()
                    if n == 'AndroidManifest.xml'
                    or (n.startswith('classes') and n.endswith('.dex'))
                }
                missing = {
                    n for n in stock.namelist()
                    if n.startswith('classes') and n.endswith('.dex')
                } - replaced
                if missing:
                    raise ValueError(f'Rebuild omitted {sorted(missing)}')

                written = set()
                with ZipFile(merged, 'w') as result:
                    for info in stock.infolist():
                        name = info.filename
                        if name.startswith('META-INF/') and (
                            name.endswith(('.RSA', '.DSA', '.EC', '.SF'))
                            or name == 'META-INF/MANIFEST.MF'
                        ):
                            continue
                        payload = code.read(name) if name in replaced else stock.read(name)
                        # stripzip rejects the stock extra fields
                        info.extra = b''
                        result.writestr(info, payload)
                        written.add(name)
                    for name in sorted(replaced - written):
                        info = code.getinfo(name)
                        info.extra = b''
                        result.writestr(info, code.read(name))

            with open(merged, 'rb') as src, open(file_path, 'wb') as dst:
                dst.write(src.read())


class apk_rebuild_fixup(apk_patch_fixup):
    """Rebuild the whole APK, resources included, from the patched smali.

    For apps whose patches also touch resources or that don't depend on their
    encrypted asset names (Sound Recorder).
    """

    def apktool_pack_impl(self, ctx, file, file_path, *args, tmp_dir=None, **kwargs):
        with TemporaryDirectory() as framework:
            run_cmd([java_path, '-jar', apktool_path, 'if', MIUI_FRAMEWORK, '-p', framework])
            run_cmd([java_path, '-jar', apktool_path, 'b', tmp_dir, '-o', file_path,
                     '-p', framework])


lib_fixups: lib_fixups_user_type = {
    **lib_fixups,
}

blob_fixups: blob_fixups_user_type = {
    'system/priv-app/MIUISoundRecorder/MIUISoundRecorder.apk': apk_rebuild_fixup()
        .apktool_patch('patches/MIUISoundRecorder'),
    'system/app/MiuiScanner/MiuiScanner.apk': apk_patch_fixup()
        .apktool_patch('patches/MiuiScanner'),
}  # fmt: skip

module = ExtractUtilsModule(
    'common',
    'xiaomi/redwood-xiaomiapps',
    device_rel_path='vendor/xiaomi/redwood-xiaomiapps',
    blob_fixups=blob_fixups,
    lib_fixups=lib_fixups,
    namespace_imports=namespace_imports,
)

if __name__ == '__main__':
    utils = ExtractUtils.device(module)
    utils.run()

    # The framework is only needed to rebuild the apps, keep it out of git
    if os.path.exists(MIUI_FRAMEWORK):
        with open(os.path.join(os.path.dirname(MIUI_FRAMEWORK), '.gitignore'), 'w') as f:
            f.write('/miuisystem-h4.apk\n')
