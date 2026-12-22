/* Asciiverse: the Windows start program, brogue.exe at the top of the
 * archive. What asciiverse/brogue does on Unix: saves, scores and the
 * keymap live in %APPDATA%\Brogue, where the game runs; keymap.txt is
 * copied there on the first start; then lib\brogue.exe runs with the
 * same arguments and its exit code is returned. */
#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#include <wchar.h>

int wmain(int argc, wchar_t **argv)
{
    wchar_t here[MAX_PATH], user[MAX_PATH], src[MAX_PATH], dst[MAX_PATH], exe[MAX_PATH];
    DWORD n = GetModuleFileNameW(NULL, here, MAX_PATH);
    while (n > 0 && here[n - 1] != L'\\' && here[n - 1] != L'/') n--;
    here[n] = 0;

    DWORD m = GetEnvironmentVariableW(L"APPDATA", user, MAX_PATH);
    if (m == 0 || m >= MAX_PATH) wcscpy(user, here);
    wcscat(user, L"\\Brogue");
    CreateDirectoryW(user, NULL);

    _snwprintf(src, MAX_PATH, L"%skeymap.txt", here);
    _snwprintf(dst, MAX_PATH, L"%s\\keymap.txt", user);
    CopyFileW(src, dst, TRUE); /* only when it is not there yet */

    _snwprintf(exe, MAX_PATH, L"%slib\\brogue.exe", here);

    /* the command line: the game, then our own arguments, quoted */
    size_t len = wcslen(exe) + 3;
    for (int i = 1; i < argc; i++) len += wcslen(argv[i]) * 2 + 3;
    wchar_t *cmd = HeapAlloc(GetProcessHeap(), 0, len * sizeof(wchar_t));
    wchar_t *p = cmd;
    p += swprintf(p, len, L"\"%ls\"", exe);
    for (int i = 1; i < argc; i++) {
        *p++ = L' '; *p++ = L'"';
        for (const wchar_t *a = argv[i]; *a; a++) {
            if (*a == L'"') *p++ = L'\\';
            *p++ = *a;
        }
        *p++ = L'"';
    }
    *p = 0;

    STARTUPINFOW si = { sizeof si };
    PROCESS_INFORMATION pi;
    if (!CreateProcessW(exe, cmd, NULL, NULL, FALSE, 0, NULL, user, &si, &pi)) {
        fwprintf(stderr, L"brogue: cannot start %ls (error %lu)\n", exe, GetLastError());
        return 1;
    }
    WaitForSingleObject(pi.hProcess, INFINITE);
    DWORD code = 1;
    GetExitCodeProcess(pi.hProcess, &code);
    return (int)code;
}
