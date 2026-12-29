/* SciTech UVBELib, Release 5.3 (Sep 04 1996 - Build 52), Win16 large model.
 * Reconstructed against holiuvbe.exe; structure follows SciTech's later
 * published uvbelib.c. Struct fields not referenced by this module are
 * padding sized to the offsets the binary uses.
 */

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <io.h>
#include <windows.h>
#include <windowsx.h>

#define malloc(size)    (void*)GlobalAllocPtr(GMEM_FIXED,size)
#define free(p)         GlobalFreePtr(p)

typedef unsigned char   uchar;
typedef unsigned short  ushort;
typedef unsigned int    uint;
typedef unsigned long   ulong;
typedef int             ibool;

/* PM/Pro 6.1 Win16 API (PMPRO61.DLL). */
typedef struct {
    uint    ax, bx, cx, dx, si, di, cflag;
    } RMREGS_X;
typedef union {
    RMREGS_X x;
    } RMREGS;
typedef struct {
    uint    es, cs, ss, ds;
    } RMSREGS;

ulong   _far _pascal PM_getLong(uint s, uint o);
void    _far _pascal PM_memcpynf(void *dst, uint src_s, uint src_o, uint n);
void    _far _pascal PM_memcpyfn(uint dst_s, uint dst_o, void *src, uint n);
void    _far _pascal PM_mapRealPointer(uint *sel, uint *off, uint r_seg, uint r_off);
int     _far _pascal PM_allocRealSeg(uint size, uint *sel, uint *off, uint *r_seg, uint *r_off);
void    _far _pascal PM_freeRealSeg(uint sel, uint off);
void    _far _pascal PM_callRealMode(uint seg, uint off, RMREGS *regs, RMSREGS *sregs);
int     _far _pascal PM_int86(int intno, RMREGS *in, RMREGS *out);
int     _far _pascal PM_int86x(int intno, RMREGS *in, RMREGS *out, RMSREGS *sregs);
void    _far _pascal _PM_getRMvect(int intno, long *realisr);
void    _far _pascal _PM_setRMvect(int intno, long realisr);

/* VBE SuperVGA information block (VBE function 00h). */
typedef struct {
    char    VESASignature[4];
    short   VESAVersion;
    ulong   OemStringPtr;
    uchar   Capabilities[4];
    ulong   VideoModePtr;
    short   TotalMemory;
    short   OemSoftwareRev;
    ulong   OemVendorNamePtr;
    ulong   OemProductNamePtr;
    ulong   OemProductRevPtr;
    char    reserved[222];
    char    OemData[256];
    } VBE_vgaInfo;

/* UniVBE information block (VBE function 0Fh, BX=1234h). */
typedef struct {
    char    SuperVGAName[80];
    char    DACName[50];
    char    ClockName[50];
    char    reserved1[83];
    uchar   releaseMajor;
    uchar   releaseMinor;
    char    reserved2[25];
    ibool   disableVBE30;
    char    reserved3[4];
    } UV_info;

/* UNIVBE.DRV header. */
typedef struct {
    char    signature[95];
    uint    checkInstall;
    uint    checkInstallSeg;
    uint    int10Entry;
    uint    int2FEntry;
    long    oldInt10;
    long    oldInt2F;
    char    reserved1[18];
    uint    TotalMemory;
    char    reserved2[14];
    uint    residentSeg;
    ibool   requiresVBE;
    uint    cntSuperVGA;
    char    reserved3[2];
    uint    cntMemory;
    char    reserved4[6];
    ushort  validModes[90];
    UV_info uvInfo;
    } UV_driverPUB;

#define DRIVER_SIG              "Universal VESA VBE"
#define UNIVBE_DRV              "univbe.drv"
#define DATFILE1                "UVCONFIG.DAT"
#define uvSVGA_NONE             0x28

#define BIOS_INT_VIDEO          0x10
#define DOS_INT_MULTIPLEX       0x2F
#define VBE_FUNC_GET_INFO       0x4F00
#define VBE_FUNC_UNIVBE_INFO    0x4F0F
#define VBE_UNIVBE_MAGIC_BX     0x1234
#define VBE_STATUS_OK           0x4F
#define VBE_VERSION_1_2         0x102
#define VBE_VERSION_2_0         0x200
#define VBE_OEM_VORT_TAG        0x54524F56UL /* "VORT" */
#define VBE_MODE_LIST_END       0xFFFF
#define VBE_INFO_REAL_SEG_BYTES 512
#define DRIVER_ALIGN_PAD_BYTES  16
#define KB_PER_64K_BLOCK        64
#define WINEXEC_ERROR_LIMIT     32
#define VBE_INSTALL_OK          1
#define UNIVBE_SKIP_BANNER_KEY  0x4321

