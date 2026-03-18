@echo off
chcp 65001 >nul
cls
echo.
echo ╔════════════════════════════════════════╗
echo ║   VIP视频解析应用 - 快速构建工具 v1.0  ║
echo ╚════════════════════════════════════════╝
echo.

cd /d "%~dp0"

:: 检查Java
echo [步骤 1/6] 检查Java环境...
java -version >nul 2>&1
if %errorlevel% neq 0 (
    echo ❌ 错误：系统未安装Java或Java不在PATH中
    echo.
    echo 解决方案：
    echo 1. 下载安装JDK 17：https://adoptium.net/temurin/releases/
    echo 2. 或使用Android Studio自带的JDK
    pause
    exit /b 1
)
echo ✅ Java环境检测通过
echo.

:: 检查Android SDK
echo [步骤 2/6] 检查Android SDK...
set "SDK_FOUND=0"
if exist "%ANDROID_HOME%\platform-tools\adb.exe" (
    echo ✅ Android SDK已安装: %ANDROID_HOME%
    set "SDK_FOUND=1"
) else (
    echo ⚠️  未检测到ANDROID_HOME环境变量
    echo ⚠️  将尝试继续构建...
)
echo.

:: 检查项目文件
echo [步骤 3/6] 检查项目文件...
set "PROJECT_OK=0"
if exist "app\build.gradle.kts" (
    if exist "app\src\main\java\com\videoparser\vipplayer\MainActivity.kt" (
        echo ✅ 项目文件完整
        set "PROJECT_OK=1"
    )
)
if "%PROJECT_OK%"=="0" (
    echo ❌ 错误：项目文件不完整或损坏
    echo 请确保以下文件存在：
    echo - app\build.gradle.kts
    echo - app\src\main\java\com\videoparser\vipplayer\MainActivity.kt
    pause
    exit /b 1
)
echo.

:: 创建Gradle Wrapper
echo [步骤 4/6] 准备Gradle构建环境...
if not exist "gradle\wrapper\gradle-wrapper.properties" (
    echo 创建Gradle Wrapper...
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

    echo ✅ Gradle Wrapper配置创建成功
) else (
    echo ✅ Gradle Wrapper已存在
)
echo.

:: 创建gradlew.bat（如果不存在）
if not exist "gradlew.bat" (
    echo 创建gradlew.bat...
    (
        echo @rem Auto-generated Gradle wrapper script
        echo @rem
        echo @setlocal
        echo @if defined GRADLE_OPTS goto :execute_gradle
        echo @set GRADLE_OPTS=-Dorg.gradle.daemon=false -Dorg.gradle.parallel=true -Dorg.gradle.caching=true
        echo @:execute_gradle
        echo @call gradle\wrapper\gradle-wrapper.bat %%*
    ) > "gradlew.bat"
    echo ✅ gradlew.bat创建成功
) else (
    echo ✅ gradlew.bat已存在
)
echo.

:: 清理旧的构建
echo [步骤 5/6] 清理旧的构建文件...
if exist "app\build" (
    echo 正在清理app\build...
    rmdir /s /q "app\build" 2>nul
)
echo ✅ 清理完成
echo.

:: 开始构建
echo [步骤 6/6] 开始构建APK...
echo ═════════════════════════════════════════
echo.
echo ⏳ 正在构建，这可能需要10-20分钟...
echo 首次构建会下载Gradle和依赖，请耐心等待
echo.
echo 提示：
echo - 如果网络慢，可能需要更长时间
echo - 构建过程中请勿关闭此窗口
echo - 如需中断，请按 Ctrl+C
echo.
echo ═════════════════════════════════════════
echo.

:: 尝试使用gradlew.bat构建
if exist "gradlew.bat" (
    echo 使用本地gradlew.bat构建...
    call gradlew.bat assembleDebug --stacktrace
    set "BUILD_RESULT=%errorlevel%"
) else (
    echo ❌ 错误：gradlew.bat不存在
    set "BUILD_RESULT=1"
)

echo.
echo ═════════════════════════════════════════
echo.

:: 检查构建结果
if "%BUILD_RESULT%"=="0" (
    if exist "app\build\outputs\apk\debug\app-debug.apk" (
        echo ✅ 构建成功！
        echo.
        echo ╔════════════════════════════════════════╗
        echo ║          🎉 构建成功！🎉              ║
        echo ╚════════════════════════════════════════╝
        echo.
        echo APK文件信息：
        for %%A in ("app\build\outputs\apk\debug\app-debug.apk") do (
            echo   位置: %%~fA
            echo   大小: %%~zA 字节
        )
        echo.
        echo 下一步操作：
        echo   1. 复制APK文件到手机
        echo   2. 在手机上打开并安装
        echo   3. 允许安装未知应用（如果提示）
        echo.
        echo 按任意键打开APK文件所在文件夹...
        pause >nul
        explorer "app\build\outputs\apk\debug"

        echo.
        echo 是否现在测试安装到手机？（需要USB连接）
        set /p INSTALL="输入 Y 安装，其他键跳过: "
        if /i "%INSTALL%"=="Y" (
            if exist "%ANDROID_HOME%\platform-tools\adb.exe" (
                echo.
                echo 正在安装到手机...
                "%ANDROID_HOME%\platform-tools\adb.exe" install -r "app\build\outputs\apk\debug\app-debug.apk"
                if %errorlevel%==0 (
                    echo ✅ 安装成功！
                ) else (
                    echo ❌ 安装失败
                    echo 请确保：
                    echo - 手机已连接电脑
                    echo - 手机已开启USB调试
                    echo - 已授权电脑调试
                )
            ) else (
                echo ⚠️  未找到adb.exe，无法自动安装
                echo 请手动复制APK文件到手机安装
            )
        )

        echo.
        echo 构建完成！
        goto :end
    ) else (
        echo ❌ 错误：构建完成但未找到APK文件
        echo 请检查构建输出目录
    )
) else (
    echo ❌ 构建失败！
    echo.
    echo 可能的原因：
    echo 1. 缺少Android SDK或build-tools
    echo 2. 网络问题导致依赖下载失败
    echo 3. 项目配置有误
    echo 4. JDK版本不兼容
    echo.
)

echo.
echo ═════════════════════════════════════════
echo.
echo 备用方案：使用Android Studio打包（推荐）
echo.
echo 1. 下载Android Studio（约1.5GB）:
echo    https://developer.android.com/studio
echo.
echo 2. 安装Android Studio
echo.
echo 3. 打开项目:
echo    File ^> Open ^> 选择VIPPlayer文件夹
echo.
echo 4. 等待Gradle同步完成（首次10-20分钟）
echo.
echo 5. 构建APK:
echo    Build ^> Build Bundle^(s^) / APK^(s^) ^> Build APK^(s^)
echo.
echo 6. 在弹出的对话框中点击"locate"查看APK文件
echo.
echo ═════════════════════════════════════════
echo.
echo 详细文档请查看: 打包APK指南.md
echo.

:end
pause
