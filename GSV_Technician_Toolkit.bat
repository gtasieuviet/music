@echo off
setlocal EnableExtensions EnableDelayedExpansion
title GSV TECHNICIAN TOOLKIT - ALL IN ONE
color 0B
mode con: cols=100 lines=38
set "APP=GSV TECHNICIAN TOOLKIT"
set "LOG=%~dp0GSV_Technician.log"
set "ISPE=0"
set "ADMIN=0"
set "WINVOL="
set "EFIVOL="
set "SYSROOT=%SystemRoot%"

:: Detect WinPE / Anhdv Boot
reg query "HKLM\SYSTEM\CurrentControlSet\Control\MiniNT" >nul 2>&1 && set "ISPE=1"
if /i "%SystemRoot%"=="X:\Windows" set "ISPE=1"
:: Detect elevation
net session >nul 2>&1 && set "ADMIN=1"
if "%ADMIN%"=="0" (
  fsutil dirty query %SystemDrive% >nul 2>&1 && set "ADMIN=1"
)
call :LOG "START - %APP%"

:MENU
cls
call :HEADER
echo  [THONG TIN]
echo   1. Tong quan cau hinh may
echo   2. O cung, phan vung, SMART, dung luong
echo   3. Kiem tra Boot mode, BCD, BitLocker
echo.
echo  [CUU HO - SUA CHUA WINDOWS]
echo   4. Sua Boot UEFI / Legacy (co huong dan)
echo   5. Quet va sua Windows dang chay
echo   6. Quet va sua Windows OFFLINE (WinPE/Anhdv)
echo   7. Sao luu / nap lai BCD
echo   8. Quan ly Driver: sao luu / nap driver
echo.
echo  [CONG CU KY THUAT]
echo   9. Mang: IP, DNS, Ping, reset
echo  10. Lay Product Key OEM trong BIOS
echo  11. Don rac Windows (co xac nhan)
echo  12. Cong cu he thong: Diskpart, CMD, Regedit...
echo.
echo  [HE THONG]
echo  13. Quet loi o dia (CHKDSK)
echo  14. Xem log thao tac
echo   0. Thoat
echo.
echo  Moi truong: !ENV!    Quyen Admin: !ADMIN!
echo  Nhat ky: "%LOG%"
echo.
set "choice="
set /p "choice=  >> Chon chuc nang: "
if "%choice%"=="1" goto SYSINFO
if "%choice%"=="2" goto DISKS
if "%choice%"=="3" goto BOOTINFO
if "%choice%"=="4" goto FIXBOOT
if "%choice%"=="5" goto ONLINE_REPAIR
if "%choice%"=="6" goto OFFLINE_REPAIR
if "%choice%"=="7" goto BCD_MENU
if "%choice%"=="8" goto DRIVERS
if "%choice%"=="9" goto NETWORK
if "%choice%"=="10" goto WINKEY
if "%choice%"=="11" goto CLEANUP
if "%choice%"=="12" goto TOOLS
if "%choice%"=="13" goto CHKDSK
if "%choice%"=="14" goto SHOWLOG
if "%choice%"=="0" goto EXIT
goto MENU

:HEADER
echo.
echo  ==================================================================================================
echo                                  GSV TECHNICIAN TOOLKIT
echo                           BO CONG CU KY THUAT VIEN - WIN / WINPE
echo  ==================================================================================================
if "!ISPE!"=="1" (set "ENV=WINPE / ANHDV BOOT") else (set "ENV=WINDOWS")
if "!ADMIN!"=="1" (echo  [OK] Da co quyen quan tri) else (echo  [!] Chua co quyen Administrator - mot so chuc nang se bi gioi han)
echo  [INFO] Windows: !SYSROOT!   System drive: %SystemDrive%
echo.
exit /b

:PAUSE
echo.
pause
goto :eof

:LOG
>>"%LOG%" echo [%date% %time%] %~1
exit /b

:CHECKADMIN
if "!ADMIN!"=="0" (
 echo.
 echo [CANH BAO] Nen chay bang Run as administrator.
 echo Mot so lenh sua Boot, DISM, SFC, Driver co the that bai.
)
exit /b

