import SwiftUI

/// 音乐场景枚举
enum MusicScene: String, CaseIterable {
    case morningEnergy = "早晨活力"
    case afterWork = "下班放松"
    case exercise = "运动激励"
    case sleepAid = "睡前助眠"
    case periodComfort = "经期舒缓"
    case moodBoost = "心情提升"
    
    var iconName: String {
        switch self {
        case .morningEnergy: return "sunrise.fill"
        case .afterWork: return "car.fill"
        case .exercise: return "figure.run"
        case .sleepAid: return "moon.stars.fill"
        case .periodComfort: return "heart.fill"
        case .moodBoost: return "sparkles"
        }
    }
    
    var color: Color {
        switch self {
        case .morningEnergy: return Color(hex: "FF9F43")
        case .afterWork: return Color(hex: "5F9EA0")
        case .exercise: return Color(hex: "FF6B6B")
        case .sleepAid: return Color(hex: "6C5CE7")
        case .periodComfort: return .primaryPink
        case .moodBoost: return Color(hex: "FDCB6E")
        }
    }
    
    var description: String {
        switch self {
        case .morningEnergy: return "用音乐开启元气满满的一天~"
        case .afterWork: return "下班了，让音乐治愈一天的疲惫~"
        case .exercise: return "让音乐点燃你的运动热情！"
        case .sleepAid: return "让轻柔的旋律伴你入眠~"
        case .periodComfort: return "温柔的音乐，陪你度过特殊时期~"
        case .moodBoost: return "让快乐的音符赶走所有烦恼~"
        }
    }
}

/// 歌曲项目
struct SongItem: Identifiable {
    let id: String
    let name: String           // 歌曲名
    let artist: String         // 歌手
    let reason: String         // 推荐理由
    
    init(name: String, artist: String, reason: String) {
        self.id = UUID().uuidString
        self.name = name
        self.artist = artist
        self.reason = reason
    }
}

/// 音乐歌单
struct MusicPlaylist: Identifiable {
    let id: String
    let name: String           // 歌单名
    let scene: MusicScene      // 适用场景
    let songs: [SongItem]      // 推荐歌曲列表
    let description: String    // 歌单描述
    let iconEmoji: String      // 表情图标
    
    init(name: String, scene: MusicScene, songs: [SongItem], description: String, iconEmoji: String) {
        self.id = UUID().uuidString
        self.name = name
        self.scene = scene
        self.songs = songs
        self.description = description
        self.iconEmoji = iconEmoji
    }
}

/// 音乐推荐数据库
struct MusicRecommendData {
    