enum {
    UV_ok,
    UV_noDetect,
    UV_alreadyVBE20,
    UV_laterVersion,
    UV_errConfNotFound, /* original binary quirk: retained in enum to preserve error code numbering */
    UV_errNotFound,
    UV_errNotValid,
    UV_errOldVersion,
    UV_errNoMemory,
    UV_errNoRealMemory,
    UV_errGenerate,
    UV_errCheckInstall,
    };

char * _cdecl UV_getMajorVersion(void);
char * _cdecl UV_getMinorVersion(void);

/*---------------------------- Global Variables ---------------------------*/

static uint     driverSel = 0,driverOff = 0;
static uint     vbeSel = 0,vbeOff = 0;
static uint     vbeROff,vbeRSeg;
static uint     driverROff,driverRSeg;
static long     oldInt10 = 0;
static long     oldInt2F = 0;
static char     SuperVGAName[80];
static char     DACName[50];
static char     ClockName[50];
/* original binary quirk: SciTech internal banner-suppression flag symbol name */
ibool           ___xyz1234___ = 0;

/*----------------------------- Implementation ----------------------------*/

/* ADDRESS: HOLIUVBE 0x000000a0 */
static void FATAL_noVBE(void)
{
    /* original binary quirk: "implemenation" spelling is verbatim from retail holiuvbe.exe */
    MessageBox(NULL,
        "In order for this program to be able to function correctly with your video "
        "card, it requires a VESA VBE SuperVGA BIOS implemenation to be installed. "
        "Please install the VESA VBE driver that came with your video card *BEFORE* "
        "attempting to run this program again.",
        "UVBELib Fatal Error!", MB_ICONEXCLAMATION);
    exit(1);
}

/* ADDRESS: HOLIUVBE 0x000000c0 */
static long fileSize(FILE *f)
{
    long    size,oldpos = ftell(f);

    fseek(f,0,SEEK_END);
    size = ftell(f);
    fseek(f,oldpos,SEEK_SET);
    return size;
}

/* ADDRESS: HOLIUVBE 0x00000118 */
static void CallVBE(RMREGS *regs, void *buffer, int size)
{
    RMSREGS     sregs;

    sregs.es = vbeRSeg;
    regs->x.di = vbeROff;
    PM_memcpyfn(vbeSel, vbeOff, buffer, size);
    PM_int86x(BIOS_INT_VIDEO, regs, regs, &sregs);
    PM_memcpynf(buffer, vbeSel, vbeOff, size);
}

/* ADDRESS: HOLIUVBE 0x00000184 */
static UV_info * UVisInstalled(void)
{
    uint            off,sel;
    char            oem[80];
    RMREGS          regs;
    VBE_vgaInfo     vgaInfo;
    static UV_info  uvInfo;

    regs.x.ax = VBE_FUNC_GET_INFO;
    strncpy(vgaInfo.VESASignature,"VBE2",4);
    CallVBE(&regs, &vgaInfo, sizeof(vgaInfo));
    if (regs.x.ax != VBE_STATUS_OK)
        return NULL;
    if (strncmp(vgaInfo.VESASignature,"VESA",4) != 0)
        return NULL;
    PM_mapRealPointer(&sel,&off,vgaInfo.OemStringPtr >> 16,vgaInfo.OemStringPtr & 0xFFFF);
    PM_memcpynf(oem,sel,off,sizeof(oem));
    if (strncmp(oem,DRIVER_SIG,sizeof(DRIVER_SIG)-1) != 0)
        return NULL;

    regs.x.ax = VBE_FUNC_UNIVBE_INFO;
    regs.x.bx = VBE_UNIVBE_MAGIC_BX;
    PM_int86(BIOS_INT_VIDEO,&regs,&regs);
    if (regs.x.ax != VBE_STATUS_OK)
        return NULL;
    PM_mapRealPointer(&sel,&off,regs.x.dx,regs.x.bx);
    PM_memcpynf(&uvInfo,sel,off,sizeof(uvInfo));
    return &uvInfo;
}

