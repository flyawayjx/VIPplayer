# VIP视频解析 Android应用 - 项目概览

## 项目简介

这是一个基于Web版VIP视频解析工具重构的Android原生应用,提供完整的功能、美观的Material Design界面和良好的用户体验。

## 核心功能

### 1. 视频解析功能
- **多线路支持**: 内置13个稳定解析线路,支持自定义添加更多
- **智能切换**: 通过下拉菜单或Chip按钮快速切换解析线路
- **自动播放**: 支持设置自动播放,输入链接后立即开始播放

### 2. 播放器功能
- **WebView集成**: 使用Android WebView嵌入解析后的播放器
- **全屏支持**: 支持全屏模式播放
- **播放器比例**: 可自定义播放器显示比例(16:9、4:3、自适应)

### 3. 界面自定义
- **5种主题色**: 绿色、蓝色、橙色、紫色、红色
- **实时切换**: 主题颜色即时生效
- **Material Design**: 遵循Google Material Design设计规范

### 4. 数据管理
- **解析源管理**: 可视化的解析源添加、编辑、删除界面
- **本地存储**: 使用SharedPreferences持久化所有设置和数据
- **默认线路**: 内置经过测试的稳定解析源

### 5. 便捷功能
- **快捷键支持**: 回车键播放,输入框清除按钮
- **URL参数**: 支持通过URL参数或Deep Link直接播放
- **缓存管理**: 一键清除WebView缓存

## 技术实现

### 开发技术栈
- **编程语言**: Kotlin 1.9.20
- **UI框架**: Material Design Components
- **构建工具**: Gradle 8.2.0
- **最低版本**: Android 7.0 (API 24)
- **目标版本**: Android 14 (API 34)

### 核心类说明

#### MainActivity (主界面)
- **功能**: 主界面逻辑,视频解析播放
- **核心方法**:
  - `setupWebView()`: 配置WebView设置
  - `setupUI()`: 初始化UI组件
  - `playVideo()`: 执行视频解析和播放
  - `loadSources()`: 加载解析源配置
  - `applyTheme()`: 应用主题颜色

#### SourcesActivity (解析源管理)
- **功能**: 解析源的增删改查管理
- **核心方法**:
  - `showAddSourceDialog()`: 显示添加解析源对话框
  - `showEditSourceDialog()`: 显示编辑解析源对话框
  - `deleteSource()`: 删除指定解析源
  - `saveSources()`: 保存解析源配置

#### SettingsActivity (设置界面)
- **功能**: 应用设置管理
- **核心方法**:
  - `setupThemeSpinner()`: 主题选择器配置
  - `setupRatioSpinner()`: 播放器比例选择器配置
  - `clearCache()`: 清除WebView缓存
  - `resetSettings()`: 重置所有设置

### 数据模型

#### VideoSource (解析源数据类)
```kotlin
data class VideoSource(
    val name: String,  // 线路名称
    val url: String    // 解析地址
)
```

## 项目结构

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
│   │       │   ├── layout/
│   │       │   │   ├── activity_main.xml     # 主界面布局
│   │       │   │   ├── activity_sources.xml  # 解析源管理布局
│   │       │   │   ├── activity_settings.xml # 设置界面布局
│   │       │   │   ├── dialog_add_source.xml  # 添加解析源对话框
│   │       │   │   └── item_source.xml       # 解析源列表项布局
│   │       │   ├── values/
│   │       │   │   ├── strings.xml            # 字符串资源
│   │       │   │   ├── colors.xml             # 颜色资源
│   │       │   │   ├── colors_full.xml        # 完整颜色资源
│   │       │   │   └── themes.xml             # 主题资源
│   │       │   ├── drawable/
│   │       │   │   ├── ic_settings.xml        # 设置图标
│   │       │   │   ├── ic_edit.xml            # 编辑图标
│   │       │   │   ├── ic_clear.xml           # 清除图标
│   │       │   │   ├── ic_play.xml            # 播放图标
│   │       │   │   ├── ic_back.xml            # 返回图标
│   │       │   │   ├── ic_delete.xml          # 删除图标
│   │       │   │   ├── ic_chevron_right.xml   # 右箭头图标
│   │       │   │   └── spinner_background.xml  # 下拉菜单背景
│   │       │   └── color/
│   │       │       ├── chip_background_selector.xml  # Chip背景选择器
│   │       │       ├── chip_stroke_selector.xml      # Chip边框选择器
│   │       │       └── chip_text_selector.xml       # Chip文本选择器
│   │       └── AndroidManifest.xml
│   └── build.gradle.kts
├── build.gradle.kts
├── settings.gradle.kts
├── gradle.properties
├── proguard-rules.pro
├── README.md
├── 使用说明.md
└── PROJECT_OVERVIEW.md
```

## 核心特性对比

| 特性 | HTML版本 | Android版本 |
|------|---------|-------------|
| 多线路支持 | 13个固定 | 13个+可自定义 |
| 主题颜色 | 1种(绿色) | 5种可选 |
| 播放器尺寸 | 固定1500x720 | 可自定义比例 |
| 解析源管理 | 代码中修改 | 可视化管理 |
| 数据持久化 | 无 | SharedPreferences |
| 移动端适配 | 一般 | 原生完美适配 |
| 界面美观度 | 基础 | Material Design |
| 用户体验 | 一般 | 流畅自然 |

## 安全与隐私

### 权限说明
- **INTERNET**: 必需,用于加载视频和解析
- **ACCESS_NETWORK_STATE**: 必需,检查网络状态
- **WRITE_EXTERNAL_STORAGE** (仅旧版本): 缓存管理

### 隐私保护
- ✅ 所有数据存储在本地设备
- ✅ 不上传任何用户数据到服务器
- ✅ 不收集用户观看记录
- ✅ 不包含第三方追踪SDK

## 未来规划

### 短期计划
- [ ] 添加播放历史记录
- [ ] 支持收藏功能
- [ ] 添加播放速度控制
- [ ] 支持字幕功能

### 长期计划
- [ ] 开源发布到GitHub
- [ ] 支持多语言国际化
- [ ] 添加暗黑模式
- [ ] 集成ExoPlayer播放器

## 开发建议

### 编译运行
1. 使用Android Studio Hedgehog或更高版本
2. 确保安装了Android SDK 34
3. 同步Gradle依赖
4. 连接Android设备或启动模拟器
5. 点击Run按钮

### 调试技巧
- 使用Chrome DevTools远程调试WebView
- 查看Logcat日志输出
- 使用Profiler检查性能
- 测试不同设备和Android版本

### 代码规范
- 遵循Kotlin代码规范
- 使用Material Design组件
- 保持代码简洁可读
- 添加必要的注释

## 免责声明

本应用仅供学习交流使用,请勿用于商业用途。使用本应用产生的任何法律问题与开发者无关。请遵守相关法律法规,尊重版权。

## 许可证

本项目代码仅供学习参考,开源协议待定。
