import SwiftUI

struct ArchiveView: View {
    @EnvironmentObject private var store: LinebJouteStore
    @State private var selectedArchive: ArchivePeriod = .sevenDays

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
        let profiles = archiveProfiles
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
