import SwiftUI
import AppKit

/// 设置视图
struct SettingsView: View {
    @ObservedObject var settingsManager = SettingsManager.shared
    @State private var showingImporter = false
    @State private var showingExporter = false
    @State private var importResult: String?
    @State private var exportResult: String?
    
    var body: some View {
        VStack(spacing: 0) {
            // 标题栏
            HStack {
                Text("QuickLauncher 设置")
                    .font(.headline)
                Spacer()
            }
            .padding()
            .background(Color(nsColor: .windowBackgroundColor))
            
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // 快捷键设置
                    settingsSection(title: "快捷键") {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("激活快捷键")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            
                            HStack {
                                Text("当前: Option + Space")
                                    .font(.system(size: 14, weight: .medium))
                                
                                Spacer()
                                
                                Button("修改") {
                                    // TODO: 实现快捷键录制
                                }
                                .buttonStyle(.bordered)
                            }
                            
                            Text("提示: 点击修改按钮，然后按下您想使用的新快捷键组合")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    // 搜索设置
                    settingsSection(title: "搜索") {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text("最大显示结果数")
                                Spacer()
                                Picker("", selection: $settingsManager.maxSearchResults) {
                                    Text("5").tag(5)
                                    Text("10").tag(10)
                                    Text("15").tag(15)
                                    Text("20").tag(20)
                                }
                                .pickerStyle(.segmented)
                                .frame(width: 150)
                            }
                        }
                    }
                    
                    // 启动设置
                    settingsSection(title: "启动") {
                        Toggle("开机自动启动", isOn: $settingsManager.autoLaunch)
                            .onChange(of: settingsManager.autoLaunch) { _ in
                                settingsManager.save()
                                updateAutoLaunch()
                            }
                    }
                    
                    // 导入/导出
                    settingsSection(title: "数据管理") {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Button("导出配置") {
                                    exportConfig()
                                }
                                .buttonStyle(.bordered)
                                
                                Button("导入配置") {
                                    importConfig()
                                }
                                .buttonStyle(.bordered)
                            }
                            
                            if let result = importResult {
                                Text(result)
                                    .font(.caption)
                                    .foregroundColor(result.contains("成功") ? .green : .red)
                            }
                            
                            if let result = exportResult {
                                Text(result)
                                    .font(.caption)
                                    .foregroundColor(result.contains("成功") ? .green : .red)
                            }
                        }
                    }
                    
                    // 关于
                    settingsSection(title: "关于") {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("QuickLauncher v1.0")
                                .font(.headline)
                            Text("macOS 效率工具，类似 Alfred")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                .padding()
            }
            
            // 底部按钮
            HStack {
                Spacer()
                Button("保存") {
                    settingsManager.save()
                }
                .buttonStyle(.borderedProminent)
            }
            .padding()
        }
        .frame(width: 500, height: 600)
        .fileImporter(
            isPresented: $showingImporter,
            allowedContentTypes: [.json],
            allowsMultipleSelection: false
        ) { result in
            handleImport(result)
        }
    }
    
    /// 设置区块
    @ViewBuilder
    func settingsSection<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
            
            content()
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(nsColor: .controlBackgroundColor))
        )
    }
    
    /// 导出配置
    private func exportConfig() {
        if let url = SettingsManager.shared.export() {
            exportResult = "已导出到桌面: \(url.lastPathComponent)"
            
            // 打开 Finder 并选中文件
            NSWorkspace.shared.selectFile(url.path, inFileViewerRootedAtPath: "")
        } else {
            exportResult = "导出失败"
        }
        
        // 清除提示
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            exportResult = nil
        }
    }
    
    /// 导入配置
    private func importConfig() {
        showingImporter = true
    }
    
    /// 处理导入结果
    private func handleImport(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            guard let url = urls.first else { return }
            
            // 需要获取访问权限
            guard url.startAccessingSecurityScopedResource() else {
                importResult = "无法访问文件"
                return
            }
            defer { url.stopAccessingSecurityScopedResource() }
            
            if SettingsManager.shared.importFrom(url: url) {
                importResult = "导入成功"
                
                // 重新加载搜索服务
                SearchService.shared.loadItems()
            } else {
                importResult = "导入失败: 配置文件格式错误"
            }
            
        case .failure(let error):
            importResult = "导入失败: \(error.localizedDescription)"
        }
        
        // 清除提示
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            importResult = nil
        }
    }
    
    /// 更新开机自动启动
    private func updateAutoLaunch() {
        // 使用 SMAppService 管理登录项 (macOS 13+)
        if #available(macOS 13.0, *) {
            do {
                if settingsManager.autoLaunch {
                    try SMAppService.mainApp.register()
                } else {
                    try SMAppService.mainApp.unregister()
                }
            } catch {
                print("Failed to update auto launch: \(error)")
            }
        }
    }
}

/// 预览
struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        SettingsView()
    }
}
