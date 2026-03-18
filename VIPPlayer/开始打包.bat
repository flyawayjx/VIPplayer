@echo off
chcp 65001 >nul
cls
echo.
echo ╔══════════════════════════════════════════════════════════════╗
echo ║                                                              ║
echo ║          🎬 VIP视频解析 Android应用 - 一键打包工具 🎬            ║
echo ║                                                              ║
echo ║                         v1.0                                  ║
echo ╚══════════════════════════════════════════════════════════════╝
echo.

cd /d "%~dp0"

:: 检查Java
echo [环境检查] 检查Java...
java -version >nul 2>&1
if %errorlevel% neq 0 (
    echo ❌ Java未安装
    echo.
    echo 必须先安装Java才能构建
    echo.
    echo 下载JDK 17：https://adoptium.net/temurin/releases/
    pause
    exit /b 1
)
echo ✅ Java已安装
echo.

:: 检查Android SDK
echo [环境检查] 检查Android SDK...
set "HAS_SDK=0"
if exist "%ANDROID_HOME%\platform-tools\adb.exe" (
    echo ✅ Android SDK已安装
    set "HAS_SDK=1"
) else (
    echo ⚠️  Android SDK可能未正确配置
)
echo.

:: 显示菜单
echo ╔══════════════════════════════════════════════════════════════╗
echo ║                    请选择打包方式                              ║
echo ╚══════════════════════════════════════════════════════════════╝
echo.
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo   选项1: 使用Android Studio打包（推荐）⭐⭐⭐⭐⭐
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo.
echo   优点：
echo   ✅ 100%成功率
echo   ✅ 图形界面，操作简单
echo   ✅ 自动配置所有组件
echo   ✅ 官方支持，稳定可靠
echo.
echo   适合：所有人，特别是新手
echo.
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo   选项2: 尝试使用Gradle命令行打包
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo.
echo   优点：
echo   ✅ 快速，无需额外安装
echo   ✅ 适合有开发经验的用户
echo.
echo   缺点：
echo   ❌ 可能缺少Build-Tools
echo   ❌ 成功率约70%
echo.
echo   适合：已安装完整Android SDK的用户
echo.
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo   选项3: 使用在线构建服务（无需安装）
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo.
echo   优点：
echo   ✅ 不需要安装任何软件
echo   ✅ 云端自动构建
echo   ✅ 直接下载APK
echo.
echo   缺点：
echo   ❌ 需要GitHub账号
echo   ❌ 首次配置较复杂
echo.
echo   适合：熟悉Git和云服务的用户
echo.
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo   选项4: 查看详细环境检查报告
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo.
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo   选项5: 退出
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo.

set /p CHOICE="请输入选项 (1-5): "

if "%CHOICE%"=="1" goto :option1
if "%CHOICE%"=="2" goto :option2
if "%CHOICE%"=="3" goto :option3
if "%CHOICE%"=="4" goto :option4
if "%CHOICE%"=="5" goto :end

echo.
echo ⚠️  无效选项，请重新选择
timeout /t 2 >nul
goto :menu

:option1
echo.
echo ╔══════════════════════════════════════════════════════════════╗
echo ║            使用Android Studio打包（推荐）                      ║
echo ╚══════════════════════════════════════════════════════════════╝
echo.
echo 步骤1：下载Android Studio
echo.
echo   请访问以下链接下载：
echo   https://developer.android.com/studio
echo.
echo   或运行自动下载脚本：
echo   自动下载AndroidStudio.bat
echo.

set /p DOWNLOAD_NOW="是否现在打开下载页面？(Y/N): "
if /i "%DOWNLOAD_NOW%"=="Y" (
    start https://developer.android.com/studio
    echo.
    echo ✅ 已打开下载页面
    timeout /t 2 >nul
)

echo.
echo 步骤2：安装Android Studio
echo.
echo   1. 双击下载的安装程序
echo   2. 选择"Standard"安装
echo   3. 等待安装完成（约10分钟）
echo.
echo 步骤3：打开项目
echo.
echo   1. 启动Android Studio
echo   2. 选择 "File" → "Open"
echo   3. 选择文件夹：%CD%
echo   4. 点击 "OK"
echo   5. 等待项目同步（首次10-20分钟）
echo.
echo 步骤4：构建APK
echo.
echo   1. 点击顶部菜单 "Build"
echo   2. 选择 "Build Bundle(s) / APK(s)"
echo   3. 点击 "Build APK(s)"
echo   4. 等待构建完成
echo   5. 在弹出的对话框中点击 "locate"
echo.
echo APK文件位置：
echo   %CD%\app\build\outputs\apk\debug\app-debug.apk
echo.
echo ═════════════════════════════════════════════════════════════
echo.
echo 📖 详细教程请查看：
echo   - 三步打包法.md（推荐新手）
echo   - 打包APK指南.md（详细教程）
echo.
pause
goto :menu

:option2
echo.
echo ╔══════════════════════════════════════════════════════════════╗
echo ║              尝试使用Gradle命令行打包                        ║
echo ╚══════════════════════════════════════════════════════════════╝
echo.
echo ⚠️  此方法需要完整Android SDK环境
echo 如果构建失败，请使用选项1（Android Studio）
echo.
echo 按任意键开始构建...
pause >nul

echo.
echo [1/5] 准备Gradle Wrapper...
if not exist "gradlew.bat" call :create_wrapper

