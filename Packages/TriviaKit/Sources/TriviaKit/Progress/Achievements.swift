import Foundation

/// A goal with a Sparks reward, earned only by playing. Stamps (big moments
/// that grant titles and card corners) stay as they are; achievements sit
/// beside them with progress bars, and each is mirrored to Game Center.
public struct Achievement: Identifiable, Hashable, Sendable {
    public enum Group: String, CaseIterable, Sendable {
        case milestones, skill, fun

        public var title: String {
            switch self {
            case .milestones: "Milestones"
            case .skill: "Skill"
            case .fun: "Just for fun"
            }
        }
    }

    /// What the progress bar counts.
    public enum Metric: Hashable, Sendable {
        case roundsPlayed, correctAnswers, bestSurvival, bestSpeedRound
        case sparksSpent, categoriesPlayed, categoriesAtLevel5, powerUpKinds, friendsPlayed
        /// A one-off moment in a round or match: progress is 0 or 1.
        case moment
    }

    /// Saved on the device and part of the Game Center ID, so never rename.
    public let id: String
    public let group: Group
    public let name: String
    public let detail: String
    public let systemImage: String
    public let metric: Metric
    public let goal: Int
    public let sparks: Int
    /// Shown as "???" until earned.
    public let hidden: Bool

    public init(_ id: String, _ group: Group, _ name: String, _ detail: String, _ systemImage: String,
                _ metric: Metric = .moment, goal: Int = 1, sparks: Int, hidden: Bool = false) {
        self.id = id
        self.group = group
        self.name = name
        self.detail = detail
        self.systemImage = systemImage
        self.metric = metric
        self.goal = goal
        self.sparks = sparks
        self.hidden = hidden
    }

    /// The matching achievement in App Store Connect.
    public var gameCenterID: String { "com.abcapps.trivia.ach.\(id)" }
    /// Game Center points (App Store Connect allows 1,000 in total).
    public var gameCenterPoints: Int { max(sparks / 5, 5) }
}

public enum AchievementCatalog {
    public static let all: [Achievement] = milestones + skill + fun

    public static func item(_ id: String) -> Achievement? { all.first { $0.id == id } }

    public static func items(in group: Achievement.Group) -> [Achievement] { all.filter { $0.group == group } }

    // Bronze, silver and gold steps pay 25, 100 and 250.
    static let milestones: [Achievement] = [
        .init("rounds10", .milestones, "Warming Up", "Finish 10 rounds", "play.circle.fill",
              .roundsPlayed, goal: 10, sparks: 25),
        .init("rounds100", .milestones, "Quiz Regular", "Finish 100 rounds", "play.circle.fill",
              .roundsPlayed, goal: 100, sparks: 100),
        .init("rounds500", .milestones, "Trivia Lifer", "Finish 500 rounds", "infinity.circle.fill",
              .roundsPlayed, goal: 500, sparks: 250),
        .init("correct100", .milestones, "Know a Thing or Two", "Get 100 answers right", "checkmark.circle.fill",
              .correctAnswers, goal: 100, sparks: 25),
        .init("correct1000", .milestones, "Walking Encyclopedia", "Get 1,000 answers right", "book.circle.fill",
              .correctAnswers, goal: 1_000, sparks: 100),
        .init("correct5000", .milestones, "Human Search Engine", "Get 5,000 answers right", "brain.head.profile",
              .correctAnswers, goal: 5_000, sparks: 250),
        .init("survival10", .milestones, "Hanging On", "Reach 10 in Survival", "heart.circle.fill",
              .bestSurvival, goal: 10, sparks: 25),
        .init("survival25", .milestones, "Survivor", "Reach 25 in Survival", "heart.circle.fill",
              .bestSurvival, goal: 25, sparks: 100),
        .init("survival50", .milestones, "Unkillable", "Reach 50 in Survival", "shield.fill",
              .bestSurvival, goal: 50, sparks: 250),
        .init("speed10", .milestones, "Quick Draw", "Get 10 right in one Speed Round", "timer",
              .bestSpeedRound, goal: 10, sparks: 25),
        .init("speed20", .milestones, "Speed Freak", "Get 20 right in one Speed Round", "hare.fill",
              .bestSpeedRound, goal: 20, sparks: 100),
        .init("speed30", .milestones, "Blur", "Get 30 right in one Speed Round", "bolt.horizontal.fill",
              .bestSpeedRound, goal: 30, sparks: 250),
    ]

