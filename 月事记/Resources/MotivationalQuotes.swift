import Foundation

/// 励志语录数据库
/// 包含多种分类的温暖治愈语录
struct MotivationalQuotes {
    
    // MARK: - 语录分类
    
    enum QuoteCategory: String, CaseIterable {
        case morning = "早安"
        case evening = "晚安"
        case encouragement = "鼓励"
        case healing = "治愈"
        case periodCare = "经期关怀"
        case fatigueCare = "疲劳关怀"
        
        var icon: String {
            switch self {
            case .morning: return "sun.max.fill"
            case .evening: return "moon.stars.fill"
            case .encouragement: return "star.fill"
            case .healing: return "heart.fill"
            case .periodCare: return "heart.circle.fill"
            case .fatigueCare: return "cup.and.saucer.fill"
            }
        }
    }
    
    // MARK: - 语录结构
    
    struct Quote: Identifiable {
        let id: String
        let text: String
        let category: QuoteCategory
        let author: String?
        
        init(id: String = UUID().uuidString, text: String, category: QuoteCategory, author: String? = nil) {
            self.id = id
            self.text = text
            self.category = category
            self.author = author
        }
    }
    
    // MARK: - 早安语录
    
    private static let morningQuotes: [Quote] = [
        Quote(text: "新的一天，你值得被温柔以待~", category: .morning),
        Quote(text: "早安呀，今天也要做最可爱的自己~", category: .morning),
        Quote(text: "太阳出来了，你的笑容比阳光还温暖~", category: .morning),
        Quote(text: "今天也是充满希望的一天呢~", category: .morning),
        Quote(text: "起床啦！世界因为有你而更美好~", category: .morning),
        Quote(text: "早上好，记得吃早餐哦，一天的能量从早餐开始~", category: .morning),
        Quote(text: "新的一天，新的开始，你可以的！", category: .morning),
        Quote(text: "睁开眼睛，今天又是可爱的一天~", category: .morning),
        Quote(text: "早安，愿今天的你元气满满~", category: .morning),
        Quote(text: "美好的一天从微笑开始~", category: .morning),
        Quote(text: "早起的你最棒了，给自己一个大大的拥抱~", category: .morning),
        Quote(text: "阳光洒在窗台，好运也会来~", category: .morning),
        Quote(text: "今天也要加油鸭~", category: .morning),
        Quote(text: "早安，世界那么大，总有属于你的惊喜~", category: .morning),
        Quote(text: "新的一天，带着好心情出发吧~", category: .morning),
        Quote(text: "早安，你是自己生活的主角~", category: .morning),
        Quote(text: "今天也是值得被爱的一天~", category: .morning),
        Quote(text: "清晨的阳光很美，你笑起来更美~", category: .morning),
        Quote(text: "早安，愿你今天遇到的都是温柔~", category: .morning),
        Quote(text: "起床啦，新的一天在等你创造奇迹~", category: .morning),
        Quote(text: "每一个早晨都是新的希望~", category: .morning),
        Quote(text: "早安，今天的你一定会很棒~", category: .morning),
        Quote(text: "太阳升起，美好即将发生~", category: .morning),
        Quote(text: "早安，愿你的每一天都闪闪发光~", category: .morning),
        Quote(text: "早起喝杯温水，开启元气一天~", category: .morning),
        Quote(text: "早安，你就是自己的小太阳~", category: .morning),
        Quote(text: "今天也是适合努力的一天呢~", category: .morning),
        Quote(text: "早安，愿今天的你被世界温柔以待~", category: .morning),
        Quote(text: "新的一天，保持微笑，好运自来~", category: .morning),
        Quote(text: "早安，今天也要做最好的自己~", category: .morning),
        Quote(text: "阳光正好，微风不燥，早安~", category: .morning),
        Quote(text: "早安，愿你眼里有光，心中有爱~", category: .morning),
        Quote(text: "美好的一天从早餐开始，记得好好吃饭哦~", category: .morning),
        Quote(text: "早安，今天的你也值得被宠爱~", category: .morning),
        Quote(text: "新的一天，用热爱生活的心去迎接一切~", category: .morning),
    ]
    