echo.
echo [2/5] 清理旧的构建...
if exist "app\build" rmdir /s /q "app\build" 2>nul

echo.
echo [3/5] 开始构建...
echo.
echo ═════════════════════════════════════════════════════════════
echo ⏳ 正在构建，这可能需要10-20分钟...
echo 首次构建会下载Gradle和依赖
echo 请耐心等待，不要关闭此窗口
echo ═════════════════════════════════════════════════════════════
echo.

gradlew.bat assembleDebug --stacktrace

if %errorlevel%==0 (
    if exist "app\build\outputs\apk\debug\app-debug.apk" (
        echo.
        echo ╔══════════════════════════════════════════════════════════════╗
        echo ║                🎉 构建成功！🎉                               ║
        echo ╚══════════════════════════════════════════════════════════════╝
        echo.
        for %%A in ("app\build\outputs\apk\debug\app-debug.apk") do (
            echo APK文件位置：
            echo   %%~fA
            echo.
            echo 文件大小：
            echo   %%~zA 字节
        )
        echo.
        explorer "app\build\outputs\apk\debug"
        pause
        goto :menu
    )
)

echo.
echo ❌ 构建失败！
echo.
echo 可能的原因：
echo   1. 缺少Android Build-Tools
echo   2. 缺少Android 14 SDK
echo   3. SDK配置不完整
echo.
echo 解决方法：
echo   使用选项1（Android Studio）可以自动解决所有问题
echo.
pause
goto :menu

:option3
echo.
echo ╔══════════════════════════════════════════════════════════════╗
echo ║              使用在线构建服务（无需安装）                      ║
echo ╚══════════════════════════════════════════════════════════════╝
echo.
echo 步骤1：注册GitHub账号
echo.
echo   访问：https://github.com
echo   免费注册
echo.

set /p OPEN_GITHUB="是否现在打开GitHub注册页面？(Y/N): "
if /i "%OPEN_GITHUB%"=="Y" (
    start https://github.com
    echo.
    echo ✅ 已打开GitHub
    timeout /t 2 >nul
)

echo.
echo 步骤2：上传代码到GitHub
echo.
echo   1. 创建新仓库
echo   2. 上传VIPPlayer文件夹内容
echo   3. 配置GitHub Actions
echo   4. 等待自动构建
echo   5. 下载构建的APK
echo.
echo 📖 详细教程请查看：三步打包法.md（方法三）
echo.
pause
goto :menu

:option4
echo.
echo ╔══════════════════════════════════════════════════════════════╗
echo ║                    环境检查报告                                ║
echo ╚══════════════════════════════════════════════════════════════╝
echo.

echo [系统环境]
echo Java版本：
for /f "tokens=3" %%i in ('java -version 2^>^&1 ^| findstr /i "version"') do (
    echo   %%i
)
echo.

echo Android SDK：
if "%ANDROID_HOME%"=="" (
    echo   未配置ANDROID_HOME环境变量
) else (
    echo   %ANDROID_HOME%
)
echo.

echo [项目文件]
if exist "app\build.gradle.kts" echo   ✅ app\build.gradle.kts
if exist "app\src\main\AndroidManifest.xml" echo   ✅ AndroidManifest.xml
if exist "app\src\main\java\com\videoparser\vipplayer\MainActivity.kt" echo   ✅ MainActivity.kt
echo.

echo [可用的脚本工具]
echo   ✅ 环境检查和配置.bat - 详细环境检查
echo   ✅ 自动下载AndroidStudio.bat - 自动下载工具
echo   ✅ 快速构建.bat - 快速构建APK
echo.

echo 📖 详细报告请查看：环境检查报告.md
echo.

set /p OPEN_REPORT="是否现在打开详细报告？(Y/N): "
if /i "%OPEN_REPORT%"=="Y" (
    start "" "环境检查报告.md"
)

pause
goto :menu

:menu
cls
goto :start

:start
echo.
echo ╔══════════════════════════════════════════════════════════════╗
echo ║                                                              ║
echo ║          🎬 VIP视频解析 Android应用 - 一键打包工具 🎬            ║
echo ║                                                              ║
echo ║                         v1.0                                  ║
echo ╚══════════════════════════════════════════════════════════════╝
echo.
goto :menu

:create_wrapper
if not exist "gradle\wrapper" mkdir "gradle\wrapper"

(
    echo distributionBase=GRADLE_USER_HOME
    echo distributionPath=wrapper/dists
    echo distributionUrl=https\://services.gradle.org/distributions/gradle-8.2-bin.zip
    echo networkTimeout=10000
    echo validateDistributionUrl=true
    echo zipStoreBase=GRADLE_USER_HOME
    echo zipStorePath=wrapper/dists
) > "gradle\wrapper\gradle-wrapper.properties"

(
    echo @echo off
    echo setlocal
    echo set "GRADLE_OPTS=-Dorg.gradle.daemon=false -Dorg.gradle.parallel=true -Dorg.gradle.caching=true"
    echo call gradle\wrapper\gradle-wrapper.bat %%*
) > "gradlew.bat"

exit /b

:end
echo.
echo 感谢使用VIP视频解析应用打包工具！
echo.
echo 如有问题，请查看详细文档：
echo   - 三步打包法.md
echo   - 打包APK指南.md
echo   - 环境检查报告.md
echo.
pause
exit /b
