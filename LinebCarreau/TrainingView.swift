import SwiftUI

struct TrainingView: View {
    @EnvironmentObject private var store: LinebJouteStore

    @State private var selectedProgram: DuelProgram = .precision
    @State private var impactAim = CGPoint(x: 0.80, y: 0.50)
    @State private var duelLive = false
    @State private var passesRemaining = DuelProgram.precision.passCount
    @State private var duelScore = 0
    @State private var wakeMarks: [WakeMark] = []
    @State private var sessionResults: [DuelResult] = []
    @State private var passSequence = 0
    @State private var boatPosition = CGPoint(x: 0.12, y: 0.52)
    @State private var boatVisible = false
    @State private var passInFlight = false
    @State private var feedback = L.s("Set the impact line and begin the duel run.")

    var body: some View {
        MelScrollCanvas(title: L.s("Duel")) {
            duelBriefing
            programDeck
            duelArena
            sessionReport
            sessionRewards
            tuningDeck
            recentPasses
        }
    }

    private var duelBriefing: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(L.s("DUEL"))
                .font(.caption.weight(.black))
                .foregroundStyle(BrandPalette.accent)

            Text(L.s("A side-on canal duel simulator built around balance and impact authority."))
                .font(.system(size: 28, weight: .black, design: .rounded))
                .foregroundStyle(BrandPalette.text)
                .fixedSize(horizontal: false, vertical: true)

