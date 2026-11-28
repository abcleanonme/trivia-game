import Foundation
import Testing
@testable import TriviaKit

private func question(_ n: Int, category: String = "Science", difficulty: String? = nil) -> Question {
    Question(category: category, prompt: "Prompt \(n)", choices: ["A", "B", "C", "D"],
             correctIndex: 0, difficulty: difficulty)
}

/// Plays a session, answering right where `pattern` is true. `wait` is how
/// long to sit on each question before answering.
private func play(_ session: inout GameSession, _ pattern: [Bool], wait: Double = 0) {
    for right in pattern {
        guard session.phase == .asking else { break }
        if wait > 0 { session.tick(by: wait) }
        session.answer(right ? 0 : 1)
        session.advance()
    }
}

private func round(_ pattern: [Bool], difficulty: String? = nil, category: String = "Science",
                   wait: Double = 0) -> GameSession {
    var s = GameSession(questions: pattern.indices.map { question($0, category: category, difficulty: difficulty) })
    play(&s, pattern, wait: wait)
    return s
}

private func at(hour: Int) -> Date {
    Calendar.current.date(bySettingHour: hour, minute: 30, second: 0, of: Date())!
}

private let noon = at(hour: 12)

@Suite struct AchievementTests {
    @Test func catalogIsSane() {
        let ids = AchievementCatalog.all.map(\.id)
        #expect(Set(ids).count == ids.count)
        // App Store Connect: at most 100 achievements and 1,000 points.
        #expect(ids.count <= 100)
        #expect(AchievementCatalog.all.reduce(0) { $0 + $1.gameCenterPoints } <= 1_000)
        for a in AchievementCatalog.all {
            #expect(a.goal >= 1 && a.sparks > 0, "\(a.id)")
            #expect((1...100).contains(a.gameCenterPoints), "\(a.id)")
            #expect(a.gameCenterID.allSatisfy { $0.isLetter || $0.isNumber || $0 == "." }, "\(a.id)")
        }
    }

    @Test func milestonesUnlockOnceAndPaySparks() {
        var p = PlayerProgress()
        var earned: [String] = []
        var bonus = 0
        for _ in 0..<10 {
            let r = p.record(round(Array(repeating: true, count: 10)), kind: .solo, at: noon)
            earned += r.newAchievements.map(\.id)
            bonus += r.achievementSparks
        }
        #expect(earned.contains("rounds10"))
        #expect(earned.contains("correct100"))
        #expect(earned.filter { $0 == "noHelp" }.count == 1)
        #expect(bonus == earned.compactMap(AchievementCatalog.item).reduce(0) { $0 + $1.sparks })
        let r = p.record(round(Array(repeating: true, count: 10)), kind: .solo, at: noon)
        #expect(!r.newAchievements.map(\.id).contains("rounds10"))
    }

    @Test func achievementSparksArePaidWithTheRound() {
        var p = PlayerProgress()
        let s = round(Array(repeating: true, count: 10))
        let r = p.record(s, kind: .solo, at: noon)
        #expect(r.newAchievements.map(\.id) == ["noHelp"])
        #expect(r.sparks == s.sparksEarned + 100)
    }

    @Test func progressIsCappedAtTheGoal() {
        var p = PlayerProgress()
        p.stats.roundsPlayed = 40
        let warmUp = AchievementCatalog.item("rounds10")!
        let regular = AchievementCatalog.item("rounds100")!
        #expect(p.achievementValue(warmUp) == 10)
        #expect(p.achievementProgress(regular) == 0.4)
        // Older players get what they already reached.
        #expect(p.checkAchievements().map(\.id) == ["rounds10"])
    }

    @Test func comebackKid() {
        var p = PlayerProgress()
        let r = p.record(round([false, false, false] + Array(repeating: true, count: 7)), kind: .solo, at: noon)
        #expect(r.newAchievements.map(\.id).contains("comeback"))
        var q = PlayerProgress()
        let miss = q.record(round([false, false, false, true, false] + Array(repeating: true, count: 5)),
                            kind: .solo, at: noon)
        #expect(!miss.newAchievements.map(\.id).contains("comeback"))
    }

    @Test func photoFinish() {
        var p = PlayerProgress()
        var s = GameSession(questions: (0..<10).map { question($0) })
        s.tick(by: GameRules.questionTime - 0.5)
        s.answer(0)
        let r = p.record(s, kind: .solo, at: noon)
        #expect(r.newAchievements.map(\.id).contains("photoFinish"))
    }

