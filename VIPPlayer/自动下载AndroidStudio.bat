@echo off
chcp 65001 >nul
cls
echo.
echo ╔══════════════════════════════════════════════════════════════╗
echo ║        Android Studio 自动下载和安装向导 v1.0                ║
echo ╚══════════════════════════════════════════════════════════════╝
echo.

cd /d "%~dp0"

echo 本脚本将帮助您：
echo   1. 检查系统环境
echo   2. 下载Android Studio
echo   3. 自动打开项目
echo   4. 指导构建APK
echo.
echo 注意：
echo   - Android Studio需要约1.5GB磁盘空间
echo   - 下载约需要10-20分钟
echo   - 安装约需要10分钟
echo.

set /p CONFIRM="是否继续？(Y/N): "
if /i not "%CONFIRM%"=="Y" (
    echo 已取消
    pause
    exit /b
)

echo.
echo ═══════════════════════════════════════════════════════════════
echo.

:: 检查磁盘空间
echo [步骤 1/5] 检查磁盘空间...
for /f "tokens=3" %%a in ('dir c:\ ^| findstr /C:"可用字节"') do set "FREE_SPACE=%%a"
set "FREE_SPACE=%FREE_SPACE:~,9%"
set /a "FREE_SPACE_GB=%FREE_SPACE:~0,-6%"

if %FREE_SPACE_GB% lss 5 (
    echo ❌ 错误：C盘可用空间不足5GB
    echo 请至少保留5GB可用空间
    pause
    exit /b 1
)
echo ✅ C盘可用空间: %FREE_SPACE_GB%GB
echo.

:: 检查网络连接
echo [步骤 2/5] 检查网络连接...
ping -n 1 www.google.com >nul 2>&1
if %errorlevel% neq 0 (
    ping -n 1 www.baidu.com >nul 2>&1
    if %errorlevel% neq 0 (
        echo ❌ 错误：无法连接到网络
        echo 请检查网络连接
        pause
        exit /b 1
    )
)
echo ✅ 网络连接正常
echo.

:: 创建下载目录
echo [步骤 3/5] 准备下载目录...
set "DOWNLOAD_DIR=%USERPROFILE%\Downloads\AndroidStudio"
if not exist "%DOWNLOAD_DIR%" mkdir "%DOWNLOAD_DIR%"
echo ✅ 下载目录: %DOWNLOAD_DIR%
echo.

:: 下载Android Studio
echo [步骤 4/5] 下载Android Studio...
echo.
echo ╔══════════════════════════════════════════════════════════════╗
echo ║  ⚠️  即将开始下载Android Studio                              ║
echo ║                                                               ║
echo ║  文件大小: 约1.5GB                                          ║
echo ║  预计时间: 10-20分钟（取决于网速）                          ║
echo ║                                                               ║
echo ║  下载过程中请不要关闭此窗口                                ║
echo ╚══════════════════════════════════════════════════════════════╝
echo.

set /p START_DOWNLOAD="按任意键开始下载，或输入C取消: "
if /i "%START_DOWNLOAD%"=="C" (
    echo 已取消
    pause
    exit /b
)

echo.
echo 开始下载，请耐心等待...
echo.

set "ANDROID_STUDIO_URL=https://dl.google.com/dl/android/studio/install/2023.1.1.28/android-studio-2023.1.1.28-windows.exe"
set "ANDROID_STUDIO_FILE=%DOWNLOAD_DIR%\android-studio-installer.exe"

:: 使用PowerShell下载
powershell -Command "& {Invoke-WebRequest -Uri '%ANDROID_STUDIO_URL%' -OutFile '%ANDROID_STUDIO_FILE%' -UseBasicParsing}"

if %errorlevel% neq 0 (
    echo.
    echo ❌ 下载失败！
    echo.
    echo 请尝试以下方法：
    echo 1. 检查网络连接
    echo 2. 手动下载: https://developer.android.com/studio
    echo 3. 使用下载工具（如IDM）加速下载
    pause
    exit /b 1
)

