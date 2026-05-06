import Foundation

enum AppData {
    static var cards: [FeatureCard] {
        [
            FeatureCard(
                id: "duel-lab",
                title: L.s("Duel Lab"),
                detail: L.s("A canal-side simulator focused on launch rhythm, impact line, and platform balance."),
                systemImage: "figure.fencing"
            ),
            FeatureCard(
                id: "banner-profile",
                title: L.s("Style Profile"),
                detail: L.s("Read how your pace, balance, and finishing quality evolve over time."),
                systemImage: "flag.fill"
            ),
            FeatureCard(
                id: "festival-cards",
                title: L.s("Session Goals"),
                detail: L.s("Choose focused goals that turn each duel run into a distinct training objective."),
                systemImage: "rectangle.stack.fill"
            ),
            FeatureCard(
                id: "atlas-intel",
                title: L.s("Atlas Intel"),
                detail: L.s("Atlas combines heritage, practical terms, and visual analytics around the sport."),
                systemImage: "chart.bar.xaxis"
            )
        ]
    }

    static var challenges: [SessionChallenge] {
        [
            SessionChallenge(
                id: "canal-poise",
                title: L.s("Canal Poise"),
                detail: L.s("Hold three productive passes in sequence without a splash reset."),
                metric: .bestBalance,
                goal: 3,
                reward: L.s("Unlock the Canal Poise ribbon."),
                systemImage: "dot.scope"
            ),
            SessionChallenge(
                id: "harbor-break",
                title: L.s("Harbor Break"),
                detail: L.s("Force two clean knockdowns before the crowd settles."),
                metric: .knockdowns,
                goal: 2,
                reward: L.s("Unlock the Harbor Break crest."),
                systemImage: "figure.fall"
            ),
            SessionChallenge(
                id: "night-parade",
                title: L.s("Night Parade"),
                detail: L.s("Complete five scoring passes in one session pattern."),
                metric: .scoringPasses,
                goal: 5,
                reward: L.s("Unlock the Night Parade card."),
                systemImage: "sparkles"
            ),
            SessionChallenge(
                id: "royal-stand",
                title: L.s("Royal Stand"),
                detail: L.s("Land one festival-grade strike while staying planted on the platform."),
                metric: .royalWakes,
                goal: 1,
                reward: L.s("Unlock the Royal Stand banner."),
                systemImage: "crown.fill"
            )
        ]
    }

    static var atlasFacts: [AtlasFactStat] {
        [
            AtlasFactStat(id: "sete", label: L.s("Sète debut"), value: "1666", detail: L.s("First recorded tournament at the port inauguration.")),
            AtlasFactStat(id: "ffjsn", label: L.s("Federation"), value: "1899", detail: L.s("FFJSN presents the sport under a national structure.")),
            AtlasFactStat(id: "season", label: L.s("Main season"), value: L.s("Jun-Sep"), detail: L.s("Sète summer tournaments run across the warm-season calendar.")),
            AtlasFactStat(id: "leagues", label: L.s("Regional leagues"), value: "4", detail: L.s("FFJSN groups several regional methods of joute."))
        ]
    }

    static var heritagePanels: [AtlasStoryPanel] {
        [
            AtlasStoryPanel(
                id: "port-1666",
                eyebrow: L.s("ORIGIN"),
                title: L.s("Port Inauguration, 1666"),
                detail: L.s("Sète ties its sporting identity to the inauguration of the port, where a ceremonial tournament becomes the city's defining reference point."),
                value: "1666",
                caption: L.s("The symbolic date most visitors and local guides return to first."),
                imageName: "JouteCanalPoster"
            ),
            AtlasStoryPanel(
                id: "federal-1899",
                eyebrow: L.s("STRUCTURE"),
                title: L.s("National structure, 1899"),
                detail: L.s("Federation history matters because it turns local ritual into a codified sport with leagues, calendars, and recognized methods."),
                value: "1899",
                caption: L.s("A shift from inherited practice toward organized competition."),
                imageName: "JouteTacticsPoster"
            ),
            AtlasStoryPanel(
                id: "saint-louis",
                eyebrow: L.s("PRESTIGE"),
                title: L.s("Saint-Louis as the pressure test"),
                detail: L.s("In practical terms, Saint-Louis is where spectacle, crowd density, and reputation meet. It is the calendar moment every strong profile wants to survive."),
                value: L.s("Peak"),
                caption: L.s("Useful when reading why August carries a different emotional weight."),
                imageName: "JouteFestivalPoster"
            )
        ]
    }