:SYSINFO
cls
call :HEADER
echo  ======================= THONG TIN PHAN CUNG =======================
echo.
echo --- MAY TINH ---
hostname
ver
systeminfo 2>nul | findstr /i /c:"OS Name" /c:"OS Version" /c:"System Manufacturer" /c:"System Model" /c:"System Type" /c:"BIOS Version" /c:"Total Physical Memory"
echo.
echo --- CPU ---
if exist "%SystemRoot%\System32\wbem\wmic.exe" (
 wmic cpu get Name,NumberOfCores,NumberOfLogicalProcessors,MaxClockSpeed 2>nul
) else (
 echo WMIC khong co san. Thong tin CPU co the xem trong Task Manager / BIOS.
)
echo.
echo --- RAM ---
if exist "%SystemRoot%\System32\wbem\wmic.exe" wmic memorychip get DeviceLocator,Capacity,Speed,Manufacturer,PartNumber 2>nul
echo.
echo --- VGA ---
if exist "%SystemRoot%\System32\wbem\wmic.exe" wmic path win32_videocontroller get Name,DriverVersion,AdapterRAM 2>nul
echo.
echo --- BIOS / UEFI ---
bcdedit /enum {current} 2>nul | findstr /i "path device"
call :LOG "Viewed system information"
call :PAUSE
goto MENU

:DISKS
cls
call :HEADER
echo  ======================= O CUNG VA PHAN VUNG =======================
echo.
if exist "%SystemRoot%\System32\wbem\wmic.exe" (
 wmic diskdrive get Index,Model,MediaType,InterfaceType,Size,Status 2>nul
 echo.
 wmic logicaldisk get DeviceID,VolumeName,FileSystem,Size,FreeSpace 2>nul
) else (
 echo WMIC khong co. Danh sach volume:
)
echo.
echo --- DISKPART LIST DISK ---
(echo list disk&echo exit) | diskpart
echo.
echo --- DISKPART LIST VOLUME ---
(echo list volume&echo exit) | diskpart
echo.
echo --- BITLOCKER ---
where manage-bde >nul 2>&1
if not errorlevel 1 manage-bde -status 2>nul
echo.
echo [1] Mo Disk Management
echo [2] Mo Diskpart (CAN THAN KHI THAO TAC)
echo [0] Quay lai
set "x="
set /p "x=Chon: "
if "!x!"=="1" start "" diskmgmt.msc
if "!x!"=="2" diskpart
call :LOG "Viewed disks and volumes"
goto MENU

:BOOTINFO
cls
call :HEADER
echo  ======================= THONG TIN BOOT =======================
echo.
echo --- KIEU BOOT HIEN TAI ---
bcdedit /enum {current} 2>nul | findstr /i "path device osdevice"
echo.
echo --- THONG TIN FIRMWARE ---
reg query "HKLM\SYSTEM\CurrentControlSet\Control" /v PEFirmwareType 2>nul
echo  0x1 = Legacy BIOS, 0x2 = UEFI (neu gia tri ton tai)
echo.
echo --- BITLOCKER ---
where manage-bde >nul 2>&1 && manage-bde -status 2>nul
echo.
echo --- EFI / SYSTEM PARTITION ---
(echo list volume&echo exit) | diskpart
call :PAUSE
goto MENU

:FIXBOOT
cls
call :HEADER
echo  ======================= SUA LOI BOOT =======================
echo  CHI THUC HIEN KHI DA XAC DINH DUNG O WINDOWS VA DUNG PHAN VUNG BOOT.
echo  Khong format EFI, khong clean disk, khong xoa phan vung.
echo.
echo  [1] Sua UEFI bang BCDBOOT (khuyen dung khi co EFI)
echo  [2] Sua Legacy / MBR (bootrec / bootsect)
echo  [3] Tu dong tim cac o co Windows
echo  [0] Quay lai
set "b="
set /p "b=Chon: "
if "!b!"=="1" goto FIX_UEFI
if "!b!"=="2" goto FIX_MBR
if "!b!"=="3" goto FIND_WINDOWS
goto MENU

:FIND_WINDOWS
cls
echo  Dang tim thu muc Windows tren cac o...
for %%D in (C D E F G H I J K L M N O P Q R S T U V W) do (
 if exist "%%D:\Windows\System32\Config\SYSTEM" echo  Tim thay: %%D:\Windows
)
echo.
echo  Hay doi chieu dung phan vung voi dung luong/nhan o truoc khi sua.
call :PAUSE
goto FIXBOOT