/* ADDRESS: HOLIUVBE 0x000002a0 */
static int VBEdetectInt(void)
{
    uint        off,sel;
    RMREGS      regs;
    VBE_vgaInfo vgaInfo;

    regs.x.ax = VBE_FUNC_GET_INFO;
    strncpy(vgaInfo.VESASignature,"VBE2",4);
    CallVBE(&regs, &vgaInfo, sizeof(vgaInfo));
    /* original binary quirk: SciTech returns NULL from int VBEdetectInt (copied from UVisInstalled) */
    if (regs.x.ax != VBE_STATUS_OK)
        return NULL;
    if (strncmp(vgaInfo.VESASignature,"VESA",4) != 0)
        return NULL;
    if (vgaInfo.VESAVersion > VBE_VERSION_2_0) {
        PM_mapRealPointer(&sel,&off,vgaInfo.OemStringPtr >> 16,vgaInfo.OemStringPtr & 0xFFFF);
        if (PM_getLong(sel,off) == VBE_OEM_VORT_TAG)
            vgaInfo.VESAVersion = VBE_VERSION_1_2;
        }
    return vgaInfo.VESAVersion;
}

/* ADDRESS: HOLIUVBE 0x00000350 */
static void disableLowResModes(UV_driverPUB *driver)
{
    ushort  *p = driver->validModes,*q;

    /* Strip UniVBE low-res (<640px) packed/hi-color/true-color mode IDs (320x200..512x384). */
    while (*p != VBE_MODE_LIST_END) {
        switch (*p) {
            case 0x10D: case 0x10E: case 0x10F:
            case 0x12D: case 0x12E: case 0x12F: case 0x130:
            case 0x135: case 0x136: case 0x137: case 0x138:
            case 0x13D: case 0x13E: case 0x13F: case 0x140:
            case 0x145: case 0x146: case 0x147: case 0x148: case 0x149:
            case 0x14E: case 0x14F: case 0x150: case 0x151: case 0x152: case 0x153:
            case 0x163: case 0x164: case 0x165: case 0x166:
                break;
            default:
                p++;
                continue;
            }
        for (q = p; *(q+1) != VBE_MODE_LIST_END; q++)
            *q = *(q+1);
        *q = VBE_MODE_LIST_END;
        }
}

/* ADDRESS: HOLIUVBE 0x000003f4 */
static void ClearMessageQueue(void)
{
    MSG msg;
    while (PeekMessage(&msg,NULL,0,0,PM_REMOVE)) {
        TranslateMessage(&msg);
        DispatchMessage(&msg);
        }
}

/* ADDRESS: HOLIUVBE 0x00000434 */
static void displayBanner(void)
{
}

/* ADDRESS: HOLIUVBE 0x00000458 */
static int generateDRVFile(char *driverDir,ibool analyseModes)
{
    int         retVal;
    char        filename[_MAX_PATH];
    char        buf[_MAX_PATH];
    HINSTANCE   hInst;

    sprintf(buf,"-gen -p%s", driverDir);
    if (!analyseModes)
        strcat(buf," -noanalyse");

    /* First try in the directory where the driver file is to go */
    strcpy(filename,driverDir);
    strcat(filename,"WCONFIG.EXE ");
    strcat(filename,buf);
    if ((hInst = (HINSTANCE)WinExec(filename,SW_SHOW)) > (HINSTANCE)WINEXEC_ERROR_LIMIT) {
        while (GetModuleUsage(hInst) > 0)
            ClearMessageQueue();
        return 1;
        }
    /* original binary quirk: SciTech reused DOS spawnl exit-code switch (0=ok, 1/6=no SVGA) on WinExec error codes */
    switch (retVal = (int)hInst) {
        case -1:
            break;
        case 0:
            return 1;
        case 1:
        case 6:
            return 0;
        default:
            return -1;
        }

    /* Then try in the current directory */
    strcpy(filename,"WCONFIG.EXE ");
    strcat(filename,buf);
    if ((hInst = (HINSTANCE)WinExec(filename,SW_SHOW)) > (HINSTANCE)WINEXEC_ERROR_LIMIT) {
        while (GetModuleUsage(hInst) > 0)
            ClearMessageQueue();
        return 1;
        }
    /* original binary quirk: retVal is still from the first WinExec call */
    switch (retVal) {
        case -1:
            return -1;
        case 0:
            return 1;
        case 1:
        case 6:
            return 0;
        default:
            return -1;
        }
}

