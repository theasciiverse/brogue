#!/bin/sh
# Lays out the av archive in stage/: the start script at the top, the
# binary in lib/, and the keymap template it copies to the player's folder.
set -eu
rm -rf stage && mkdir -p stage/lib
if [ -f bin/brogue.exe ]; then
  # Windows: brogue.exe is the start program (asciiverse/windows/brogue-start.c)
  cp bin/brogue.exe stage/lib/brogue.exe
  cp bin/brogue-start.exe stage/brogue.exe
else
  cp bin/brogue stage/lib/brogue
  cp asciiverse/brogue stage/brogue
fi
cp bin/keymap.txt stage/keymap.txt
cp LICENSE.txt README.md CHANGELOG.md PATCHES.md stage/
