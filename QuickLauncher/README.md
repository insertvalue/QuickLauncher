# QuickLauncher

macOS 效率工具，类似 Alfred，可快速启动网址和本地应用。

## 功能特性

- 🔍 **快速搜索** - 输入关键词即时搜索应用和网址
- ⌨️ **全局快捷键** - 按 `Option + Space` 唤起搜索面板
- 🌐 **网址管理** - 添加、管理常用网址
- 📱 **应用扫描** - 自动扫描 `/Applications` 和 `~/Applications`
- ⚙️ **自定义设置** - 配置快捷键、搜索延迟、最大结果数
- 📦 **导入/导出** - 支持配置备份和恢复

## 安装

### 方式一：从源码编译

```bash
# 克隆项目
git clone https://github.com/insertvalue/QuickLauncher.git
cd QuickLauncher

# 生成 Xcode 项目
xcodegen generate

# 编译
xcodebuild -project QuickLauncher.xcodeproj -scheme QuickLauncher -configuration Release

# 编译产物位于:
# ~/Library/Developer/Xcode/DerivedData/QuickLauncher-*/Build/Products/Release/QuickLauncher.app
```

### 方式二：直接运行

```bash
# Debug 模式运行
xcodebuild -project QuickLauncher.xcodeproj -scheme QuickLauncher -configuration Debug build
open ~/Library/Developer/Xcode/DerivedData/QuickLauncher-*/Build/Products/Debug/QuickLauncher.app
```

## 使用方法

1. **唤起搜索面板**: 按 `Option + Space`
2. **搜索**: 输入关键词搜索应用或网址
3. **打开**: 按 `Enter` 或双击打开选中项
4. **关闭**: 按 `Escape` 关闭面板
5. **设置**: 菜单 `QuickLauncher > 设置...` 或 `⌘,`

## 快捷键

| 快捷键 | 功能 |
|--------|------|
| `Option + Space` | 唤起/隐藏搜索面板 |
| `↑` / `↓` | 选择结果 |
| `Enter` | 打开选中项 |
| `Escape` | 关闭面板 |
| `⌘,` | 打开设置 |

## 项目结构

```
QuickLauncher/
├── Sources/
│   ├── QuickLauncherApp.swift    # App 入口
│   ├── SearchPanelWindow.swift   # 搜索面板窗口
│   ├── HotkeyManager.swift       # 全局快捷键管理
│   ├── Models/
│   │   └── SearchItem.swift      # 搜索项模型
│   ├── Services/
│   │   ├── AppScanner.swift      # 应用扫描
│   │   ├── SearchService.swift   # 搜索服务
│   │   ├── SettingsManager.swift # 设置管理
│   │   └── URLManager.swift      # 网址管理
│   └── Views/
│       └── SettingsView.swift    # 设置界面
├── Resources/
│   └── Info.plist
├── project.yml
└── Assets.xcassets/
```

## 技术栈

- Swift 5.9+
- SwiftUI + AppKit
- Xcode 15+

## License

MIT
