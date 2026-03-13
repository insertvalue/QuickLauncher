import Foundation
import AppKit

/// 应用扫描器 - 扫描 /Applications 和 ~/Applications
class AppScanner {
    
    /// 扫描所有已安装的应用
    func scanApplications() -> [SearchItem] {
        var apps: [SearchItem] = []
        
        // 扫描系统应用目录
        let systemAppsPath = "/Applications"
        apps.append(contentsOf: scanDirectory(systemAppsPath))
        
        // 扫描用户应用目录
        let userAppsPath = NSHomeDirectory() + "/Applications"
        apps.append(contentsOf: scanDirectory(userAppsPath))
        
        return apps
    }
    
    /// 扫描指定目录下的应用
    private func scanDirectory(_ path: String) -> [SearchItem] {
        var apps: [SearchItem] = []
        
        let fileManager = FileManager.default
        guard let contents = try? fileManager.contentsOfDirectory(atPath: path) else {
            return apps
        }
        
        for item in contents {
            // 只处理 .app 后缀的应用包
            guard item.hasSuffix(".app") else { continue }
            
            let appPath = (path as NSString).appendingPathComponent(item)
            let appName = (item as NSString).deletingPathExtension
            
            // 跳过系统不需要显示的应用
            if shouldSkipApp(named: appName) { continue }
            
            // 获取应用图标
            let icon = getAppIcon(path: appPath)
            
            let searchItem = SearchItem(
                id: UUID().uuidString,
                name: appName,
                type: .application,
                path: URL(fileURLWithPath: appPath),
                icon: icon,
                keywords: extractKeywords(from: appName),
                url: nil
            )
            
            apps.append(searchItem)
        }
        
        return apps
    }
    
    /// 判断是否应该跳过该应用
    private func shouldSkipApp(named name: String) -> Bool {
        let skipList = [
            "Installer",
            "App Store",
            "System Preferences",
            "System Settings",
            "Launchpad",
            "Finder",
            "Safari",
            "FaceTime",
            "Photos",
            "Music",
            "Podcasts",
            "TV",
            "News",
            "Stocks",
            "Home",
            "Weather",
            "Notes",
            "Reminders",
            "Calendar",
            "Messages",
            "Mail",
            "Maps",
            "Books",
            "Preview",
            "TextEdit",
            "Calculator",
            "Dictionary",
            "Font Book",
            "Keychain Access",
            "Activity Monitor",
            "Disk Utility",
            "Terminal",
            "Console",
            "Grapher",
            "Migration Assistant",
            "Bluetooth",
            "AirPort Utility",
            "Audio MIDI Setup",
            "Boot Camp Assistant",
            "ColorSync Utility",
            "Digital Color Meter",
            "Grab",
            "Grapher",
            "Keychain Access",
            "Network Utility",
            "Password Assistant",
            "Screen Sharing",
            "VoiceOver Utility"
        ]
        
        return skipList.contains(name)
    }
    
    /// 获取应用图标
    private func getAppIcon(path: String) -> NSImage? {
        let workspace = NSWorkspace.shared
        let url = URL(fileURLWithPath: path)
        return workspace.icon(forFile: url.path)
    }
    
    /// 从应用名称提取关键词
    private func extractKeywords(from name: String) -> [String] {
        var keywords: [String] = []
        
        // 拆分驼峰命名
        let pattern = "([a-z])([A-Z])"
        if let regex = try? NSRegularExpression(pattern: pattern, options: []) {
            let range = NSRange(name.startIndex..., in: name)
            let splitName = regex.stringByReplacingMatches(
                in: name,
                options: [],
                range: range,
                withTemplate: "$1 $2"
            )
            keywords = splitName.components(separatedBy: " ").map { $0.lowercased() }
        }
        
        // 添加常见关键词
        let commonKeywords = [
            "app", "application", "tool", "utility", "software"
        ]
        keywords.append(contentsOf: commonKeywords)
        
        return Array(Set(keywords))
    }
}