:FIX_UEFI
cls
call :CHECKADMIN
echo  SUA BOOT UEFI - BCDBOOT
echo.
echo  1. Chay Diskpart, nhap list vol, xac dinh:
echo     - Phan vung Windows (thuong NTFS, dung luong lon)
echo     - EFI (FAT32, thuong 100-500MB)
echo  2. Neu EFI chua co ky tu, gan mot ky tu chua su dung (vi du S).
echo  3. KHONG format EFI neu khong chac chan.
echo.
(echo list volume&echo exit) | diskpart
echo.
set "wv="
set /p "wv=Nhap ky tu o Windows (vd D): "
set "ev="
set /p "ev=Nhap ky tu EFI (vd S): "
set "wv=!wv:~0,1!"
set "ev=!ev:~0,1!"
if not exist "!wv!:\Windows\System32\Config\SYSTEM" (
 echo [LOI] Khong tim thay Windows tai !wv!:\Windows
 call :PAUSE
 goto FIXBOOT
)
if not exist "!ev!:\EFI" (
 echo [CANH BAO] Khong thay thu muc EFI tren !ev!:\
 echo Neu EFI rong/chua co thu muc, van can xac minh dung volume FAT32 trong Diskpart.
 set "ok="
 set /p "ok=Da xac minh day la EFI FAT32 dung? Nhap YES de tiep tuc: "
 if /i not "!ok!"=="YES" goto FIXBOOT
)
echo.
echo Lenh se chay: bcdboot !wv!:\Windows /s !ev!: /f UEFI
set "ok="
set /p "ok=Xac nhan chay? Nhap YES: "
if /i not "!ok!"=="YES" goto FIXBOOT
bcdboot !wv!:\Windows /s !ev!: /f UEFI
if errorlevel 1 (echo [THAT BAI] BCDBOOT bao loi.) else (echo [OK] Da chay BCDBOOT.)
call :LOG "BCDBOOT UEFI Windows=!wv!: EFI=!ev!:"
call :PAUSE
goto MENU

:FIX_MBR
cls
call :CHECKADMIN
echo  SUA BOOT LEGACY / MBR
echo  Chi dung cho may cai Windows theo Legacy BIOS/MBR.
echo  Khong dung muc nay de sua may UEFI/GPT.
echo.
set "ok="
set /p "ok=Ban da xac nhan may dang Legacy/MBR va da sao luu du lieu? Nhap YES: "
if /i not "!ok!"=="YES" goto FIXBOOT
where bootrec >nul 2>&1
if not errorlevel 1 (
 bootrec /fixmbr
 bootrec /fixboot
 bootrec /scanos
 bootrec /rebuildbcd
) else (
 echo Khong co bootrec trong moi truong nay.
 echo Thu bootsect /nt60 SYS /mbr neu co bootsect:
 where bootsect >nul 2>&1 && bootsect /nt60 SYS /mbr
)
call :LOG "Ran Legacy boot repair commands"
call :PAUSE
goto MENU

:ONLINE_REPAIR
cls
call :HEADER
echo  SUA WINDOWS DANG CHAY - KHONG DUNG TRONG WINPE
if "!ISPE!"=="1" (
 echo [CHAN] Ban dang o WinPE/Anhdv. Hay chon muc 6 - OFFLINE.
 call :PAUSE
 goto MENU
)
call :CHECKADMIN
echo.
echo  [1] DISM CheckHealth
echo  [2] DISM ScanHealth
echo  [3] DISM RestoreHealth + SFC
echo  [4] Chi SFC Scannow
echo  [0] Quay lai
set "r="
set /p "r=Chon: "
if "!r!"=="1" dism /Online /Cleanup-Image /CheckHealth
if "!r!"=="2" dism /Online /Cleanup-Image /ScanHealth
if "!r!"=="3" (
 dism /Online /Cleanup-Image /RestoreHealth
 sfc /scannow
)
if "!r!"=="4" sfc /scannow
call :LOG "Online repair option !r!"
call :PAUSE
goto MENU