    /// 所有歌单
    static let allPlaylists: [MusicPlaylist] = [
        // MARK: - 早晨活力
        MusicPlaylist(
            name: "斗志燃烧必听",
            scene: .morningEnergy,
            songs: [
                SongItem(name: "Young And Beautiful", artist: "Lana Del Rey", reason: "优雅的旋律唤醒美好的一天"),
                SongItem(name: "Fight Song", artist: "Rachel Platten", reason: "勇敢追梦，无所畏惧"),
                SongItem(name: "Stronger", artist: "Kelly Clarkson", reason: "越挫越勇，活出精彩"),
                SongItem(name: "不再犹豫", artist: "Beyond", reason: "经典励志，永不放弃"),
                SongItem(name: "倔强", artist: "五月天", reason: "坚持自我，勇往直前"),
                SongItem(name: "最初的梦想", artist: "范玮琪", reason: "记住初心，砥砺前行"),
                SongItem(name: "海阔天空", artist: "Beyond", reason: "追求自由，永不言败")
            ],
            description: "用满满正能量开启新的一天，让斗志燃烧起来！",
            iconEmoji: "🔥"
        ),
        MusicPlaylist(
            name: "元气早安曲",
            scene: .morningEnergy,
            songs: [
                SongItem(name: "好心情", artist: "徐怀钰", reason: "简单快乐的旋律"),
                SongItem(name: "阳光宅男", artist: "周杰伦", reason: "轻松愉快的周董风"),
                SongItem(name: "我的未来不是梦", artist: "张雨生", reason: "充满希望与力量"),
                SongItem(name: "青春修炼手册", artist: "TFBOYS", reason: "青春活力满满"),
                SongItem(name: "稻香", artist: "周杰伦", reason: "简单的幸福最美好"),
                SongItem(name: "快乐崇拜", artist: "潘玮柏/张韶涵", reason: "快乐就是要大声唱出来")
            ],
            description: "轻快的节奏陪你迎接美好早晨~",
            iconEmoji: "☀️"
        ),
        
        // MARK: - 下班放松
        MusicPlaylist(
            name: "下班路上的快乐电台",
            scene: .afterWork,
            songs: [
                SongItem(name: "带你去旅行", artist: "校长", reason: "想象一场说走就走的旅行"),
                SongItem(name: "一起去海边", artist: "JOYCE", reason: "感受海风的自由"),
                SongItem(name: "晴天", artist: "周杰伦", reason: "经典温暖，满满回忆"),
                SongItem(name: "小幸运", artist: "田馥甄", reason: "感恩生活中的小确幸"),
                SongItem(name: "平凡之路", artist: "朴树", reason: "平凡的日子也闪闪发光"),
                SongItem(name: "旅行的意义", artist: "陈绮贞", reason: "用音乐开启心灵之旅"),
                SongItem(name: "蓝莲花", artist: "许巍", reason: "追寻内心的宁静")
            ],
            description: "一天的忙碌结束了，让音乐带你回家~",
            iconEmoji: "🚗"
        ),
        MusicPlaylist(
            name: "治愈系慢歌精选",
            scene: .afterWork,
            songs: [
                SongItem(name: "遇见", artist: "孙燕姿", reason: "温柔的声音治愈疲惫"),
                SongItem(name: "可惜不是你", artist: "梁静茹", reason: "淡淡的惆怅，深深的感动"),
                SongItem(name: "那些花儿", artist: "朴树", reason: "怀念美好的青春时光"),
                SongItem(name: "我愿意", artist: "王菲", reason: "天后的声音总是那么动人"),
                SongItem(name: "童年", artist: "罗大佑", reason: "找回最初的纯真"),
                SongItem(name: "白月光", artist: "张信哲", reason: "月光下的温柔思念")
            ],
            description: "放慢脚步，享受属于自己的时光~",
            iconEmoji: "🌙"
        ),
        
        // MARK: - 运动激励
        MusicPlaylist(
            name: "燃脂运动必听",
            scene: .exercise,
            songs: [
                SongItem(name: "Eye of the Tiger", artist: "Survivor", reason: "经典燃曲，战斗力满格"),
                SongItem(name: "Unstoppable", artist: "Sia", reason: "我是不可阻挡的！"),
                SongItem(name: "热爱105°C的你", artist: "阿肆", reason: "超洗脑的燃脂神曲"),
                SongItem(name: "Rise Up", artist: "Andra Day", reason: "振奋人心的力量"),
                SongItem(name: "卡路里", artist: "火箭少女101", reason: "燃烧我的卡路里！"),
                SongItem(name: "本色", artist: "蔡依林", reason: "做最真实的自己")
            ],
            description: "让节奏带动你的身体，燃烧吧！",
            iconEmoji: "💪"
        ),
        MusicPlaylist(
            name: "有氧跑步歌单",
            scene: .exercise,
            songs: [
                SongItem(name: "Cheap Thrills", artist: "Sia", reason: "节奏感超强的跑步伴侣"),
                SongItem(name: "Can't Stop the Feeling", artist: "Justin Timberlake", reason: "根本停不下来的快乐"),
                SongItem(name: "Shape of You", artist: "Ed Sheeran", reason: "全球热门运动歌曲"),
                SongItem(name: "野子", artist: "苏运莹", reason: "像风一样自由奔跑"),
                SongItem(name: "追光者", artist: "岑宁儿", reason: "追逐心中的光芒"),
                SongItem(name: "Firework", artist: "Katy Perry", reason: "绽放属于你的光芒")
            ],
            description: "配速刚刚好的跑步BGM~",
            iconEmoji: "🏃‍♀️"
        ),
        
        // MARK: - 睡前助眠
        MusicPlaylist(
            name: "白噪音与轻音乐",
            scene: .sleepAid,
            songs: [
                SongItem(name: "River Flows in You", artist: "Yiruma", reason: "如流水般轻柔的钢琴曲"),
                SongItem(name: "Canon in D", artist: "Pachelbel", reason: "世界上最治愈的古典乐"),
                SongItem(name: "雨的印记", artist: "Yiruma", reason: "听着雨声入眠"),
                SongItem(name: "天空之城", artist: "久石让", reason: "宫崎骏的梦幻世界"),
                SongItem(name: "Kiss The Rain", artist: "Yiruma", reason: "雨中的浪漫"),
                SongItem(name: "夜的钢琴曲", artist: "石进", reason: "静谧夜晚的最佳陪伴")
            ],
            description: "让温柔的旋律带你进入甜美梦乡~",
            iconEmoji: "🌙"
        ),
        MusicPlaylist(
            name: "深度睡眠引导",
            scene: .sleepAid,
            songs: [
                SongItem(name: "摇篮曲", artist: "勃拉姆斯", reason: "经典助眠名曲"),
                SongItem(name: "月光奏鸣曲", artist: "贝多芬", reason: "月光下的宁静"),
                SongItem(name: "卡农变奏曲", artist: "George Winston", reason: "钢琴版卡农，更加舒缓"),
                SongItem(name: "森林狂想曲", artist: "自然音乐", reason: "置身于大自然中"),
                SongItem(name: "海浪声", artist: "白噪音", reason: "海边入眠的感觉"),
                SongItem(name: "夏日香气", artist: "久石让", reason: "夏日微风般的温柔")
            ],
            description: "放下手机，闭上眼睛，晚安~",
            iconEmoji: "💤"
        ),
        
        // MARK: - 经期舒缓
        MusicPlaylist(
            name: "温柔治愈系",
            scene: .periodComfort,
            songs: [
                SongItem(name: "安静", artist: "周杰伦", reason: "让心情慢慢平静下来"),
                SongItem(name: "蒲公英的约定", artist: "周杰伦", reason: "温暖的回忆治愈一切"),
                SongItem(name: "暖暖", artist: "梁静茹", reason: "给你满满的温暖"),
                SongItem(name: "小情歌", artist: "苏打绿", reason: "简单的幸福最动人"),
                SongItem(name: "知足", artist: "五月天", reason: "知足常乐，轻松面对"),
                SongItem(name: "依然爱你", artist: "王力宏", reason: "温柔的情歌抚慰心灵"),
                SongItem(name: "陪你度过漫长岁月", artist: "陈奕迅", reason: "有音乐陪伴就不孤单")
            ],
            description: "特殊时期，给自己多一点温柔~",
            iconEmoji: "🌸"
        ),
        MusicPlaylist(
            name: "轻柔抱抱歌单",
            scene: .periodComfort,
            songs: [
                SongItem(name: "突然好想你", artist: "五月天", reason: "想念也是一种温暖"),
                SongItem(name: "彩虹", artist: "周杰伦", reason: "雨后总会有彩虹"),
                SongItem(name: "记念", artist: "蔡琴", reason: "低沉温柔的女中音"),
                SongItem(name: "爱你", artist: "王心凌", reason: "可爱甜蜜的小情歌"),
                SongItem(name: "月亮代表我的心", artist: "邓丽君", reason: "经典永流传的温柔"),
                SongItem(name: "味道", artist: "辛晓琪", reason: "细腻动人的情感")
            ],
            description: "像被音乐轻轻抱住一样舒服~",
            iconEmoji: "🤗"
        ),
        
        // MARK: - 心情提升
        MusicPlaylist(
            name: "快乐能量补给站",
            scene: .moodBoost,
            songs: [
                SongItem(name: "好日子", artist: "宋祖英", reason: "每一天都是好日子"),
                SongItem(name: "阳光总在风雨后", artist: "许美静", reason: "困难总会过去"),
                SongItem(name: "最初的梦想", artist: "范玮琪", reason: "找回最初的勇气"),
                SongItem(name: "我相信", artist: "杨培安", reason: "相信自己无所不能"),
                SongItem(name: "隐形的翅膀", artist: "张韶涵", reason: "你比想象中更强大"),
                SongItem(name: "挥着翅膀的女孩", artist: "容祖儿", reason: "勇敢飞翔")
            ],
            description: "让快乐的音符赶走所有不开心~",
            iconEmoji: "✨"
        ),
        MusicPlaylist(
            name: "元气回血歌单",
            scene: .moodBoost,
            songs: [
                SongItem(name: "Lucky", artist: "Jason Mraz/Colbie Caillat", reason: "幸运就在身边"),
                SongItem(name: "Happy", artist: "Pharrell Williams", reason: "快乐就是这么简单"),
                SongItem(name: "最近比较烦", artist: "周华健/李宗盛", reason: "唱出来就不烦了"),
                SongItem(name: "披着羊皮的狼", artist: "刀郎", reason: "洒脱的人生态度"),
                SongItem(name: "大城小爱", artist: "王力宏", reason: "城市中的小温暖"),
                SongItem(name: "恋爱ING", artist: "五月天", reason: "甜甜的恋爱感觉"),
                SongItem(name: "给我一个吻", artist: "张露", reason: "复古可爱的小情歌")
            ],
            description: "满血复活，元气满满！",
            iconEmoji: "💖"
        )
    ]
    
