import SwiftUI

#if canImport(UIKit)
public struct LinebLaunchStart: View {
    public let config: LinebLaunchConfig
    public let languageCode: String
    @State private var isChecking = false
    @State private var statusMessage: String?
    @State private var activeExperience: ActiveLinebLaunchDestination?

    public init(config: LinebLaunchConfig, languageCode: String = Locale.current.identifier) {
        self.config = config
        self.languageCode = languageCode
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Open Lineb", systemImage: "arrow.up.forward.app")
                .font(.headline)
                .foregroundStyle(LinebLaunchTheme.accent)

            Text("Continue to the best available Lineb experience.")
                .font(.subheadline)
                .foregroundStyle(LinebLaunchTheme.secondaryText)
                .fixedSize(horizontal: false, vertical: true)

            Button {
                Task { await checkAndOpen() }
            } label: {
                HStack {
                    if isChecking {
                        ProgressView()
                            .tint(LinebLaunchTheme.navy)
                    }
                    Text(isChecking ? "Opening..." : "Continue")
                        .font(.headline)
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(LinebLaunchTheme.accent)
            .foregroundStyle(LinebLaunchTheme.navy)
            .disabled(isChecking)

            if let statusMessage {
                Text(statusMessage)
                    .font(.footnote)
                    .foregroundStyle(LinebLaunchTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(LinebLaunchTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .fullScreenCover(item: $activeExperience) { item in
            NavigationStack {
                LinebLaunchDestination(config: item.config)
            }
        }
    }

    @MainActor
    private func checkAndOpen() async {
        isChecking = true
        statusMessage = nil
        defer { isChecking = false }

        do {
            let client = LinebLaunchClient(config: config)
            let response = try await client.checkAccess(languageCode: languageCode)

            guard response.enabled else {
                return
            }

            guard let url = response.url else {
                return
            }

            activeExperience = ActiveLinebLaunchDestination(config: config.withResolvedURL(url))
        } catch {
            statusMessage = "Online content is unavailable right now. The app will stay on the local experience."
        }
    }
}
#endif

public struct ActiveLinebLaunchDestination: Identifiable {
    public let id = UUID()
    public let config: LinebLaunchConfig

    public init(config: LinebLaunchConfig) {
        self.config = config
    }
}
