/* Asciiverse: <ncurses.h> for the Windows build, from PDCurses. Its old
   BUTTON_PRESSED macro is dropped: Rogue.h names a button state so, and
   term.c uses the ncurses mouse names (PDC_NCMOUSE). */
#include <curses.h>
#undef BUTTON_PRESSED