    // MARK: - 晚安语录
    
    private static let eveningQuotes: [Quote] = [
        Quote(text: "今天辛苦了，好好休息，明天又是元气满满的一天~", category: .evening),
        Quote(text: "月亮出来了，该让自己好好休息了~", category: .evening),
        Quote(text: "今天的你已经很棒了，晚安好梦~", category: .evening),
        Quote(text: "放下手机，闭上眼睛，让美梦来找你~", category: .evening),
        Quote(text: "不管今天怎么样，你都值得一个好觉~", category: .evening),
        Quote(text: "晚安，愿你的梦里有星星和月亮~", category: .evening),
        Quote(text: "今天的烦恼就留在今天吧，晚安~", category: .evening),
        Quote(text: "夜深了，让自己好好休息，明天继续加油~", category: .evening),
        Quote(text: "晚安，愿你有个甜甜的梦~", category: .evening),
        Quote(text: "星星为你亮着，月亮为你守候，晚安~", category: .evening),
        Quote(text: "今天也很努力了，给自己一个拥抱吧~", category: .evening),
        Quote(text: "晚安，愿你在梦里也能笑~", category: .evening),
        Quote(text: "睡个好觉，明天又是元气少女~", category: .evening),
        Quote(text: "晚安，世界很大，但今晚只需要做个好梦~", category: .evening),
        Quote(text: "今天的你已经很了不起了，好好休息吧~", category: .evening),
        Quote(text: "晚安，愿明天醒来一切都是新的~", category: .evening),
        Quote(text: "把今天的疲惫都交给枕头吧~", category: .evening),
        Quote(text: "晚安，愿你的睡眠和你一样美好~", category: .evening),
        Quote(text: "月光轻轻洒落，愿你安然入睡~", category: .evening),
        Quote(text: "晚安，今天的自己辛苦了~", category: .evening),
        Quote(text: "闭上眼睛，让温柔的夜色拥抱你~", category: .evening),
        Quote(text: "晚安，愿你今夜好梦，明日无忧~", category: .evening),
        Quote(text: "今天结束了，明天又是新的希望~", category: .evening),
        Quote(text: "晚安，愿你的梦里有花有蝴蝶~", category: .evening),
        Quote(text: "夜色温柔，愿你被温柔对待~", category: .evening),
        Quote(text: "晚安，愿你睡得安稳，醒得从容~", category: .evening),
        Quote(text: "今天不管怎样都过去了，晚安~", category: .evening),
        Quote(text: "晚安，愿你的明天比今天更美好~", category: .evening),
        Quote(text: "闭上眼睛，听听夜的声音，晚安~", category: .evening),
        Quote(text: "晚安，愿所有美好在梦里相遇~", category: .evening),
        Quote(text: "今天很好，明天会更好，晚安~", category: .evening),
        Quote(text: "晚安，做个好梦，梦里要记得笑~", category: .evening),
        Quote(text: "夜深了，愿你和月亮一起入睡~", category: .evening),
        Quote(text: "晚安，愿你的每个夜晚都有好梦相伴~", category: .evening),
        Quote(text: "今天也结束了，早点休息吧，晚安~", category: .evening),
    ]
    
    // MARK: - 鼓励语录
    
