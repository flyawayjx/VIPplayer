@echo off
chcp 65001 >nul
cls
echo.
echo ╔══════════════════════════════════════════════════════════════╗
echo ║     Android开发环境检查和自动配置工具 v2.0                  ║
echo ╚══════════════════════════════════════════════════════════════╝
echo.

cd /d "%~dp0"

set "ALL_READY=true"
set "JAVA_OK=false"
set "SDK_OK=false"
set "BUILDTOOLS_OK=false"
set "PLATFORM_OK=false"

:: ═══════════════════════════════════════════════════════════════
:: 检查Java环境
:: ═══════════════════════════════════════════════════════════════
echo [检查 1/5] Java环境...
java -version >nul 2>&1
if %errorlevel% neq 0 (
    echo ❌ Java未安装
    set "ALL_READY=false"
    goto :check_sdk
)

for /f "tokens=3" %%i in ('java -version 2^>^&1 ^| findstr /i "version"') do (
    set "JAVA_VERSION=%%i"
)
set "JAVA_VERSION=%JAVA_VERSION:~1,-2%"
echo ✅ Java已安装: %JAVA_VERSION%

:: 检查JDK版本是否符合要求
if "%JAVA_VERSION:~0,2%" lss "17" (
    echo ⚠️  Java版本低于17，建议使用JDK 17或更高版本
    set "JAVA_OK=false"
) else (
    echo ✅ Java版本符合要求
    set "JAVA_OK=true"
)
echo.

:: ═══════════════════════════════════════════════════════════════
:: 检查Android SDK
:: ═══════════════════════════════════════════════════════════════
:check_sdk
echo [检查 2/5] Android SDK...
if not exist "%ANDROID_HOME%\platform-tools\adb.exe" (
    echo ❌ 未找到Android SDK
    echo.
    echo ANDROID_HOME环境变量未设置或SDK未安装
    echo.
    echo 解决方法：
    echo 1. 安装Android Studio: https://developer.android.com/studio
    echo 2. 或下载命令行工具: https://developer.android.com/studio#command-tools
    echo.
    set "ALL_READY=false"
    set "SDK_OK=false"
    goto :check_gradle
)

echo ✅ Android SDK已安装: %ANDROID_HOME%

:: 检查必要组件
if exist "%ANDROID_HOME%\build-tools" (
    echo ✅ build-tools目录存在
    set "BUILDTOOLS_OK=true"
) else (
    echo ❌ 缺少build-tools
    set "ALL_READY=false"
    set "BUILDTOOLS_OK=false"
)

if exist "%ANDROID_HOME%\platforms\android-34" (
    echo ✅ Android 14 (API 34) 已安装
    set "PLATFORM_OK=true"
) else (
    echo ⚠️  Android 14 (API 34) 未安装
    set "ALL_READY=false"
    set "PLATFORM_OK=false"
)

if exist "%ANDROID_HOME%\cmdline-tools\latest\bin\sdkmanager" (
    echo ✅ SDK命令行工具可用
    set "SDK_OK=true"
) else (
    echo ⚠️  SDK命令行工具不可用
    set "ALL_READY=false"
    set "SDK_OK=false"
)
echo.

:: ═══════════════════════════════════════════════════════════════
:: 检查Gradle
:: ═══════════════════════════════════════════════════════════════
:check_gradle
echo [检查 3/5] Gradle构建工具...

:: 检查系统是否安装了Gradle
gradle --version >nul 2>&1
if %errorlevel%==0 (
    for /f "tokens=2" %%i in ('gradle --version ^| findstr "Gradle"') do (
        echo ✅ Gradle已安装: %%i
    )
    echo.
    goto :check_project
)

echo ⚠️  系统未安装Gradle
echo 将使用Gradle Wrapper（项目中自带）
echo.

:: ═══════════════════════════════════════════════════════════════
:: 检查项目文件
:: ═══════════════════════════════════════════════════════════════
:check_project
echo [检查 4/5] 项目文件完整性...

set "PROJECT_FILES_OK=true"

if not exist "app\build.gradle.kts" (
    echo ❌ 缺少 app\build.gradle.kts
    set "PROJECT_FILES_OK=false"
    set "ALL_READY=false"
)

if not exist "app\src\main\AndroidManifest.xml" (
    echo ❌ 缺少 app\src\main\AndroidManifest.xml
    set "PROJECT_FILES_OK=false"
    set "ALL_READY=false"
)

if not exist "app\src\main\java\com\videoparser\vipplayer\MainActivity.kt" (
    echo ❌ 缺少 MainActivity.kt
    set "PROJECT_FILES_OK=false"
    set "ALL_READY=false"
)

if "%PROJECT_FILES_OK%"=="true" (
    echo ✅ 项目文件完整
)
echo.

:: ═══════════════════════════════════════════════════════════════
:: 检查Gradle Wrapper
:: ═══════════════════════════════════════════════════════════════
echo [检查 5/5] Gradle Wrapper...

if not exist "gradlew.bat" (
    echo ⚠️  缺少Gradle Wrapper，正在创建...
    call :create_gradle_wrapper
) else (
    echo ✅ Gradle Wrapper已存在
)
echo.

:: ═══════════════════════════════════════════════════════════════
:: 显示检查结果
:: ═══════════════════════════════════════════════════════════════
echo ╔══════════════════════════════════════════════════════════════╗
echo ║                      检查结果汇总                            ║
echo ╚══════════════════════════════════════════════════════════════╝
echo.
echo 环境组件状态：
echo ┌────────────────────────────────────────────────────────────┐
echo │ Java环境:         %JAVA_OK%         │
echo │ Android SDK:      %SDK_OK%         │
echo │ Build-Tools:      %BUILDTOOLS_OK%         │
echo │ Android 14 SDK:   %PLATFORM_OK%         │
echo │ 项目文件:         %PROJECT_FILES_OK%         │
echo └────────────────────────────────────────────────────────────┘
echo.

