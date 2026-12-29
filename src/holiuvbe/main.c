/* HOLIUVBE launcher: installs UniVBE from .\vbe, runs the game and
 * removes UniVBE when the game exits. */

#include <windows.h>

#define WINEXEC_ERROR_LIMIT 32

int _cdecl UV_install(char *driverDir,int ignoreVBE,int analyseModes);
void _cdecl UV_exit(void);

/* ADDRESS: HOLIUVBE 0x00000000 */
int PASCAL WinMain(HINSTANCE hInstance, HINSTANCE hPrevInstance,
    LPSTR lpCmdLine, int nCmdShow)
{
    MSG         msg;
    HINSTANCE   hInst;

    UV_install(".\\vbe", 1, 1);
    if ((hInst = WinExec("holiday.exe", SW_SHOWMAXIMIZED)) > WINEXEC_ERROR_LIMIT) {
        do {
            while (PeekMessage(&msg, NULL, 0, 0, PM_REMOVE)) {
                TranslateMessage(&msg);
                DispatchMessage(&msg);
                }
            } while (GetModuleUsage(hInst));
        }
    UV_exit();
    return 0;
}
