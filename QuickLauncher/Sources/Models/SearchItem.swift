import Foundation
import AppKit

/// 搜索项类型
enum SearchItemType: String, Codable {
    case application
    case url
}

/// 搜索项模型
struct SearchItem: Identifiable, Hashable {
    let id: String
    let name: String
    let type: SearchItemType
    let path: URL?      // 应用路径
    let icon: NSImage?  // 应用图标
    let keywords: [String]
    let url: String?    // 网址 URL
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: SearchItem, rhs: SearchItem) -> Bool {
        lhs.id == rhs.id
    }
}