    private static let encouragementQuotes: [Quote] = [
        Quote(text: "你已经做得很棒了，不要对自己太苛刻~", category: .encouragement),
        Quote(text: "每一步都算数，即使是很小的一步~", category: .encouragement),
        Quote(text: "你比你想象中更勇敢、更强大~", category: .encouragement),
        Quote(text: "失败不可怕，可怕的是不敢再试~", category: .encouragement),
        Quote(text: "相信自己，你值得所有美好的事物~", category: .encouragement),
        Quote(text: "慢慢来，比较快，不要急~", category: .encouragement),
        Quote(text: "你正在变成更好的自己，继续加油~", category: .encouragement),
        Quote(text: "每一天都在进步，即使你没有察觉~", category: .encouragement),
        Quote(text: "困难是暂时的，你的努力不会白费~", category: .encouragement),
        Quote(text: "你值得被爱，你值得被善待~", category: .encouragement),
        Quote(text: "今天的你比昨天更厉害了~", category: .encouragement),
        Quote(text: "不要放弃，你的坚持终会有回报~", category: .encouragement),
        Quote(text: "你可以的，你一直都可以~", category: .encouragement),
        Quote(text: "没有什么能够阻挡你成为更好的自己~", category: .encouragement),
        Quote(text: "即使现在很难，未来一定会好起来~", category: .encouragement),
        Quote(text: "你的努力，时间都会看见~", category: .encouragement),
        Quote(text: "勇敢地往前走，背后有光在为你照亮~", category: .encouragement),
        Quote(text: "每一次尝试都是一次成长~", category: .encouragement),
        Quote(text: "你已经很努力了，为自己感到骄傲吧~", category: .encouragement),
        Quote(text: "没有到达不了的远方，只要你愿意出发~", category: .encouragement),
        Quote(text: "你是最棒的，请相信自己~", category: .encouragement),
        Quote(text: "一步一步来，你终会到达想去的地方~", category: .encouragement),
        Quote(text: "不管结果如何，你的付出都有意义~", category: .encouragement),
        Quote(text: "你正在成为那个自己想成为的人~", category: .encouragement),
        Quote(text: "困难只是人生的插曲，不是主旋律~", category: .encouragement),
        Quote(text: "相信过程，好的结果会来的~", category: .encouragement),
        Quote(text: "你的存在本身就是一种力量~", category: .encouragement),
        Quote(text: "不完美也没关系，努力就好~", category: .encouragement),
        Quote(text: "你已经很勇敢了，继续前进吧~", category: .encouragement),
        Quote(text: "每一个今天的努力，都是明天的礼物~", category: .encouragement),
        Quote(text: "你比任何人都清楚自己有多努力~", category: .encouragement),
        Quote(text: "坚持下去，你会发现不一样的风景~", category: .encouragement),
        Quote(text: "你的潜力比你想象的要大得多~", category: .encouragement),
        Quote(text: "前方有光，只要你愿意抬头看~", category: .encouragement),
        Quote(text: "你是独一无二的，请珍惜自己~", category: .encouragement),
    ]
    
    // MARK: - 治愈语录
    
