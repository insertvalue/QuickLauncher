import SwiftUI
import AppKit

@main
struct QuickLauncherApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    private var searchPanelWindow: SearchPanelWindow?
    private var hotkeyManager: HotkeyManager?
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        // 创建浮动搜索面板
        searchPanelWindow = SearchPanelWindow()
        
        // 注册全局快捷键 (Option + Space)
        hotkeyManager = HotkeyManager { [weak self] in
            self?.toggleSearchPanel()
        }
        hotkeyManager?.register()
        
        // 隐藏 Dock 图标（已通过 Info.plist LSUIElement = true）
    }
    
    func applicationWillTerminate(_ notification: Notification) {
        hotkeyManager?.unregister()
    }
    
    private func toggleSearchPanel() {
        searchPanelWindow?.toggle()
    }
}
