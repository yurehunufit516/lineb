import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: LinebJouteStore
    @EnvironmentObject private var navigation: AppNavigationState

    var body: some View {
        MelScrollCanvas(title: L.s("Club")) {
            commandHeader
            overviewBand
            focusGrid
            festivalAndGuide
            recentPassesDeck
        }
    }

    private var commandHeader: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .center, spacing: 16) {
                BrandLogoImage()
                    .frame(width: 76, height: 76)

                VStack(alignment: .leading, spacing: 6) {
                    Text("LINEB")
                        .font(.system(size: 14, weight: .black, design: .rounded))
                        .tracking(1.4)
                        .foregroundStyle(BrandPalette.accent)

                    Text(L.s("Club board"))
                        .font(.system(size: 24, weight: .black, design: .rounded))
                        .foregroundStyle(BrandPalette.text)

                    Text(L.s("Track the next duel session, recent form, and current water conditions from one place."))
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(BrandPalette.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            Button(action: openDuel) {
                MelCard {
                    HStack(alignment: .top, spacing: 16) {
                        VStack(alignment: .leading, spacing: 12) {
                            Text(L.s("Session command"))
                                .font(.caption.weight(.black))
                                .foregroundStyle(BrandPalette.accent)

                            Text(L.s("Ready for the next pass"))
                                .font(.system(size: 28, weight: .black, design: .rounded))
                                .foregroundStyle(BrandPalette.text)
                                .fixedSize(horizontal: false, vertical: true)

                            Text(L.s("Review water mood, predicted impact, and the control setup before opening Duel."))
                                .font(.subheadline)
                                .foregroundStyle(Color.white.opacity(0.82))
                                .fixedSize(horizontal: false, vertical: true)

                            HStack(spacing: 10) {
                                headerChip(L.s("Water read"))
                                headerChip(L.s("Control setup"))
                                headerChip(L.s("Challenge focus"))
                            }
                        }

                        Spacer(minLength: 0)
                    }

                    HStack(spacing: 12) {
                        compactInfoTile(
                            title: L.s("Water"),
                            value: store.selectedWater.title,
                            accent: BrandPalette.accent
                        )
                        compactInfoTile(
                            title: L.s("Prediction"),
                            value: store.predictedResult.title,
                            accent: store.predictedResult.tint
                        )
                        compactInfoTile(
                            title: L.s("Setup"),
                            value: "\(Int(store.boatSpeed)) / \(Int(store.lanceAngle)) / \(Int(store.deckStance))",
                            accent: BrandPalette.text
                        )
                    }
                }
            }
            .buttonStyle(.plain)
        }
    }

    private var overviewBand: some View {
        HStack(spacing: 12) {
            statTile(title: L.s("Passes"), value: "\(store.totalPasses)", action: openArchive)
            statTile(title: L.s("Knockdowns"), value: "\(store.knockdowns)", action: openArchive)
            statTile(title: L.s("Poise"), value: "\(store.bestBalanceStreak)", action: openProfile)
        }
    }

    private var focusGrid: some View {
        VStack(spacing: 12) {
            Button(action: openDuel) {
                MelCard {
                    HStack(alignment: .top, spacing: 16) {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(L.s("Tonight's active water"))
                                .font(.caption.weight(.black))
                                .foregroundStyle(BrandPalette.accent)

                            Text(store.selectedWater.title)
                                .font(.system(size: 24, weight: .black, design: .rounded))
                                .foregroundStyle(BrandPalette.text)

                            Text(store.selectedWater.note)
                                .font(.subheadline)
                                .foregroundStyle(BrandPalette.secondaryText)
                                .fixedSize(horizontal: false, vertical: true)

                            Text(waterFocusText)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(Color.white.opacity(0.78))
                                .fixedSize(horizontal: false, vertical: true)
                        }

                        Spacer()

                        VStack(alignment: .trailing, spacing: 8) {
                            Text(L.s("Predicted result"))
                                .font(.caption.weight(.bold))
                                .foregroundStyle(BrandPalette.secondaryText)
                            Text(store.predictedResult.title)
                                .font(.headline.weight(.black))
                                .foregroundStyle(store.predictedResult.tint)
                            Image(systemName: store.predictedResult.systemImage)
                                .font(.system(size: 34, weight: .black))
                                .foregroundStyle(store.predictedResult.tint)
                        }
                    }
                }
            }
            .buttonStyle(.plain)

            HStack(alignment: .top, spacing: 12) {
                Button(action: openDuel) {
                    MelCard {
                        Text(L.s("Training focus"))
                            .font(.caption.weight(.black))
                            .foregroundStyle(BrandPalette.accent)

                        Text(primaryFocusTitle)
                            .font(.title3.weight(.black))
                            .foregroundStyle(BrandPalette.text)

                        Text(primaryFocusDetail)
                            .font(.subheadline)
                            .foregroundStyle(BrandPalette.secondaryText)
                            .fixedSize(horizontal: false, vertical: true)

                        Divider()
                            .overlay(BrandPalette.accent.opacity(0.14))

                        metricRow(
                            label: L.s("Average angle"),
                            value: "\(Int(store.averageAngle))"
                        )
                        metricRow(
                            label: L.s("Average stance"),
                            value: "\(Int(store.averageStance))"
                        )
                    }
                }
                .buttonStyle(.plain)

                Button(action: openProfile) {
                    MelCard {
                        Text(L.s("Active challenge"))
                            .font(.caption.weight(.black))
                            .foregroundStyle(BrandPalette.accent)

                        Text(activeChallengeTitle)
                            .font(.title3.weight(.black))
                            .foregroundStyle(BrandPalette.text)

                        Text(activeChallengeDetail)
                            .font(.subheadline)
                            .foregroundStyle(BrandPalette.secondaryText)
                            .fixedSize(horizontal: false, vertical: true)

                        progressBadge(
                            value: "\(activeChallengeProgress)/\(activeChallengeGoal)",
                            label: L.s("Current progress")
                        )

                        Text(activeChallengeReward)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color.white.opacity(0.78))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var festivalAndGuide: some View {
        HStack(alignment: .top, spacing: 12) {
            Button(action: openAtlasOverview) {
                MelCard {
                    Text(L.s("Festival watch"))
                        .font(.caption.weight(.black))
                        .foregroundStyle(BrandPalette.accent)

                    Text(currentFestivalTitle)
                        .font(.title3.weight(.black))
                        .foregroundStyle(BrandPalette.text)

                    Text(currentFestivalDetail)
                        .font(.subheadline)
                        .foregroundStyle(BrandPalette.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)

                    metricRow(label: L.s("Season pulse"), value: currentSeasonValue)
                    metricRow(label: L.s("Best read"), value: currentSeasonCaption)
                }
            }
            .buttonStyle(.plain)

            Button(action: openAtlasOverview) {
                MelCard {
                    Text(L.s("Joute guide"))
                        .font(.caption.weight(.black))
                        .foregroundStyle(BrandPalette.accent)

                    Text(currentGuideTitle)
                        .font(.title3.weight(.black))
                        .foregroundStyle(BrandPalette.text)

                    Text(currentGuideDetail)
                        .font(.subheadline)
                        .foregroundStyle(BrandPalette.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)

                    metricRow(label: L.s("Key term"), value: currentGuideTitle)
                    metricRow(label: L.s("Use case"), value: currentGuideUseCase)
                }
            }
            .buttonStyle(.plain)
        }
    }

    private var recentPassesDeck: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(
                title: L.s("Recent passes"),
                detail: L.s("A compact match log for the latest canal attempts and their outcomes.")
            )

            if recentProfiles.isEmpty {
                Button(action: openDuel) {
                    MelCard {
                        Text(L.s("No passes recorded yet."))
                            .font(.headline)
                            .foregroundStyle(BrandPalette.text)

                        Text(L.s("Open Duel, launch the first five-pass run, and the latest results will appear here."))
                            .font(.subheadline)
                            .foregroundStyle(BrandPalette.secondaryText)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .buttonStyle(.plain)
            } else {
                ForEach(recentProfiles) { profile in
                    Button(action: openArchive) {
                        MelCard {
                            HStack(alignment: .top, spacing: 14) {
                                ringBadge(system: profile.result.systemImage, tint: profile.result.tint)

                                VStack(alignment: .leading, spacing: 6) {
                                    HStack {
                                        Text(profile.result.title)
                                            .font(.headline)
                                            .foregroundStyle(BrandPalette.text)

                                        Spacer()

                                        Text(profile.timestamp.formatted(date: .omitted, time: .shortened))
                                            .font(.caption)
                                            .foregroundStyle(BrandPalette.secondaryText)
                                    }

                                    Text(profile.water.title)
                                        .font(.subheadline.weight(.bold))
                                        .foregroundStyle(profile.result.tint)

                                    Text(L.f("Speed %d • Angle %d • Stance %d", Int(profile.speed), Int(profile.angle), Int(profile.stance)))
                                        .font(.subheadline)
                                        .foregroundStyle(BrandPalette.secondaryText)

                                    Text(profile.result.note)
                                        .font(.caption)
                                        .foregroundStyle(Color.white.opacity(0.74))
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var primaryFocusTitle: String {
        switch store.selectedWater {
        case .canalGlass:
            return L.s("Refine lance angle")
        case .harborWake:
            return L.s("Hold a calmer platform")
        case .mistralChop:
            return L.s("Protect stance first")
        case .festivalLights:
            return L.s("Stay composed under noise")
        }
    }

    private var primaryFocusDetail: String {
        switch store.selectedWater {
        case .canalGlass:
            return L.s("Flat water makes clean angle changes visible, so use this mood to chase sharper contact lines.")
        case .harborWake:
            return L.s("Harbor wake adds small disruptions. The best correction is patience through the knees and rear foot.")
        case .mistralChop:
            return L.s("When the canal gets rough, stable shoulders and planted recovery matter more than raw entry force.")
        case .festivalLights:
            return L.s("Festival rhythm rewards confidence, but the strongest results still come from body control before impact.")
        }
    }

    private var waterFocusText: String {
        switch store.selectedWater {
        case .canalGlass:
            return L.s("Best for reading whether angle changes are actually improving authority.")
        case .harborWake:
            return L.s("Useful for testing timing while the platform starts to move beneath you.")
        case .mistralChop:
            return L.s("Treat this as a stance discipline session, not a speed session.")
        case .festivalLights:
            return L.s("A strong choice when you want match-like pressure and louder visual rhythm.")
        }
    }

    private var activeChallengeTitle: String {
        store.activeChallenge?.title ?? L.s("No active challenge")
    }

    private var activeChallengeDetail: String {
        store.activeChallenge?.detail ?? L.s("Choose a festival card in Profile to track a focused session objective.")
    }

    private var activeChallengeReward: String {
        store.activeChallenge?.reward ?? L.s("No reward selected yet.")
    }

    private var activeChallengeProgress: Int {
        guard let challenge = store.activeChallenge else { return 0 }
        return min(store.challengeProgress(for: challenge), challenge.goal)
    }

    private var activeChallengeGoal: Int {
        store.activeChallenge?.goal ?? 0
    }

    private var recentProfiles: [DuelProfile] {
        Array(store.duelLog.prefix(3))
    }

    private var currentFestivalTitle: String {
        AppData.seasonDesk.first?.title ?? L.s("Festival watch unavailable")
    }

    private var currentFestivalDetail: String {
        AppData.seasonDesk.first?.detail ?? L.s("Season insight will appear here once Atlas content is available.")
    }

    private var currentSeasonValue: String {
        AppData.heritagePanels.last?.value ?? L.s("Peak")
    }

    private var currentSeasonCaption: String {
        AppData.seasonDesk.first?.value ?? L.s("Balance first")
    }

    private var currentGuideTitle: String {
        AppData.quickGuide.first?.title ?? L.s("Guide unavailable")
    }

    private var currentGuideDetail: String {
        AppData.quickGuide.first?.detail ?? L.s("Quick terms will appear here once Atlas content is available.")
    }

    private var currentGuideUseCase: String {
        AppData.quickGuide.first?.systemImage == "shield.fill" ? L.s("Protect impact") : L.s("Understand the platform")
    }

    private func statTile(title: String, value: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 6) {
                Text(title.uppercased())
                    .font(.caption2.weight(.black))
                    .foregroundStyle(BrandPalette.secondaryText)
                Text(value)
                    .font(.system(size: 28, weight: .black, design: .rounded))
                    .foregroundStyle(BrandPalette.text)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .background(Color.white.opacity(0.07))
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(Color.white.opacity(0.08), lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
    }

    private func compactInfoTile(title: String, value: String, accent: Color) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title)
                .font(.caption.weight(.bold))
                .foregroundStyle(Color.white.opacity(0.70))
            Text(value)
                .font(.system(size: 15, weight: .black, design: .rounded))
                .foregroundStyle(accent)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color.white.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func metricRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.caption.weight(.semibold))
                .foregroundStyle(BrandPalette.secondaryText)
            Spacer()
            Text(value)
                .font(.caption.weight(.black))
                .foregroundStyle(BrandPalette.text)
        }
    }

    private func progressBadge(value: String, label: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title2.monospacedDigit().weight(.black))
                .foregroundStyle(BrandPalette.text)
            Text(label)
                .font(.caption.weight(.bold))
                .foregroundStyle(BrandPalette.secondaryText)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color.white.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func headerChip(_ title: String) -> some View {
        Text(title)
            .font(.caption.weight(.bold))
            .foregroundStyle(BrandPalette.text)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color.white.opacity(0.08))
            .clipShape(Capsule())
    }

    private func ringBadge(system: String, tint: Color) -> some View {
        ZStack {
            Circle()
                .stroke(tint.opacity(0.30), lineWidth: 3)
                .frame(width: 52, height: 52)
            Circle()
                .fill(tint.opacity(0.10))
                .frame(width: 42, height: 42)
            Image(systemName: system)
                .font(.system(size: 18, weight: .black))
                .foregroundStyle(tint)
        }
    }

    private func openDuel() {
        navigation.selectedTab = .duel
    }

    private func openProfile() {
        navigation.selectedTab = .profile
    }

    private func openArchive() {
        navigation.selectedTab = .archive
    }

    private func openAtlasOverview() {
        navigation.atlasTab = .overview
        navigation.selectedTab = .atlas
    }
}