/* ADDRESS: HOLIUVBE 0x000005f0 */
int _cdecl UV_install(char *driverDir0,ibool ignoreVBE,
    ibool analyseModes)
{
    char            driverDir[_MAX_PATH];
    char            filename[_MAX_PATH];
    FILE            *driverFile;
    int             errCode,size,secondTime = 0,haveVBE;
    UV_driverPUB    *driver;
    UV_driverPUB    *driverStart;
    UV_info         *uvInfo;
    RMREGS          regs;
    RMSREGS         sregs;

    if (!PM_allocRealSeg(VBE_INFO_REAL_SEG_BYTES, &vbeSel, &vbeOff, &vbeRSeg, &vbeROff))
        return UV_errNoRealMemory;
    haveVBE = VBEdetectInt();
    uvInfo = UVisInstalled();
    PM_freeRealSeg(vbeSel, vbeOff);
    if (!ignoreVBE && haveVBE >= VBE_VERSION_2_0)
        return UV_alreadyVBE20;

BeginInstall:
    if (secondTime)
        free(driverStart);

    strcpy(driverDir,driverDir0);
    if ((size = strlen(driverDir)) == 0)
        strcpy(driverDir,".\\");
    else {
        if (driverDir[size-1] != '\\') {
            driverDir[size] = '\\';
            driverDir[size+1] = '\0';
            }
        }

    strcpy(filename,driverDir);
    strcat(filename,UNIVBE_DRV);
    if ((driverFile = fopen(filename,"rb")) == NULL) {
        switch (generateDRVFile(driverDir,analyseModes)) {
            case -1:
                return UV_errGenerate;
            case 0:
                /* original binary quirk: DontInstall frees uninitialized driverStart on first pass */
                errCode = UV_noDetect;
                goto DontInstall;
            }
        if ((driverFile = fopen(filename,"rb")) == NULL)
            return UV_errNotFound;
        }
    size = fileSize(driverFile);

    if ((driverStart = malloc(size+DRIVER_ALIGN_PAD_BYTES)) == NULL)
        return UV_errNoMemory;
    driver = driverStart;
    fread(driver,1,size,driverFile);
    fclose(driverFile);

    if (strncmp(driver->signature,DRIVER_SIG,sizeof(DRIVER_SIG)-1) != 0) {
        errCode = UV_errNotValid;
        goto DontInstall;
        }
    /* original binary quirk: dead version string formatting retained from SciTech source */
    sprintf(filename,"%s.%s",UV_getMajorVersion(),UV_getMinorVersion());
    if ((driver->uvInfo.releaseMajor < UV_getMajorVersion()[0]) ||
        ((driver->uvInfo.releaseMajor == UV_getMajorVersion()[0])
        && (driver->uvInfo.releaseMinor < UV_getMinorVersion()[0]))) {
        errCode = UV_errOldVersion;
        goto DontInstall;
        }
    if (driver->cntSuperVGA == uvSVGA_NONE) {
        errCode = UV_noDetect;
        goto DontInstall;
        }

    if (uvInfo) {
        if (uvInfo->releaseMajor > driver->uvInfo.releaseMajor) {
            errCode = UV_laterVersion;
            goto DontInstall;
            }
        if (uvInfo->releaseMajor == driver->uvInfo.releaseMajor
                && uvInfo->releaseMinor >= driver->uvInfo.releaseMinor) {
            errCode = UV_laterVersion;
            goto DontInstall;
            }
        }

    if (!PM_allocRealSeg(size,&driverSel,&driverOff,&driverRSeg,&driverROff)) {
        errCode = UV_errNoRealMemory;
        goto DontInstall;
        }

    _PM_getRMvect(BIOS_INT_VIDEO,&oldInt10);
    _PM_getRMvect(DOS_INT_MULTIPLEX,&oldInt2F);
    driver->oldInt10 = oldInt10;
    driver->oldInt2F = oldInt2F;
    driver->TotalMemory = driver->cntMemory / KB_PER_64K_BLOCK;
    driver->residentSeg = driverRSeg;
    PM_memcpyfn(driverSel,driverOff,driver,size);

    PM_callRealMode(driverRSeg,driver->checkInstall,&regs,&sregs);
    if (regs.x.ax != VBE_INSTALL_OK) {
        PM_freeRealSeg(driverSel,driverOff);
        if (secondTime) {
            errCode = UV_errCheckInstall;
            goto DontInstall;
            }
        strcpy(filename,driverDir);
        strcat(filename,DATFILE1);
        unlink(filename);
        strcpy(filename,driverDir);
        strcat(filename,UNIVBE_DRV);
        unlink(filename);
        secondTime = 1;
        goto BeginInstall;
        }

    if (driver->requiresVBE && !haveVBE)
        FATAL_noVBE();

    strcpy(SuperVGAName,driver->uvInfo.SuperVGAName);
    strcpy(DACName,driver->uvInfo.DACName);
    strcpy(ClockName,driver->uvInfo.ClockName);

    if (___xyz1234___ != UNIVBE_SKIP_BANNER_KEY)
        displayBanner();
    driver->uvInfo.disableVBE30 = 1;
    disableLowResModes(driver);

    PM_memcpyfn(driverSel,driverOff,driver,size);
    _PM_setRMvect(BIOS_INT_VIDEO,((ulong)driverRSeg << 16) | driver->int10Entry);
    _PM_setRMvect(DOS_INT_MULTIPLEX,((ulong)driverRSeg << 16) | driver->int2FEntry);
    free(driverStart);
    return UV_ok;

DontInstall:
    free(driverStart);
    oldInt10 = 0;
    oldInt2F = 0;
    return errCode;
}

