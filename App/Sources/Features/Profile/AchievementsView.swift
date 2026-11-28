import SwiftUI
import TriviaKit

/// Every achievement with its progress, grouped, plus the stamps earned so far.
struct AchievementsView: View {
    @Environment(PlayerStore.self) private var store

    var body: some View {
        let p = store.progress
        let total = AchievementCatalog.all.count
        ScrollView {
            VStack(alignment: .leading, spacing: Space.xl) {
                AchievementsSummary(unlocked: p.achievements.count, total: total,
                                    sparks: AchievementCatalog.all.filter(p.achievements.isUnlocked).reduce(0) { $0 + $1.sparks })

                ForEach(Achievement.Group.allCases, id: \.self) { group in
                    VStack(alignment: .leading, spacing: Space.s) {
                        SectionLabel(group.title)
                        // Earned first, then closest to done.
                        let items = AchievementCatalog.items(in: group).sorted { a, b in
                            let (ua, ub) = (p.achievements.isUnlocked(a), p.achievements.isUnlocked(b))
                            if ua != ub { return ua }
                            return p.achievementProgress(a) > p.achievementProgress(b)
                        }
                        DividedCard(items, verticalPadding: 0) { item in
                            AchievementRow(item: item)
                        }
                    }
                }

                VStack(alignment: .leading, spacing: Space.s) {
                    SectionLabel("Stamps")
                    StampList(stamps: p.stamps)
                }
            }
            .padding(.horizontal, Theme.gutter)
            .padding(.top, Space.s)
            .padding(.bottom, Space.m)
            .readableWidth()
        }
        .themeBackground()
        .navigationTitle("Achievements")
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// "12 of 26 earned" with a bar, used on Profile and at the top of the list.
struct AchievementsSummary: View {
    let unlocked: Int
    let total: Int
    var sparks: Int?

    var body: some View {
        VStack(alignment: .leading, spacing: Space.s) {
            HStack(alignment: .firstTextBaseline) {
                Image(systemName: "trophy.fill").foregroundStyle(Theme.spark)
                    .shadow(color: Theme.shadow, radius: 0, x: 0.6, y: 0.6)
                    .accessibilityHidden(true)
                Text("\(unlocked) of \(total) earned").font(.headline)
                Spacer()
                if let sparks, sparks > 0 {
                    Text("+\(sparks.formatted()) Sparks").font(.footnote.bold()).foregroundStyle(Theme.muted)
                }
            }
            AchievementBar(value: total == 0 ? 0 : Double(unlocked) / Double(total))
        }
        .foregroundStyle(Theme.ink)
        .padding(Theme.cardPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
        .accessibilityElement(children: .combine)
    }
}

struct AchievementRow: View {
    let item: Achievement
    @Environment(PlayerStore.self) private var store

    var body: some View {
        let p = store.progress
        let earned = p.achievements.isUnlocked(item)
        let secret = item.hidden && !earned
        let value = p.achievementValue(item)
        HStack(alignment: .center, spacing: Space.m) {
            ZStack {
                Circle().fill(earned ? Theme.spark : Theme.line)
                Image(systemName: secret ? "questionmark" : item.systemImage)
                    .font(.headline)
                    .foregroundStyle(earned ? Theme.onSpark : Theme.muted)
            }
            .frame(width: 40, height: 40)
            .overlay(Circle().stroke(earned ? Theme.ink : .clear, lineWidth: 1.5))
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .firstTextBaseline) {
                    Text(secret ? "Hidden achievement" : item.name)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(earned ? Theme.ink : Theme.ink.opacity(0.85))
                    Spacer()
                    Text(earned ? "Earned" : "+\(item.sparks)")
                        .font(.caption.bold())
                        .foregroundStyle(earned ? Theme.correct : Theme.muted)
                }
                Text(secret ? "Keep playing to find this one." : item.detail)
                    .font(.caption)
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
                if !earned, item.goal > 1 {
                    HStack(spacing: Space.s) {
                        AchievementBar(value: p.achievementProgress(item))
                        Text("\(value.formatted())/\(item.goal.formatted())")
                            .font(.caption2.monospacedDigit())
                            .foregroundStyle(Theme.muted)
                    }
                }
            }
        }
        .padding(.vertical, Space.m)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText(earned: earned, secret: secret, value: value))
    }

    private func accessibilityText(earned: Bool, secret: Bool, value: Int) -> String {
        if secret { return "Hidden achievement, not earned yet" }
        var parts = [item.name, item.detail]
        if earned {
            parts.append("Earned")
        } else {
            if item.goal > 1 { parts.append("\(value) of \(item.goal)") }
            parts.append("\(item.sparks) Sparks")
        }
        return parts.joined(separator: ", ")
    }
}

struct StampList: View {
    let stamps: Set<Stamp>

    var body: some View {
        if stamps.isEmpty {
            Text("Stamps come from big moments: a perfect round, a 7-day Daily streak, level 5 in a category.")
                .font(.subheadline)
                .foregroundStyle(Theme.muted)
        } else {
            FlowLayout(spacing: 8) {
                ForEach(stamps.sorted { $0.name < $1.name }) { stamp in
                    Label(stamp.name, systemImage: stamp.systemImage)
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Theme.ink)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(Theme.pill.fill(Theme.card))
                        .overlay(Theme.pill.stroke(Theme.ink, lineWidth: 1.5))
                }
            }
        }
    }
}

struct AchievementBar: View {
    let value: Double

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Theme.line)
                Capsule().fill(Theme.accent).frame(width: geo.size.width * min(max(value, 0), 1))
            }
        }
        .frame(height: 6)
    }
}

#Preview {
    NavigationStack { AchievementsView() }.environment(PlayerStore.preview)
}