echo.
echo ✅ 下载完成！
echo.

:: 安装Android Studio
echo [步骤 5/5] 安装Android Studio...
echo.
echo ╔══════════════════════════════════════════════════════════════╗
echo ║  ⚠️  即将开始安装Android Studio                              ║
echo ║                                                               ║
echo ║  安装过程中：                                                ║
echo ║  - 选择"Standard"安装                                      ║
echo ║  - 等待下载SDK（首次需要10-20分钟）                        ║
echo ║  - 保持网络连接                                            ║
echo ╚══════════════════════════════════════════════════════════════╝
echo.

set /p START_INSTALL="按任意键开始安装，或输入M手动安装: "

if /i "%START_INSTALL%"=="M" (
    echo.
    echo 请手动运行安装程序：
    echo %ANDROID_STUDIO_FILE%
    echo.
    echo 安装完成后，请按照以下步骤操作：
    echo.
    echo 1. 启动Android Studio
    echo 2. 选择 "File" → "Open"
    echo 3. 选择文件夹: d:\桌面\00视频\VIPPlayer
    echo 4. 等待项目同步完成
    echo 5. 点击 "Build" → "Build APK(s)"
    echo.
    pause
    exit /b
)

echo.
echo 正在启动安装程序...
start "" "%ANDROID_STUDIO_FILE%"

echo.
echo ╔══════════════════════════════════════════════════════════════╗
echo ║          📋 安装完成后的操作指南                              ║
echo ╚══════════════════════════════════════════════════════════════╝
echo.
echo 步骤1：完成Android Studio安装
echo   - 选择"Standard"安装模式
echo   - 等待SDK下载完成（可能需要10-20分钟）
echo.
echo 步骤2：打开VIPPlayer项目
echo   - 启动Android Studio
echo   - 选择 "File" → "Open"
echo   - 选择文件夹: d:\桌面\00视频\VIPPlayer
echo.
echo 步骤3：等待项目同步
echo   - 首次打开会自动下载Gradle和依赖
echo   - 等待底部进度条完成（10-20分钟）
echo.
echo 步骤4：构建APK
echo   - 点击顶部菜单 "Build"
echo   - 选择 "Build Bundle^(s^) / APK^(s^)"
echo   - 点击 "Build APK^(s^)"
echo   - 等待构建完成
echo.
echo 步骤5：获取APK文件
echo   - 构建完成后点击 "locate"
echo   - APK文件位置：
echo     d:\桌面\00视频\VIPPlayer\app\build\outputs\apk\debug\app-debug.apk
echo.
echo ═══════════════════════════════════════════════════════════════
echo.

:: 创建快速启动脚本
(
    echo @echo off
    echo chcp 65001 ^>nul
    echo echo 正在打开Android Studio...
    echo start "" "%LOCALAPPDATA%\Android\android-studio\bin\studio64.exe"
    echo echo Android Studio已启动
    echo pause
) > "%~dp0启动AndroidStudio.bat"

echo ✅ 已创建快速启动脚本: 启动AndroidStudio.bat
echo.

set /p OPEN_PROJECT="是否现在打开项目？(需要Android Studio已安装) (Y/N): "
if /i "%OPEN_PROJECT%"=="Y" (
    echo.
    echo 请先完成Android Studio安装，然后手动打开项目
    echo.
)

echo.
echo ╔══════════════════════════════════════════════════════════════╗
echo ║          ✅ 自动下载脚本执行完成！                           ║
echo ╚══════════════════════════════════════════════════════════════╝
echo.
echo 📖 详细文档：
echo   - 三步打包法.md（推荐新手）
echo   - 打包APK指南.md（详细教程）
echo   - BUILD_GUIDE.md（构建指南）
echo.
echo 💡 提示：
echo   - 首次使用Android Studio需要下载SDK和工具，请耐心等待
echo   - 构建APK需要10-20分钟
echo   - 如遇问题，请参考详细文档
echo.

pause
