import SwiftUI
import SwiftData

/// 上下文记忆视图
/// 展示用户的所有记忆，支持搜索和筛选
struct MemoryView: View {
    @Query private var memories: [ContextMemory]
    @Environment(\.modelContext) private var modelContext
    
    @State private var searchText = ""
    @State private var selectedType: MemoryType? = nil
    @State private var showAddMemory = false
    
    private var memoryManager: ContextMemoryManager {
        ContextMemoryManager(modelContext: modelContext)
    }
    
    private var filteredMemories: [ContextMemory] {
        var result = memories.filter { !$0.isExpired }
        
        if let type = selectedType {
            result = result.filter { $0.memoryType == type }
        }
        
        if !searchText.isEmpty {
            result = result.filter { memory in
                memory.title.localizedCaseInsensitiveContains(searchText) ||
                memory.content.localizedCaseInsensitiveContains(searchText) ||
                memory.keywords.contains { $0.localizedCaseInsensitiveContains(searchText) }
            }
        }
        
        return result.sorted { $0.createdAt > $1.createdAt }
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                searchBar
                typeFilter
                memoriesList
            }
            .navigationTitle("我的记忆")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showAddMemory = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showAddMemory) {
                AddMemoryView(memoryManager: memoryManager)
            }
        }
    }
    
    private var searchBar: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
            TextField("搜索记忆...", text: $searchText)
                .textFieldStyle(.plain)
            if !searchText.isEmpty {
                Button(action: { searchText = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(12)
        .background(Color(.systemGray6))
        .cornerRadius(12)
        .padding(.horizontal)
        .padding(.vertical, 8)
    }
    
    private var typeFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                FilterChip(
                    title: "全部",
                    isSelected: selectedType == nil,
                    action: { selectedType = nil }
                )
                
                ForEach(MemoryType.allCases, id: \.self) { type in
                    FilterChip(
                        title: type.rawValue,
                        icon: type.icon,
                        isSelected: selectedType == type,
                        action: { selectedType = type }
                    )
                }
            }
            .padding(.horizontal)
        }
        .padding(.bottom, 8)
    }
    
    private var memoriesList: some View {
        Group {
            if filteredMemories.isEmpty {
                emptyState
            } else {
                List {
                    ForEach(filteredMemories) { memory in
                        MemoryRow(memory: memory)
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    memoryManager.deleteMemory(memory)
                                } label: {
                                    Label("删除", systemImage: "trash")
                                }
                            }
                    }
                }
                .listStyle(.plain)
            }
        }
    }
    
    private var emptyState: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "brain.head.profile")
                .font(.system(size: AppConstants.IconSize.emptyState))
                .foregroundColor(.secondary.opacity(0.5))
            Text("还没有记忆")
                .font(.title2)
                .foregroundColor(.secondary)
            Text("点击右上角的 + 添加第一个记忆吧")
                .font(.subheadline)
                .foregroundColor(.secondary.opacity(0.8))
            Spacer()
        }
    }
}

// MARK: - 记忆行
struct MemoryRow: View {
    let memory: ContextMemory
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(memory.memoryType.icon)
                    .font(.title2)
                Text(memory.title)
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
                importanceBadge
            }
            
            Text(memory.content)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .lineLimit(2)
            
            if !memory.keywords.isEmpty {
                HStack(spacing: 6) {
                    ForEach(memory.keywords.prefix(3), id: \.self) { keyword in
                        Text(keyword)
                            .font(.caption)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color(.systemGray5))
                            .cornerRadius(8)
                    }
                    if memory.keywords.count > 3 {
                        Text("+\(memory.keywords.count - 3)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            HStack {
                Text(memory.createdAt, style: .relative)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                if let relatedDate = memory.relatedDate {
                    Text("·")
                        .foregroundColor(.secondary)
                    Text(relatedDate, style: .date)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                if memory.expiresAt != nil {
                    Text("·")
                        .foregroundColor(.secondary)
                    Text("临时记忆")
                        .font(.caption)
                        .foregroundColor(.orange)
                }
            }
        }
        .padding(.vertical, 8)
    }
    
    private var importanceBadge: some View {
        HStack(spacing: 2) {
            ForEach(0..<5, id: \.self) { index in
                Image(systemName: index < memory.importance ? "star.fill" : "star")
                    .font(.system(size: AppConstants.IconSize.tiny))
                    .foregroundColor(index < memory.importance ? .yellow : .secondary.opacity(0.3))
            }
        }
    }
}