    @Test func hardKnocksNeedsHardQuestions() {
        var p = PlayerProgress()
        let easy = p.record(round(Array(repeating: true, count: 6), difficulty: "easy"), kind: .solo, at: noon)
        #expect(!easy.newAchievements.map(\.id).contains("hardKnocks"))
        let hard = p.record(round(Array(repeating: true, count: 6), difficulty: "hard"), kind: .solo, at: noon)
        #expect(hard.newAchievements.map(\.id).contains("hardKnocks"))
    }

    @Test func oopsIsHiddenAndForFiveMissesInARow() {
        #expect(AchievementCatalog.item("oops")!.hidden)
        var p = PlayerProgress()
        let r = p.record(round([true] + Array(repeating: false, count: 5) + [true, true, true, true]),
                         kind: .solo, at: noon)
        #expect(r.newAchievements.map(\.id).contains("oops"))
    }

    @Test func timeOfDay() {
        var p = PlayerProgress()
        let late = p.record(round([true, false]), kind: .solo, at: at(hour: 2))
        #expect(late.newAchievements.map(\.id) == ["nightOwl"])
        // Early Bird is for the Daily only.
        var q = PlayerProgress()
        let solo = q.record(round([true]), kind: .solo, at: at(hour: 6))
        #expect(!solo.newAchievements.map(\.id).contains("earlyBird"))
        let daily = q.record(round([true]), kind: .daily(Day(year: 2026, month: 12, day: 2)), at: at(hour: 6))
        #expect(daily.newAchievements.map(\.id).contains("earlyBird"))
    }

    @Test func weekendWarrior() {
        let saturday = Day(year: 2026, month: 12, day: 5)
        #expect(saturday.weekday == 5)
        var p = PlayerProgress()
        let sat = p.record(round([true]), kind: .daily(saturday), at: noon)
        #expect(!sat.newAchievements.map(\.id).contains("weekendWarrior"))
        let sun = p.record(round([true]), kind: .daily(saturday + 1), at: noon)
        #expect(sun.newAchievements.map(\.id).contains("weekendWarrior"))
    }

    @Test func explorerCountsCategories() {
        var p = PlayerProgress()
        for (i, c) in ["Art", "Books", "Food", "Games", "History", "Music", "Nature", "Space", "Sports"].enumerated() {
            _ = p.record(round([i.isMultiple(of: 2)], category: c), kind: .solo, at: noon)
        }
        #expect(!p.achievements.isUnlocked(AchievementCatalog.item("explorer")!))
        let r = p.record(round([false], category: "TV"), kind: .solo, at: noon)
        #expect(r.newAchievements.map(\.id).contains("explorer"))
    }

    @Test func toolboxAndBigSpender() {
        var p = PlayerProgress()
        for powerUp in PowerUp.allCases.dropLast() { p.noteUsed(powerUp) }
        #expect(p.checkAchievements().isEmpty)
        p.noteUsed(PowerUp.allCases.last!)
        p.noteSpent(999)
        #expect(p.checkAchievements().map(\.id) == ["toolbox"])
        p.noteSpent(1)
        #expect(p.checkAchievements().map(\.id) == ["bigSpender"])
    }

    @Test func nailBiterOnlyForCloseWins() {
        #expect(AchievementCatalog.moments(afterMatch: .won, margin: 10) == ["nailBiter"])
        #expect(AchievementCatalog.moments(afterMatch: .won, margin: 11).isEmpty)
        #expect(AchievementCatalog.moments(afterMatch: .lost, margin: 2).isEmpty)
        #expect(AchievementCatalog.moments(afterMatch: .won, margin: nil).isEmpty)
    }

    @Test func socialButterfly() {
        var p = PlayerProgress()
        for i in 0..<5 { p.recordMatch(.lost, against: "f\(i)", name: "F\(i)", matchID: "m\(i)") }
        #expect(p.checkAchievements().map(\.id) == ["socialButterfly"])
    }

    @Test func savedAndOlderSavesStillLoad() throws {
        var p = PlayerProgress()
        p.noteSpent(40)
        _ = p.record(round(Array(repeating: true, count: 10)), kind: .solo, at: noon)
        let data = try JSONEncoder().encode(p)
        let back = try JSONDecoder().decode(PlayerProgress.self, from: data)
        #expect(back.achievements == p.achievements)
        #expect(back.achievements.sparksSpent == 40)
        let old = try JSONDecoder().decode(PlayerProgress.self, from: Data("{}".utf8))
        #expect(old.achievements.count == 0)
    }
}
