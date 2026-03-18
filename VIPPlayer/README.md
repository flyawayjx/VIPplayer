# VIP视频解析 Android应用

基于HTML版本重构的Android原生应用,提供更好的用户体验和功能。

## 功能特性

### 核心功能
- ✅ **多线路视频解析**: 支持13个默认解析线路,可自定义添加/删除/编辑
- ✅ **WebView播放器**: 嵌入式播放器,支持全屏播放
- ✅ **自定义界面**: 支持多种主题颜色(绿色、蓝色、橙色、紫色、红色)
- ✅ **播放器比例**: 支持16:9、4:3、自适应等多种比例
- ✅ **智能快捷键**: 支持回车键播放、Esc键清空
- ✅ **URL参数支持**: 支持通过URL参数直接播放视频

### 界面功能
- 🎨 **主题切换**: 5种主题颜色可选
- 📐 **播放器比例**: 自定义播放器显示比例
- ⚡ **自动播放**: 可设置自动播放
- 🎬 **全屏播放**: 支持全屏模式
- 🗑️ **清除缓存**: 一键清除WebView缓存
- 🔄 **重置设置**: 恢复默认设置

### 数据管理
- 💾 **解析源管理**: 可添加、编辑、删除自定义解析源
- 💾 **本地存储**: 所有设置和解析源本地持久化
- 🔄 **默认线路**: 内置13个稳定解析线路

## 默认解析线路

| 线路名称 | 解析地址 |
|---------|---------|
| 线路0 | https://video.isyour.love/player/getplayer?url= |
| 线路88 | https://jx.hls.one/?url= |
| 线路99 | https://jx.nnxv.cn/tv.php?url= |
| 线路1 | https://www.ckplayer.vip/jiexi/?url= |
| 线路2 | https://jx.jsonplayer.com/player/?url= |
| 线路3 | https://jx.aidouer.net/?url= |
| 线路4 | https://jx.playerjy.com/?url= |
| 线路5 | https://jx.yparse.com/index.php?url= |
| 线路6 | https://www.8090g.cn/?url= |
| 线路7 | https://www.pouyun.com/?url= |
| 线路8 | https://jx.xmflv.com/?url= |
| 线路9 | https://43.240.74.102:4433?url= |
| 线路10 | https://api.okjx.cc:3389/jx.php?url= |
| 线路11 | https://okjx.cc/?url= |
| 线路12 | https://im1907.top/?jx= |

## 技术架构

### 开发环境
- **语言**: Kotlin
- **最低SDK**: 24 (Android 7.0)
- **目标SDK**: 34 (Android 14)
- **构建工具**: Gradle 8.2.0
- **Kotlin版本**: 1.9.20

### 主要依赖
- Material Components (com.google.android.material)
- AndroidX Core & AppCompat
- AndroidX WebView
- Gson (JSON序列化)

### 项目结构
```
VIPPlayer/
├── app/
│   ├── src/
│   │   └── main/
│   │       ├── java/com/videoparser/vipplayer/
│   │       │   ├── MainActivity.kt           # 主界面
│   │       │   ├── SourcesActivity.kt         # 解析源管理
│   │       │   └── SettingsActivity.kt        # 设置界面
│   │       ├── res/
│   │       │   ├── layout/                    # 布局文件
│   │       │   ├── values/                    # 资源文件
│   │       │   ├── drawable/                  # 图标资源
│   │       │   └── color/                     # 颜色选择器
│   │       └── AndroidManifest.xml
│   └── build.gradle.kts
├── build.gradle.kts
├── settings.gradle.kts
└── gradle.properties
```

## 使用说明

### 基本使用
1. 在输入框中粘贴视频链接
2. 点击"播放"按钮或按回车键开始解析
3. 可以通过下拉菜单或Chip按钮切换不同解析线路

### 管理解析源
1. 点击右上角编辑图标进入解析源管理
2. 点击"添加"按钮添加新的解析源
3. 可以编辑或删除已有解析源

### 主题设置
1. 点击右上角设置图标进入设置界面
2. 选择喜欢的主题颜色
3. 设置播放器比例和播放选项

## 与HTML版本的对比

| 功能 | HTML版本 | Android版本 |
|-----|---------|-----------|
| 多线路支持 | ✅ 13个线路 | ✅ 13个线路+自定义 |
| 界面主题 | ❌ 固定主题 | ✅ 5种主题 |
| 播放器比例 | ❌ 固定尺寸 | ✅ 多种比例可选 |
| 解析源管理 | ❌ 代码中固定 | ✅ 可视化管理 |
| 本地存储 | ❌ 无 | ✅ SharedPreferences |
| 移动端适配 | ❌ 响应式不佳 | ✅ 原生适配 |
| 快捷键 | ✅ 回车/Esc | ✅ 回车/触摸 |
| URL参数 | ✅ 支持 | ✅ 支持 |

## 权限说明

应用需要以下权限:
- **INTERNET**: 网络访问,用于加载视频和解析
- **ACCESS_NETWORK_STATE**: 检查网络状态
- **WRITE_EXTERNAL_STORAGE** (旧版本): 缓存管理

## 构建说明

### 环境要求
- Android Studio Hedgehog (2023.1.1) 或更高版本
- JDK 8 或更高版本
- Android SDK 34

### 构建步骤
1. 克隆或下载项目代码
2. 使用Android Studio打开项目
3. 等待Gradle同步完成
4. 连接Android设备或启动模拟器
5. 点击Run按钮或使用Gradle命令构建

### Gradle命令
```bash
# Debug版本
./gradlew assembleDebug

# Release版本
./gradlew assembleRelease

# 安装到设备
./gradlew installDebug
```

## 注意事项

1. **解析源有效性**: 解析线路可能因服务器原因失效,请及时更新
2. **网络权限**: 确保设备已连接网络
3. **视频版权**: 请遵守相关法律法规,仅供学习交流使用
4. **广告问题**: 部分解析源可能包含广告,请注意识别

## 更新日志

### v1.3 (当前版本)
- ✅ 完整的Material Design界面
- ✅ 支持主题颜色切换
- ✅ 解析源可视化管理
- ✅ 播放器比例设置
- ✅ 本地数据持久化
- ✅ URL参数支持

## 免责声明

本应用仅供学习交流使用,请勿用于商业用途。使用本应用产生的任何法律问题与开发者无关。请遵守相关法律法规,尊重版权。

## 许可证

本项目仅供学习交流使用。
