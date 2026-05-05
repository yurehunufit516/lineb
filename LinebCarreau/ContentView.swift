import SwiftUI

enum AppTab: Hashable {
    case club
    case duel
    case atlas
    case archive
    case profile
}

@MainActor
final class AppNavigationState: ObservableObject {
    @Published var selectedTab: AppTab = .club
    @Published var atlasTab: AtlasTab = .overview
}

struct ContentView: View {
    @StateObject private var store = LinebJouteStore()
    @StateObject private var navigation = AppNavigationState()
    @AppStorage("linebjoute.onboarding.completed") private var onboardingCompleted = false
    @AppStorage(AppLanguage.storageKey) private var selectedLanguageRawValue = AppLanguage.current.rawValue

    var body: some View {
        Group {
            if onboardingCompleted {
                TabView(selection: $navigation.selectedTab) {
                    HomeView()
                        .environmentObject(store)
                        .environmentObject(navigation)
                        .tabItem { Label(L.s("Club"), systemImage: "house.fill") }
                        .tag(AppTab.club)

                    TrainingView()
                        .environmentObject(store)
                        .environmentObject(navigation)
                        .tabItem { Label(L.s("Duel"), systemImage: "figure.fencing") }
                        .tag(AppTab.duel)

                    ExploreView()
                        .environmentObject(navigation)
                        .tabItem { Label(L.s("Atlas"), systemImage: "map.fill") }
                        .tag(AppTab.atlas)

                    ArchiveView()
                        .environmentObject(store)
                        .environmentObject(navigation)
                        .tabItem { Label(L.s("Archive"), systemImage: "clock.arrow.trianglehead.counterclockwise.rotate.90") }
                        .tag(AppTab.archive)

                    CultureView()
                        .environmentObject(store)
                        .environmentObject(navigation)
                        .tabItem { Label(L.s("Profile"), systemImage: "flag.fill") }
                        .tag(AppTab.profile)
                }
                .tint(BrandPalette.accent)
                .toolbarBackground(BrandPalette.background, for: .tabBar)
                .toolbarBackground(.visible, for: .tabBar)
                .toolbarColorScheme(.dark, for: .tabBar)
            } else {
                OnboardingView {
                    onboardingCompleted = true
                }
            }
        }
        .id(selectedLanguageRawValue)
        .preferredColorScheme(.dark)
    }
}