/* ADDRESS: HOLIUVBE 0x00000bc4 */
void _cdecl UV_exit(void)
{
    if (oldInt10) {
        _PM_setRMvect(DOS_INT_MULTIPLEX,oldInt2F);
        _PM_setRMvect(BIOS_INT_VIDEO,oldInt10);
        PM_freeRealSeg(driverSel,driverOff);
        oldInt10 = 0;
        oldInt2F = 0;
        }
}

static char *copyright_str = "Copyright (C) 1993-96 SciTech Software Inc, All Rights Reserved.";
static char *release_major = "5";
static char *release_minor = "3";
static char *release_date = "Sep 04 1996 - Build 52";

/* ADDRESS: HOLIUVBE 0x00000c24 */
void _cdecl UV_getDriverPath(char *argv0, char *buf)
{
    char    *p;
    int     i;

    if ((p = strrchr(argv0,'\\')) != NULL) {
        p += 1;
        i = p-argv0;
        strncpy(buf,argv0,i);
        buf[i] = '\0';
        }
    else {
        buf[0] = '\0';
        }
}

/* ADDRESS: HOLIUVBE 0x00000c74 */
char * _cdecl UV_getCopyrightStr(void)
{ return copyright_str; }

/* ADDRESS: HOLIUVBE 0x00000c8c */
char * _cdecl UV_getMajorVersion(void)
{ return release_major; }

/* ADDRESS: HOLIUVBE 0x00000ca4 */
char * _cdecl UV_getMinorVersion(void)
{ return release_minor; }

/* ADDRESS: HOLIUVBE 0x00000cbc */
char * _cdecl UV_getReleaseDate(void)
{ return release_date; }

/* ADDRESS: HOLIUVBE 0x00000cec */
char * _cdecl UV_getErrorStr(int err)
{
    switch (err) {
        case UV_ok:
            return "Ok";
        case UV_noDetect:
            return "Graphics hardware not detected";
        case UV_alreadyVBE20:
            return "VBE 2.0 detected and ignoreVBE was false";
        case UV_laterVersion:
            return "A later version of UniVBE TSR is installed";
        case UV_errNotFound:
            return "Could not find UNIVBE.DRV driver file!";
        case UV_errNotValid:
            return "UNIVBE.DRV is not a valid driver file!";
        case UV_errOldVersion:
            return "UNIVBE.DRV driver file is older version!";
        case UV_errNoMemory:
            return "Could not allocate memory to load driver!";
        case UV_errNoRealMemory:
            return "Could not allocate real mode memory!";
        case UV_errGenerate:
            return "Could not generate UNIVBE.DRV driver (could not run UVCONFIG.EXE)";
        case UV_errCheckInstall:
            return "Check install failed repeatedly! Please report immediately!";
        }
    return "Unknown error code from UV_install!";
}

/* ADDRESS: HOLIUVBE 0x00000d48 */
char * _cdecl UV_getSuperVGAStr(void)
{ return SuperVGAName; }

/* ADDRESS: HOLIUVBE 0x00000d5c */
char * _cdecl UV_getDACStr(void)
{ return DACName; }

/* ADDRESS: HOLIUVBE 0x00000d70 */
char * _cdecl UV_getClockStr(void)
{ return ClockName; }
