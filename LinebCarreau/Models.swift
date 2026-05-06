import Foundation
import SwiftUI

enum WaterMood: String, CaseIterable, Identifiable, Codable {
    case canalGlass
    case harborWake
    case mistralChop
    case festivalLights

    var id: String { rawValue }

    var title: String {
        switch self {
        case .canalGlass: return L.s("Canal Glass")
        case .harborWake: return L.s("Harbor Wake")
        case .mistralChop: return L.s("Mistral Chop")
        case .festivalLights: return L.s("Festival Lights")
        }
    }

    var shortTitle: String {
        switch self {
        case .canalGlass: return L.s("GLS")
        case .harborWake: return L.s("WAK")
        case .mistralChop: return L.s("MST")
        case .festivalLights: return L.s("LGT")
        }
    }

    var note: String {
        switch self {
        case .canalGlass:
            return L.s("Flat water where pure balance and lance angle stay readable.")
        case .harborWake:
            return L.s("Residual ripples that test timing as the platform starts to chatter.")
        case .mistralChop:
            return L.s("Crosswind chop that punishes lazy footwork and loose shoulders.")
        case .festivalLights:
            return L.s("Night-event canal energy with spectacle, noise, and unstable rhythm.")
        }
    }

    var tuningBonus: Int {
        switch self {
        case .canalGlass: return 4
        case .harborWake: return 0
        case .mistralChop: return -4
        case .festivalLights: return 2
        }
    }
}

enum DuelResult: String, CaseIterable, Identifiable, Codable {
    case splash
    case brush
    case tilt
    case knockdown
    case royalWake

    var id: String { rawValue }

    var title: String {
        switch self {
        case .splash: return L.s("Splash")
        case .brush: return L.s("Brush")
        case .tilt: return L.s("Tilt")
        case .knockdown: return L.s("Knockdown")
        case .royalWake: return L.s("Royal Wake")
        }
    }

    var systemImage: String {
        switch self {
        case .splash: return "drop.fill"
        case .brush: return "wind"
        case .tilt: return "figure.fencing"
        case .knockdown: return "figure.fall"
        case .royalWake: return "crown.fill"
        }
    }

    var points: Int {
        switch self {
        case .splash: return 0
        case .brush: return 1
        case .tilt: return 3
        case .knockdown: return 6
        case .royalWake: return 9
        }
    }

    var note: String {
        switch self {
        case .splash:
            return L.s("Missed the body line and fed the canal.")
        case .brush:
            return L.s("Made contact, but without authority.")
        case .tilt:
            return L.s("Shifted the opponent enough to win pressure.")
        case .knockdown:
            return L.s("Clean platform victory with committed impact.")
        case .royalWake:
            return L.s("Festival-grade strike: balance held, rival gone, wake exploding.")
        }
    }

    var tint: Color {
        switch self {
        case .splash: return BrandPalette.mutedText
        case .brush: return BrandPalette.glow
        case .tilt: return BrandPalette.text
        case .knockdown: return BrandPalette.accent
        case .royalWake: return BrandPalette.success
        }
    }
}

struct DuelProfile: Identifiable, Codable, Equatable {
    let id: UUID
    let speed: Double
    let angle: Double
    let stance: Double
    let water: WaterMood
    let result: DuelResult
    let timestamp: Date

    init(
        id: UUID = UUID(),
        speed: Double,
        angle: Double,
        stance: Double,
        water: WaterMood,
        result: DuelResult,
        timestamp: Date = Date()
    ) {
        self.id = id
        self.speed = speed
        self.angle = angle
        self.stance = stance
        self.water = water
        self.result = result
        self.timestamp = timestamp
    }

    var isScoring: Bool {
        result != .splash
    }

    var isPremium: Bool {
        result == .knockdown || result == .royalWake
    }
}

enum ChallengeMetric: String, Codable {
    case totalPasses
    case scoringPasses
    case knockdowns
    case royalWakes
    case bestBalance
}

struct SessionChallenge: Identifiable, Codable, Equatable {
    let id: String
    let title: String
    let detail: String
    let metric: ChallengeMetric
    let goal: Int
    let reward: String
    let systemImage: String
}

struct FeatureCard: Identifiable {
    let id: String
    let title: String
    let detail: String
    let systemImage: String
}

struct AtlasArticle: Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let imageName: String
    let readTime: String
    let eyebrow: String
    let theme: AtlasArticleTheme
    let sections: [AtlasSection]
}

enum AtlasArticleTheme: String, CaseIterable, Identifiable {
    case heritage
    case tactics
    case festival

    var id: String { rawValue }

    var title: String {
        switch self {
        case .heritage:
            return L.s("Heritage")
        case .tactics:
            return L.s("Tactics")
        case .festival:
            return L.s("Festival")
        }
    }
}

struct AtlasSection: Identifiable {
    let id: String
    let title: String
    let body: String
}

struct AtlasStoryPanel: Identifiable {
    let id: String
    let eyebrow: String
    let title: String
    let detail: String
    let value: String
    let caption: String
    let imageName: String
}

struct AtlasFactStat: Identifiable {
    let id: String
    let label: String
    let value: String
    let detail: String
}

struct SeasonPulse: Identifiable {
    let id: String
    let month: String
    let intensity: Double
}

struct TechniqueReading: Identifiable {
    let id: String
    let mood: String
    let metric: String
    let value: Double
}

struct FestivalMilestone: Identifiable {
    let id: String
    let year: String
    let title: String
    let detail: String
}

struct QuickGuideItem: Identifiable {
    let id: String
    let title: String
    let detail: String
    let systemImage: String
}

struct CultureFact: Identifiable {
    let id: String
    let title: String
    let detail: String
}

struct AtlasDeskItem: Identifiable {
    let id: String
    let title: String
    let detail: String
    let value: String
    let systemImage: String
}

struct SignatureMetric: Identifiable {
    let id: String
    let title: String
    let value: String
    let detail: String
}

struct OnboardingPage: Identifiable {
    let id: String
    let eyebrow: String
    let title: String
    let detail: String
}
