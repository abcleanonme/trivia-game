@preconcurrency import GameKit
import TriviaKit

/// Mirrors Quizio's achievements to Game Center (IDs and setup in
/// docs/game-center-setup.md). The device is the source of truth; Game
/// Center just shows them, so a report that fails is tried again next time.
extension GameCenter {
    /// Reports any achievement whose progress went up since the last report.
    /// Cheap to call often: unchanged ones are skipped.
    func reportAchievements() {
        guard !isDemo, auth == .signedIn else { return }
        let progress = store.progress
        var changed: [(id: String, percent: Double)] = []
        for item in AchievementCatalog.all {
            // Hidden ones only appear once earned.
            let percent = item.hidden && !progress.achievements.isUnlocked(item)
                ? 0 : (progress.achievementProgress(item) * 100).rounded()
            guard percent > lastReportedPercent(item.gameCenterID) else { continue }
            changed.append((item.gameCenterID, percent))
        }
        guard !changed.isEmpty else { return }
        let reports = changed.map { c in
            let a = GKAchievement(identifier: c.id)
            a.percentComplete = c.percent
            a.showsCompletionBanner = c.percent >= 100
            return a
        }
        Task {
            do {
                try await GKAchievement.report(reports)
                for c in changed { setLastReportedPercent(c.percent, for: c.id) }
            } catch {
                // Not set up in App Store Connect yet, or offline: next time.
            }
        }
    }

    private func lastReportedPercent(_ gameCenterID: String) -> Double {
        defaults.double(forKey: "achievement.reported.\(gameCenterID)")
    }

    private func setLastReportedPercent(_ percent: Double, for gameCenterID: String) {
        defaults.set(percent, forKey: "achievement.reported.\(gameCenterID)")
    }
}
