import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: LinebJouteStore

    var body: some View {
        MelScrollCanvas(title: L.s("Club")) {
            briefingHeader
            overviewBand
            focusDeck
            identityDeck
        }
    }

    private var briefingHeader: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .center, spacing: 16) {
                BrandLogoImage()
                    .frame(width: 76, height: 76)

                VStack(alignment: .leading, spacing: 6) {
                    Text("LINEB JOUTE")
                        .font(.system(size: 14, weight: .black, design: .rounded))
                        .tracking(1.2)
                        .foregroundStyle(BrandPalette.accent)

                    Text(L.s("French Canal Duel Club"))
                        .font(.system(size: 24, weight: .black, design: .rounded))
                        .foregroundStyle(BrandPalette.text)

                    Text(L.s("A product about wake, balance, and public-water spectacle."))
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(BrandPalette.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            ZStack(alignment: .bottomLeading) {
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color.white.opacity(0.10), BrandPalette.background, BrandPalette.accentDeep],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(height: 214)

                VStack(alignment: .leading, spacing: 10) {
                    Text(L.s("Own the wake. Stay on the platform."))
                        .font(.system(size: 28, weight: .black, design: .rounded))
                        .foregroundStyle(BrandPalette.text)
                        .fixedSize(horizontal: false, vertical: true)

                    Text(L.s("Lineb turns joutes nautiques into an iPhone-native sports experience with duel training, heritage intel, and a profile that reads your style over time."))
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundStyle(Color.white.opacity(0.82))
                        .fixedSize(horizontal: false, vertical: true)

                    HStack(spacing: 10) {
                        headerChip(L.s("Duel simulator"))
                        headerChip(L.s("Atlas + charts"))
                        headerChip(L.s("Profile cards"))
                    }
                }
                .padding(18)
            }
        }
    }

    private var overviewBand: some View {
        HStack(spacing: 12) {
            statTile(title: L.s("Passes"), value: "\(store.totalPasses)")
            statTile(title: L.s("Knockdowns"), value: "\(store.knockdowns)")
            statTile(title: L.s("Poise"), value: "\(store.bestBalanceStreak)")
        }
    }

    private var focusDeck: some View {
        VStack(spacing: 12) {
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

            MelCard {
                HStack(alignment: .top, spacing: 16) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(L.s("Current banner"))
                            .font(.caption.weight(.black))
                            .foregroundStyle(BrandPalette.accent)
                        Text(store.signatureTitle)
                            .font(.system(size: 24, weight: .black, design: .rounded))
                            .foregroundStyle(BrandPalette.text)
                        Text(store.signatureNote)
                            .font(.subheadline)
                            .foregroundStyle(BrandPalette.secondaryText)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    Spacer()

                    VStack(spacing: 8) {
                        ringBadge(system: "flag.fill", tint: BrandPalette.accent)
                        Text("\(Int(store.scoringAccuracy * 100))%")
                            .font(.headline.monospacedDigit().weight(.black))
                            .foregroundStyle(BrandPalette.text)
                        Text(L.s("stable passes"))
                            .font(.caption)
                            .foregroundStyle(BrandPalette.secondaryText)
                    }
                }
            }
        }
    }

    private var identityDeck: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(
                title: L.s("Why Lineb feels different"),
                detail: L.s("A tighter product stack than a generic sports dashboard.")
            )

            ForEach(AppData.cards) { card in
                MelCard {
                    HStack(alignment: .top, spacing: 14) {
                        ringBadge(system: card.systemImage, tint: BrandPalette.accent)

                        VStack(alignment: .leading, spacing: 6) {
                            Text(card.title)
                                .font(.headline)
                                .foregroundStyle(BrandPalette.text)
                            Text(card.detail)
                                .font(.subheadline)
                                .foregroundStyle(BrandPalette.secondaryText)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
            }
        }
    }

    private func statTile(title: String, value: String) -> some View {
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
}