:OFFLINE_REPAIR
cls
call :HEADER
echo  SUA WINDOWS OFFLINE - DUNG TRONG WINPE / ANHDV BOOT
echo.
echo  Tim Windows bang file SYSTEM registry...
for %%D in (C D E F G H I J K L M N O P Q R S T U V W) do (
 if exist "%%D:\Windows\System32\Config\SYSTEM" echo  [FOUND] %%D:\Windows
)
echo.
set "wv="
set /p "wv=Nhap ky tu o Windows can sua (vd C hoac D): "
set "wv=!wv:~0,1!"
if not exist "!wv!:\Windows\System32\Config\SYSTEM" (
 echo [LOI] Khong tim thay bo Windows tren o !wv!:
 call :PAUSE
 goto MENU
)
echo.
echo  [1] SFC offline (kiem tra va sua file he thong)
echo  [2] DISM offline ScanHealth
echo  [3] DISM offline RestoreHealth
echo  [4] SFC + DISM RestoreHealth
echo  [0] Quay lai
set "r="
set /p "r=Chon: "
if "!r!"=="1" sfc /scannow /offbootdir=!wv!:\ /offwindir=!wv!:\Windows
if "!r!"=="2" dism /Image:!wv!:\ /Cleanup-Image /ScanHealth
if "!r!"=="3" dism /Image:!wv!:\ /Cleanup-Image /RestoreHealth
if "!r!"=="4" (
 dism /Image:!wv!:\ /Cleanup-Image /RestoreHealth
 sfc /scannow /offbootdir=!wv!:\ /offwindir=!wv!:\Windows
)
call :LOG "Offline repair Windows=!wv!: option=!r!"
call :PAUSE
goto MENU

:BCD_MENU
cls
echo  ======================= SAO LUU / NAP BCD =======================
echo.
echo  [1] Sao luu BCD (nhap duong dan file backup)
echo  [2] Liet ke BCD hien tai
echo  [3] Mo cong cu sua BCD (BCDEdit)
echo  [0] Quay lai
set "x="
set /p "x=Chon: "
if "!x!"=="1" (
 set "dest="
 set /p "dest=Nhap noi luu, vd E:\BCD_Backup: "
 if not exist "!dest!" md "!dest!" 2>nul
 bcdedit /export "!dest!\BCD_Backup"
 if not errorlevel 1 echo Da sao luu BCD.
 call :LOG "BCD exported to !dest!"
)
if "!x!"=="2" bcdedit /enum all
if "!x!"=="3" bcdedit
call :PAUSE
goto MENU

:DRIVERS
cls
call :HEADER
echo  ======================= QUAN LY DRIVER =======================
echo.
echo  [1] Sao luu toan bo driver ben thu ba ra USB/ o khac
echo  [2] Nap driver tu thu muc (PNPUTIL)
echo  [3] Liet ke driver da cai
echo  [0] Quay lai
set "x="
set /p "x=Chon: "
if "!x!"=="1" (
 set "dest="
 set /p "dest=Nhap thu muc dich (vd E:\DriverBackup): "
 if not exist "!dest!" md "!dest!" 2>nul
 pnputil /export-driver * "!dest!"
 call :LOG "Exported drivers to !dest!"
)
if "!x!"=="2" (
 set "src="
 set /p "src=Nhap thu muc chua file INF (vd E:\Drivers): "
 if exist "!src!" (
  pnputil /add-driver "!src!\*.inf" /subdirs /install
  call :LOG "Imported drivers from !src!"
 ) else echo [LOI] Khong tim thay thu muc.
)
if "!x!"=="3" (
 pnputil /enum-drivers
 if errorlevel 1 (
  echo Pnputil cu khong ho tro enum-drivers, thu:
  pnputil -e
 )
)
call :PAUSE
goto MENU

:NETWORK
cls
echo  ======================= KIEM TRA MANG =======================
echo.
ipconfig /all
echo.
echo  [1] Ping IP 8.8.8.8
echo  [2] Ping ten mien google.com
echo  [3] Xoa DNS cache
echo  [4] Reset Winsock (can khoi dong lai)
echo  [5] Release / Renew IP (co the mat ket noi tam thoi)
echo  [0] Quay lai
set "x="
set /p "x=Chon: "
if "!x!"=="1" ping -n 4 8.8.8.8
if "!x!"=="2" ping -n 4 google.com
if "!x!"=="3" ipconfig /flushdns
if "!x!"=="4" (
 netsh winsock reset
 echo Hay khoi dong lai Windows neu can.
)
if "!x!"=="5" (
 ipconfig /release
 ipconfig /renew
)
call :LOG "Network option !x!"
call :PAUSE
goto MENU

