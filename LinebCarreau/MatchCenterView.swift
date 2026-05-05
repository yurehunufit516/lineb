import SwiftUI

struct MatchCenterView: View {
    @EnvironmentObject private var store: LinebJouteStore

    var body: some View {
        MelScrollCanvas(title: L.s("Festival Cards")) {
            MelHeader(
                eyebrow: L.s("Festival Cards"),
                title: L.s("Turn a canal night into a duel story instead of a dry score sheet."),
                subtitle: L.s("Choose a session card, understand the ritual, and let Duel Lab build the night's identity through real passes.")
            )

            activeChallenge
            progressStrip
            progressExplain
            challengeGrid
            ritualNote
        }
    }

    private var activeChallenge: some View {
        MelCard {
            Text(L.s("Active card"))
                .font(.headline)
                .foregroundStyle(BrandPalette.text)

            if let challenge = store.activeChallenge {
                HStack(alignment: .top, spacing: 12) {
                    MelBadge(systemName: challenge.systemImage)
                    VStack(alignment: .leading, spacing: 6) {
                        Text(challenge.title)
                            .font(.title3.weight(.black))
                            .foregroundStyle(BrandPalette.text)
                        Text(challenge.detail)
                            .font(.subheadline)
                            .foregroundStyle(BrandPalette.secondaryText)
                            .fixedSize(horizontal: false, vertical: true)
                        Text(L.f("Reward: %@", challenge.reward))
                            .font(.caption.weight(.bold))
                            .foregroundStyle(BrandPalette.accent)
                    }
                }
            }
        }
    }

    private var progressStrip: some View {
        HStack(spacing: 12) {
            MetricPill(value: "\(store.totalPasses)", label: L.s("passes"))
            MetricPill(value: "\(store.knockdowns)", label: L.s("down"))
            MetricPill(value: "\(store.royalWakes)", label: L.s("royal"))
            MetricPill(value: "\(store.bestBalanceStreak)", label: L.s("poise"))
        }
    }

    private var challengeGrid: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(
                title: L.s("Choose the night's ritual"),
                detail: L.s("These cards push the session toward poise, crowd energy, or hard knockdown intent instead of generic repetition.")
            )

            ForEach(AppData.challenges) { challenge in
                let progress = store.challengeProgress(for: challenge)
                let completed = store.completedChallenges.contains(challenge.id)

                Button {
                    store.activateChallenge(challenge)
                } label: {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text(challenge.title)
                                .font(.headline)
                            Spacer()
                            if completed {
                                Text(L.s("Completed"))
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(BrandPalette.success)
                            }
                        }
                        Text(challenge.detail)
                            .font(.subheadline)
                            .foregroundStyle(BrandPalette.secondaryText)
                            .multilineTextAlignment(.leading)
                        Text(metricDescription(for: challenge))
                            .font(.caption)
                            .foregroundStyle(BrandPalette.mutedText)
                        ProgressView(value: Double(min(progress, challenge.goal)), total: Double(challenge.goal))
                            .tint(BrandPalette.accent)
                        Text(L.f("Progress %d/%d", min(progress, challenge.goal), challenge.goal))
                            .font(.caption.weight(.bold))
                            .foregroundStyle(BrandPalette.accent)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 4)
                }
                .buttonStyle(.borderedProminent)
                .tint(store.activeChallengeID == challenge.id ? BrandPalette.panelSoft : BrandPalette.ink)
                .foregroundStyle(BrandPalette.text)
            }
        }
    }

    private var ritualNote: some View {
        MelCard {
            Text(L.s("How to use this screen"))
                .font(.headline)
                .foregroundStyle(BrandPalette.text)
            Text(L.s("Start here, choose one festival card, then move to Duel Lab and make real passes. The card system only advances from actual canal play, so the night's story feels earned."))
                .font(.subheadline)
                .foregroundStyle(BrandPalette.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var progressExplain: some View {
        MelCard {
            Text(L.s("How progress works"))
                .font(.headline)
                .foregroundStyle(BrandPalette.text)

            VStack(alignment: .leading, spacing: 8) {
                Text(L.s("1. Choose a festival card here."))
                Text(L.s("2. Go to Duel Lab and make real passes on the canal."))
                Text(L.s("3. Every pass updates metrics like knockdowns, royal wakes, and poise streaks."))
                Text(L.s("4. The selected card completes when its watched metric reaches the goal."))
            }
            .font(.subheadline)
            .foregroundStyle(BrandPalette.secondaryText)
            .frame(maxWidth: .infinity, alignment: .leading)

            if let challenge = store.activeChallenge {
                let progress = store.challengeProgress(for: challenge)
                Text(L.f("Active now: %@ is watching %@ and is currently at %d/%d.", challenge.title, metricTitle(for: challenge.metric).lowercased(), min(progress, challenge.goal), challenge.goal))
                    .font(.caption.weight(.bold))
                    .foregroundStyle(BrandPalette.accent)
            }
        }
    }

    private func metricTitle(for metric: ChallengeMetric) -> String {
        switch metric {
        case .totalPasses:
            return L.s("Total Passes")
        case .scoringPasses:
            return L.s("Scoring Passes")
        case .knockdowns:
            return L.s("Knockdowns")
        case .royalWakes:
            return L.s("Royal Wakes")
        case .bestBalance:
            return L.s("Best Balance Streak")
        }
    }

    private func metricDescription(for challenge: SessionChallenge) -> String {
        switch challenge.metric {
        case .totalPasses:
            return L.s("Counts every completed pass from Duel Lab.")
        case .scoringPasses:
            return L.s("Counts every pass better than Splash.")
        case .knockdowns:
            return L.s("Counts only Knockdown and Royal Wake outcomes.")
        case .royalWakes:
            return L.s("Counts only your cleanest festival-grade wins.")
        case .bestBalance:
            return L.s("Counts your longest productive run without a Splash reset.")
        }
    }
}