    static var seasonPulse: [SeasonPulse] {
        [
            SeasonPulse(id: "may", month: L.s("May"), intensity: 1),
            SeasonPulse(id: "jun", month: L.s("Jun"), intensity: 6),
            SeasonPulse(id: "jul", month: L.s("Jul"), intensity: 8),
            SeasonPulse(id: "aug", month: L.s("Aug"), intensity: 10),
            SeasonPulse(id: "sep", month: L.s("Sep"), intensity: 4)
        ]
    }

    static var techniqueReadings: [TechniqueReading] {
        [
            TechniqueReading(id: "glass-balance", mood: L.s("Canal Glass"), metric: L.s("Stance"), value: 72),
            TechniqueReading(id: "glass-angle", mood: L.s("Canal Glass"), metric: L.s("Angle"), value: 81),
            TechniqueReading(id: "glass-speed", mood: L.s("Canal Glass"), metric: L.s("Speed"), value: 64),
            TechniqueReading(id: "wake-balance", mood: L.s("Harbor Wake"), metric: L.s("Stance"), value: 78),
            TechniqueReading(id: "wake-angle", mood: L.s("Harbor Wake"), metric: L.s("Angle"), value: 72),
            TechniqueReading(id: "wake-speed", mood: L.s("Harbor Wake"), metric: L.s("Speed"), value: 68),
            TechniqueReading(id: "mistral-balance", mood: L.s("Mistral Chop"), metric: L.s("Stance"), value: 86),
            TechniqueReading(id: "mistral-angle", mood: L.s("Mistral Chop"), metric: L.s("Angle"), value: 74),
            TechniqueReading(id: "mistral-speed", mood: L.s("Mistral Chop"), metric: L.s("Speed"), value: 61),
            TechniqueReading(id: "lights-balance", mood: L.s("Festival Lights"), metric: L.s("Stance"), value: 75),
            TechniqueReading(id: "lights-angle", mood: L.s("Festival Lights"), metric: L.s("Angle"), value: 78),
            TechniqueReading(id: "lights-speed", mood: L.s("Festival Lights"), metric: L.s("Speed"), value: 70)
        ]
    }

    static var milestones: [FestivalMilestone] {
        [
            FestivalMilestone(
                id: "1177",
                year: "1177",
                title: L.s("Earliest medieval reference"),
                detail: L.s("FFJSN historical material cites a Lyon tournament as one of the oldest medieval documents.")
            ),
            FestivalMilestone(
                id: "1270",
                year: "1270",
                title: L.s("Aigues-Mortes tradition"),
                detail: L.s("Accounts describe crusade-era fighters training on light boats before departure.")
            ),
            FestivalMilestone(
                id: "1666",
                year: "1666",
                title: L.s("Sète becomes iconic"),
                detail: L.s("The inauguration of the port gives Sète its defining tournament date and ritual identity.")
            ),
            FestivalMilestone(
                id: "1899",
                year: "1899",
                title: L.s("Federal era"),
                detail: L.s("FFJSN presents the sport through a formal national federation structure.")
            ),
            FestivalMilestone(
                id: "1960",
                year: "1960",
                title: L.s("Sport recognition"),
                detail: L.s("Sète tourism materials note formal recognition as a sporting discipline in 1960.")
            )
        ]
    }