    static let skill: [Achievement] = [
        .init("photoFinish", .skill, "Photo Finish", "Answer right with under 1 second left", "stopwatch.fill",
              sparks: 50),
        .init("comeback", .skill, "Comeback Kid", "Miss the first 3, then get every other one right",
              "arrow.uturn.up.circle.fill", sparks: 75),
        .init("noHelp", .skill, "No Help Needed", "Perfect Classic round without power-ups", "hand.raised.fill",
              sparks: 100),
        .init("hardKnocks", .skill, "Hard Knocks", "Get 5 hard questions right in one round", "hammer.fill",
              sparks: 75),
    ]

    static let fun: [Achievement] = [
        .init("nightOwl", .fun, "Night Owl", "Finish a round between midnight and 4 AM", "moon.stars.fill",
              sparks: 25),
        .init("earlyBird", .fun, "Early Bird", "Play the Daily before 7 AM", "sunrise.fill", sparks: 25),
        .init("weekendWarrior", .fun, "Weekend Warrior", "Play the Daily on a Saturday and the Sunday after",
              "calendar.badge.checkmark", sparks: 50),
        .init("explorer", .fun, "Explorer", "Play 10 different categories", "map.fill",
              .categoriesPlayed, goal: 10, sparks: 50),
        .init("polymath", .fun, "Polymath", "Reach level 5 in five categories", "graduationcap.fill",
              .categoriesAtLevel5, goal: 5, sparks: 150),
        .init("toolbox", .fun, "Toolbox", "Use every kind of power-up", "wrench.and.screwdriver.fill",
              .powerUpKinds, goal: PowerUp.allCases.count, sparks: 50),
        .init("bigSpender", .fun, "Big Spender", "Spend 1,000 Sparks in the shops", "bag.fill",
              .sparksSpent, goal: 1_000, sparks: 50),
        .init("socialButterfly", .fun, "Social Butterfly", "Play 5 different friends", "person.3.fill",
              .friendsPlayed, goal: 5, sparks: 75),
        .init("nailBiter", .fun, "Nail-biter", "Beat a friend by 10 points or less", "exclamationmark.triangle.fill",
              sparks: 50),
        .init("oops", .fun, "Oops", "Miss 5 in a row. Happens to the best of us.", "tornado",
              sparks: 25, hidden: true),
    ]

    // MARK: Moments

    /// One-off achievements a finished friend match earned.
    public static func moments(afterMatch outcome: ChallengeOutcome, margin: Int?) -> Set<String> {
        guard outcome == .won, let margin, margin <= nailBiterMargin else { return [] }
        return ["nailBiter"]
    }

    /// Seconds left that count as a photo finish.
    public static let photoFinishSeconds = 1.0
    public static let nailBiterMargin = 10
    public static let hardKnocksCount = 5
    public static let oopsCount = 5

    /// One-off achievements a finished round earned. `date` is when it ended.
    static func moments(in session: GameSession, kind: RoundKind, at date: Date,
                        calendar: Calendar = .current) -> Set<String> {
        let results = session.results
        var ids: Set<String> = []
        if results.contains(where: { $0.correct && ($0.timeRemaining ?? .infinity) < photoFinishSeconds }) {
            ids.insert("photoFinish")
        }
        if results.count >= GameRules.questionsPerRound, results.prefix(3).allSatisfy({ !$0.correct }),
           results.dropFirst(3).allSatisfy(\.correct) {
            ids.insert("comeback")
        }
        if session.mode == .classic, results.count >= GameRules.questionsPerRound,
           session.correctCount == results.count, session.powerUpsUsed == 0 {
            ids.insert("noHelp")
        }
        if results.filter({ $0.correct && $0.question.difficulty == "hard" }).count >= hardKnocksCount {
            ids.insert("hardKnocks")
        }
        var misses = 0
        for r in results {
            misses = r.correct ? 0 : misses + 1
            if misses >= oopsCount { ids.insert("oops"); break }
        }
        let hour = calendar.component(.hour, from: date)
        if hour < 4 { ids.insert("nightOwl") }
        if case .daily = kind, hour < 7 { ids.insert("earlyBird") }
        return ids
    }
}

