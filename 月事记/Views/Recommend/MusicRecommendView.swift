import SwiftUI
import SwiftData
import UIKit

/// 音乐疗愈推荐页面
struct MusicRecommendView: View {
    @Query private var userProfiles: [UserProfile]
    @Environment(\.modelContext) private var modelContext
    
    @State private var selectedScene: MusicScene = .moodBoost
    
    private var memoryManager: ContextMemoryManager {
        ContextMemoryManager(modelContext: modelContext)
    }
    
    private var userProfile: UserProfile? {
        userProfiles.first
    }
    
    // 判断是否是经期
    private var isPeriod: Bool {
        guard let profile = userProfile, let lastPeriod = profile.lastPeriodDate else {
            return false
        }
        let phase = CycleCalculator.currentPhase(
            for: Date(),
            lastPeriodDate: lastPeriod,
            cycleLength: profile.cycleLength,
            periodLength: profile.periodLength
        )
        return phase == .menstrual
    }
    
    // 推荐的场景
    private var recommendedScene: MusicScene {
        MusicRecommendData.recommendedScene(isPeriod: isPeriod)
    }
    
    // 当前选中场景的歌单
    private var currentPlaylists: [MusicPlaylist] {
        MusicRecommendData.playlists(for: selectedScene)
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: AppConstants.Spacing.lg) {
                // 顶部当前推荐
                recommendationHeader
                
                // 场景分类标签栏
                sceneTabBar
                
                // 歌单列表
                playlistList
                
                // 底部温馨提示
                bottomTip
            }
            .padding(AppConstants.Spacing.md)
        }
        .background(musicBackground)
        .navigationTitle("音乐疗愈")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            selectedScene = recommendedScene
        }
    }
    
    // MARK: - 背景渐变
    private var musicBackground: some View {
        LinearGradient(
            colors: [
                .healingDark,
                .healingMid,
                .healingBlue
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
    
    // MARK: - 推荐头部
    private var recommendationHeader: some View {
        VStack(spacing: AppConstants.Spacing.md) {
            // 推荐文案
            Text(MusicRecommendData.recommendText(for: recommendedScene))
                .font(.system(size: AppConstants.FontSize.body))
                .foregroundColor(.white.opacity(0.8))
            
            // 推荐卡片
            if let firstPlaylist = MusicRecommendData.playlists(for: recommendedScene).first {
                Button(action: {
                    selectedScene = recommendedScene
                }) {
                    HStack(spacing: AppConstants.Spacing.md) {
                        // 表情图标
                        Text(firstPlaylist.iconEmoji)
                            .font(.system(size: AppConstants.FontSize.jumbo))
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("为你推荐")
                                .font(.system(size: AppConstants.FontSize.caption))
                                .foregroundColor(.white.opacity(0.6))
                            
                            Text(firstPlaylist.name)
                                .font(.system(size: AppConstants.FontSize.title3, weight: .bold))
                                .foregroundColor(.white)
                            
                            Text(firstPlaylist.description)
                                .font(.system(size: AppConstants.FontSize.caption))
                                .foregroundColor(.white.opacity(0.7))
                                .lineLimit(1)
                        }
                        
                        Spacer()
                        
                        Image(systemName: "play.circle.fill")
                            .font(.system(size: AppConstants.FontSize.display))
                            .foregroundColor(.white.opacity(0.9))
                    }
                    .padding(AppConstants.Spacing.md)
                    .background(
                        LinearGradient(
                            colors: [
                                recommendedScene.color.opacity(0.8),
                                recommendedScene.color.opacity(0.5)
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(AppConstants.CornerRadius.large)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(.top, AppConstants.Spacing.sm)
    }
    
    // MARK: - 场景标签栏
    private var sceneTabBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: AppConstants.Spacing.sm) {
                ForEach(MusicScene.allCases, id: \.rawValue) { scene in
                    sceneTab(scene)
                }
            }
            .padding(.horizontal, 4)
        }
    }
    
    private func sceneTab(_ scene: MusicScene) -> some View {
        Button(action: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                selectedScene = scene
            }
            HapticManager.selection()
        }) {
            HStack(spacing: 6) {
                Image(systemName: scene.iconName)
                    .font(.system(size: AppConstants.FontSize.small))
                Text(scene.rawValue)
                    .font(.system(size: AppConstants.FontSize.caption, weight: .medium))
            }
            .foregroundColor(selectedScene == scene ? .white : .white.opacity(0.6))
            .padding(.horizontal, AppConstants.Spacing.md)
            .padding(.vertical, AppConstants.Spacing.sm)
            .background(
                Capsule()
                    .fill(selectedScene == scene ? scene.color : Color.white.opacity(0.1))
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // MARK: - 歌单列表
    private var playlistList: some View {
        VStack(spacing: AppConstants.Spacing.md) {
            ForEach(currentPlaylists) { playlist in
                playlistCard(playlist)
            }
        }
    }
    
    private func playlistCard(_ playlist: MusicPlaylist) -> some View {
        VStack(alignment: .leading, spacing: AppConstants.Spacing.md) {
            // 歌单头部
            HStack(spacing: AppConstants.Spacing.sm) {
                Text(playlist.iconEmoji)
                    .font(.system(size: AppConstants.FontSize.display))
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(playlist.name)
                        .font(.system(size: AppConstants.FontSize.body, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text(playlist.description)
                        .font(.system(size: AppConstants.FontSize.caption))
                        .foregroundColor(.white.opacity(0.6))
                }
                
                Spacer()
            }
            
            // 分隔线
            Rectangle()
                .fill(Color.white.opacity(0.1))
                .frame(height: 1)
            
            // 歌曲列表
            VStack(spacing: AppConstants.Spacing.sm) {
                ForEach(Array(playlist.songs.enumerated()), id: \.element.id) { index, song in
                    songRow(song, index: index + 1)
                }
            }
            
            // 搜索提示
            HStack {
                Spacer()
                HStack(spacing: 4) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: AppConstants.FontSize.caption))
                    Text("可在 QQ音乐、网易云音乐等平台搜索收听~")
                        .font(.system(size: AppConstants.FontSize.caption))
                }
                .foregroundColor(.white.opacity(0.5))
                Spacer()
            }
            .padding(.top, AppConstants.Spacing.xs)
        }
        .padding(AppConstants.Spacing.md)
        .background(Color.white.opacity(0.08))
        .cornerRadius(AppConstants.CornerRadius.large)
    }
    
    private func songRow(_ song: SongItem, index: Int) -> some View {
        Button(action: { playSong(song) }) {
            HStack(spacing: AppConstants.Spacing.sm) {
                // 序号
                Text("\(index)")
                    .font(.system(size: AppConstants.FontSize.caption, weight: .medium))
                    .foregroundColor(.white.opacity(0.4))
                    .frame(width: 20)
                
                // 歌曲信息
                VStack(alignment: .leading, spacing: 2) {
                    Text(song.name)
                        .font(.system(size: AppConstants.FontSize.body, weight: .medium))
                        .foregroundColor(.white)
                    
                    HStack(spacing: 8) {
                        Text(song.artist)
                            .font(.system(size: AppConstants.FontSize.caption))
                            .foregroundColor(.white.opacity(0.5))
                        
                        Text("·")
                            .foregroundColor(.white.opacity(0.3))
                        
                        Text(song.reason)
                            .font(.system(size: AppConstants.FontSize.caption))
                            .foregroundColor(selectedScene.color.opacity(0.8))
                            .lineLimit(1)
                    }
                }
                
                Spacer()
                
                // 播放图标
                Image(systemName: "play.circle.fill")
                    .font(.system(size: AppConstants.FontSize.headline))
                    .foregroundColor(selectedScene.color.opacity(0.8))
            }
            .padding(.vertical, 4)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    /// 播放歌曲（跳转到音乐播放器）
    private func playSong(_ song: SongItem) {
        // 记录用户的音乐偏好到上下文记忆
        recordMusicPreference(song: song)
        
        // 构建搜索URL
        let searchQuery = "\(song.name) \(song.artist)".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        
        // 尝试打开各大音乐平台
        let platforms = [
            "qqmusic://search?key=\(searchQuery)",
            "neteasemusic://search?query=\(searchQuery)",
            "kugou://search?keyword=\(searchQuery)",
            "https://music.apple.com/search?term=\(searchQuery)"
        ]
        
        for urlString in platforms {
            if let url = URL(string: urlString), UIApplication.shared.canOpenURL(url) {
                UIApplication.shared.open(url)
                return
            }
        }
        
        // 如果没有安装音乐应用，打开网页搜索
        if let webUrl = URL(string: "https://www.baidu.com/s?wd=\(searchQuery)") {
            UIApplication.shared.open(webUrl)
        }
    }
    
    /// 记录音乐偏好到上下文记忆
    private func recordMusicPreference(song: SongItem) {
        let keywords = [
            song.name,
            song.artist,
            song.reason,
            selectedScene.rawValue
        ].filter { !$0.isEmpty }
        
        let content = """
        歌曲：\(song.name)
        艺术家：\(song.artist)
        推荐理由：\(song.reason)
        场景：\(selectedScene.rawValue)
        """
        
        memoryManager.addMemory(
            type: .musicPreference,
            title: "播放了《\(song.name)》",
            content: content,
            keywords: keywords,
            importance: 2,
            relatedDate: Date(),
            expiresAfter: 30 * 24 * 60 * 60 // 30天后过期
        )
    }
    
    // MARK: - 底部提示
    private var bottomTip: some View {
        HStack(spacing: AppConstants.Spacing.sm) {
            Image(systemName: "headphones")
                .font(.system(size: AppConstants.FontSize.title3))
                .foregroundColor(.lavender)
            
            Text("音乐是最好的疗愈~ 戴上耳机，享受属于你的时光")
                .font(.system(size: AppConstants.FontSize.caption))
                .foregroundColor(.white.opacity(0.6))
        }
        .padding(AppConstants.Spacing.md)
        .frame(maxWidth: .infinity)
        .background(Color.white.opacity(0.05))
        .cornerRadius(AppConstants.CornerRadius.medium)
    }
}

// MARK: - 预览
#Preview {
    NavigationStack {
        MusicRecommendView()
    }
    .modelContainer(for: [UserProfile.self])
}