    private static let healingQuotes: [Quote] = [
        Quote(text: "生活不会一直很难，总会有柳暗花明的时候~", category: .healing),
        Quote(text: "允许自己偶尔脆弱，这不是软弱~", category: .healing),
        Quote(text: "你不需要完美，你只需要做自己~", category: .healing),
        Quote(text: "哭完了就擦干眼泪，明天还是元气少女~", category: .healing),
        Quote(text: "世界很大，值得你慢慢去探索~", category: .healing),
        Quote(text: "不开心的时候，就去做让自己开心的事~", category: .healing),
        Quote(text: "时间会带走所有不好的，留下美好的~", category: .healing),
        Quote(text: "你值得所有温柔的对待~", category: .healing),
        Quote(text: "不要太在意别人的看法，你自己开心最重要~", category: .healing),
        Quote(text: "今天心情不好没关系，明天又是新的一天~", category: .healing),
        Quote(text: "难过的时候就吃点甜的，世界会变得温柔~", category: .healing),
        Quote(text: "你不必一直坚强，偶尔也可以依靠别人~", category: .healing),
        Quote(text: "所有的坏情绪都会过去的，相信我~", category: .healing),
        Quote(text: "慢慢来，不着急，你的节奏刚刚好~", category: .healing),
        Quote(text: "每一个低落的时刻，都是在为下一次高光积蓄能量~", category: .healing),
        Quote(text: "你不必讨好所有人，做自己就很好~", category: .healing),
        Quote(text: "生活偶尔会捉弄你，但别忘了它也会温柔你~", category: .healing),
        Quote(text: "累了就休息，没有什么比你重要~", category: .healing),
        Quote(text: "你已经很努力了，对自己温柔一点~", category: .healing),
        Quote(text: "不管经历了什么，你依然值得被爱~", category: .healing),
        Quote(text: "黑夜之后一定有黎明，坚持下去~", category: .healing),
        Quote(text: "你不需要向任何人证明自己~", category: .healing),
        Quote(text: "现在的不顺利，是为了以后更好的遇见~", category: .healing),
        Quote(text: "心情不好的时候，就去看看天空吧~", category: .healing),
        Quote(text: "你的存在本身就很美好~", category: .healing),
        Quote(text: "不管发生什么，你都不是一个人~", category: .healing),
        Quote(text: "给自己一点时间，一切都会好起来的~", category: .healing),
        Quote(text: "偶尔停下来休息，不是放弃，是为了走更远~", category: .healing),
        Quote(text: "每一朵云后面都有阳光，相信美好~", category: .healing),
        Quote(text: "你已经很棒了，不要再苛责自己~", category: .healing),
        Quote(text: "生活会有低谷，但你的人生不止于此~", category: .healing),
        Quote(text: "抱抱自己，你已经做得很好了~", category: .healing),
        Quote(text: "不开心的时候，就想想那些让你微笑的事~", category: .healing),
        Quote(text: "你的眼泪很珍贵，要留给值得的事物~", category: .healing),
        Quote(text: "生活总有意外的美好在等待你~", category: .healing),
    ]
    
    // MARK: - 经期关怀语录
    
    private static let periodCareQuotes: [Quote] = [
        Quote(text: "这几天对自己温柔一点，你值得所有的宠爱~", category: .periodCare),
        Quote(text: "经期不舒服？抱抱你，会过去的~", category: .periodCare),
        Quote(text: "给自己泡杯暖暖的红糖水吧~", category: .periodCare),
        Quote(text: "今天什么都不想做也没关系，好好休息就好~", category: .periodCare),
        Quote(text: "经期的你最需要被温柔对待~", category: .periodCare),
        Quote(text: "不舒服就休息，不要硬撑~", category: .periodCare),
        Quote(text: "这几天多吃点暖暖的食物，身体会感谢你~", category: .periodCare),
        Quote(text: "经期的小情绪是正常的，不要责怪自己~", category: .periodCare),
        Quote(text: "记得多喝热水，保持身体暖暖的~", category: .periodCare),
        Quote(text: "经期避免冷饮哦，对身体好一点~", category: .periodCare),
        Quote(text: "这几天就是要对自己好一点，不接受反驳~", category: .periodCare),
        Quote(text: "经期的你也很美，只是需要多一点休息~", category: .periodCare),
        Quote(text: "肚子痛的话，热敷一下会舒服很多~", category: .periodCare),
        Quote(text: "这几天可以任性一点，你值得~", category: .periodCare),
        Quote(text: "经期就是要好好照顾自己的时间~", category: .periodCare),
        Quote(text: "不开心就哭出来，没关系的~", category: .periodCare),
        Quote(text: "经期的疲惫是真实的，好好休息吧~", category: .periodCare),
        Quote(text: "多吃点补铁的食物，对身体好~", category: .periodCare),
        Quote(text: "经期不适？给自己一个温暖的拥抱~", category: .periodCare),
        Quote(text: "这几天就做自己喜欢的事，开心最重要~", category: .periodCare),
        Quote(text: "经期的你需要更多的爱和关怀~", category: .periodCare),
        Quote(text: "记得按时换卫生巾，保持清爽~", category: .periodCare),
        Quote(text: "经期腰酸可以轻轻按摩一下~", category: .periodCare),
        Quote(text: "今天可以吃点甜食，犒劳自己~", category: .periodCare),
        Quote(text: "经期就是要好好宠爱自己~", category: .periodCare),
        Quote(text: "不舒服的时候就躺着吧，没关系~", category: .periodCare),
        Quote(text: "经期的你已经很棒了，继续加油~", category: .periodCare),
        Quote(text: "多穿点，保持身体暖暖的~", category: .periodCare),
        Quote(text: "经期不要太累，你的身体需要休息~", category: .periodCare),
        Quote(text: "这几天就好好照顾自己，其他的都可以等~", category: .periodCare),
        Quote(text: "经期心情不好？吃点巧克力吧~", category: .periodCare),
        Quote(text: "不舒服的时候要及时说出来哦~", category: .periodCare),
        Quote(text: "经期的每一天都在为你加油~", category: .periodCare),
        Quote(text: "好好照顾自己，你是最重要的~", category: .periodCare),
        Quote(text: "经期快结束了，再坚持一下~", category: .periodCare),
    ]
    