    static var quickGuide: [QuickGuideItem] {
        [
            QuickGuideItem(
                id: "tintaine",
                title: L.s("Tintaine"),
                detail: L.s("The raised platform at the stern where the jouter stands before impact."),
                systemImage: "rectangle.portrait.tophalf.inset.filled"
            ),
            QuickGuideItem(
                id: "pavois",
                title: L.s("Pavois"),
                detail: L.s("The shield used to receive the lance and stay protected during the pass."),
                systemImage: "shield.fill"
            ),
            QuickGuideItem(
                id: "lance",
                title: L.s("Lance"),
                detail: L.s("The long pole used to attack the rival and shift them off the platform."),
                systemImage: "line.diagonal"
            ),
            QuickGuideItem(
                id: "cadre",
                title: L.s("Cadre Royal"),
                detail: L.s("The famous Sète canal stretch that acts as a summer arena for the biggest events."),
                systemImage: "water.waves"
            )
        ]
    }

    static var atlasArticles: [AtlasArticle] {
        [
            AtlasArticle(
                id: "why-joutes-are-different",
                title: L.s("Why Joutes Nautiques Feels Different"),
                subtitle: L.s("The sport combines public theatre, water instability, ritual costume, and violent precision."),
                imageName: "JouteCanalPoster",
                readTime: L.s("3 min read"),
                eyebrow: L.s("ROOTS"),
                theme: .heritage,
                sections: [
                    AtlasSection(
                        id: "public-stage",
                        title: L.s("A public-water stage"),
                        body: L.s("In Sète, the canal behaves like a public square. The city gathers around the water, and the duel becomes part sport, part civic performance.")
                    ),
                    AtlasSection(
                        id: "water-logic",
                        title: L.s("Water is part of the tactic"),
                        body: L.s("The duel is never just about contact. Wake, chop, timing, and stance all influence whether the strike becomes elegant or chaotic.")
                    ),
                    AtlasSection(
                        id: "ritual-identity",
                        title: L.s("Ritual is not decoration"),
                        body: L.s("Traditional music, white clothing, and ceremonial tournament formats are part of the identity of the sport, especially in Sète.")
                    )
                ]
            ),
            AtlasArticle(
                id: "reading-the-pass",
                title: L.s("How to Read a Pass"),
                subtitle: L.s("What speed, angle, and stance really mean inside a duel run."),
                imageName: "JouteTacticsPoster",
                readTime: L.s("2 min read"),
                eyebrow: L.s("TACTICS"),
                theme: .tactics,
                sections: [
                    AtlasSection(
                        id: "speed",
                        title: L.s("Speed creates entry pressure"),
                        body: L.s("Fast does not automatically mean good. The best pass carries force without compromising the body line before impact.")
                    ),
                    AtlasSection(
                        id: "angle",
                        title: L.s("Angle decides whether contact counts"),
                        body: L.s("A poor angle creates noise, glancing blows, and bad control. A correct angle gives the strike authority.")
                    ),
                    AtlasSection(
                        id: "stance",
                        title: L.s("Stance saves the platform"),
                        body: L.s("The best jouter does not just dismount rivals. They stay planted when the return force travels through the body.")
                    )
                ]
            ),
            AtlasArticle(
                id: "festival-culture",
                title: L.s("Festival Culture in Sète"),
                subtitle: L.s("Why the Saint-Louis environment changes how the sport feels."),
                imageName: "JouteFestivalPoster",
                readTime: L.s("2 min read"),
                eyebrow: L.s("FESTIVAL"),
                theme: .festival,
                sections: [
                    AtlasSection(
                        id: "summer-rhythm",
                        title: L.s("Summer gives the sport its rhythm"),
                        body: L.s("Tourism information for Sète describes a summer circuit where tournaments shape the season from mid-June to early September.")
                    ),
                    AtlasSection(
                        id: "saint-louis",
                        title: L.s("Saint-Louis is the prestige peak"),
                        body: L.s("The Saint-Louis tournament is treated as the flagship moment of the local calendar and a defining test of status.")
                    ),
                    AtlasSection(
                        id: "spectacle",
                        title: L.s("Spectacle changes pressure"),
                        body: L.s("Grandstands, music, and crowd density make the duel feel more public and less clinical than many combat sports.")
                    )
                ]
            )
        ]
    }