if "%ALL_READY%"=="true" (
    echo ╔══════════════════════════════════════════════════════════════╗
    echo ║          ✅ 恭喜！环境配置完成，可以开始构建！              ║
    echo ╚══════════════════════════════════════════════════════════════╝
    echo.
    echo 立即开始构建？(Y/N)
    set /p BUILD_NOW="请选择: "
    if /i "%BUILD_NOW%"=="Y" (
        echo.
        echo 开始构建...
        call gradlew.bat assembleDebug
    ) else (
        echo.
        echo 您可以稍后运行以下命令开始构建：
        echo   gradlew.bat assembleDebug
    )
    goto :end
)

:: ═══════════════════════════════════════════════════════════════
:: 缺少组件的自动配置建议
:: ═══════════════════════════════════════════════════════════════
echo ╔══════════════════════════════════════════════════════════════╗
echo ║              ⚠️  检测到环境配置不完整，需要手动配置          ║
echo ╚══════════════════════════════════════════════════════════════╝
echo.

echo 缺少的组件：
echo.
if "%JAVA_OK%"=="false" echo   ❌ Java 17或更高版本
if "%SDK_OK%"=="false" echo   ❌ Android SDK命令行工具
if "%BUILDTOOLS_OK%"=="false" echo   ❌ Android Build-Tools
if "%PLATFORM_OK%"=="false" echo   ❌ Android 14 SDK (API 34)
echo.

echo ═══════════════════════════════════════════════════════════════
echo.
echo 推荐解决方案（按优先级排序）：
echo.
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo 方案1: 使用Android Studio（推荐，最简单）
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo.
echo 1. 下载Android Studio（约1.5GB）
echo    https://developer.android.com/studio
echo.
echo 2. 安装Android Studio
echo    - 双击安装程序
echo    - 选择"Standard"安装
echo    - 等待下载和安装完成
echo.
echo 3. 打开项目
echo    - 启动Android Studio
echo    - File ^> Open
echo    - 选择文件夹: d:\桌面\00视频\VIPPlayer
echo.
echo 4. 构建APK
echo    - 等待Gradle同步完成
echo    - Build ^> Build APK^(s^)
echo.
echo 优点：✅ 100%成功率  ✅ 自动配置  ✅ 图形界面
echo 预计时间：30分钟
echo.
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo 方案2: 手动安装Android SDK命令行工具
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo.
echo 1. 下载命令行工具
echo    https://developer.android.com/studio#command-tools
echo.
echo 2. 解压到指定目录，如 C:\Android\cmdline-tools
echo.
echo 3. 配置环境变量：
echo    ANDROID_HOME = C:\Android\android-sdk
echo    将 %%ANDROID_HOME%%\cmdline-tools\latest\bin 添加到PATH
echo.
echo 4. 使用sdkmanager安装组件：
echo    sdkmanager "platform-tools" "platforms;android-34" "build-tools;34.0.0"
echo.
echo 优点：✅ 轻量级  ✅ 命令行操作
echo 缺点：❌ 配置复杂  ❌ 可能遇到网络问题
echo 预计时间：1-2小时
echo.
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo 方案3: 使用在线构建服务（无需安装）
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo.
echo 1. 注册GitHub账号
echo    https://github.com
echo.
echo 2. 创建新仓库并上传代码
echo.
echo 3. 配置GitHub Actions自动构建
echo.
echo 4. 下载构建的APK
echo.
echo 优点：✅ 无需安装  ✅ 云端构建  ✅ 免费
echo 缺点：❌ 需要Git知识  ❌ 首次配置复杂
echo 预计时间：1小时
echo.
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

echo.
echo 📖 详细文档：
echo    - 三步打包法.md（推荐新手）
echo    - 打包APK指南.md（详细教程）
echo    - BUILD_GUIDE.md（构建指南）
echo.
set /p CHOICE="选择方案 (1/2/3，直接回车跳过): "

if "%CHOICE%"=="1" (
    start https://developer.android.com/studio
    echo.
    echo 已打开Android Studio下载页面，请按照上述步骤操作
) else if "%CHOICE%"=="2" (
    start https://developer.android.com/studio#command-tools
    echo.
    echo 已打开命令行工具下载页面，请按照上述步骤操作
) else if "%CHOICE%"=="3" (
    start https://github.com
    echo.
    echo 已打开GitHub，请按照上述步骤操作
)

:end
echo.
echo ═══════════════════════════════════════════════════════════════
echo.
echo 检查完成！
echo 按任意键退出...
pause >nul
exit /b

:create_gradle_wrapper
if not exist "gradle" mkdir "gradle"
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

echo @echo off> gradlew.bat
echo setlocal>> gradlew.bat
echo set DIRNAME=%%~dp0>> gradlew.bat
echo if "%%DIRNAME%%"=="" set DIRNAME=.>> gradlew.bat
echo set APP_BASE_NAME=%%~n0>> gradlew.bat
echo set APP_HOME=%%DIRNAME%%>> gradlew.bat
echo.>> gradlew.bat
echo if "not defined GRADLE_OPTS" set GRADLE_OPTS=-Dorg.gradle.daemon=false>> gradlew.bat
echo.>> gradlew.bat
echo call "%%APP_HOME%%\gradle\wrapper\gradle-wrapper.bat" %%*>> gradlew.bat

exit /b
