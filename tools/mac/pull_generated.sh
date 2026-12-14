#!/bin/bash
# Copies what extgen generated on the Mac (and the Mac/iOS binaries) back into this repo.
# Run it after every extgen run, before the next sync_to_mac.sh / sync_to_windowspc.sh: those send this repo's
# GMVoxel.yy, which must be the one extgen patched.
set -e
cd "$(dirname "$0")/../../.."
E=GMVoxel/source/GMVoxel_gml/extensions/GMVoxel
ssh macmini "cd ~/Github && tar cf - GMVoxel/docs GMVoxel/source/GMVoxel_gml/scripts/GMVoxel_API GMVoxel/source/GMVoxel_gml/scripts/ExtensionCore_api \
  $E/GMVoxel.yy $E/injections $E/AndroidSource/Java $E/source/code_gen $E/source/cmake $E/source/CMakeLists.txt \
  $E/source/CMakePresets.json $E/source/extgen.schema.json $E/source/src/native/GMVoxel_native.h \
  \$(ls -d $E/libGMVoxel.dylib $E/iOSSourceFromMac 2>/dev/null)" | tar xf -
