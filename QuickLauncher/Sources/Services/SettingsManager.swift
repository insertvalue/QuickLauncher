import Foundation

/// 设置管理器 - 处理设置存储和导入/导出
class SettingsManager: ObservableObject {
    static let shared = SettingsManager()
    
    // 用户设置
    @Published var hotkeyModifiers: UInt32 = UInt32(optionKey)
    @Published var hotkeyKeyCode: UInt32 = 49  // Space
    @Published var maxSearchResults: Int = 10
    @Published var autoLaunch: Bool = false
    
    private let settingsFileName = "settings.json"
    private let exportFileName = "quicklauncher_export.json"
    
    private var settingsURL: URL {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let appDir = appSupport.appendingPathComponent("QuickLauncher", isDirectory: true)
        try? FileManager.default.createDirectory(at: appDir, withIntermediateDirectories: true)
        return appDir.appendingPathComponent(settingsFileName)
    }
    
    private var exportURL: URL {
        let desktop = FileManager.default.urls(for: .desktopDirectory, in: .userDomainMask).first!
        return desktop.appendingPathComponent(exportFileName)
    }
    
    private init() {
        load()
    }
    
    /// 加载设置
    func load() {
        guard let data = try? Data(contentsOf: settingsURL),
              let settings = try? JSONDecoder().decode(AppSettings.self, from: data) else {
            return
        }
        
        hotkeyModifiers = settings.hotkeyModifiers
        hotkeyKeyCode = settings.hotkeyKeyCode
        maxSearchResults = settings.maxSearchResults
        autoLaunch = settings.autoLaunch
    }
    
    /// 保存设置
    func save() {
        let settings = AppSettings(
            hotkeyModifiers: hotkeyModifiers,
            hotkeyKeyCode: hotkeyKeyCode,
            maxSearchResults: maxSearchResults,
            autoLaunch: autoLaunch,
            userURLs: URLManager().loadUserURLs().map { item in
                UserURL(id: item.id, name: item.name, url: item.url ?? "", keywords: item.keywords)
            }
        )
        
        if let data = try? JSONEncoder().encode(settings) {
            try? data.write(to: settingsURL)
        }
        
        // 通知热键管理器更新
        NotificationCenter.default.post(name: .hotkeySettingsChanged, object: nil)
    }
    
    /// 导出配置到桌面
    func export() -> URL? {
        let settings = ExportData(
            version: "1.0",
            exportedAt: ISO8601DateFormatter().string(from: Date()),
            settings: AppSettings(
                hotkeyModifiers: hotkeyModifiers,
                hotkeyKeyCode: hotkeyKeyCode,
                maxSearchResults: maxSearchResults,
                autoLaunch: autoLaunch,
                userURLs: URLManager().loadUserURLs().map { item in
                    UserURL(id: item.id, name: item.name, url: item.url ?? "", keywords: item.keywords)
                }
            )
        )
        
        guard let data = try? JSONEncoder().encode(settings) else { return nil }
        
        // 添加格式化
        if let jsonObject = try? JSONSerialization.jsonObject(with: data),
           let prettyData = try? JSONSerialization.data(withJSONObject: jsonObject, options: .prettyPrinted) {
            try? prettyData.write(to: exportURL)
        } else {
            try? data.write(to: exportURL)
        }
        
        return exportURL
    }
    
    /// 从文件导入配置
    func importFrom(url: URL) -> Bool {
        guard let data = try? Data(contentsOf: url),
              let exportData = try? JSONDecoder().decode(ExportData.self, from: data) else {
            return false
        }
        
        let settings = exportData.settings
        hotkeyModifiers = settings.hotkeyModifiers
        hotkeyKeyCode = settings.hotkeyKeyCode
        maxSearchResults = settings.maxSearchResults
        autoLaunch = settings.autoLaunch
        
        // 导入用户网址
        let urlManager = URLManager()
        let searchItems = settings.userURLs.map { userURL in
            SearchItem(
                id: userURL.id,
                name: userURL.name,
                type: .url,
                path: nil,
                icon: nil,
                keywords: userURL.keywords,
                url: userURL.url
            )
        }
        urlManager.saveUserURLs(searchItems)
        
        save()
        return true
    }
}

/// 应用设置模型
struct AppSettings: Codable {
    var hotkeyModifiers: UInt32
    var hotkeyKeyCode: UInt32
    var maxSearchResults: Int
    var autoLaunch: Bool
    var userURLs: [UserURL]
    
    init(hotkeyModifiers: UInt32 = UInt32(optionKey),
         hotkeyKeyCode: UInt32 = 49,
         maxSearchResults: Int = 10,
         autoLaunch: Bool = false,
         userURLs: [UserURL] = []) {
        self.hotkeyModifiers = hotkeyModifiers
        self.hotkeyKeyCode = hotkeyKeyCode
        self.maxSearchResults = maxSearchResults
        self.autoLaunch = autoLaunch
        self.userURLs = userURLs
    }
}

/// 导出数据结构
struct ExportData: Codable {
    let version: String
    let exportedAt: String
    let settings: AppSettings
}

/// 通知名称
extension Notification.Name {
    static let hotkeySettingsChanged = Notification.Name("hotkeySettingsChanged")
}
