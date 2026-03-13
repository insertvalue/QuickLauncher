import SwiftUI
import AppKit

/// 浮动搜索面板窗口
class SearchPanelWindow: NSWindow {
    private var hostingView: NSHostingView<SearchPanelView>?
    private var searchViewModel: SearchViewModel?
    
    init() {
        // 计算屏幕中心位置
        let screenFrame = NSScreen.main?.visibleFrame ?? NSRect(x: 0, y: 0, width: 800, height: 600)
        let windowWidth: CGFloat = 600
        let windowHeight: CGFloat = 400 // 增加高度以显示搜索结果
        let windowX = screenFrame.midX - windowWidth / 2
        let windowY = screenFrame.midY + 200 // 稍微偏上
        
        let contentRect = NSRect(x: windowX, y: windowY, width: windowWidth, height: windowHeight)
        
        super.init(
            contentRect: contentRect,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        
        // 窗口配置
        self.isFloatingPanel = true
        self.level = .floating
        self.backgroundColor = .clear
        self.isOpaque = false
        self.hasShadow = true
        self.isMovableByWindowBackground = false
        self.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        
        // 创建 ViewModel
        searchViewModel = SearchViewModel()
        
        // 使用 SwiftUI 视图
        let searchView = SearchPanelView(
            viewModel: searchViewModel!,
            onClose: { [weak self] in
                self?.close()
            }
        )
        hostingView = NSHostingView(rootView: searchView)
        hostingView?.frame = self.frame
        self.contentView = hostingView
    }
    
    override func keyDown(with event: NSEvent) {
        // 处理键盘事件
        switch event.keyCode {
        case 53: // Escape
            close()
        case 125: // Down arrow
            searchViewModel?.selectNext()
        case 126: // Up arrow
            searchViewModel?.selectPrevious()
        case 36: // Return/Enter
            searchViewModel?.executeSelected()
            close()
        default:
            super.keyDown(with: event)
        }
    }
    
    func toggle() {
        if self.isVisible {
            close()
        } else {
            // 重新加载数据
            searchViewModel?.reload()
            searchViewModel?.searchText = ""
            
            // 重置窗口高度
            let screenFrame = NSScreen.main?.visibleFrame ?? NSRect(x: 0, y: 0, width: 800, height: 600)
            let windowWidth: CGFloat = 600
            let windowHeight: CGFloat = 400
            let windowX = screenFrame.midX - windowWidth / 2
            let windowY = screenFrame.midY + 200
            
            self.setFrame(NSRect(x: windowX, y: windowY, width: windowWidth, height: windowHeight), display: true)
            
            center()
            makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
        }
    }
}

/// 搜索视图模型
class SearchViewModel: ObservableObject {
    @Published var searchText: String = ""
    @Published var results: [SearchItem] = []
    @Published var selectedIndex: Int = 0
    
    private let searchService = SearchService.shared
    
    init() {
        // 初始加载一些应用
        reload()
    }
    
    func reload() {
        searchService.loadItems()
        performSearch()
    }
    
    func performSearch() {
        results = searchService.search(query: searchText)
        selectedIndex = 0
    }
    
    func selectNext() {
        if selectedIndex < results.count - 1 {
            selectedIndex += 1
        }
    }
    
    func selectPrevious() {
        if selectedIndex > 0 {
            selectedIndex -= 1
        }
    }
    
    func executeSelected() {
        guard selectedIndex < results.count else { return }
        let item = results[selectedIndex]
        searchService.execute(item: item)
    }
}

/// 搜索面板 SwiftUI 视图
struct SearchPanelView: View {
    @ObservedObject var viewModel: SearchViewModel
    let onClose: () -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            // 搜索框
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                
                TextField("搜索应用或网址...", text: $viewModel.searchText)
                    .textFieldStyle(.plain)
                    .font(.system(size: 18))
                    .onChange(of: viewModel.searchText) { _ in
                        viewModel.performSearch()
                    }
                
                if !viewModel.searchText.isEmpty {
                    Button(action: { 
                        viewModel.searchText = ""
                        viewModel.performSearch()
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.secondary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            
            // 搜索结果列表
            if viewModel.results.count > 0 {
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 2) {
                            ForEach(Array(viewModel.results.enumerated()), id: \.element.id) { index, item in
                                SearchResultRow(item: item, isSelected: index == viewModel.selectedIndex)
                                    .id(index)
                                    .onTapGesture {
                                        viewModel.selectedIndex = index
                                        viewModel.executeSelected()
                                        onClose()
                                    }
                            }
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                    }
                    .onChange(of: viewModel.selectedIndex) { newIndex in
                        withAnimation {
                            proxy.scrollTo(newIndex, anchor: .center)
                        }
                    }
                }
            } else if !viewModel.searchText.isEmpty {
                Text("没有找到匹配的结果")
                    .foregroundColor(.secondary)
                    .padding()
            }
        }
        .frame(width: 600, height: 400)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(nsColor: .windowBackgroundColor))
                .shadow(color: .black.opacity(0.3), radius: 20, x: 0, y: 10)
        )
    }
}

/// 搜索结果行
struct SearchResultRow: View {
    let item: SearchItem
    let isSelected: Bool
    
    var body: some View {
        HStack(spacing: 12) {
            // 图标
            if let icon = item.icon {
                Image(nsImage: icon)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 32, height: 32)
            } else if item.type == .url {
                Image(systemName: "globe")
                    .font(.system(size: 24))
                    .foregroundColor(.blue)
                    .frame(width: 32, height: 32)
            }
            
            // 名称
            VStack(alignment: .leading, spacing: 2) {
                Text(item.name)
                    .font(.system(size: 14, weight: isSelected ? .semibold : .regular))
                    .foregroundColor(.primary)
                
                // 类型标签
                Text(item.type == .application ? "应用" : "网址")
                    .font(.system(size: 10))
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // 快捷键提示
            if isSelected {
                Text("⏎ 打开")
                    .font(.system(size: 10))
                    .foregroundColor(.secondary)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(isSelected ? Color.accentColor.opacity(0.2) : Color.clear)
        )
    }
}