    // MARK: - 疲劳关怀语录
    
    private static let fatigueCareQuotes: [Quote] = [
        Quote(text: "工作很重要，但你的身体更重要~", category: .fatigueCare),
        Quote(text: "累了就休息，不要硬撑~", category: .fatigueCare),
        Quote(text: "你不是机器人，允许自己喘口气~", category: .fatigueCare),
        Quote(text: "今天早点下班好不好？你值得拥有自己的时间~", category: .fatigueCare),
        Quote(text: "疲惫的时候，就停下来休息一会~", category: .fatigueCare),
        Quote(text: "记得站起来活动一下，身体会感谢你~", category: .fatigueCare),
        Quote(text: "工作再忙也要记得吃饭哦~", category: .fatigueCare),
        Quote(text: "疲劳的时候，给自己倒杯热茶吧~", category: .fatigueCare),
        Quote(text: "休息是为了走更远的路~", category: .fatigueCare),
        Quote(text: "不要太辛苦了，你的健康最重要~", category: .fatigueCare),
        Quote(text: "累的时候就放空一下，什么都不想~", category: .fatigueCare),
        Quote(text: "今天也很努力了，辛苦你了~", category: .fatigueCare),
        Quote(text: "记得伸个懒腰，放松一下肩颈~", category: .fatigueCare),
        Quote(text: "疲惫的时候听听音乐，会好很多~", category: .fatigueCare),
        Quote(text: "你值得好好休息，不要有负罪感~", category: .fatigueCare),
        Quote(text: "工作可以明天做，身体要今天休息~", category: .fatigueCare),
        Quote(text: "累了就闭上眼睛休息几分钟吧~", category: .fatigueCare),
        Quote(text: "不要忘记喝水哦，保持精力充沛~", category: .fatigueCare),
        Quote(text: "疲劳的你也很可爱，好好照顾自己~", category: .fatigueCare),
        Quote(text: "今天的你已经很棒了，可以休息了~", category: .fatigueCare),
        Quote(text: "记得看看窗外，让眼睛休息一下~", category: .fatigueCare),
        Quote(text: "不要太拼了，你的身体需要你的关爱~", category: .fatigueCare),
        Quote(text: "疲惫是身体在提醒你该休息了~", category: .fatigueCare),
        Quote(text: "慢一点也没关系，不要太着急~", category: .fatigueCare),
        Quote(text: "今天就早点休息吧，明天会更好~", category: .fatigueCare),
        Quote(text: "你已经很努力了，请对自己好一点~", category: .fatigueCare),
        Quote(text: "累的时候吃点甜食，会开心一点~", category: .fatigueCare),
        Quote(text: "不管多忙都要按时吃饭睡觉哦~", category: .fatigueCare),
        Quote(text: "疲劳的时候就放慢脚步，没关系的~", category: .fatigueCare),
        Quote(text: "你的身体比任何工作都重要~", category: .fatigueCare),
        Quote(text: "今天也辛苦了，给自己一个大大的拥抱~", category: .fatigueCare),
        Quote(text: "记得睡个好觉，明天又是新的开始~", category: .fatigueCare),
        Quote(text: "不要忘了照顾自己的情绪和身体~", category: .fatigueCare),
        Quote(text: "累的时候就停下来，不要勉强自己~", category: .fatigueCare),
        Quote(text: "你是最重要的，好好爱自己~", category: .fatigueCare),
    ]
    
