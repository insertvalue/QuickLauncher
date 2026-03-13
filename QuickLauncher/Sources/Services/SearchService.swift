import Foundation
import AppKit

/// 搜索服务 - 支持按名称、关键词匹配
class SearchService {
    static let shared = SearchService()
    
    private var allItems: [SearchItem] = []
    private var appScanner = AppScanner()
    private var urlManager = URLManager()
    
    private init() {
        loadItems()
    }
    
    /// 加载所有搜索项（应用 + 网址）
    func loadItems() {
        allItems = []
        
        // 扫描应用
        let apps = appScanner.scanApplications()
        allItems.append(contentsOf: apps)
        
        // 加载预设网址
        let urls = urlManager.getPresetURLs()
        allItems.append(contentsOf: urls)
    }
    
    /// 搜索 - 支持名称和关键词匹配
    func search(query: String) -> [SearchItem] {
        guard !query.isEmpty else { return Array(allItems.prefix(10)) }
        
        let lowercasedQuery = query.lowercased()
        
        return allItems.filter { item in
            // 匹配名称
            if item.name.lowercased().contains(lowercasedQuery) {
                return true
            }
            // 匹配关键词
            if item.keywords.contains(where: { $0.lowercased().contains(lowercasedQuery) }) {
                return true
            }
            return false
        }
        .sorted { item1, item2 in
            // 优先完全匹配
            let name1StartsWithQuery = item1.name.lowercased().hasPrefix(lowercasedQuery)
            let name2StartsWithQuery = item2.name.lowercased().hasPrefix(lowercasedQuery)
            
            if name1StartsWithQuery && !name2StartsWithQuery {
                return true
            } else if !name1StartsWithQuery && name2StartsWithQuery {
                return false
            }
            
            // 然后按使用频率排序（这里简化为按名称）
            return item1.name < item2.name
        }
        .prefix(10)
        .map { $0 }
    }
    
    /// 执行搜索项（打开应用或网址）
    func execute(item: SearchItem) {
        switch item.type {
        case .application:
            NSWorkspace.shared.open(item.path ?? URL(fileURLWithPath: "/Applications"))
        case .url:
            if let urlString = item.url, let url = URL(string: urlString) {
                NSWorkspace.shared.open(url)
            }
        }
    }
}