/// What the device remembers for achievements beyond `PlayerStats`.
public struct AchievementBook: Codable, Equatable, Sendable {
    /// Achievement id to when it was earned.
    public private(set) var unlocked: [String: Date] = [:]
    public internal(set) var sparksSpent = 0
    public internal(set) var categoriesPlayed: Set<String> = []
    /// `PowerUp` raw values the player has used.
    public internal(set) var powerUpKinds: Set<String> = []

    public init() {}

    public func isUnlocked(_ a: Achievement) -> Bool { unlocked[a.id] != nil }
    public func unlockedDate(_ a: Achievement) -> Date? { unlocked[a.id] }
    public var count: Int { unlocked.count }

    mutating func unlock(_ a: Achievement, at date: Date) -> Bool {
        guard unlocked[a.id] == nil else { return false }
        unlocked[a.id] = date
        return true
    }

    private enum CodingKeys: String, CodingKey { case unlocked, sparksSpent, categoriesPlayed, powerUpKinds }

    public init(from decoder: any Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        unlocked = try c.decodeIfPresent([String: Date].self, forKey: .unlocked) ?? [:]
        sparksSpent = try c.decodeIfPresent(Int.self, forKey: .sparksSpent) ?? 0
        categoriesPlayed = try c.decodeIfPresent(Set<String>.self, forKey: .categoriesPlayed) ?? []
        powerUpKinds = try c.decodeIfPresent(Set<String>.self, forKey: .powerUpKinds) ?? []
    }
}

extension PlayerProgress {
    /// How far along an achievement is, capped at its goal.
    public func achievementValue(_ a: Achievement) -> Int {
        let value: Int = switch a.metric {
        case .roundsPlayed: stats.roundsPlayed
        case .correctAnswers: stats.correctAnswers
        case .bestSurvival: stats.bestSurvival
        case .bestSpeedRound: stats.bestSpeedRound
        case .sparksSpent: achievements.sparksSpent
        case .categoriesPlayed: achievements.categoriesPlayed.union(masteryCorrect.keys).count
        case .categoriesAtLevel5: masteryCorrect.keys.filter { masteryLevel($0) >= 5 }.count
        case .powerUpKinds: achievements.powerUpKinds.count
        case .friendsPlayed: rivals.records.count
        case .moment: 0
        }
        return achievements.isUnlocked(a) ? a.goal : min(value, a.goal)
    }

    public func achievementProgress(_ a: Achievement) -> Double {
        Double(achievementValue(a)) / Double(max(a.goal, 1))
    }

    /// Unlocks everything now reached (plus any `moments`) and returns the
    /// new ones. Callers pay out their Sparks.
    public mutating func checkAchievements(moments: Set<String> = [], at date: Date = Date()) -> [Achievement] {
        var earned: [Achievement] = []
        for a in AchievementCatalog.all {
            let reached = a.metric == .moment ? moments.contains(a.id) : achievementValue(a) >= a.goal
            if reached, achievements.unlock(a, at: date) { earned.append(a) }
        }
        return earned
    }

    /// Sparks spent in either shop, for Big Spender.
    public mutating func noteSpent(_ sparks: Int) {
        achievements.sparksSpent += max(sparks, 0)
    }

    /// A power-up used in any round, for Toolbox.
    public mutating func noteUsed(_ powerUp: PowerUp) {
        achievements.powerUpKinds.insert(powerUp.rawValue)
    }

    /// Categories seen in a round (friend challenges too), for Explorer.
    public mutating func notePlayed(_ session: GameSession) {
        achievements.categoriesPlayed.formUnion(session.results.map(\.question.category))
    }
}

extension Day {
    /// 0 is Monday, 6 is Sunday (1970-01-01 was a Thursday).
    public var weekday: Int { ((ordinal + 3) % 7 + 7) % 7 }
}