    // MARK: - 所有语录
    
    static let allQuotes: [Quote] = {
        var quotes: [Quote] = []
        quotes.append(contentsOf: morningQuotes)
        quotes.append(contentsOf: eveningQuotes)
        quotes.append(contentsOf: encouragementQuotes)
        quotes.append(contentsOf: healingQuotes)
        quotes.append(contentsOf: periodCareQuotes)
        quotes.append(contentsOf: fatigueCareQuotes)
        return quotes
    }()
    
    // MARK: - 获取语录方法
    
    /// 获取今日语录（基于日期，每天显示相同的语录）
    /// - Parameter category: 可选的分类过滤
    /// - Returns: 今日语录
    static func todayQuote(category: QuoteCategory? = nil) -> Quote {
        let quotes = category == nil ? allQuotes : allQuotes.filter { $0.category == category }
        guard !quotes.isEmpty else {
            return Quote(text: "今天也要加油哦~", category: .encouragement)
        }
        
        // 基于日期生成索引，确保每天显示相同的语录
        let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
        let index = dayOfYear % quotes.count
        return quotes[index]
    }
    
    /// 获取随机语录（排除最近使用过的）
    /// - Parameter recentIds: 最近使用过的语录ID列表
    /// - Returns: 随机语录
    static func randomQuote(excluding recentIds: [String] = []) -> Quote {
        var availableQuotes = allQuotes.filter { !recentIds.contains($0.id) }
        
        // 如果所有语录都被排除了，则重新使用所有语录
        if availableQuotes.isEmpty {
            availableQuotes = allQuotes
        }
        
        return availableQuotes.randomElement() ?? Quote(text: "今天也要加油哦~", category: .encouragement)
    }
    
    /// 获取指定分类的随机语录
    /// - Parameters:
    ///   - category: 语录分类
    ///   - excluding: 排除的语录ID列表
    /// - Returns: 随机语录
    static func randomQuote(category: QuoteCategory, excluding recentIds: [String] = []) -> Quote {
        let categoryQuotes = allQuotes.filter { $0.category == category }
        var availableQuotes = categoryQuotes.filter { !recentIds.contains($0.id) }
        
        if availableQuotes.isEmpty {
            availableQuotes = categoryQuotes
        }
        
        return availableQuotes.randomElement() ?? Quote(text: "今天也要加油哦~", category: category)
    }
    
    /// 根据当前时间和状态获取合适的语录
    /// - Parameter isInPeriod: 是否在经期中
    /// - Returns: 合适的语录
    static func contextualQuote(isInPeriod: Bool = false) -> Quote {
        let hour = Calendar.current.component(.hour, from: Date())
        
        if isInPeriod {
            return todayQuote(category: .periodCare)
        } else if hour >= 5 && hour < 10 {
            return todayQuote(category: .morning)
        } else if hour >= 21 || hour < 5 {
            return todayQuote(category: .evening)
        } else {
            // 白天随机返回鼓励或治愈类
            let categories: [QuoteCategory] = [.encouragement, .healing]
            let randomCategory = categories.randomElement() ?? .encouragement
            return todayQuote(category: randomCategory)
        }
    }
    
    /// 获取指定分类的所有语录
    /// - Parameter category: 语录分类
    /// - Returns: 该分类的所有语录
    static func quotes(for category: QuoteCategory) -> [Quote] {
        return allQuotes.filter { $0.category == category }
    }
}
