import SwiftUI

struct CultureView: View {
    @EnvironmentObject private var store: LinebJouteStore
    @State private var showingClearAlert = false
    @AppStorage(AppLanguage.storageKey) private var selectedLanguageRawValue = AppLanguage.current.rawValue

    var body: some View {
        MelScrollCanvas(title: L.s("Profile")) {
            profileHero
            metrics
            challengeHub
            resultBreakdown
            settingsCard
            cultureFacts
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(L.s("Clear")) {
                    showingClearAlert = true
                }
            }
        }
        .alert(L.s("Clear all saved Lineb Joute data?"), isPresented: $showingClearAlert) {
            Button(L.s("Cancel"), role: .cancel) {}
            Button(L.s("Clear"), role: .destructive) {
                store.clearAllStats()
            }
        }
    }

    private var profileHero: some View {
        MelCard {
            Text(L.s("PROFILE"))
                .font(.caption.weight(.black))
                .foregroundStyle(BrandPalette.accent)
            Text(store.signatureTitle)
                .font(.system(size: 30, weight: .black, design: .rounded))
                .foregroundStyle(BrandPalette.text)
            Text(store.signatureNote)
                .font(.subheadline)
                .foregroundStyle(BrandPalette.secondaryText)
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 12) {
                metricBubble(value: "\(Int(store.scoringAccuracy * 100))%", label: L.s("stable"))
                metricBubble(value: "\(Int(store.premiumRate * 100))%", label: L.s("finish"))
                metricBubble(value: "\(store.bestBalanceStreak)", label: L.s("poise"))
            }
        }
    }

    private var metrics: some View {
        let items: [SignatureMetric] = [
            SignatureMetric(id: "scoring-rate", title: L.s("Stable-pass rate"), value: "\(Int(store.scoringAccuracy * 100))%", detail: L.s("Passes that stayed useful.")),
            SignatureMetric(id: "premium-rate", title: L.s("Knockdown rate"), value: "\(Int(store.premiumRate * 100))%", detail: L.s("Knockdown and Royal Wake frequency.")),
            SignatureMetric(id: "average-speed", title: L.s("Average speed"), value: "\(Int(store.averageSpeed))", detail: L.s("How aggressively you approach the duel.")),
            SignatureMetric(id: "average-stance", title: L.s("Average stance"), value: "\(Int(store.averageStance))", detail: L.s("How planted the body profile stays."))
        ]

        return VStack(alignment: .leading, spacing: 12) {
            SectionTitle(
                title: L.s("Banner metrics"),
                detail: L.s("These numbers describe duel style, not only total volume.")
            )

            ForEach(items) { item in
                MelCard {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(item.title)
                                .font(.headline)
                                .foregroundStyle(BrandPalette.text)
                            Text(item.detail)
                                .font(.caption)
                                .foregroundStyle(BrandPalette.secondaryText)
                        }
                        Spacer()
                        Text(item.value)
                            .font(.title3.monospacedDigit().weight(.black))
                            .foregroundStyle(BrandPalette.accent)
                    }
                }
            }
        }
    }

    private var challengeHub: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(
                title: L.s("Festival cards"),
                detail: L.s("Cards now live inside the profile so your goals and your style stay in one place.")
            )

            if let active = store.activeChallenge {
                MelCard {
                    Text(L.s("Active card"))
                        .font(.caption.weight(.black))
                        .foregroundStyle(BrandPalette.accent)
                    Text(active.title)
                        .font(.headline)
                        .foregroundStyle(BrandPalette.text)
                    Text(active.detail)
                        .font(.subheadline)
                        .foregroundStyle(BrandPalette.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                    ProgressView(
                        value: Double(min(store.challengeProgress(for: active), active.goal)),
                        total: Double(active.goal)
                    )
                    .tint(BrandPalette.accent)
                    Text(L.f("Progress %d/%d", min(store.challengeProgress(for: active), active.goal), active.goal))
                        .font(.caption.weight(.bold))
                        .foregroundStyle(BrandPalette.accent)
                }
            }

            ForEach(AppData.challenges) { challenge in
                let progress = store.challengeProgress(for: challenge)
                let completed = store.completedChallenges.contains(challenge.id)

                Button {
                    store.activateChallenge(challenge)
                } label: {
                    MelCard {
                        HStack(alignment: .top, spacing: 14) {
                            ZStack {
                                Circle()
                                    .fill(BrandPalette.accent.opacity(0.10))
                                    .frame(width: 46, height: 46)
                                Image(systemName: challenge.systemImage)
                                    .foregroundStyle(BrandPalette.accent)
                            }

                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text(challenge.title)
                                        .font(.headline)
                                        .foregroundStyle(BrandPalette.text)
                                    Spacer()
                                    if completed {
                                        Text(L.s("Done"))
                                            .font(.caption.weight(.black))
                                            .foregroundStyle(BrandPalette.success)
                                    }
                                }

                                Text(challenge.detail)
                                    .font(.subheadline)
                                    .foregroundStyle(BrandPalette.secondaryText)
                                    .fixedSize(horizontal: false, vertical: true)

                                ProgressView(value: Double(min(progress, challenge.goal)), total: Double(challenge.goal))
                                    .tint(BrandPalette.accent)

                                Text(L.f("Reward: %@", challenge.reward))
                                    .font(.caption)
                                    .foregroundStyle(BrandPalette.secondaryText)
                            }
                        }
                    }
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var resultBreakdown: some View {
        MelCard {
            Text(L.s("Wake language"))
                .font(.headline)
                .foregroundStyle(BrandPalette.text)

            ForEach(DuelResult.allCases) { result in
                HStack {
                    Image(systemName: result.systemImage)
                        .foregroundStyle(result.tint)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(result.title)
                            .foregroundStyle(BrandPalette.text)
                        Text(result.note)
                            .font(.caption)
                            .foregroundStyle(BrandPalette.secondaryText)
                    }
                    Spacer()
                    Text("\(store.resultCounts[result, default: 0])")
                        .font(.headline.monospacedDigit())
                        .foregroundStyle(BrandPalette.text)
                }
            }
        }
    }

    private var settingsCard: some View {
        MelCard {
            Text(L.s("Settings"))
                .font(.headline)
                .foregroundStyle(BrandPalette.text)

            VStack(alignment: .leading, spacing: 10) {
                Text(L.s("App language"))
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(BrandPalette.secondaryText)

                Picker(L.s("App language"), selection: $selectedLanguageRawValue) {
                    ForEach(AppLanguage.allCases) { language in
                        Text(language.displayName).tag(language.rawValue)
                    }
                }
                .pickerStyle(.segmented)

                Text(L.s("Choose the language used inside Lineb Joute without changing your iPhone system language."))
                    .font(.caption)
                    .foregroundStyle(BrandPalette.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var cultureFacts: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(
                title: L.s("Why the app is shaped this way"),
                detail: L.s("Short reminders of the design principles behind the product.")
            )

            ForEach(AppData.cultureFacts) { fact in
                MelCard {
                    Text(fact.title)
                        .font(.headline)
                        .foregroundStyle(BrandPalette.text)
                    Text(fact.detail)
                        .font(.subheadline)
                        .foregroundStyle(BrandPalette.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    private func metricBubble(value: String, label: String) -> some View {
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
}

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