    static var seasonDesk: [AtlasDeskItem] {
        [
            AtlasDeskItem(
                id: "platform-watch",
                title: L.s("Watch the platform before the strike"),
                detail: L.s("A stable upper body and planted rear foot often tell you more than raw boat speed about whether a pass will finish cleanly."),
                value: L.s("Balance first"),
                systemImage: "figure.stand"
            ),
            AtlasDeskItem(
                id: "august-pressure",
                title: L.s("August carries prestige pressure"),
                detail: L.s("The summer peak changes decision-making. Athletes often chase cleaner authority because every miss feels more public."),
                value: L.s("Peak month"),
                systemImage: "calendar"
            ),
            AtlasDeskItem(
                id: "water-read",
                title: L.s("Chop punishes loose shoulders"),
                detail: L.s("When the canal is noisy, stance discipline matters more than adding force. The best correction is usually calmer posture, not extra aggression."),
                value: L.s("Stance up"),
                systemImage: "water.waves"
            ),
            AtlasDeskItem(
                id: "royal-pattern",
                title: L.s("Royal Wake needs angle plus poise"),
                detail: L.s("The app's cleanest outcome does not come from speed alone. It usually arrives when angle and stance stay in sync through contact."),
                value: L.s("Angle + poise"),
                systemImage: "crown.fill"
            )
        ]
    }

    static var cultureFacts: [CultureFact] {
        [
            CultureFact(
                id: "water-logic",
                title: L.s("Why water conditions matter"),
                detail: L.s("Wake, chop, and calm water each change how balance, timing, and strike control should be managed.")
            ),
            CultureFact(
                id: "sete-context",
                title: L.s("Why Sète matters"),
                detail: L.s("Sète gives the sport its strongest public identity, with summer tournaments, canal crowds, and the Saint-Louis tradition.")
            ),
            CultureFact(
                id: "theme",
                title: L.s("Why the visual theme fits"),
                detail: L.s("Black, white, and green echo night canals, white uniforms, and reflected light on the water.")
            )
        ]
    }

    static var onboardingPages: [OnboardingPage] {
        [
            OnboardingPage(
                id: "identity",
                eyebrow: "LINEB JOUTE",
                title: L.s("French canal jousting, built for iPhone."),
                detail: L.s("Follow duel training, archive form, and sport culture around joutes nautiques in one focused app.")
            ),
            OnboardingPage(
                id: "lab",
                eyebrow: "DUEL LAB",
                title: L.s("Shape the pass."),
                detail: L.s("Train speed, angle, and deck stance while the duel run reacts to water mood and balance.")
            ),
            OnboardingPage(
                id: "atlas",
                eyebrow: "ATLAS",
                title: L.s("Learn the sport as you play."),
                detail: L.s("Atlas brings history, useful terms, and match context into the same experience as your duel sessions.")
            )
        ]
    }
}

@MainActor
final class LinebJouteStore: ObservableObject {
    @Published var boatSpeed: Double = 64 { didSet { save() } }
    @Published var lanceAngle: Double = 71 { didSet { save() } }
    @Published var deckStance: Double = 76 { didSet { save() } }
    @Published var selectedWater: WaterMood = .canalGlass { didSet { save() } }