            Text(L.s("Unlike a target board, this run is about how the boat enters, where the lance line lands, and whether your body survives the return force."))
                .font(.subheadline)
                .foregroundStyle(BrandPalette.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var programDeck: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(
                title: L.s("Session modes"),
                detail: L.s("Switch between focused drills, longer rhythm work, and pressure sessions.")
            )

            ForEach(DuelProgram.allCases) { program in
                Button {
                    guard !duelLive else { return }
                    selectedProgram = program
                    passesRemaining = program.passCount
                    feedback = program.startPrompt
                } label: {
                    MelCard {
                        HStack(alignment: .top, spacing: 14) {
                            ZStack {
                                Circle()
                                    .fill((selectedProgram == program ? BrandPalette.accent : Color.white).opacity(0.12))
                                    .frame(width: 46, height: 46)
                                Image(systemName: program.systemImage)
                                    .font(.headline.weight(.black))
                                    .foregroundStyle(selectedProgram == program ? BrandPalette.accent : BrandPalette.text)
                            }

                            VStack(alignment: .leading, spacing: 5) {
                                HStack {
                                    Text(program.title)
                                        .font(.headline)
                                        .foregroundStyle(BrandPalette.text)
                                    Spacer()
                                    Text(L.f("%d passes", program.passCount))
                                        .font(.caption.weight(.black))
                                        .foregroundStyle(selectedProgram == program ? BrandPalette.accent : BrandPalette.secondaryText)
                                }

                                Text(program.detail)
                                    .font(.subheadline)
                                    .foregroundStyle(BrandPalette.secondaryText)
                                    .fixedSize(horizontal: false, vertical: true)

                                Text(program.objective)
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(Color.white.opacity(0.80))
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                    .overlay {
                        RoundedRectangle(cornerRadius: 28, style: .continuous)
                            .stroke(selectedProgram == program ? BrandPalette.accent.opacity(0.45) : Color.white.opacity(0.05), lineWidth: 1)
                    }
                }
                .buttonStyle(.plain)
                .disabled(duelLive)
            }
        }
    }

    private var duelArena: some View {
        MelCard {
            HStack(spacing: 10) {
                duelChip(title: L.s("Run"), value: duelLive ? L.s("LIVE") : L.s("READY"))
                duelChip(title: L.s("Score"), value: "\(duelScore)")
                duelChip(title: L.s("Left"), value: "\(passesRemaining)")
                duelChip(title: L.s("Mode"), value: selectedProgram.shortTitle)
            }

            GeometryReader { geometry in
                let width = geometry.size.width
                let height = geometry.size.height

                ZStack {
                    RoundedRectangle(cornerRadius: 30, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color.white.opacity(0.08), BrandPalette.background, BrandPalette.accentDeep.opacity(0.85)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )

                    ForEach(0..<4, id: \.self) { lane in
                        Path { path in
                            let y = height * (0.24 + (CGFloat(lane) * 0.16))
                            path.move(to: CGPoint(x: 26, y: y))
                            path.addLine(to: CGPoint(x: width - 26, y: y))
                        }
                        .stroke(style: StrokeStyle(lineWidth: lane == 1 ? 2 : 1, dash: [8, 8]))
                        .foregroundStyle(Color.white.opacity(lane == 1 ? 0.24 : 0.08))
                    }

                    VStack(spacing: 0) {
                        Rectangle()
                            .fill(Color.white.opacity(0.06))
                            .frame(height: 1)
                        Spacer()
                        Rectangle()
                            .fill(Color.white.opacity(0.06))
                            .frame(height: 1)
                    }

                    rivalPlatform(width: width, height: height)

                    ForEach(wakeMarks) { mark in
                        ZStack {
                            Circle()
                                .fill(mark.result.tint.opacity(0.20))
                                .frame(width: 34, height: 34)
                            Circle()
                                .stroke(mark.result.tint, lineWidth: 2)
                                .frame(width: 34, height: 34)
                        }
                        .position(x: mark.point.x * width, y: mark.point.y * height)
                    }

                    impactCursor(width: width, height: height)

                    if boatVisible {
                        attackBoat
                            .frame(width: 86, height: 34)
                            .position(x: boatPosition.x * width, y: boatPosition.y * height)
                    } else {
                        attackBoat
                            .frame(width: 86, height: 34)
                            .position(x: width * 0.12, y: height * 0.52)
                            .opacity(0.28)
                    }
                }
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            guard !passInFlight else { return }
                            impactAim = normalizedAim(from: value.location, in: geometry.size)
                        }
                )
            }
            .frame(height: 320)

            Text(feedback)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(BrandPalette.secondaryText)
                .fixedSize(horizontal: false, vertical: true)

            VStack(spacing: 12) {
                HStack(spacing: 12) {
                    actionButton(
                        title: duelLive ? L.s("Live run") : L.f("Start x%d", selectedProgram.passCount),
                        systemImage: "play.fill",
                        tint: BrandPalette.accent,
                        foreground: BrandPalette.ink,
                        disabled: duelLive
                    ) {
                        startRun()
                    }

                    actionButton(
                        title: L.s("Launch"),
                        systemImage: "paperplane.fill",
                        tint: duelLive ? BrandPalette.text : BrandPalette.panelSoft,
                        foreground: duelLive ? BrandPalette.ink : BrandPalette.secondaryText,
                        disabled: !duelLive || passInFlight || passesRemaining == 0
                    ) {
                        launchPass()
                    }
                }

                HStack(spacing: 12) {
                    actionButton(
                        title: L.s("Reset"),
                        systemImage: "arrow.counterclockwise",
                        tint: BrandPalette.panelSoft,
                        foreground: BrandPalette.text,
                        disabled: passInFlight
                    ) {
                        resetRun()
                    }

                    VStack(alignment: .trailing, spacing: 2) {
                        Text(L.s("Predicted"))
                            .font(.caption.weight(.bold))
                            .foregroundStyle(BrandPalette.secondaryText)
                        Text(store.predictedResult.title)
                            .font(.headline.weight(.black))
                            .foregroundStyle(store.predictedResult.tint)
                    }
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .padding(.horizontal, 4)
                }
            }
        }
    }

    private var sessionReport: some View {
        MelCard {
            SectionTitle(
                title: L.s("Run report"),
                detail: L.s("Track the session objective, current output, and the coaching read for this mode.")
            )

            HStack(spacing: 10) {
                reportPill(title: L.s("Objective"), value: selectedProgram.shortTitle)
                reportPill(title: L.s("Best"), value: bestSessionResult?.title ?? L.s("None"))
                reportPill(title: L.s("Clean"), value: sessionResults.isEmpty ? "0%" : "\(Int(sessionCleanRate * 100))%")
            }

            Text(selectedProgram.objective)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(BrandPalette.text)
                .fixedSize(horizontal: false, vertical: true)

            Text(sessionCoachNote)
                .font(.caption)
                .foregroundStyle(BrandPalette.secondaryText)
                .fixedSize(horizontal: false, vertical: true)

            if !sessionResults.isEmpty {
                HStack(spacing: 8) {
                    ForEach(Array(sessionResults.enumerated()), id: \.offset) { _, result in
                        Circle()
                            .fill(result.tint.opacity(0.22))
                            .overlay {
                                Image(systemName: result.systemImage)
                                    .font(.caption2.weight(.black))
                                    .foregroundStyle(result.tint)
                            }
                            .frame(width: 30, height: 30)
                    }
                    Spacer()
                }
            }
        }
    }