    /// 根据场景获取歌单
    static func playlists(for scene: MusicScene) -> [MusicPlaylist] {
        allPlaylists.filter { $0.scene == scene }
    }
    
    /// 根据时间和周期状态获取推荐场景
    static func recommendedScene(isPeriod: Bool) -> MusicScene {
        // 如果是经期，优先推荐经期舒缓
        if isPeriod {
            return .periodComfort
        }
        
        let hour = Calendar.current.component(.hour, from: Date())
        
        switch hour {
        case 6..<10:
            return .morningEnergy
        case 17..<20:
            return .afterWork
        case 21..<24, 0..<6:
            return .sleepAid
        default:
            return .moodBoost
        }
    }
    
    /// 获取推荐场景的文案
    static func recommendText(for scene: MusicScene) -> String {
        let hour = Calendar.current.component(.hour, from: Date())
        
        switch scene {
        case .morningEnergy:
            return "早安~ 用音乐开启美好的一天"
        case .afterWork:
            return "辛苦了~ 让音乐带你回家"
        case .sleepAid:
            return "夜深了~ 该准备休息啦"
        case .periodComfort:
            return "特殊时期要好好照顾自己哦~"
        case .moodBoost:
            if hour >= 10 && hour < 12 {
                return "上午好~ 来点好听的音乐吧"
            } else if hour >= 12 && hour < 14 {
                return "午间休息~ 听首歌放松一下"
            } else {
                return "下午好~ 用音乐提提神吧"
            }
        case .exercise:
            return "运动时间~ 让音乐点燃你的热情"
        }
    }
}