    @Published var duelLog: [DuelProfile] = [] { didSet { save() } }
    @Published var totalPasses = 0 { didSet { save() } }
    @Published var scoringPasses = 0 { didSet { save() } }
    @Published var knockdowns = 0 { didSet { save() } }
    @Published var royalWakes = 0 { didSet { save() } }
    @Published var currentBalanceStreak = 0 { didSet { save() } }
    @Published var bestBalanceStreak = 0 { didSet { save() } }
    @Published var resultCounts: [DuelResult: Int] = Dictionary(uniqueKeysWithValues: DuelResult.allCases.map { ($0, 0) }) { didSet { save() } }
    @Published var activeChallengeID: String = AppData.challenges.first?.id ?? "" { didSet { save() } }
    @Published var completedChallenges: [String] = [] { didSet { save() } }

    private let storageKey = "lineb.joute.unique.state"

    init() {
        load()
    }

    var predictedResult: DuelResult {
        let delta = abs(boatSpeed - 64) + abs(lanceAngle - 71) + abs(deckStance - 76)
        let duelScore = ((boatSpeed * 0.26) + (lanceAngle * 0.34) + (deckStance * 0.40)) + Double(selectedWater.tuningBonus)

        if delta < 10, duelScore >= 81 {
            return .royalWake
        } else if delta < 18, duelScore >= 72 {
            return .knockdown
        } else if delta < 26, duelScore >= 61 {
            return .tilt
        } else if boatSpeed >= 45 {
            return .brush
        } else {
            return .splash
        }
    }

    var signatureTitle: String {
        guard totalPasses > 0 else { return L.s("New Profile") }

        if royalWakes >= max(1, totalPasses / 7) {
            return L.s("Royal Lancer")
        } else if knockdowns >= max(2, totalPasses / 4) {
            return L.s("Canal Commander")
        } else if bestBalanceStreak >= 5 {
            return L.s("Balance Captain")
        } else if averageStance >= 74 {
            return L.s("Wake Stylist")
        } else {
            return L.s("Rising Profile")
        }
    }

    var signatureNote: String {
        switch signatureTitle {
        case L.s("Royal Lancer"):
            return L.s("You stay planted and still find the strike that turns a canal quiet for a second.")
        case L.s("Canal Commander"):
            return L.s("Your profile leans toward decisive knockdowns and strong duel intent.")
        case L.s("Balance Captain"):
            return L.s("You build sessions through repeatable poise and disciplined recovery.")
        case L.s("Wake Stylist"):
            return L.s("Your stance and body control make the duel feel elegant before it feels violent.")
        default:
            return L.s("Your profile is just starting to form, but your canal style is already visible.")
        }
    }

    var scoringAccuracy: Double {
        guard totalPasses > 0 else { return 0 }
        return Double(scoringPasses) / Double(totalPasses)
    }

    var premiumRate: Double {
        guard totalPasses > 0 else { return 0 }
        return Double(knockdowns) / Double(totalPasses)
    }

    var averageSpeed: Double { average(\.speed) }
    var averageAngle: Double { average(\.angle) }
    var averageStance: Double { average(\.stance) }

    var activeChallenge: SessionChallenge? {
        AppData.challenges.first(where: { $0.id == activeChallengeID })
    }

    func activateChallenge(_ challenge: SessionChallenge) {
        activeChallengeID = challenge.id
    }

    func challengeProgress(for challenge: SessionChallenge) -> Int {
        switch challenge.metric {
        case .totalPasses: return totalPasses
        case .scoringPasses: return scoringPasses
        case .knockdowns: return knockdowns
        case .royalWakes: return royalWakes
        case .bestBalance: return bestBalanceStreak
        }
    }

    func commitPass(
        result: DuelResult,
        speed: Double,
        angle: Double,
        stance: Double,
        water: WaterMood
    ) {
        let profile = DuelProfile(
            speed: speed,
            angle: angle,
            stance: stance,
            water: water,
            result: result
        )

        duelLog.insert(profile, at: 0)
        duelLog = Array(duelLog.prefix(18))
        totalPasses += 1
        resultCounts[result, default: 0] += 1

        if result != .splash {
            scoringPasses += 1
            currentBalanceStreak += 1
            bestBalanceStreak = max(bestBalanceStreak, currentBalanceStreak)
        } else {
            currentBalanceStreak = 0
        }

        if result == .knockdown || result == .royalWake {
            knockdowns += 1
        }

        if result == .royalWake {
            royalWakes += 1
        }

        updateCompletedChallenges()
    }

