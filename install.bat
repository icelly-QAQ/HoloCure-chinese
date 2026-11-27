@echo off
setlocal EnableExtensions EnableDelayedExpansion
chcp 65001 >nul
title HoloCure 简体中文补丁 - 一键安装

set "PATCH_DIR=%~dp0patch"
set "GAME_DIR="

rem 1) 支持把 HoloCure 文件夹（或 HoloCure.exe）拖到这个 bat 上
if not "%~1"=="" (
    if exist "%~1\" (
        set "GAME_DIR=%~1"
    ) else (
        for %%I in ("%~1") do set "GAME_DIR=%%~dpI"
    )
)

rem 2) Steam 默认安装位置
if not defined GAME_DIR (
    for %%D in (
        "%ProgramFiles(x86)%\Steam\steamapps\common\HoloCure"
        "%ProgramFiles%\Steam\steamapps\common\HoloCure"
    ) do (
        if exist "%%~D\HoloCure.exe" set "GAME_DIR=%%~D"
    )
)

rem 3) 从注册表读取 Steam 安装位置
if not defined GAME_DIR (
    for /f "tokens=2,*" %%A in ('reg query "HKCU\Software\Valve\Steam" /v SteamPath 2^>nul ^| findstr /i "SteamPath"') do (
        set "STEAM_PATH=%%B"
        set "STEAM_PATH=!STEAM_PATH:/=\!"
        if exist "!STEAM_PATH!\steamapps\common\HoloCure\HoloCure.exe" (
            set "GAME_DIR=!STEAM_PATH!\steamapps\common\HoloCure"
        )
    )
)

rem 4) 没找到就让用户输入 / 拖拽
if not defined GAME_DIR (
    echo.
    echo 没有自动找到 HoloCure 游戏目录。
    echo 请把 HoloCure 文件夹拖到这个窗口，或直接输入路径。
    echo 例如：D:\SteamLibrary\steamapps\common\HoloCure
    echo.
    echo 游戏目录:
set /p "GAME_DIR=Path: "
)

if not defined GAME_DIR goto :bad_dir
set "GAME_DIR=%GAME_DIR:"=%"
if "%GAME_DIR:~-1%"=="\" set "GAME_DIR=%GAME_DIR:~0,-1%"

if not exist "%GAME_DIR%\HoloCure.exe" goto :bad_dir
if not exist "%GAME_DIR%\data.win" goto :bad_dir
if not exist "%PATCH_DIR%\HoloCure.exe" goto :bad_patch
if not exist "%PATCH_DIR%\data.win" goto :bad_patch

rem 已经安装过就直接退出（简体补丁的 data.win 大小是 23682540）
for %%F in ("%GAME_DIR%\HoloCure.exe") do set "SIZE_EXE=%%~zF"
for %%F in ("%GAME_DIR%\data.win") do set "SIZE_DATA=%%~zF"
if "%SIZE_DATA%"=="23682540" (
    echo.
    echo 检测到简体中文补丁已经安装，无需重复安装。
    echo 如果游戏内不是中文，请进入 Settings - Language 选择“中文”。
    echo.
    pause
    exit /b 0
)

rem 简单版本校验：原版文件大小
for %%F in ("%GAME_DIR%\HoloCure.exe") do set "SIZE_EXE=%%~zF"
for %%F in ("%GAME_DIR%\data.win") do set "SIZE_DATA=%%~zF"
if not "%SIZE_EXE%"=="94892032" (
    echo.
    echo 警告：HoloCure.exe 大小与 0.7.1746645739 原版不一致，游戏可能已经更新。
    set /p "ANS=仍要继续安装吗？[Y/N] "
    if /i not "!ANS!"=="Y" goto :cancel
)
if not "%SIZE_DATA%"=="23029436" (
    echo.
    echo 警告：data.win 大小与 0.7.1746645739 原版不一致，游戏可能已经更新。
    set /p "ANS=仍要继续安装吗？[Y/N] "
    if /i not "!ANS!"=="Y" goto :cancel
)

for /f %%i in ('powershell -NoProfile -Command "Get-Date -Format yyyyMMdd_HHmmss"') do set "TS=%%i"
if not defined TS set "TS=%RANDOM%"
set "BACKUP_DIR=%GAME_DIR%\HoloCure_CN_simp_backup_%TS%"
mkdir "%BACKUP_DIR%" >nul 2>nul
if not exist "%BACKUP_DIR%" (
    echo 错误：无法创建备份目录。
    pause
    exit /b 1
)

echo.
echo 正在备份原文件...
copy /Y "%GAME_DIR%\HoloCure.exe" "%BACKUP_DIR%\HoloCure.exe" >nul
if errorlevel 1 goto :copy_fail
copy /Y "%GAME_DIR%\data.win" "%BACKUP_DIR%\data.win" >nul
if errorlevel 1 goto :copy_fail

echo 正在安装简体中文补丁...
copy /Y "%PATCH_DIR%\HoloCure.exe" "%GAME_DIR%\HoloCure.exe" >nul
if errorlevel 1 goto :copy_fail
copy /Y "%PATCH_DIR%\data.win" "%GAME_DIR%\data.win" >nul
if errorlevel 1 goto :copy_fail

rem 尝试把游戏语言切换到中文（内部语言键为 jp）
call :setlang "%GAME_DIR%\settings.json"
call :setlang "%LOCALAPPDATA%\HoloCure\settings.json"

echo.
echo ============================================
echo  安装完成！
echo ============================================
echo 游戏目录:
echo %GAME_DIR%
echo 备份目录:
echo %BACKUP_DIR%
echo.
echo 启动游戏后，如果界面不是中文：
echo   进入 Settings - Language，选择“中文”。
echo.
echo 还原原版：双击“一键还原简体中文.bat”
echo 或 Steam 中右键游戏 - 属性 - 已安装文件 - 验证完整性。
echo.
pause
exit /b 0

:setlang
if not exist "%~1" exit /b 0
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$p='%~1'; try { $j=Get-Content -LiteralPath $p -Raw | ConvertFrom-Json; $j.CurrentLanguage='jp'; $s=$j | ConvertTo-Json -Compress; [IO.File]::WriteAllText($p,$s,(New-Object Text.UTF8Encoding($false))) } catch {}" >nul 2>nul
exit /b 0

:bad_dir
echo.
echo 错误：没有找到 HoloCure.exe 或 data.win。
echo 请确认选择的是 HoloCure 游戏根目录。
echo.
pause
exit /b 1

:bad_patch
echo.
echo 错误：patch 文件夹不完整，缺少 HoloCure.exe 或 data.win。
echo 请重新解压整个压缩包，不要只复制 bat 文件。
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

:cancel
echo.
echo 已取消安装。
pause
exit /b 1
