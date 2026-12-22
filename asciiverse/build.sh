#!/bin/sh
# Builds Brogue's terminal version (ncurses, no SDL). Linux: run inside
# alpine:3.22 for a fully static binary; macOS: run on the runner with
# CC_ARCH set to x86_64 or arm64, linking the system's ncurses.
#   docker run --rm -v "$PWD":/src -w /src alpine:3.22 sh asciiverse/build.sh
# Leaves bin/brogue. Upstream's Makefile is used as is: options and the
# link libraries are set on make's command line. A terminal-only build
# needs no data files and starts in terminal mode without -t.
set -eu
if [ -n "${MSYSTEM:-}" ]; then
  # Windows (MSYS2): upstream's own Windows build (SYSTEM=WINDOWS: the icon
  # and manifest through windres, brogue.exe) with the terminal version
  # against PDCurses instead of SDL, linked statically, so it draws in the
  # Windows console. asciiverse/windows/ncurses.h stands in for <ncurses.h>.
  sh asciiverse/windows/win-pdcurses.sh
  pdc=$(cygpath -m "$PWD/build/pdcurses"); win=$(cygpath -m "$PWD/asciiverse/windows")
  if ! command -v windres >/dev/null && command -v llvm-windres >/dev/null; then
    mkdir -p build/bin && ln -sf "$(command -v llvm-windres)" build/bin/windres
    PATH="$PWD/build/bin:$PATH"
  fi
  make -B -j4 SYSTEM=WINDOWS TERMINAL=YES GRAPHICS=NO RELEASE=YES DATADIR=. \
    CC="${CC:-cc}" CFLAGS="-std=gnu11 -DPDC_WIDE -DPDC_FORCE_UTF8 -DPDC_NCMOUSE -I$pdc -I$win" \
    LDFLAGS=-static libs="-lm $pdc/pdcurses.a" bin/brogue.exe
  strip bin/brogue.exe
  "${CC:-cc}" -O2 -s -municode -Wall -o bin/brogue-start.exe asciiverse/windows/brogue-start.c
  exit 0
elif [ -f /etc/alpine-release ]; then
  apk add --no-cache build-base bash ncurses-dev ncurses-static >/dev/null
  libs="-lm -lncursesw" ldflags="-static"
else
  libs="-lm -lncurses" ldflags=""
fi
cc="cc${CC_ARCH:+ -arch $CC_ARCH}"
make -B -j4 TERMINAL=YES GRAPHICS=NO RELEASE=YES DATADIR=. \
  CC="$cc" LDFLAGS="$ldflags" libs="$libs" bin/brogue
strip bin/brogue
