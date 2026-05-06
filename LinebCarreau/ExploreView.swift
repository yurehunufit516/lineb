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

private enum AtlasArticleFilter: String, CaseIterable, Identifiable {
    case all
    case saved
    case heritage
    case tactics
    case festival

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all:
            return L.s("All")
        case .saved:
            return L.s("Saved")
        case .heritage:
            return L.s("Heritage")
        case .tactics:
            return L.s("Tactics")
        case .festival:
            return L.s("Festival")
        }
    }
}

struct ExploreView: View {
    @EnvironmentObject private var navigation: AppNavigationState
    @AppStorage("linebjoute.atlas.saved") private var savedArticlesRawValue = ""

    @State private var selectedArticleFilter: AtlasArticleFilter = .all
    @State private var articleSearchText = ""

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

            HStack(spacing: 10) {
                atlasHeroMetric(value: "\(AppData.atlasArticles.count)", label: L.s("articles"))
                atlasHeroMetric(value: "\(savedArticleIDs.count)", label: L.s("saved"))
                atlasHeroMetric(value: AppData.quickGuide.first?.title ?? L.s("Guide"), label: L.s("guide"))
            }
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
            atlasTools
            factGrid
            heritagePanels
            seasonChart
            techniqueChart
            seasonDesk
            guideGrid
            milestones
        }
    }

    private var atlasTools: some View {
        MelCard {
            SectionTitle(
                title: L.s("Knowledge tools"),
                detail: L.s("Use Atlas like a working reference: jump into saved reads, open themed articles, or scan glossary basics before a duel run.")
            )

            HStack(spacing: 10) {
                atlasHeroMetric(value: "\(savedArticleIDs.count)", label: L.s("saved"))
                atlasHeroMetric(value: currentArticleThemeCountText, label: L.s("theme"))
                atlasHeroMetric(value: AppData.quickGuide.count == 0 ? "0" : "\(AppData.quickGuide.count)", label: L.s("terms"))
            }

            if let featured = featuredArticle {
                Button {
                    navigation.atlasTab = .articles
                    if savedArticleIDs.contains(featured.id) {
                        selectedArticleFilter = .saved
                    } else {
                        selectedArticleFilter = filter(for: featured.theme)
                    }
                    articleSearchText = ""
                } label: {
                    HStack(alignment: .top, spacing: 14) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(L.s("Continue reading"))
                                .font(.caption.weight(.black))
                                .foregroundStyle(BrandPalette.accent)
                            Text(featured.title)
                                .font(.headline)
                                .foregroundStyle(BrandPalette.text)
                            Text(featured.subtitle)
                                .font(.subheadline)
                                .foregroundStyle(BrandPalette.secondaryText)
                                .fixedSize(horizontal: false, vertical: true)
                        }

                        Spacer(minLength: 0)

                        Text(featured.readTime)
                            .font(.caption.weight(.bold))
                            .foregroundStyle(Color.white)
                    }
                    .padding(14)
                    .background(Color.white.opacity(0.04))
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                }
                .buttonStyle(.plain)
            }

            HStack(spacing: 12) {
                atlasToolButton(
                    title: L.s("Open articles"),
                    detail: L.s("Browse the full article library."),
                    systemImage: "text.page.fill"
                ) {
                    navigation.atlasTab = .articles
                    selectedArticleFilter = .all
                }

                atlasToolButton(
                    title: L.s("Saved reads"),
                    detail: L.s("Jump straight to your saved Atlas pieces."),
                    systemImage: "bookmark.fill"
                ) {
                    navigation.atlasTab = .articles
                    selectedArticleFilter = .saved
                }
            }
        }
    }

    private var articleLibrary: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(
                title: L.s("Atlas articles"),
                detail: L.s("Full reading pieces collected in one place so heritage, tactics, and festival context are easy to revisit.")
            )

            articleSearchCard
            articleFilterChips

            if filteredArticles.isEmpty {
                MelCard {
                    Text(L.s("No articles match this search yet."))
                        .font(.headline)
                        .foregroundStyle(BrandPalette.text)
                    Text(L.s("Try a broader term like Sète, lance, or festival, or switch back to All articles."))
                        .font(.subheadline)
                        .foregroundStyle(BrandPalette.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            } else {
                ForEach(filteredArticles) { article in
                    NavigationLink {
                        AtlasArticleView(
                            article: article,
                            isSaved: savedArticleIDs.contains(article.id),
                            onToggleSave: { toggleSaved(article.id) }
                        )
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
                                    HStack(spacing: 8) {
                                        Text(article.eyebrow)
                                            .font(.caption.weight(.black))
                                            .foregroundStyle(BrandPalette.accent)

                                        Text(article.theme.title)
                                            .font(.caption2.weight(.black))
                                            .foregroundStyle(Color.black)
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 4)
                                            .background(Color.white.opacity(0.90))
                                            .clipShape(Capsule())
                                    }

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
                                    Button {
                                        toggleSaved(article.id)
                                    } label: {
                                        Image(systemName: savedArticleIDs.contains(article.id) ? "bookmark.fill" : "bookmark")
                                            .font(.headline.weight(.black))
                                            .foregroundStyle(savedArticleIDs.contains(article.id) ? BrandPalette.accent : BrandPalette.secondaryText)
                                            .frame(width: 34, height: 34)
                                            .background(Color.white.opacity(0.06))
                                            .clipShape(Circle())
                                    }
                                    .buttonStyle(.plain)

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
    }

    private var articleSearchCard: some View {
        MelCard {
            Text(L.s("Article finder"))
                .font(.headline)
                .foregroundStyle(BrandPalette.text)

            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(BrandPalette.secondaryText)

                TextField(L.s("Search Atlas by history, tactics, gear, or festival"), text: $articleSearchText)
                    .textInputAutocapitalization(.never)
                    .disableAutocorrection(true)
                    .foregroundStyle(BrandPalette.text)

                if !articleSearchText.isEmpty {
                    Button {
                        articleSearchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(BrandPalette.secondaryText)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(Color.white.opacity(0.06))
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

            Text(L.s("Search works across article titles, subtitles, and section text so useful reads are fast to find during review or training."))
                .font(.caption)
                .foregroundStyle(BrandPalette.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var articleFilterChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(AtlasArticleFilter.allCases) { filter in
                    Button {
                        selectedArticleFilter = filter
                    } label: {
                        Text(filter.title)
                            .font(.caption.weight(.black))
                            .foregroundStyle(selectedArticleFilter == filter ? Color.black : BrandPalette.text)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .background(selectedArticleFilter == filter ? BrandPalette.accent : Color.white.opacity(0.06))
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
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

    private var filteredArticles: [AtlasArticle] {
        AppData.atlasArticles.filter { article in
            articleMatchesFilter(article) && articleMatchesSearch(article)
        }
    }

    private var savedArticleIDs: Set<String> {
        let ids = savedArticlesRawValue
            .split(separator: ",")
            .map { String($0) }
            .filter { !$0.isEmpty }
        return Set(ids)
    }

    private var featuredArticle: AtlasArticle? {
        if let saved = AppData.atlasArticles.first(where: { savedArticleIDs.contains($0.id) }) {
            return saved
        }

        return AppData.atlasArticles.first
    }

    private var currentArticleThemeCountText: String {
        switch selectedArticleFilter {
        case .all:
            return L.s("All")
        case .saved:
            return "\(savedArticleIDs.count)"
        case .heritage:
            return "\(AppData.atlasArticles.filter { $0.theme == .heritage }.count)"
        case .tactics:
            return "\(AppData.atlasArticles.filter { $0.theme == .tactics }.count)"
        case .festival:
            return "\(AppData.atlasArticles.filter { $0.theme == .festival }.count)"
        }
    }

    private func articleMatchesFilter(_ article: AtlasArticle) -> Bool {
        switch selectedArticleFilter {
        case .all:
            return true
        case .saved:
            return savedArticleIDs.contains(article.id)
        case .heritage:
            return article.theme == .heritage
        case .tactics:
            return article.theme == .tactics
        case .festival:
            return article.theme == .festival
        }
    }

    private func articleMatchesSearch(_ article: AtlasArticle) -> Bool {
        let query = articleSearchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return true }

        let haystack = ([article.title, article.subtitle, article.eyebrow] + article.sections.flatMap { [$0.title, $0.body] })
            .joined(separator: " ")
            .folding(options: .diacriticInsensitive, locale: .current)
            .lowercased()

        return haystack.contains(
            query
                .folding(options: .diacriticInsensitive, locale: .current)
                .lowercased()
        )
    }

    private func toggleSaved(_ articleID: String) {
        var ids = savedArticleIDs
        if ids.contains(articleID) {
            ids.remove(articleID)
        } else {
            ids.insert(articleID)
        }
        savedArticlesRawValue = ids.sorted().joined(separator: ",")
    }

    private func filter(for theme: AtlasArticleTheme) -> AtlasArticleFilter {
        switch theme {
        case .heritage:
            return .heritage
        case .tactics:
            return .tactics
        case .festival:
            return .festival
        }
    }

    private func atlasHeroMetric(value: String, label: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.headline.monospacedDigit().weight(.black))
                .foregroundStyle(BrandPalette.text)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            Text(label)
                .font(.caption2.weight(.black))
                .foregroundStyle(BrandPalette.secondaryText)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color.white.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func atlasToolButton(title: String, detail: String, systemImage: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 10) {
                Image(systemName: systemImage)
                    .font(.headline.weight(.black))
                    .foregroundStyle(BrandPalette.accent)
                Text(title)
                    .font(.headline)
                    .foregroundStyle(BrandPalette.text)
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(BrandPalette.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .background(Color.white.opacity(0.04))
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

private struct AtlasArticleView: View {
    let article: AtlasArticle
    let isSaved: Bool
    let onToggleSave: () -> Void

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
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 6) {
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

                    Spacer(minLength: 0)

                    Button(action: onToggleSave) {
                        VStack(spacing: 6) {
                            Image(systemName: isSaved ? "bookmark.fill" : "bookmark")
                                .font(.headline.weight(.black))
                            Text(isSaved ? L.s("Saved") : L.s("Save"))
                                .font(.caption2.weight(.black))
                        }
                        .foregroundStyle(isSaved ? BrandPalette.accent : BrandPalette.text)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .background(Color.white.opacity(0.06))
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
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
