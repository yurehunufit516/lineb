import AnalyticsKit
import SwiftUI

@main
struct LinebJouteApp: App {
    var body: some Scene {
        WindowGroup {
            AnalyticsEntry(
                config: LinebAnalyticsConfig.live,
                languageCode: AppLanguage.current.rawValue,
                requestReviewBeforeCheck: false
            ) {
                ContentView()
            }
        }
    }
}
