import Charts
import SwiftUI

enum AtlasTab: String, CaseIterable, Identifiable {
    case overview
    case articles

    var id: String { rawValue }

    var title: String {
        switch self {
        case .overview:
            return L.s("Overview")
        case .articles:
            return L.s("Articles")
        }
    }
}

struct ExploreView: View {
    @EnvironmentObject private var navigation: AppNavigationState

    var body: some View {
        MelScrollCanvas(title: L.s("Atlas")) {
            hero
            atlasTabPicker

            switch navigation.atlasTab {
            case .overview:
                overviewContent
            case .articles:
                articleLibrary
            }
        }
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(L.s("ATLAS"))
                .font(.caption.weight(.black))
                .foregroundStyle(BrandPalette.accent)

            Text(L.s("Useful heritage, practical language, and performance readings around French water jousting."))
                .font(.system(size: 28, weight: .black, design: .rounded))
                .foregroundStyle(BrandPalette.text)
                .fixedSize(horizontal: false, vertical: true)

            Text(L.s("Atlas is built to make the sport clearer: where it comes from, what the gear means, when the season peaks, and how the water changes technique."))
                .font(.subheadline)
                .foregroundStyle(BrandPalette.secondaryText)
                .fixedSize(horizontal: false, vertical: true)

            Image("JouteCanalPoster")
                .resizable()
                .scaledToFill()
                .frame(height: 200)
                .frame(maxWidth: .infinity)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        }
    }

    private var atlasTabPicker: some View {
        HStack(spacing: 10) {
            ForEach(AtlasTab.allCases) { tab in
                Button {
                    navigation.atlasTab = tab
                } label: {
                    Text(tab.title)
                        .font(.subheadline.weight(.black))
                        .foregroundStyle(navigation.atlasTab == tab ? Color.black : BrandPalette.text)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(navigation.atlasTab == tab ? BrandPalette.accent : Color.white.opacity(0.06))
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var overviewContent: some View {
        VStack(alignment: .leading, spacing: 24) {
            factGrid
            heritagePanels
            seasonChart
            techniqueChart
            seasonDesk
            guideGrid
            milestones
        }
    }

    private var articleLibrary: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(
                title: L.s("Atlas articles"),
                detail: L.s("Full reading pieces collected in one place so heritage, tactics, and festival context are easy to revisit.")
            )

            ForEach(AppData.atlasArticles) { article in
                NavigationLink {
                    AtlasArticleView(article: article)
                } label: {
                    MelCard {
                        Image(article.imageName)
                            .resizable()
                            .scaledToFill()
                            .frame(height: 172)
                            .frame(maxWidth: .infinity)
                            .clipped()
                            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))

                        HStack(alignment: .top, spacing: 12) {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(article.eyebrow)
                                    .font(.caption.weight(.black))
                                    .foregroundStyle(BrandPalette.accent)
                                Text(article.title)
                                    .font(.headline)
                                    .foregroundStyle(BrandPalette.text)
                                Text(article.subtitle)
                                    .font(.subheadline)
                                    .foregroundStyle(BrandPalette.secondaryText)
                                    .fixedSize(horizontal: false, vertical: true)
                            }

                            Spacer(minLength: 0)

                            VStack(alignment: .trailing, spacing: 8) {
                                Text(article.readTime)
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(Color.white)

                                Text(L.f("%d sections", article.sections.count))
                                    .font(.caption2.weight(.semibold))
                                    .foregroundStyle(BrandPalette.secondaryText)
                            }
                        }

                        HStack {
                            Text(L.s("Open article"))
                                .font(.caption.weight(.black))
                                .foregroundStyle(Color.black)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(BrandPalette.accent)
                                .clipShape(Capsule())

                            Spacer()
                        }
                    }
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var factGrid: some View {
        let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

        return LazyVGrid(columns: columns, spacing: 12) {
            ForEach(AppData.atlasFacts) { fact in
                MelCard {
                    Text(fact.label.uppercased())
                        .font(.caption2.weight(.black))
                        .foregroundStyle(BrandPalette.secondaryText)
                    Text(fact.value)
                        .font(.system(size: 28, weight: .black, design: .rounded))
                        .foregroundStyle(BrandPalette.accent)
                    Text(fact.detail)
                        .font(.caption)
                        .foregroundStyle(BrandPalette.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    private var seasonChart: some View {
        MelCard {
            SectionTitle(
                title: L.s("Sète season pulse"),
                detail: L.s("A practical reading of how tournament intensity rises through the summer cycle.")
            )

            Chart(AppData.seasonPulse) { item in
                BarMark(
                    x: .value("Month", item.month),
                    y: .value("Intensity", item.intensity)
                )
                .foregroundStyle(BrandPalette.accent.gradient)
                .cornerRadius(8)
            }
            .chartYAxis(.hidden)
            .chartXAxis {
                AxisMarks(values: .automatic) { _ in
                    AxisValueLabel()
                        .foregroundStyle(Color.white)
                }
            }
            .frame(height: 180)

            Text(L.s("Use this as an atmosphere guide: August is the prestige peak, while June and September feel more transitional."))
                .font(.caption)
                .foregroundStyle(BrandPalette.secondaryText)
        }
    }

    private var heritagePanels: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(
                title: L.s("Heritage spotlights"),
                detail: L.s("Three anchors that explain why the sport feels ceremonial, local, and physically demanding.")
            )

            ForEach(AppData.heritagePanels) { item in
                MelCard {
                    Image(item.imageName)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 148)
                        .frame(maxWidth: .infinity)
                        .clipped()
                        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))

                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(item.eyebrow)
                                .font(.caption.weight(.black))
                                .foregroundStyle(BrandPalette.accent)
                            Text(item.title)
                                .font(.headline)
                                .foregroundStyle(BrandPalette.text)
                            Text(item.detail)
                                .font(.subheadline)
                                .foregroundStyle(BrandPalette.secondaryText)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 4) {
                            Text(item.value)
                                .font(.system(size: 24, weight: .black, design: .rounded))
                                .foregroundStyle(BrandPalette.accent)
                            Text(item.caption)
                                .font(.caption)
                                .multilineTextAlignment(.trailing)
                                .foregroundStyle(BrandPalette.secondaryText)
                                .frame(width: 90, alignment: .trailing)
                        }
                    }
                }
            }
        }
    }

    private var techniqueChart: some View {
        MelCard {
            SectionTitle(
                title: L.s("Technique emphasis by water mood"),
                detail: L.s("An in-app training reading of which skills matter most as conditions change.")
            )

            Chart(AppData.techniqueReadings) { item in
                BarMark(
                    x: .value("Mood", item.mood),
                    y: .value("Value", item.value)
                )
                .foregroundStyle(by: .value("Metric", item.metric))
                .position(by: .value("Metric", item.metric))
                .cornerRadius(6)
            }
            .chartForegroundStyleScale([
                L.s("Stance"): BrandPalette.accent,
                L.s("Angle"): Color.white,
                L.s("Speed"): BrandPalette.success
            ])
            .frame(height: 220)

            Text(L.s("Flat water rewards angle clarity. Chop demands more stance. Festival nights tolerate a touch more speed if the body stays composed."))
                .font(.caption)
                .foregroundStyle(BrandPalette.secondaryText)
        }
    }

    private var guideGrid: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(
                title: L.s("Quick guide"),
                detail: L.s("Core terms worth understanding before you watch or simulate a duel.")
            )

            ForEach(AppData.quickGuide) { item in
                MelCard {
                    HStack(alignment: .top, spacing: 14) {
                        ZStack {
                            Circle()
                                .fill(BrandPalette.accent.opacity(0.10))
                                .frame(width: 48, height: 48)
                            Image(systemName: item.systemImage)
                                .font(.system(size: 18, weight: .black))
                                .foregroundStyle(BrandPalette.accent)
                        }

                        VStack(alignment: .leading, spacing: 4) {
                            Text(item.title)
                                .font(.headline)
                                .foregroundStyle(BrandPalette.text)
                            Text(item.detail)
                                .font(.subheadline)
                                .foregroundStyle(BrandPalette.secondaryText)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
            }
        }
    }

    private var seasonDesk: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(
                title: L.s("Season desk"),
                detail: L.s("Quick notes that read like match prep: what to watch, what spikes in summer, and which signals point to clean wins.")
            )

            ForEach(AppData.seasonDesk) { item in
                MelCard {
                    HStack(alignment: .top, spacing: 14) {
                        ZStack {
                            Circle()
                                .fill(BrandPalette.accent.opacity(0.10))
                                .frame(width: 46, height: 46)
                            Image(systemName: item.systemImage)
                                .font(.headline.weight(.black))
                                .foregroundStyle(BrandPalette.accent)
                        }

                        VStack(alignment: .leading, spacing: 5) {
                            Text(item.title)
                                .font(.headline)
                                .foregroundStyle(BrandPalette.text)
                            Text(item.detail)
                                .font(.subheadline)
                                .foregroundStyle(BrandPalette.secondaryText)
                                .fixedSize(horizontal: false, vertical: true)
                        }

                        Spacer()

                        Text(item.value)
                            .font(.caption.weight(.black))
                            .foregroundStyle(Color.black)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 8)
                            .background(BrandPalette.accent)
                            .clipShape(Capsule())
                    }
                }
            }
        }
    }

    private var milestones: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(
                title: L.s("Historical timeline"),
                detail: L.s("Useful anchors for understanding how the sport moved from tradition into modern organization.")
            )

            ForEach(AppData.milestones) { item in
                MelCard {
                    HStack(alignment: .top, spacing: 14) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.year)
                                .font(.system(size: 22, weight: .black, design: .rounded))
                                .foregroundStyle(BrandPalette.accent)
                            Rectangle()
                                .fill(BrandPalette.accent.opacity(0.65))
                                .frame(width: 2, height: 28)
                                .padding(.leading, 2)
                        }

                        VStack(alignment: .leading, spacing: 4) {
                            Text(item.title)
                                .font(.headline)
                                .foregroundStyle(BrandPalette.text)
                            Text(item.detail)
                                .font(.subheadline)
                                .foregroundStyle(BrandPalette.secondaryText)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
            }
        }
    }
}

private struct AtlasArticleView: View {
    let article: AtlasArticle

    var body: some View {
        MelScrollCanvas(title: article.title) {
            Image(article.imageName)
                .resizable()
                .scaledToFill()
                .frame(height: 220)
                .frame(maxWidth: .infinity)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))

            MelCard {
                Text(article.eyebrow)
                    .font(.caption.weight(.black))
                    .foregroundStyle(BrandPalette.accent)
                Text(article.title)
                    .font(.title2.weight(.black))
                    .foregroundStyle(BrandPalette.text)
                Text(article.readTime)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Color.white)
                Text(article.subtitle)
                    .font(.subheadline)
                    .foregroundStyle(BrandPalette.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }

            ForEach(article.sections) { section in
                MelCard {
                    Text(section.title)
                        .font(.headline)
                        .foregroundStyle(BrandPalette.text)
                    Text(section.body)
                        .font(.subheadline)
                        .foregroundStyle(BrandPalette.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }
}
