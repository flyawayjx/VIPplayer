@echo off
chcp 65001 >nul
echo ========================================
echo    VIP视频解析应用 - APK打包工具
echo ========================================
echo.

cd /d "%~dp0"

echo [1/5] 检查环境...
java -version >nul 2>&1
if %errorlevel% neq 0 (
    echo ❌ 错误: 未检测到Java，请先安装JDK
    pause
    exit /b 1
)
echo ✅ Java环境正常

if not exist "%ANDROID_HOME%\platform-tools\adb.exe" (
    echo ⚠️  警告: 未检测到Android SDK，但可以继续尝试
) else (
    echo ✅ Android SDK环境正常
)
echo.

echo [2/5] 检查项目文件...
if not exist "app\src\main\java\com\videoparser\vipplayer\MainActivity.kt" (
    echo ❌ 错误: 项目文件不完整
    pause
    exit /b 1
)
echo ✅ 项目文件完整
echo.

echo [3/5] 准备构建环境...
if not exist "gradlew.bat" (
    echo ⚠️  警告: 缺少Gradle Wrapper，尝试创建...

    if not exist "gradle\wrapper" mkdir "gradle\wrapper"

    echo distributionUrl=https\://services.gradle.org/distributions/gradle-8.2-bin.zip> gradle\wrapper\gradle-wrapper.properties
    echo distributionBase=GRADLE_USER_HOME>> gradle\wrapper\gradle-wrapper.properties
    echo distributionPath=wrapper/dists>> gradle\wrapper\gradle-wrapper.properties
    echo zipStoreBase=GRADLE_USER_HOME>> gradle\wrapper\gradle-wrapper.properties
    echo zipStorePath=wrapper/dists>> gradle\wrapper\gradle-wrapper.properties
    echo.>> gradle\wrapper\gradle-wrapper.properties

    echo @echo off> gradlew.bat
    echo setlocal>> gradlew.bat
    echo set DIRNAME=%%~dp0>> gradlew.bat
    echo if "%%DIRNAME%%"=="" set DIRNAME=.>> gradlew.bat
    echo set APP_BASE_NAME=%%~n0>> gradlew.bat
    echo set APP_HOME=%%DIRNAME%%>> gradlew.bat
    echo.>> gradlew.bat
    echo call "%%APP_HOME%%\gradlew.bat" %%*>> gradlew.bat

    echo ✅ Gradle Wrapper创建完成
)
echo.

echo [4/5] 开始构建APK...
echo 这可能需要10-20分钟，请耐心等待...
echo.

REM 检查是否有gradlew.bat
if exist "gradlew.bat" (
    gradlew.bat assembleDebug
) else (
    echo ⚠️  无法使用Gradle Wrapper，请使用Android Studio打包
    echo.
    echo 推荐方法:
    echo 1. 下载安装Android Studio: https://developer.android.com/studio
    echo 2. 打开项目: File ^> Open ^> 选择VIPPlayer文件夹
    echo 3. 点击 Build ^> Build APK^(s^)
    echo 4. 等待构建完成
    echo 5. 在弹出的对话框中点击 locate 查看APK文件
    echo.
    pause
    exit /b 1
)

if %errorlevel% neq 0 (
    echo.
    echo ❌ 构建失败！
    echo.
    echo 可能的原因:
    echo 1. 缺少Android SDK或build-tools
    echo 2. 网络连接问题导致依赖下载失败
    echo 3. JDK版本不兼容
    echo.
    echo 解决方法:
    echo 方法1: 使用Android Studio打包（推荐）
    echo   - 下载: https://developer.android.com/studio
    echo   - 打开项目后点击 Build ^> Build APK^(s^)
    echo.
    echo 方法2: 安装完整的Android开发环境
    echo   - Android SDK: https://developer.android.com/studio#command-tools
    echo   - build-tools 34.0.0
    echo.
    pause
    exit /b 1
)

echo.
echo [5/5] 检查构建结果...
if exist "app\build\outputs\apk\debug\app-debug.apk" (
    echo ========================================
    echo ✅ 构建成功！
    echo ========================================
    echo.
    echo APK文件位置:
    echo %CD%\app\build\outputs\apk\debug\app-debug.apk
    echo.
    echo 文件大小:
    for %%A in ("app\build\outputs\apk\debug\app-debug.apk") do echo %%~zA 字节
    echo.
    echo 下一步:
    echo 1. 将APK文件复制到手机
    echo 2. 在手机上打开APK文件
    echo 3. 点击安装
    echo.
    explorer "app\build\outputs\apk\debug"
) else (
    echo ❌ 未找到APK文件
)

echo.
pause