    private var sessionRewards: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(
                title: L.s("Session rewards"),
                detail: L.s("Completed runs now unlock small achievement-style rewards so each duel session carries a clearer payoff.")
            )

            if !sessionCompleted {
                MelCard {
                    Text(L.s("Finish the current run to unlock session rewards."))
                        .font(.headline)
                        .foregroundStyle(BrandPalette.text)
                    Text(L.s("Different modes reward different strengths: clean rhythm, pressure finishes, or disciplined angle control."))
                        .font(.subheadline)
                        .foregroundStyle(BrandPalette.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            } else if sessionAchievements.isEmpty {
                MelCard {
                    Text(L.s("No session reward unlocked yet."))
                        .font(.headline)
                        .foregroundStyle(BrandPalette.text)
                    Text(L.s("The run still logged useful data. Try tightening the angle, protecting posture, or chasing one more premium finish next time."))
                        .font(.subheadline)
                        .foregroundStyle(BrandPalette.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            } else {
                ForEach(sessionAchievements) { achievement in
                    MelCard {
                        HStack(alignment: .top, spacing: 14) {
                            ZStack {
                                Circle()
                                    .fill(achievement.tint.opacity(0.16))
                                    .frame(width: 46, height: 46)
                                Image(systemName: achievement.systemImage)
                                    .font(.headline.weight(.black))
                                    .foregroundStyle(achievement.tint)
                            }

                            VStack(alignment: .leading, spacing: 6) {
                                HStack(alignment: .top) {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(achievement.title)
                                            .font(.headline)
                                            .foregroundStyle(BrandPalette.text)
                                        Text(achievement.detail)
                                            .font(.subheadline)
                                            .foregroundStyle(BrandPalette.secondaryText)
                                            .fixedSize(horizontal: false, vertical: true)
                                    }

                                    Spacer(minLength: 0)

                                    Text(achievement.reward)
                                        .font(.caption.weight(.black))
                                        .foregroundStyle(Color.black)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 8)
                                        .background(achievement.tint)
                                        .clipShape(Capsule())
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    private var tuningDeck: some View {
        VStack(spacing: 12) {
            MelCard {
                Text(L.s("Pilot controls"))
                    .font(.headline)
                    .foregroundStyle(BrandPalette.text)

                tuningSlider(title: L.s("Boat Speed"), note: L.s("Entry force"), value: $store.boatSpeed)
                tuningSlider(title: L.s("Lance Angle"), note: L.s("Body-line precision"), value: $store.lanceAngle)
                tuningSlider(title: L.s("Deck Stance"), note: L.s("Platform stability"), value: $store.deckStance)
            }

            MelCard {
                Text(L.s("Water mood"))
                    .font(.headline)
                    .foregroundStyle(BrandPalette.text)

                ForEach(WaterMood.allCases) { mood in
                    Button {
                        store.selectedWater = mood
                    } label: {
                        HStack(alignment: .top) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(mood.title)
                                    .font(.headline)
                                    .foregroundStyle(BrandPalette.text)
                                Text(mood.note)
                                    .font(.caption)
                                    .foregroundStyle(BrandPalette.secondaryText)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            Spacer()
                            if store.selectedWater == mood {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(BrandPalette.accent)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(12)
                        .background(store.selectedWater == mood ? BrandPalette.panelSoft : Color.white.opacity(0.04))
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }

            MelCard {
                Text(L.s("Festival presets"))
                    .font(.headline)
                    .foregroundStyle(BrandPalette.text)

                presetButton(title: L.s("Sète Captain"), note: L.s("Poised approach with clean stance discipline.")) {
                    store.applyPreset(speed: 62, angle: 74, stance: 82, water: .canalGlass)
                }
                presetButton(title: L.s("Harbor Breaker"), note: L.s("More aggression for knockout hunting.")) {
                    store.applyPreset(speed: 71, angle: 69, stance: 70, water: .harborWake)
                }
                presetButton(title: L.s("Mistral Survivor"), note: L.s("Harder water with defensive platform control.")) {
                    store.applyPreset(speed: 66, angle: 72, stance: 78, water: .mistralChop)
                }
            }
        }
    }

    private var recentPasses: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(
                title: L.s("Recent telemetry"),
                detail: L.s("Every pass updates your style profile and active challenge progress.")
            )

            if store.duelLog.isEmpty {
                MelCard {
                    Text(L.s("No passes committed yet."))
                        .font(.headline)
                        .foregroundStyle(BrandPalette.text)
                    Text(L.s("Start a duel run to generate the first telemetry cards."))
                        .font(.subheadline)
                        .foregroundStyle(BrandPalette.secondaryText)
                }
            } else {
                ForEach(store.duelLog.prefix(4)) { profile in
                    MelCard {
                        HStack(alignment: .top) {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(profile.result.title)
                                    .font(.headline)
                                    .foregroundStyle(profile.result.tint)
                                Text(L.f("Speed %d • Angle %d • Stance %d", Int(profile.speed), Int(profile.angle), Int(profile.stance)))
                                    .font(.caption)
                                    .foregroundStyle(BrandPalette.secondaryText)
                            }
                            Spacer()
                            Text(profile.water.shortTitle)
                                .font(.caption.weight(.black))
                                .foregroundStyle(BrandPalette.accent)
                        }
                    }
                }
            }
        }
    }

    private func rivalPlatform(width: CGFloat, height: CGFloat) -> some View {
        ZStack {
            Rectangle()
                .fill(BrandPalette.accent.opacity(0.92))
                .frame(width: 8, height: height * 0.62)
                .position(x: width * 0.82, y: height * 0.50)

            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color.white.opacity(0.14))
                .frame(width: 40, height: height * 0.32)
                .position(x: width * 0.88, y: height * 0.50)

            Image(systemName: "figure.stand")
                .font(.system(size: 20, weight: .black))
                .foregroundStyle(BrandPalette.text)
                .position(x: width * 0.88, y: height * 0.50)
        }
    }

    private var attackBoat: some View {
        ZStack(alignment: .trailing) {
            Capsule()
                .fill(
                    LinearGradient(
                        colors: [Color.white, Color.white.opacity(0.78), Color.black.opacity(0.88)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )

            Rectangle()
                .fill(BrandPalette.accent)
                .frame(width: 28, height: 4)
                .offset(x: 10)
        }
        .shadow(color: BrandPalette.ink.opacity(0.34), radius: 8, y: 6)
    }

    private func duelChip(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title.uppercased())
                .font(.caption2.weight(.black))
                .foregroundStyle(BrandPalette.secondaryText)
            Text(value)
                .font(.headline.monospacedDigit().weight(.black))
                .foregroundStyle(BrandPalette.text)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(Color.white.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func actionButton(
        title: String,
        systemImage: String,
        tint: Color,
        foreground: Color,
        disabled: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: systemImage)
                    .font(.caption.weight(.black))
                Text(title)
                    .font(.subheadline.weight(.black))
                    .lineLimit(1)
                    .minimumScaleFactor(0.82)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(tint)
            .foregroundStyle(foreground)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .opacity(disabled ? 0.55 : 1)
        }
        .buttonStyle(.plain)
        .disabled(disabled)
    }

    private func tuningSlider(title: String, note: String, value: Binding<Double>) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(BrandPalette.text)
                    Text(note)
                        .font(.caption)
                        .foregroundStyle(BrandPalette.secondaryText)
                }
                Spacer()
                Text("\(Int(value.wrappedValue))")
                    .font(.headline.monospacedDigit().weight(.black))
                    .foregroundStyle(BrandPalette.accent)
            }
            Slider(value: value, in: 0...100)
                .tint(BrandPalette.accent)
        }
    }

    private func presetButton(title: String, note: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(BrandPalette.text)
                    Text(note)
                        .font(.caption)
                        .foregroundStyle(BrandPalette.secondaryText)
                }
                Spacer()
                Image(systemName: "arrow.up.right")
                    .foregroundStyle(BrandPalette.accent)
            }
            .padding(12)
            .background(Color.white.opacity(0.05))
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private func reportPill(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption2.weight(.black))
                .foregroundStyle(BrandPalette.secondaryText)
            Text(value)
                .font(.caption.weight(.black))
                .foregroundStyle(BrandPalette.text)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(Color.white.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func startRun() {
        duelLive = true
        passesRemaining = selectedProgram.passCount
        duelScore = 0
        wakeMarks = []
        sessionResults = []
        passSequence = 0
        feedback = selectedProgram.startPrompt
        resetBoat()
    }

    private func resetRun() {
        duelLive = false
        passesRemaining = selectedProgram.passCount
        duelScore = 0
        wakeMarks = []
        sessionResults = []
        passSequence = 0
        feedback = L.s("Canal reset. Set a new impact line when ready.")
        resetBoat()
    }

    private func launchPass() {
        guard duelLive, !passInFlight, passesRemaining > 0 else { return }

        let impactPoint = resolvedImpactPoint()
        let result = resultForImpact(at: impactPoint)
        let impactFeedback = resultFeedback(result: result)

        passInFlight = true
        boatVisible = true
        boatPosition = CGPoint(x: 0.12, y: 0.52)

        withAnimation(.easeInOut(duration: 0.65)) {
            boatPosition = impactPoint
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.68) {
            passSequence += 1
            wakeMarks.append(WakeMark(id: "pass-\(passSequence)", point: impactPoint, result: result))
            wakeMarks = Array(wakeMarks.suffix(10))
            sessionResults.append(result)
            duelScore += result.points
            passesRemaining -= 1

            store.commitPass(
                result: result,
                speed: store.boatSpeed,
                angle: store.lanceAngle,
                stance: store.deckStance,
                water: store.selectedWater
            )

            feedback = impactFeedback

            withAnimation(.easeOut(duration: 0.25)) {
                boatVisible = false
            }

            passInFlight = false
            resetBoat()

            if passesRemaining == 0 {
                duelLive = false
                feedback = selectedProgram.completionMessage(score: duelScore, results: sessionResults)
            }
        }
    }

    private func resolvedImpactPoint() -> CGPoint {
        let stanceSpread = (100 - store.deckStance) / 260
        let speedSpread = abs(store.boatSpeed - 64) / 520
        let angleSpread = abs(store.lanceAngle - 71) / 540
        let waterSpread = spreadModifier(for: store.selectedWater)
        let totalSpread = stanceSpread + speedSpread + angleSpread + waterSpread

        let yOffset = Double.random(in: -totalSpread...totalSpread)
        let xOffset = Double.random(in: -0.03...0.03)

        return CGPoint(
            x: min(max(impactAim.x + xOffset, 0.67), 0.85),
            y: min(max(impactAim.y + yOffset, 0.24), 0.76)
        )
    }

    private func resultForImpact(at point: CGPoint) -> DuelResult {
        let centerDistance = abs(point.y - 0.50)
        let anglePenalty = abs(store.lanceAngle - 71) / 100
        let stancePenalty = abs(store.deckStance - 76) / 110
        let speedPenalty = abs(store.boatSpeed - 64) / 110
        let composite = centerDistance + anglePenalty + stancePenalty + speedPenalty

        if composite < 0.19 {
            return .royalWake
        } else if composite < 0.29 {
            return .knockdown
        } else if composite < 0.40 {
            return .tilt
        } else if composite < 0.52 {
            return .brush
        } else {
            return .splash
        }
    }

    private func resultFeedback(result: DuelResult) -> String {
        switch result {
        case .splash:
            return L.s("Splash. The pass lost its body line before impact.")
        case .brush:
            return L.s("Brush. Contact happened, but the rival stayed alive.")
        case .tilt:
            return L.s("Tilt. You disrupted the rival without a full finish.")
        case .knockdown:
            return L.s("Knockdown. Clean platform win.")
        case .royalWake:
            return L.s("Royal Wake. Signature festival strike landed.")
        }
    }

    private var bestSessionResult: DuelResult? {
        sessionResults.max(by: { $0.points < $1.points })
    }

    private var sessionCleanRate: Double {
        guard !sessionResults.isEmpty else { return 0 }
        let cleanCount = sessionResults.filter { $0 == .knockdown || $0 == .royalWake }.count
        return Double(cleanCount) / Double(sessionResults.count)
    }

    private var sessionCompleted: Bool {
        !duelLive && !sessionResults.isEmpty && passesRemaining == 0
    }

    private var sessionAchievements: [SessionAchievement] {
        guard sessionCompleted else { return [] }

        let premiumCount = sessionResults.filter { $0 == .knockdown || $0 == .royalWake }.count
        let scoringCount = sessionResults.filter { $0 != .splash }.count
        let splashCount = sessionResults.filter { $0 == .splash }.count

        var achievements: [SessionAchievement] = []

        if selectedProgram == .precision && scoringCount >= 2 && splashCount <= 1 {
            achievements.append(
                SessionAchievement(
                    id: "angle-keeper",
                    title: L.s("Angle Keeper"),
                    detail: L.s("You turned the precision run into repeatable contact instead of noisy misses."),
                    reward: L.s("Angle ribbon"),
                    systemImage: "scope",
                    tint: BrandPalette.accent
                )
            )
        }

        if selectedProgram == .endurance && splashCount == 0 && scoringCount == sessionResults.count {
            achievements.append(
                SessionAchievement(
                    id: "steady-canal",
                    title: L.s("Steady Canal"),
                    detail: L.s("Every pass stayed live, which makes this run useful as a true rhythm benchmark."),
                    reward: L.s("Rhythm badge"),
                    systemImage: "figure.run",
                    tint: Color.white
                )
            )
        }

        if selectedProgram == .festival && premiumCount >= 1 {
            achievements.append(
                SessionAchievement(
                    id: "pressure-answer",
                    title: L.s("Pressure Answered"),
                    detail: L.s("You found at least one premium finish while the session was asking for match-like authority."),
                    reward: L.s("Festival crest"),
                    systemImage: "sparkles",
                    tint: BrandPalette.success
                )
            )
        }

        if premiumCount >= 2 {
            achievements.append(
                SessionAchievement(
                    id: "double-finish",
                    title: L.s("Double Finish"),
                    detail: L.s("Two premium outcomes in one run means this session produced genuine finishing value, not just safe volume."),
                    reward: L.s("Finish token"),
                    systemImage: "crown.fill",
                    tint: BrandPalette.accent
                )
            )
        }

        if splashCount == 0 && store.deckStance >= 74 {
            achievements.append(
                SessionAchievement(
                    id: "platform-anchor",
                    title: L.s("Platform Anchor"),
                    detail: L.s("No splash resets and stable stance settings point to a composed body line through contact."),
                    reward: L.s("Poise stamp"),
                    systemImage: "figure.stand",
                    tint: BrandPalette.glow
                )
            )
        }

        return achievements
    }

    private var sessionCoachNote: String {
        if sessionResults.isEmpty {
            return selectedProgram.coachPrompt
        }

        if sessionCleanRate >= 0.5 {
            return L.s("Strong output. Keep this setup for one more run and test whether the result stays repeatable.")
        }

        if let bestSessionResult, bestSessionResult == .splash {
            return L.s("This run needs a calmer body line. Reduce noise first, then chase power.")
        }

        switch selectedProgram {
        case .precision:
            return L.s("Precision mode rewards cleaner angle control more than extra speed. Stay patient through contact.")
        case .endurance:
            return L.s("Rhythm mode is about repeatable scoring, so protect stance and avoid panic launches late in the run.")
        case .festival:
            return L.s("Festival mode is match-like pressure. Keep the strike authoritative, but let posture lead the force.")
        }
    }

    private func resetBoat() {
        boatPosition = CGPoint(x: 0.12, y: 0.52)
    }

    private func normalizedAim(from location: CGPoint, in size: CGSize) -> CGPoint {
        CGPoint(
            x: min(max(location.x / size.width, 0.67), 0.85),
            y: min(max(location.y / size.height, 0.24), 0.76)
        )
    }

    private func spreadModifier(for mood: WaterMood) -> Double {
        switch mood {
        case .canalGlass: return 0.02
        case .harborWake: return 0.03
        case .mistralChop: return 0.05
        case .festivalLights: return 0.035
        }
    }

    private func impactCursor(width: CGFloat, height: CGFloat) -> some View {
        ZStack {
            Circle()
                .stroke(BrandPalette.glow.opacity(0.92), lineWidth: 2)
                .frame(width: 30, height: 30)
            Rectangle()
                .fill(BrandPalette.glow)
                .frame(width: 2, height: 26)
            Rectangle()
                .fill(BrandPalette.glow)
                .frame(width: 26, height: 2)
        }
        .position(x: impactAim.x * width, y: impactAim.y * height)
        .shadow(color: BrandPalette.glow.opacity(0.4), radius: 8)
    }
}

private struct WakeMark: Identifiable {
    let id: String
    let point: CGPoint
    let result: DuelResult
}

private struct SessionAchievement: Identifiable {
    let id: String
    let title: String
    let detail: String
    let reward: String
    let systemImage: String
    let tint: Color
}

private enum DuelProgram: String, CaseIterable, Identifiable {
    case precision
    case endurance
    case festival

    var id: String { rawValue }

    var title: String {
        switch self {
        case .precision:
            return L.s("Precision Drill")
        case .endurance:
            return L.s("Rhythm Run")
        case .festival:
            return L.s("Festival Pressure")
        }
    }

    var shortTitle: String {
        switch self {
        case .precision:
            return L.s("PREC")
        case .endurance:
            return L.s("RHY")
        case .festival:
            return L.s("FEST")
        }
    }

    var detail: String {
        switch self {
        case .precision:
            return L.s("A shorter session that rewards cleaner angle control and stable landings.")
        case .endurance:
            return L.s("A longer form run built to measure consistency across repeated passes.")
        case .festival:
            return L.s("A pressure-focused session designed to chase premium finishes under noisier conditions.")
        }
    }

    var objective: String {
        switch self {
        case .precision:
            return L.s("Target two scoring passes with balanced angle and low splash risk.")
        case .endurance:
            return L.s("Build a clean scoring rhythm across the full session without losing platform control.")
        case .festival:
            return L.s("Hunt for at least one knockdown-quality finish while protecting stance under pressure.")
        }
    }

    var coachPrompt: String {
        switch self {
        case .precision:
            return L.s("Use this mode to test exact angle changes and stable entry timing.")
        case .endurance:
            return L.s("Use this mode to see whether your setup holds up over a longer sequence.")
        case .festival:
            return L.s("Use this mode when you want a higher-risk, match-like session with louder intent.")
        }
    }

    var systemImage: String {
        switch self {
        case .precision:
            return "scope"
        case .endurance:
            return "figure.run"
        case .festival:
            return "sparkles"
        }
    }

    var passCount: Int {
        switch self {
        case .precision:
            return 4
        case .endurance:
            return 7
        case .festival:
            return 5
        }
    }

    var startPrompt: String {
        switch self {
        case .precision:
            return L.s("Precision run live. Keep the angle honest and the body line calm.")
        case .endurance:
            return L.s("Rhythm run live. Score repeatedly without losing structure late in the set.")
        case .festival:
            return L.s("Festival pressure live. Chase authority, but let posture control the hit.")
        }
    }

    func completionMessage(score: Int, results: [DuelResult]) -> String {
        let premium = results.filter { $0 == .knockdown || $0 == .royalWake }.count

        switch self {
        case .precision:
            return L.f("Precision run complete. Score %d with %d premium finishes.", score, premium)
        case .endurance:
            return L.f("Rhythm run complete. Score %d across the full sequence.", score)
        case .festival:
            return L.f("Festival pressure complete. Score %d and %d premium landings.", score, premium)
        }
    }
}
