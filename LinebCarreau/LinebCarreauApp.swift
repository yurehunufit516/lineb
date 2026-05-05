import LinebLaunchKit
import SwiftUI

@main
struct LinebJouteApp: App {
    var body: some Scene {
        WindowGroup {
            LinebLaunchEntry(
                config: LinebLaunchProfile.live,
                languageCode: AppLanguage.current.rawValue,
                requestReviewBeforeCheck: false
            ) {
                ContentView()
            }
        }
    }
}
