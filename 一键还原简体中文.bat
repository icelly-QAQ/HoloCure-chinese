@echo off
setlocal EnableExtensions EnableDelayedExpansion
chcp 65001 >nul
title HoloCure 简体中文补丁 - 一键还原

set "GAME_DIR="

if not "%~1"=="" (
    if exist "%~1\" (
        set "GAME_DIR=%~1"
    ) else (
        for %%I in ("%~1") do set "GAME_DIR=%%~dpI"
    )
)

if not defined GAME_DIR (
    for %%D in (
        "%ProgramFiles(x86)%\Steam\steamapps\common\HoloCure"
        "%ProgramFiles%\Steam\steamapps\common\HoloCure"
    ) do (
        if exist "%%~D\HoloCure.exe" set "GAME_DIR=%%~D"
    )
)

if not defined GAME_DIR (
    for /f "tokens=2,*" %%A in ('reg query "HKCU\Software\Valve\Steam" /v SteamPath 2^>nul ^| findstr /i "SteamPath"') do (
        set "STEAM_PATH=%%B"
        set "STEAM_PATH=!STEAM_PATH:/=\!"
        if exist "!STEAM_PATH!\steamapps\common\HoloCure\HoloCure.exe" (
            set "GAME_DIR=!STEAM_PATH!\steamapps\common\HoloCure"
        )
    )
)

if not defined GAME_DIR (
    echo.
    echo 没有自动找到 HoloCure 游戏目录。
    echo 请把 HoloCure 文件夹拖到这个窗口，或直接输入路径。
    echo.
    set /p "GAME_DIR=游戏目录: "
)

if not defined GAME_DIR goto :bad_dir
set "GAME_DIR=%GAME_DIR:"=%"
if "%GAME_DIR:~-1%"=="\" set "GAME_DIR=%GAME_DIR:~0,-1%"

if not exist "%GAME_DIR%\HoloCure.exe" goto :bad_dir

set "BACKUP_DIR="
for /f "delims=" %%D in ('dir /b /ad /o-d "%GAME_DIR%\HoloCure_CN_simp_backup_*" 2^>nul') do (
    if not defined BACKUP_DIR set "BACKUP_DIR=%GAME_DIR%\%%D"
)

if not defined BACKUP_DIR (
    echo.
    echo 没有找到中文补丁的备份目录。
    echo 推荐使用 Steam 的“验证游戏文件完整性”来还原：
    echo   Steam 库 - 右键 HoloCure - 属性 - 已安装文件 - 验证游戏文件完整性
    echo.
    pause
    exit /b 1
)

if not exist "%BACKUP_DIR%\HoloCure.exe" goto :bad_backup
if not exist "%BACKUP_DIR%\data.win" goto :bad_backup

echo.
echo 正在从备份还原：
echo   %BACKUP_DIR%
copy /Y "%BACKUP_DIR%\HoloCure.exe" "%GAME_DIR%\HoloCure.exe" >nul
if errorlevel 1 goto :copy_fail
copy /Y "%BACKUP_DIR%\data.win" "%GAME_DIR%\data.win" >nul
if errorlevel 1 goto :copy_fail

echo.
echo 还原完成。
echo.
pause
exit /b 0

:bad_dir
echo.
echo 错误：没有找到 HoloCure.exe。
echo 请确认选择的是 HoloCure 游戏根目录。
echo.
pause
exit /b 1

:bad_backup
echo.
echo 错误：备份目录不完整，无法还原。
echo 请使用 Steam 验证游戏文件完整性。
echo.
pause
exit /b 1

:copy_fail
echo.
echo 错误：复制文件失败。
echo 可能原因：游戏正在运行、没有写入权限，或杀毒软件拦截。
echo 请关闭游戏后重试，或以管理员身份运行。
echo.
pause
exit /b 1
