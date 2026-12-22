# Changes from upstream

This is the Asciiverse packaging of Brogue: Community Edition 1.16
(AGPL-3.0-or-later), Brian Walker's roguelike as kept by the Brogue CE
team (github.com/tmewett/BrogueCE). `main` is upstream's `v1.16` tag,
with upstream's history, and our packaging on top; the `upstream` remote
points there.

We ship the terminal (ncurses) version only: built with `TERMINAL=YES
GRAPHICS=NO`, it needs no SDL and no data files, and starts in terminal
mode without `-t`.

## The game

Unchanged: the game is upstream's `v1.16` as released. Its settings file
(`brogue_config.json`, new in 1.16) is written beside the saves, in the
folder the start script runs it from.

## Packaging (new files)

- `asciiverse/brogue`: the start script, for the av archive and for the
  system packages. Brogue keeps saves, recordings, high scores and
  `keymap.txt` in the current directory; the script runs it from
  `${XDG_DATA_HOME:-~/.local/share}/Brogue`, the folder upstream's
  `linux/brogue-multiuser.sh` suggests, and copies the commented
  `keymap.txt` there on first run.
- `asciiverse/build.sh`: static Linux build in Alpine, macOS builds per
  architecture, through upstream's Makefile with its options and link
  libraries set on make's command line.
- `asciiverse/stage.sh`: the av archive (start script, `lib/brogue`,
  keymap template).
- `asciiverse/nfpm.yaml`: .deb, .rpm, .apk and Arch packages:
  `/usr/bin/brogue` (the start script), `/usr/lib/brogue/brogue`,
  `/usr/share/brogue/keymap.txt`.
- `asciiverse/record-preview.py`: records the catalog preview at 100x34
  with a pilot that reads the screen through pyte; the kept take is
  `asciiverse/brogue.cast`.
- Windows x64 and ARM64 (since v1.16-av.2), `asciiverse/windows/`:
  `asciiverse/build.sh` runs upstream's own Windows build
  (`SYSTEM=WINDOWS`, with its icon and manifest) in MSYS2 (UCRT64 gcc for
  x64, CLANGARM64 clang for ARM64), but the terminal version against
  PDCurses 3.9 (`win-pdcurses.sh`, pinned, wide characters and UTF-8,
  linked statically) instead of SDL, so it draws in the Windows console
  and needs only Windows' own DLLs. `ncurses.h` stands in for
  `<ncurses.h>`: PDCurses' header, without its old `BUTTON_PRESSED`
  macro, which clashed with a button state of that name in `Rogue.h`
  (`term.c` uses the ncurses mouse names, `PDC_NCMOUSE`).
  `brogue-start.c` is the start program, `brogue.exe` at the top of the
  archive, doing what `asciiverse/brogue` does: saves, scores and the
  keymap in `%APPDATA%\Brogue`, the game in `lib\brogue.exe`. No game
  code changed.
- `.github/workflows/release.yml`: builds all of it on a tag. Upstream's
  own workflows are left as they are. Both macOS builds run on the Intel
  runner (arm64 cross-compiled with `-arch`), since the arm64 runners
  were often not available.
- `.gitignore`: `stage/` and `dist/`.

## Not changed

- The screen is a fixed 100x34. In a smaller terminal Brogue asks the
  window to grow (xterm's resize sequence) and otherwise waits, showing
  the size it needs.
- No graphical (SDL) version, no tiles.