:WINKEY
cls
echo  ======================= PRODUCT KEY OEM =======================
echo.
echo  Doc key OEM duoc luu trong firmware BIOS/UEFI (neu nha san xuat co nhung).
echo  Khong phai luc nao cung co key; khong hien key khong co nghia Windows khong ban quyen.
echo.
if exist "%SystemRoot%\System32\wbem\wmic.exe" (
 wmic path softwarelicensingservice get OA3xOriginalProductKey 2>nul
) else (
 echo WMIC khong co. Neu PowerShell co san, thu doc bang lenh:
 powershell -NoProfile -Command "(Get-CimInstance -ClassName SoftwareLicensingService).OA3xOriginalProductKey" 2>nul
)
call :PAUSE
goto MENU

:CLEANUP
cls
call :HEADER
echo  DON RAC WINDOWS DANG CHAY
if "!ISPE!"=="1" (
 echo [CHAN] Khong don rac tu dong trong WinPE. Tranh xoa nham du lieu tren may.
 call :PAUSE
 goto MENU
)
echo.
echo  Chi xoa noi dung file tam, khong xoa thu muc Windows.
echo  Khong xoa Downloads, Desktop, Recycle Bin hay Windows.old.
echo.
set "ok="
set /p "ok=Xac nhan don %%TEMP%% va Windows\Temp? Nhap YES: "
if /i not "!ok!"=="YES" goto MENU
del /f /q "%TEMP%\*.*" 2>nul
for /d %%G in ("%TEMP%\*") do rd /s /q "%%~G" 2>nul
del /f /q "%SystemRoot%\Temp\*.*" 2>nul
for /d %%G in ("%SystemRoot%\Temp\*") do rd /s /q "%%~G" 2>nul
echo Da don cac file tam co the xoa. File dang duoc su dung se duoc bo qua.
call :LOG "Cleaned TEMP folders"
call :PAUSE
goto MENU

:TOOLS
cls
echo  ======================= CONG CU HE THONG =======================
echo.
echo  [1] CMD moi
echo  [2] Registry Editor
echo  [3] Device Manager
echo  [4] Disk Management
echo  [5] Event Viewer
echo  [6] System Configuration (msconfig)
echo  [7] System Properties
echo  [8] Mo thu muc Windows
echo  [0] Quay lai
set "x="
set /p "x=Chon: "
if "!x!"=="1" start "" cmd
if "!x!"=="2" start "" regedit
if "!x!"=="3" start "" devmgmt.msc
if "!x!"=="4" start "" diskmgmt.msc
if "!x!"=="5" start "" eventvwr.msc
if "!x!"=="6" start "" msconfig
if "!x!"=="7" start "" sysdm.cpl
if "!x!"=="8" start "" explorer "%SystemRoot%"
goto MENU

:CHKDSK
cls
echo  ======================= KIEM TRA O DIA =======================
echo.
echo  CHKDSK /scan chi ho tro mot so phien ban Windows moi.
echo  /f co the sua cau truc file system va can khoa volume.
echo  Khong chay /r tren o nghi hong vat ly neu chua sao luu du lieu.
echo.
set "drv="
set /p "drv=Nhap ky tu o can kiem tra (vd C): "
set "drv=!drv:~0,1!"
if not exist "!drv!:\." (
 echo Khong tim thay o !drv!:
 call :PAUSE
 goto MENU
)
echo  [1] Chi kiem tra (chkdsk !drv!:)
echo  [2] Kiem tra va sua loi (/f)
echo  [0] Quay lai
set "x="
set /p "x=Chon: "
if "!x!"=="1" chkdsk !drv!:
if "!x!"=="2" (
 set "ok="
 set /p "ok=Lenh co the can unmount/restart. Nhap YES de tiep tuc: "
 if /i "!ok!"=="YES" chkdsk !drv!: /f
)
call :LOG "CHKDSK drive=!drv!: option=!x!"
call :PAUSE
goto MENU

:SHOWLOG
cls
echo  ======================= NHAT KY THAO TAC =======================
if exist "%LOG%" (type "%LOG%") else echo Chua co nhat ky.
call :PAUSE
goto MENU

:EXIT
call :LOG "EXIT"
echo.
echo Cam on ban da su dung %APP%.
endlocal
exit /b
