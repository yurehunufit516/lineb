import SwiftUI

struct ContentView: View {
    @StateObject private var store = LinebJouteStore()
    @AppStorage("linebjoute.onboarding.completed") private var onboardingCompleted = false
    @AppStorage(AppLanguage.storageKey) private var selectedLanguageRawValue = AppLanguage.current.rawValue

    var body: some View {
        Group {
            if onboardingCompleted {
                TabView {
                    HomeView()
                        .environmentObject(store)
                        .tabItem { Label(L.s("Club"), systemImage: "house.fill") }

                    TrainingView()
                        .environmentObject(store)
                        .tabItem { Label(L.s("Duel"), systemImage: "figure.fencing") }

                    ExploreView()
                        .tabItem { Label(L.s("Atlas"), systemImage: "map.fill") }

                    ArchiveView()
                        .environmentObject(store)
                        .tabItem { Label(L.s("Archive"), systemImage: "clock.arrow.trianglehead.counterclockwise.rotate.90") }

                    CultureView()
                        .environmentObject(store)
                        .tabItem { Label(L.s("Profile"), systemImage: "flag.fill") }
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