// MARK: - 筛选标签
struct FilterChip: View {
    let title: String
    let icon: String?
    let isSelected: Bool
    let action: () -> Void
    
    init(title: String, icon: String? = nil, isSelected: Bool, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.isSelected = isSelected
        self.action = action
    }
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                if let icon = icon {
                    Text(icon)
                        .font(.system(size: AppConstants.IconSize.sm))
                }
                Text(title)
                    .font(.subheadline)
                    .fontWeight(isSelected ? .semibold : .regular)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(isSelected ? Color.primaryPink.opacity(0.15) : Color.lightGrayBackground)
            .foregroundColor(isSelected ? .primaryPink : .textPrimary)
            .cornerRadius(20)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - 添加记忆视图
struct AddMemoryView: View {
    @Environment(\.dismiss) private var dismiss
    let memoryManager: ContextMemoryManager
    
    @State private var title = ""
    @State private var content = ""
    @State private var selectedType: MemoryType = .note
    @State private var keywords = ""
    @State private var importance = 3
    @State private var hasRelatedDate = false
    @State private var relatedDate = Date()
    @State private var isTemporary = false
    @State private var expiresDays = 7
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("基本信息")) {
                    TextField("标题", text: $title)
                    
                    Picker("记忆类型", selection: $selectedType) {
                        ForEach(MemoryType.allCases, id: \.self) { type in
                            HStack {
                                Text(type.icon)
                                Text(type.rawValue)
                            }
                            .tag(type)
                        }
                    }
                }
                
                Section(header: Text("内容")) {
                    TextEditor(text: $content)
                        .frame(minHeight: 100)
                }
                
                Section(header: Text("关键词")) {
                    TextField("用逗号分隔多个关键词", text: $keywords)
                }
                
                Section(header: Text("重要程度")) {
                    HStack {
                        Text("重要度")
                        Spacer()
                        HStack(spacing: 4) {
                            ForEach(1...5, id: \.self) { level in
                                Button(action: { importance = level }) {
                                    Image(systemName: level <= importance ? "star.fill" : "star")
                                        .font(.title2)
                                        .foregroundColor(level <= importance ? .yellow : .secondary.opacity(0.3))
                                }
                            }
                        }
                    }
                }
                
                Section(header: Text("关联日期")) {
                    Toggle("关联日期", isOn: $hasRelatedDate)
                    if hasRelatedDate {
                        DatePicker("选择日期", selection: $relatedDate, displayedComponents: .date)
                    }
                }
                
                Section(header: Text("临时记忆")) {
                    Toggle("设为临时记忆", isOn: $isTemporary)
                    if isTemporary {
                        Stepper("\(expiresDays) 天后过期", value: $expiresDays, in: 1...30)
                    }
                }
            }
            .navigationTitle("添加记忆")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("保存") {
                        saveMemory()
                        dismiss()
                    }
                    .disabled(title.isEmpty || content.isEmpty)
                }
            }
        }
    }
    
    private func saveMemory() {
        let keywordList = keywords
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        
        let expiresAfter = isTemporary ? TimeInterval(expiresDays * 24 * 60 * 60) : nil
        
        memoryManager.addMemory(
            type: selectedType,
            title: title,
            content: content,
            keywords: keywordList,
            importance: importance,
            relatedDate: hasRelatedDate ? relatedDate : nil,
            expiresAfter: expiresAfter
        )
    }
}

#Preview {
    MemoryView()
        .modelContainer(for: [ContextMemory.self], inMemory: true)
}
