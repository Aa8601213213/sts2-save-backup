@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion
title STS2 Save Backup / 杀戮尖塔2 存档备份还原
rem ============================================================
rem  Slay the Spire 2 (Steam, AppID 2868840) save backup & restore
rem  杀戮尖塔2 正版存档 备份/还原 工具  (非官方, 明文可读, 不联网, 不删原档)
rem  Backups go to the "backups" folder next to this script.
rem  Optional env: STS2_SRC=<save dir>  STS2_BACKUP=<backup root>
rem  CLI: script backup ["dir"] | list | restore <N> ["dir"]
rem ============================================================
set "HERE=%~dp0"
if defined STS2_BACKUP (set "BK=%STS2_BACKUP%") else (set "BK=%HERE%backups")
set "SRC="
if defined STS2_SRC set "SRC=%STS2_SRC%"

if /i "%~1"=="backup"  goto cli_backup
if /i "%~1"=="list"    goto cli_list
if /i "%~1"=="restore" goto cli_restore

:menu
cls
echo ==============================================================
echo   Slay the Spire 2 - Save Backup / 杀戮尖塔2 存档防丢工具
echo ==============================================================
echo   Backup folder / 备份目录: %BK%
echo.
echo   [1] Backup now / 立即备份存档(时间戳快照)
echo   [2] List and restore / 列出快照并回滚
echo   [3] Choose save folder manually / 手动指定存档目录(可拖入)
echo   [0] Exit / 退出
echo.
set "C="
set /p "C=Select / 请选择: "
if "%C%"=="1" call :do_backup manual & pause & goto menu
if "%C%"=="2" call :do_restore_menu & pause & goto menu
if "%C%"=="3" call :ask_manual & pause & goto menu
if "%C%"=="0" exit /b 0
goto menu

:cli_backup
if not "%~2"=="" set "SRC=%~2"
call :do_backup manual
exit /b %errorlevel%
:cli_list
call :list_snaps
exit /b 0
:cli_restore
if not "%~3"=="" set "SRC=%~3"
call :restore_n %~2
exit /b %errorlevel%

rem ---------- detect save dir ----------
:detect
if defined SRC if exist "%SRC%\" exit /b 0
set "SRC="
set N=0
set "CAND1=%APPDATA%\SlayTheSpire2"
set "CAND2=%LOCALAPPDATA%\SlayTheSpire2"
for %%P in ("%CAND1%" "%CAND2%") do (
  if exist "%%~P\" ( set /a N+=1 & set "FOUND!N!=%%~P" )
)
set "STEAMDIR="
for /f "tokens=2,*" %%A in ('reg query "HKCU\Software\Valve\Steam" /v SteamPath 2^>nul ^| find "SteamPath"') do set "STEAMDIR=%%B"
if defined STEAMDIR set "STEAMDIR=!STEAMDIR:/=\!"
if not defined STEAMDIR if exist "%ProgramFiles(x86)%\Steam\" set "STEAMDIR=%ProgramFiles(x86)%\Steam"
if defined STEAMDIR (
  for /d %%U in ("!STEAMDIR!\userdata\*") do (
    if exist "%%~U\2868840\" ( set /a N+=1 & set "FOUND!N!=%%~U\2868840" )
  )
)
if %N%==0 (
  echo [!] No default save folder found / 未自动找到存档目录.
  call :ask_manual
  if not defined SRC exit /b 1
  exit /b 0
)
if %N%==1 ( set "SRC=!FOUND1!" & exit /b 0 )
echo Found several candidates / 找到多个候选目录:
for /l %%I in (1,1,%N%) do echo   [%%I] !FOUND%%I!
echo   [M] Manual / 手动输入或拖入
set "PICK="
set /p "PICK=Select / 请选择: "
if /i "!PICK!"=="M" ( call :ask_manual & if defined SRC (exit /b 0) else (exit /b 1) )
if defined FOUND!PICK! ( set "SRC=!FOUND%PICK%!" & exit /b 0 )
echo Invalid choice / 无效选择.
exit /b 1

:ask_manual
echo Drag the save folder here, or type its full path, then Enter.
echo 把存档文件夹拖进本窗口,或粘贴完整路径后回车:
set "TMPIN="
set /p "TMPIN=> "
if not defined TMPIN exit /b 1
set "TMPIN=!TMPIN:"=!"
if not exist "!TMPIN!\" ( echo [!] Folder not found / 目录不存在: !TMPIN! & exit /b 1 )
set "SRC=!TMPIN!"
echo OK / 已设置: !SRC!
exit /b 0

rem ---------- backup ----------
:do_backup
call :detect
if errorlevel 1 exit /b 1
for /f %%T in ('powershell -NoProfile -Command "Get-Date -Format yyyyMMdd_HHmmss"') do set "TS=%%T"
set "TAG=%1"
set "DEST=%BK%\!TS!_!TAG!"
if exist "!DEST!\" set "DEST=!DEST!_2"
mkdir "!DEST!\data" >nul 2>&1
robocopy "!SRC!" "!DEST!\data" /E /R:1 /W:1 /NFL /NDL /NJH /NJS /NP >nul
if errorlevel 8 ( echo [X] Backup failed / 备份失败 & exit /b 1 )
> "!DEST!\source.txt" echo !SRC!
echo [OK] Backup saved / 备份完成: !DEST!
exit /b 0

rem ---------- list / restore ----------
:list_snaps
set SN=0
if not exist "%BK%\" ( echo No backups yet / 还没有备份. & exit /b 0 )
for /d %%D in ("%BK%\*") do (
  set /a SN+=1
  echo   [!SN!] %%~nxD
)
if !SN!==0 echo No backups yet / 还没有备份.
exit /b 0

:do_restore_menu
call :list_snaps
if !SN!==0 exit /b 0
set "NUM="
set /p "NUM=Snapshot number to restore (empty=cancel) / 输入要回滚的编号(空=取消): "
if not defined NUM exit /b 0
call :restore_n !NUM!
exit /b 0

:restore_n
set "WANT=%1"
set SN=0
set "PICKDIR="
for /d %%D in ("%BK%\*") do (
  set /a SN+=1
  if "!SN!"=="!WANT!" set "PICKDIR=%%~fD"
)
if not defined PICKDIR ( echo [X] No such snapshot / 编号不存在 & exit /b 1 )
if not exist "!PICKDIR!\data\" ( echo [X] Snapshot broken / 快照损坏 & exit /b 1 )
if not defined SRC if exist "!PICKDIR!\source.txt" set /p "SRC="<"!PICKDIR!\source.txt"
call :detect
if errorlevel 1 exit /b 1
echo Restoring to / 将还原到: !SRC!
echo Snapshot / 快照: !PICKDIR!
if /i not "%STS2_YES%"=="1" (
  set "OK="
  set /p "OK=Make sure the game is CLOSED. Type Y to continue / 请先关闭游戏, 输入 Y 继续: "
  if /i not "!OK!"=="Y" ( echo Cancelled / 已取消 & exit /b 1 )
)
echo Backing up current state first / 先自动备份当前状态...
call :do_backup prerestore
if errorlevel 1 ( echo [X] Pre-backup failed, abort / 回滚前备份失败,已中止 & exit /b 1 )
robocopy "!PICKDIR!\data" "!SRC!" /E /R:1 /W:1 /NFL /NDL /NJH /NJS /NP >nul
if errorlevel 8 ( echo [X] Restore failed / 还原失败 & exit /b 1 )
echo [OK] Restored / 回滚完成. Tip: if Steam Cloud overwrites it, pause cloud sync in game properties.
exit /b 0
