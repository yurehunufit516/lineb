import SwiftUI

struct CultureView: View {
    @EnvironmentObject private var store: LinebJouteStore
    @State private var showingClearAlert = false
    @AppStorage(AppLanguage.storageKey) private var selectedLanguageRawValue = AppLanguage.current.rawValue

    var body: some View {
        MelScrollCanvas(title: L.s("Profile")) {
            profileHero
            metrics
            coachBoard
            challengeHub
            achievements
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
                title: L.s("Performance metrics"),
                detail: L.s("These numbers show how your duel style is taking shape over time.")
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
                title: L.s("Session goals"),
                detail: L.s("Keep your active challenge, progress, and profile in one place.")
            )

            if let active = store.activeChallenge {
                MelCard {
                    Text(L.s("Active goal"))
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

    private var coachBoard: some View {
        MelCard {
            SectionTitle(
                title: L.s("Coach board"),
                detail: L.s("A quick reading of what your current profile does well and where the next gain probably lives.")
            )

            HStack(spacing: 10) {
                metricBubble(value: bestWaterLabel, label: L.s("best water"))
                metricBubble(value: "\(store.bestBalanceStreak)", label: L.s("best streak"))
                metricBubble(value: topFinishLabel, label: L.s("top finish"))
            }

            Text(primaryCoachInsight)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(BrandPalette.text)
                .fixedSize(horizontal: false, vertical: true)

            Text(secondaryCoachInsight)
                .font(.caption)
                .foregroundStyle(BrandPalette.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var achievements: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(
                title: L.s("Career markers"),
                detail: L.s("Small milestones that show whether your profile is becoming stable, decisive, or ready for pressure.")
            )

            ForEach(careerMarkers, id: \.title) { marker in
                MelCard {
                    HStack(alignment: .top, spacing: 14) {
                        ZStack {
                            Circle()
                                .fill((marker.unlocked ? BrandPalette.accent : Color.white).opacity(0.10))
                                .frame(width: 44, height: 44)
                            Image(systemName: marker.systemImage)
                                .foregroundStyle(marker.unlocked ? BrandPalette.accent : BrandPalette.secondaryText)
                        }

                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(marker.title)
                                    .font(.headline)
                                    .foregroundStyle(BrandPalette.text)
                                Spacer()
                                Text(marker.unlocked ? L.s("Unlocked") : L.s("In progress"))
                                    .font(.caption.weight(.black))
                                    .foregroundStyle(marker.unlocked ? BrandPalette.success : BrandPalette.secondaryText)
                            }

                            Text(marker.detail)
                                .font(.subheadline)
                                .foregroundStyle(BrandPalette.secondaryText)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
            }
        }
    }

    private var resultBreakdown: some View {
        MelCard {
            Text(L.s("Duel outcomes"))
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
                title: L.s("Profile notes"),
                detail: L.s("Short notes that explain how Lineb reads sessions, style, and context.")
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

    private var bestWaterLabel: String {
        Dictionary(grouping: store.duelLog) { $0.water }
            .max { lhs, rhs in
                lhs.value.filter(\.isPremium).count < rhs.value.filter(\.isPremium).count
            }?.key.shortTitle ?? L.s("None")
    }

    private var topFinishLabel: String {
        store.duelLog.max(by: { $0.result.points < $1.result.points })?.result.title ?? L.s("None")
    }

    private var primaryCoachInsight: String {
        if store.totalPasses == 0 {
            return L.s("Start with a short duel session so the profile can establish a first style read.")
        }

        if store.bestBalanceStreak >= 5 {
            return L.s("Your platform discipline is already a strength. The next gain is turning that stability into more premium finishes.")
        }

        if store.premiumRate >= 0.3 {
            return L.s("You are already finding decisive contact often enough to build a strong pressure profile.")
        }

        return L.s("The biggest opening right now is cleaner angle control before impact, not more raw entry speed.")
    }

    private var secondaryCoachInsight: String {
        if store.averageStance >= store.averageSpeed {
            return L.s("Your body control is ahead of your aggression profile. That is a good base for more ambitious session modes.")
        }

        return L.s("Your setup is leaning faster than it is stable. Use Profile and Archive together to spot where posture starts to fall away.")
    }

    private var careerMarkers: [(title: String, detail: String, systemImage: String, unlocked: Bool)] {
        [
            (
                title: L.s("First clean session"),
                detail: L.s("Record at least five total passes so the app can establish a meaningful baseline."),
                systemImage: "figure.fencing",
                unlocked: store.totalPasses >= 5
            ),
            (
                title: L.s("Stable platform"),
                detail: L.s("Reach a best scoring streak of three or more to show repeatable balance."),
                systemImage: "figure.stand",
                unlocked: store.bestBalanceStreak >= 3
            ),
            (
                title: L.s("Decisive finisher"),
                detail: L.s("Land at least two premium outcomes to prove you can finish with authority."),
                systemImage: "crown.fill",
                unlocked: store.knockdowns >= 2
            )
        ]
    }
}
