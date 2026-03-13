import Foundation

/// 网址管理器 - 预设常用网址
class URLManager {
    
    /// 获取预设常用网址
    func getPresetURLs() -> [SearchItem] {
        let presets: [(name: String, url: String, keywords: [String])] = [
            // 搜索引擎
            ("百度", "https://www.baidu.com", ["baidu", "搜索", "搜索引擎"]),
            ("Google", "https://www.google.com", ["google", "搜索", "搜索引擎"]),
            ("Bing", "https://www.bing.com", ["bing", "搜索", "搜索引擎"]),
            
            // 社交
            ("微博", "https://weibo.com", ["微博", "社交", "weibo"]),
            ("Twitter", "https://twitter.com", ["twitter", "x", "社交", "tweet"]),
            ("Facebook", "https://facebook.com", ["facebook", "fb", "社交"]),
            ("Instagram", "https://instagram.com", ["instagram", "ins", "社交", "照片"]),
            ("知乎", "https://www.zhihu.com", ["知乎", "问答", "zhihu"]),
            
            // 视频
            ("YouTube", "https://www.youtube.com", ["youtube", "视频", "yt"]),
            ("Bilibili", "https://www.bilibili.com", ["bilibili", "b站", "视频", "弹幕"]),
            ("抖音", "https://www.douyin.com", ["抖音", "视频", "douyin"]),
            ("爱奇艺", "https://www.iqiyi.com", ["爱奇艺", "视频", "iqiyi"]),
            ("腾讯视频", "https://v.qq.com", ["腾讯视频", "视频", "qq"]),
            
            // 购物
            ("淘宝", "https://www.taobao.com", ["淘宝", "购物", "taobao"]),
            ("京东", "https://www.jd.com", ["京东", "购物", "jd"]),
            ("天猫", "https://www.tmall.com", ["天猫", "购物", "tmall"]),
            ("拼多多", "https://www.pinduoduo.com", ["拼多多", "购物", "pdd"]),
            ("Amazon", "https://www.amazon.com", ["amazon", "购物", "亚马逊"]),
            
            // 开发者
            ("GitHub", "https://github.com", ["github", "代码", "git"]),
            ("GitLab", "https://gitlab.com", ["gitlab", "代码", "git"]),
            ("Stack Overflow", "https://stackoverflow.com", ["stackoverflow", "so", "编程", "问答"]),
            ("掘金", "https://juejin.cn", ["掘金", "编程", "juejin"]),
            ("CSDN", "https://blog.csdn.net", ["csdn", "编程", "博客"]),
            
            // 工具
            ("Notion", "https://www.notion.so", ["notion", "笔记", "文档"]),
            ("Figma", "https://www.figma.com", ["figma", "设计", "ui"]),
            ("Raycast", "https://www.raycast.com", ["raycast", "效率", "启动器"]),
            
            // 资讯
            ("Reddit", "https://www.reddit.com", ["reddit", "社区", "新闻"]),
            ("Medium", "https://medium.com", ["medium", "博客", "文章"]),
            ("36氪", "https://36kr.com", ["36kr", "科技", "新闻"]),
            
            // 邮箱
            ("Gmail", "https://mail.google.com", ["gmail", "邮箱", "google"]),
            ("Outlook", "https://outlook.com", ["outlook", "邮箱", "microsoft"]),
            
            // 音乐
            ("Spotify", "https://open.spotify.com", ["spotify", "音乐", "播放"]),
            ("网易云音乐", "https://music.163.com", ["网易云", "音乐", "netease"]),
            ("QQ音乐", "https://y.qq.com", ["qq音乐", "音乐", "tencent"]),
        ]
        
        return presets.map { preset in
            SearchItem(
                id: UUID().uuidString,
                name: preset.name,
                type: .url,
                path: nil,
                icon: nil,
                keywords: preset.keywords,
                url: preset.url
            )
        }
    }
    
    /// 用户自定义网址存储路径
    private var userURLsFilePath: URL {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let appDir = appSupport.appendingPathComponent("QuickLauncher", isDirectory: true)
        
        // 创建目录（如果不存在）
        try? FileManager.default.createDirectory(at: appDir, withIntermediateDirectories: true)
        
        return appDir.appendingPathComponent("user_urls.json")
    }
    
    /// 加载用户自定义网址
    func loadUserURLs() -> [SearchItem] {
        guard let data = try? Data(contentsOf: userURLsFilePath),
              let urls = try? JSONDecoder().decode([UserURL].self, from: data) else {
            return []
        }
        
        return urls.map { url in
            SearchItem(
                id: url.id,
                name: url.name,
                type: .url,
                path: nil,
                icon: nil,
                keywords: url.keywords,
                url: url.url
            )
        }
    }
    
    /// 保存用户自定义网址
    func saveUserURLs(_ urls: [SearchItem]) {
        let userURLs = urls.map { item in
            UserURL(id: item.id, name: item.name, url: item.url ?? "", keywords: item.keywords)
        }
        
        if let data = try? JSONEncoder().encode(userURLs) {
            try? data.write(to: userURLsFilePath)
        }
    }
}

/// 用户自定义网址模型
struct UserURL: Codable {
    let id: String
    let name: String
    let url: String
    let keywords: [String]
}
