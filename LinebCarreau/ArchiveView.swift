import SwiftUI

struct ArchiveView: View {
    @EnvironmentObject private var store: LinebJouteStore
    @State private var selectedArchive: ArchivePeriod = .sevenDays
    @State private var selectedFilter: ArchiveFilter = .all

    var body: some View {
        MelScrollCanvas(title: L.s("Archive")) {
            hero
            archiveBody
        }
    }

    private enum ArchivePeriod: String, CaseIterable, Identifiable {
        case sevenDays
        case thirtyDays
        case season

        var id: String { rawValue }

        var title: String {
            switch self {
            case .sevenDays:
                return L.s("7D")
            case .thirtyDays:
                return L.s("30D")
            case .season:
                return L.s("Season")
            }
        }
    }

    private enum ArchiveFilter: String, CaseIterable, Identifiable {
        case all
        case scoring
        case premium

        var id: String { rawValue }

        var title: String {
            switch self {
            case .all:
                return L.s("All")
            case .scoring:
                return L.s("Scoring")
            case .premium:
                return L.s("Premium")
            }
        }
    }

    private var hero: some View {
        MelCard {
            Text(L.s("ARCHIVE"))
                .font(.caption.weight(.black))
                .foregroundStyle(BrandPalette.accent)
            Text(L.s("Recent duel form, sorted by time window."))
                .font(.system(size: 28, weight: .black, design: .rounded))
                .foregroundStyle(BrandPalette.text)
                .fixedSize(horizontal: false, vertical: true)
            Text(L.s("Use Archive to read recent production, premium finishes, and the shape of your latest canal sessions without mixing it into profile identity metrics."))
                .font(.subheadline)
                .foregroundStyle(BrandPalette.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var archiveBody: some View {
        let profiles = filteredProfiles
        let scoringCount = profiles.filter(\.isScoring).count
        let premiumCount = profiles.filter(\.isPremium).count

        return VStack(alignment: .leading, spacing: 12) {
            MelCard {
                Picker(L.s("Archive period"), selection: $selectedArchive) {
                    ForEach(ArchivePeriod.allCases) { period in
                        Text(period.title).tag(period)
                    }
                }
                .pickerStyle(.segmented)

                Picker(L.s("Archive filter"), selection: $selectedFilter) {
                    ForEach(ArchiveFilter.allCases) { filter in
                        Text(filter.title).tag(filter)
                    }
                }
                .pickerStyle(.segmented)

                HStack(spacing: 10) {
                    archiveMetric(value: "\(profiles.count)", label: L.s("passes"))
                    archiveMetric(value: "\(premiumCount)", label: L.s("premium"))
                    archiveMetric(
                        value: profiles.isEmpty ? "0%" : "\(Int((Double(scoringCount) / Double(profiles.count)) * 100))%",
                        label: L.s("clean")
                    )
                }

                Text(archiveSummaryText)
                    .font(.caption)
                    .foregroundStyle(BrandPalette.secondaryText)
            }

            MelCard {
                SectionTitle(
                    title: L.s("Form comparison"),
                    detail: L.s("Read whether this window is sharper, flatter, or more efficient than the previous one.")
                )

                HStack(spacing: 10) {
                    archiveMetric(value: comparisonDeltaText, label: L.s("vs prev"))
                    archiveMetric(value: bestWaterMoodText, label: L.s("best water"))
                    archiveMetric(value: topResultText, label: L.s("top finish"))
                }

                Text(comparisonInsightText)
                    .font(.caption)
                    .foregroundStyle(BrandPalette.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }

            MelCard {
                SectionTitle(
                    title: L.s("Session records"),
                    detail: L.s("Useful personal bests and markers that make the archive read like a training log.")
                )

                HStack(spacing: 10) {
                    archiveMetric(value: "\(bestScoreWindow)", label: L.s("best score"))
                    archiveMetric(value: "\(bestPremiumWindow)", label: L.s("best premium"))
                    archiveMetric(value: "\(longestScoringSequence)", label: L.s("best streak"))
                }

                Text(recordInsightText)
                    .font(.caption)
                    .foregroundStyle(BrandPalette.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }

            if profiles.isEmpty {
                MelCard {
                    Text(L.s("No logged passes in this window yet."))
                        .font(.headline)
                        .foregroundStyle(BrandPalette.text)
                    Text(L.s("Play a few duel runs and this archive will start reading like a recent form tracker."))
                        .font(.subheadline)
                        .foregroundStyle(BrandPalette.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            } else {
                ForEach(profiles.prefix(12)) { profile in
                    MelCard {
                        HStack(alignment: .center, spacing: 14) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(profile.result.tint.opacity(0.18))
                                    .frame(width: 52, height: 52)
                                Image(systemName: profile.result.systemImage)
                                    .foregroundStyle(profile.result.tint)
                            }

                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text(profile.result.title)
                                        .font(.headline)
                                        .foregroundStyle(BrandPalette.text)
                                    Spacer()
                                    Text(statusTitle(for: profile))
                                        .font(.caption.weight(.black))
                                        .foregroundStyle(statusColor(for: profile))
                                }

                                Text(profile.water.title)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(BrandPalette.accent)

                                Text(L.f("Speed %d • Angle %d • Stance %d", Int(profile.speed), Int(profile.angle), Int(profile.stance)))
                                    .font(.caption)
                                    .foregroundStyle(BrandPalette.secondaryText)

                                Text(profile.timestamp.formatted(date: .abbreviated, time: .shortened))
                                    .font(.caption2)
                                    .foregroundStyle(BrandPalette.mutedText)
                            }
                        }
                    }
                }
            }
        }
    }

    private func archiveMetric(value: String, label: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.headline.monospacedDigit().weight(.black))
                .foregroundStyle(BrandPalette.text)
            Text(label)
                .font(.caption2.weight(.black))
                .foregroundStyle(BrandPalette.secondaryText)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color.white.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var archiveProfiles: [DuelProfile] {
        let calendar = Calendar.current
        let now = Date()

        switch selectedArchive {
        case .sevenDays:
            guard let start = calendar.date(byAdding: .day, value: -7, to: now) else { return store.duelLog }
            return store.duelLog.filter { $0.timestamp >= start }
        case .thirtyDays:
            guard let start = calendar.date(byAdding: .day, value: -30, to: now) else { return store.duelLog }
            return store.duelLog.filter { $0.timestamp >= start }
        case .season:
            let year = calendar.component(.year, from: now)
            let month = calendar.component(.month, from: now)
            let seasonYear = month >= 6 ? year : year - 1
            let start = calendar.date(from: DateComponents(year: seasonYear, month: 6, day: 1)) ?? .distantPast
            return store.duelLog.filter { $0.timestamp >= start }
        }
    }

    private var filteredProfiles: [DuelProfile] {
        switch selectedFilter {
        case .all:
            return archiveProfiles
        case .scoring:
            return archiveProfiles.filter(\.isScoring)
        case .premium:
            return archiveProfiles.filter(\.isPremium)
        }
    }

    private var previousProfiles: [DuelProfile] {
        let calendar = Calendar.current
        let now = Date()

        switch selectedArchive {
        case .sevenDays:
            guard let currentStart = calendar.date(byAdding: .day, value: -7, to: now),
                  let previousStart = calendar.date(byAdding: .day, value: -14, to: now) else { return [] }
            return store.duelLog.filter { $0.timestamp >= previousStart && $0.timestamp < currentStart }
        case .thirtyDays:
            guard let currentStart = calendar.date(byAdding: .day, value: -30, to: now),
                  let previousStart = calendar.date(byAdding: .day, value: -60, to: now) else { return [] }
            return store.duelLog.filter { $0.timestamp >= previousStart && $0.timestamp < currentStart }
        case .season:
            let year = calendar.component(.year, from: now)
            let month = calendar.component(.month, from: now)
            let seasonYear = month >= 6 ? year : year - 1
            let currentStart = calendar.date(from: DateComponents(year: seasonYear, month: 6, day: 1)) ?? .distantPast
            guard let previousStart = calendar.date(byAdding: .year, value: -1, to: currentStart) else { return [] }
            return store.duelLog.filter { $0.timestamp >= previousStart && $0.timestamp < currentStart }
        }
    }

    private var archiveSummaryText: String {
        switch selectedArchive {
        case .sevenDays:
            return L.s("Last 7 days of duel activity with a bias toward recency and form.")
        case .thirtyDays:
            return L.s("A wider form window that helps you read consistency instead of one hot session.")
        case .season:
            return L.s("Season view tracks all stored passes since the June build-up to the summer calendar.")
        }
    }

    private var comparisonDeltaText: String {
        let delta = filteredProfiles.count - previousProfiles.count
        if delta > 0 { return "+\(delta)" }
        if delta < 0 { return "\(delta)" }
        return L.s("Even")
    }

    private var bestWaterMoodText: String {
        let best = Dictionary(grouping: filteredProfiles) { $0.water }
            .max { lhs, rhs in
                lhs.value.filter(\.isPremium).count < rhs.value.filter(\.isPremium).count
            }?.key
        return best?.shortTitle ?? L.s("None")
    }

    private var topResultText: String {
        filteredProfiles.max(by: { $0.result.points < $1.result.points })?.result.title ?? L.s("None")
    }

    private var bestScoreWindow: Int {
        filteredProfiles.map(\.result.points).max() ?? 0
    }

    private var bestPremiumWindow: Int {
        filteredProfiles.filter(\.isPremium).count
    }

    private var longestScoringSequence: Int {
        var best = 0
        var current = 0
        for profile in filteredProfiles.reversed() {
            if profile.isScoring {
                current += 1
                best = max(best, current)
            } else {
                current = 0
            }
        }
        return best
    }

    private var comparisonInsightText: String {
        let currentPremium = filteredProfiles.filter(\.isPremium).count
        let previousPremium = previousProfiles.filter(\.isPremium).count

        if filteredProfiles.isEmpty {
            return L.s("No archive insight yet. Complete more sessions to compare periods.")
        }

        if currentPremium > previousPremium {
            return L.s("This window is producing more decisive finishes than the previous one, which points to cleaner authority at impact.")
        }

        if filteredProfiles.count < previousProfiles.count {
            return L.s("Volume is lighter than the previous window. One more session would make the trend easier to trust.")
        }

        return L.s("The current window looks steady rather than explosive. Use it to read consistency before changing setup.")
    }

    private var recordInsightText: String {
        if filteredProfiles.isEmpty {
            return L.s("Records will appear once the archive has enough sessions to compare.")
        }

        if longestScoringSequence >= 4 {
            return L.s("Your best streak is turning into a real rhythm marker. That usually means stance is staying stable under repetition.")
        }

        return L.s("The strongest gains now likely come from upgrading one scoring pass into a cleaner knockdown finish.")
    }

    private func statusTitle(for profile: DuelProfile) -> String {
        if profile.result == .royalWake {
            return L.s("Elite")
        } else if profile.isPremium {
            return L.s("Win")
        } else if profile.isScoring {
            return L.s("Live")
        } else {
            return L.s("Reset")
        }
    }

    private func statusColor(for profile: DuelProfile) -> Color {
        if profile.result == .royalWake {
            return BrandPalette.success
        } else if profile.isPremium {
            return BrandPalette.accent
        } else if profile.isScoring {
            return Color.white
        } else {
            return BrandPalette.mutedText
        }
    }
}