    func applyPreset(speed: Double, angle: Double, stance: Double, water: WaterMood) {
        boatSpeed = speed
        lanceAngle = angle
        deckStance = stance
        selectedWater = water
    }

    func clearAllStats() {
        duelLog = []
        totalPasses = 0
        scoringPasses = 0
        knockdowns = 0
        royalWakes = 0
        currentBalanceStreak = 0
        bestBalanceStreak = 0
        resultCounts = Dictionary(uniqueKeysWithValues: DuelResult.allCases.map { ($0, 0) })
        completedChallenges = []
        activeChallengeID = AppData.challenges.first?.id ?? ""
    }

    private func updateCompletedChallenges() {
        for challenge in AppData.challenges where !completedChallenges.contains(challenge.id) {
            if challengeProgress(for: challenge) >= challenge.goal {
                completedChallenges.append(challenge.id)
            }
        }
    }

    private func average(_ keyPath: KeyPath<DuelProfile, Double>) -> Double {
        guard !duelLog.isEmpty else { return 0 }
        let total = duelLog.reduce(0) { $0 + $1[keyPath: keyPath] }
        return total / Double(duelLog.count)
    }

    private func save() {
        let snapshot = LinebJouteSnapshot(
            boatSpeed: boatSpeed,
            lanceAngle: lanceAngle,
            deckStance: deckStance,
            selectedWater: selectedWater,
            duelLog: duelLog,
            totalPasses: totalPasses,
            scoringPasses: scoringPasses,
            knockdowns: knockdowns,
            royalWakes: royalWakes,
            currentBalanceStreak: currentBalanceStreak,
            bestBalanceStreak: bestBalanceStreak,
            resultCounts: Dictionary(uniqueKeysWithValues: resultCounts.map { ($0.key.rawValue, $0.value) }),
            activeChallengeID: activeChallengeID,
            completedChallenges: completedChallenges
        )

        guard let data = try? JSONEncoder().encode(snapshot) else { return }
        UserDefaults.standard.set(data, forKey: storageKey)
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let snapshot = try? JSONDecoder().decode(LinebJouteSnapshot.self, from: data) else {
            return
        }

        boatSpeed = snapshot.boatSpeed
        lanceAngle = snapshot.lanceAngle
        deckStance = snapshot.deckStance
        selectedWater = snapshot.selectedWater
        duelLog = snapshot.duelLog
        totalPasses = snapshot.totalPasses
        scoringPasses = snapshot.scoringPasses
        knockdowns = snapshot.knockdowns
        royalWakes = snapshot.royalWakes
        currentBalanceStreak = snapshot.currentBalanceStreak
        bestBalanceStreak = snapshot.bestBalanceStreak
        resultCounts = Dictionary(uniqueKeysWithValues: DuelResult.allCases.map { ($0, snapshot.resultCounts[$0.rawValue] ?? 0) })
        activeChallengeID = snapshot.activeChallengeID
        completedChallenges = snapshot.completedChallenges
    }
}

private struct LinebJouteSnapshot: Codable {
    let boatSpeed: Double
    let lanceAngle: Double
    let deckStance: Double
    let selectedWater: WaterMood
    let duelLog: [DuelProfile]
    let totalPasses: Int
    let scoringPasses: Int
    let knockdowns: Int
    let royalWakes: Int
    let currentBalanceStreak: Int
    let bestBalanceStreak: Int
    let resultCounts: [String: Int]
    let activeChallengeID: String
    let completedChallenges: [String]
}
