import SwiftUI
import Combine

/// Root game state & campaign progression store for OrbSort.
@MainActor
final class GameViewModel: ObservableObject {

    // MARK: - Navigation & Sheets
    @Published var screen: AppScreen = .title
    @Published var selectedChapterID: Int = 1
    @Published var showThemesSheet: Bool = false
    @Published var showSettingsSheet: Bool = false

    // MARK: - Persisted Progress & Preferences
    @Published private(set) var progress: SavedProgress
    @Published var colorblindSymbols: Bool {
        didSet { UserDefaults.standard.set(colorblindSymbols, forKey: "OrbSort.colorblindSymbols") }
    }
    @Published var highlightValidMoves: Bool {
        didSet { UserDefaults.standard.set(highlightValidMoves, forKey: "OrbSort.highlightValidMoves") }
    }
    @Published var soundEnabled: Bool {
        didSet { SoundManager.shared.isSoundEnabled = soundEnabled }
    }
    @Published var ambientEnabled: Bool {
        didSet { SoundManager.shared.isAmbientEnabled = ambientEnabled }
    }
    @Published var hapticsEnabled: Bool {
        didSet { HapticsManager.shared.isEnabled = hapticsEnabled }
    }

    // MARK: - Active Level State
    @Published private(set) var currentLevel: LevelDefinition = LevelCatalog.levels[0]
    @Published private(set) var tubes: [TubeState] = []
    @Published private(set) var selectedTubeIndex: Int? = nil
    @Published private(set) var moves: Int = 0
    @Published private(set) var undoStack: [MoveSnapshot] = []
    @Published private(set) var usedBonusTube: Bool = false
    @Published private(set) var hintMove: HintMove? = nil
    @Published private(set) var isComputingHint: Bool = false
    @Published private(set) var isDeadlocked: Bool = false
    @Published private(set) var isLevelComplete: Bool = false
    @Published private(set) var lastEarnedStars: Int = 0
    @Published private(set) var lastWasNewBest: Bool = false
    @Published private(set) var statusBanner: String? = nil

    // MARK: - Tactile Animation & Micro-Feedback State
    @Published private(set) var isAnimatingPour: Bool = false
    @Published private(set) var flyingOrbs: [FlyingOrbToken] = []
    @Published private(set) var hiddenDestSlots: [Int: Set<Int>] = [:]
    @Published private(set) var celebratingTubeIDs: Set<Int> = []
    @Published private(set) var shakingTubeID: Int? = nil
    @Published private(set) var revealedOrbIDs: Set<UUID> = []
    @Published private(set) var victoryBurstTrigger: Int = 0

    private let progressKey = "OrbSort.savedProgress.v1"
    private var bannerTask: Task<Void, Never>?
    private var hintTask: Task<Void, Never>?

    // MARK: - Initialization

    init() {
        if let data = UserDefaults.standard.data(forKey: "OrbSort.savedProgress.v1"),
           let decoded = try? JSONDecoder().decode(SavedProgress.self, from: data) {
            self.progress = decoded
        } else {
            self.progress = SavedProgress()
        }

        let defaults = UserDefaults.standard
        self.colorblindSymbols = defaults.bool(forKey: "OrbSort.colorblindSymbols")
        self.highlightValidMoves = defaults.object(forKey: "OrbSort.highlightValidMoves") == nil
            ? true : defaults.bool(forKey: "OrbSort.highlightValidMoves")
        self.soundEnabled = SoundManager.shared.isSoundEnabled
        self.ambientEnabled = SoundManager.shared.isAmbientEnabled
        self.hapticsEnabled = HapticsManager.shared.isEnabled

        loadLevel(LevelCatalog.level(id: highestPlayableCampaignLevelID))
    }

    // MARK: - Computed Campaign Stats

    var totalStars: Int {
        progress.records.values.reduce(0) { $0 + $1.stars }
    }

    var completedCampaignCount: Int {
        progress.records.count
    }

    var maxPossibleStars: Int {
        LevelCatalog.levels.count * 3
    }

    var highestPlayableCampaignLevelID: Int {
        for lv in LevelCatalog.levels {
            if progress.records[lv.id] == nil && isLevelUnlocked(lv.id) {
                return lv.id
            }
        }
        return LevelCatalog.levels.last?.id ?? 1
    }

    var isTodayDailyCompleted: Bool {
        progress.dailyCompletedKeys.contains(LevelCatalog.utcDateKey())
    }

    func isLevelUnlocked(_ id: Int) -> Bool {
        if LevelCatalog.chapterStarterIDs.contains(id) { return true }
        if progress.records[id] != nil { return true }
        return progress.records[id - 1] != nil
    }

    func record(for levelID: Int) -> LevelRecord? {
        progress.records[levelID]
    }

    func starsEarned(in chapter: ChapterDefinition) -> Int {
        LevelCatalog.levels(in: chapter.id).reduce(0) { acc, lv in
            acc + (progress.records[lv.id]?.stars ?? 0)
        }
    }

    func completedCount(in chapter: ChapterDefinition) -> Int {
        LevelCatalog.levels(in: chapter.id).filter { progress.records[$0.id] != nil }.count
    }

    func isThemeUnlocked(_ theme: StudioTheme) -> Bool {
        totalStars >= theme.starsRequired
    }

    func selectTheme(_ theme: StudioTheme) {
        guard isThemeUnlocked(theme) else { return }
        progress.selectedTheme = theme
        saveProgress()
        HapticsManager.shared.orbLift()
        SoundManager.shared.playHintChime()
    }

    var activeTheme: StudioTheme {
        progress.selectedTheme
    }

    var canUndo: Bool {
        !undoStack.isEmpty && !isAnimatingPour && !isLevelComplete
    }

    var canAddBonusTube: Bool {
        !usedBonusTube && !isAnimatingPour && !isLevelComplete
    }

    var completedTubeCount: Int {
        tubes.filter { $0.isComplete(targetSize: currentLevel.colorSize) }.count
    }

    var nextCampaignLevel: LevelDefinition? {
        guard !currentLevel.isDaily else { return nil }
        return LevelCatalog.levels.first(where: { $0.id == currentLevel.id + 1 })
    }

    // MARK: - Navigation Actions

    func startContinuePlay() {
        let targetID = highestPlayableCampaignLevelID
        loadLevel(LevelCatalog.level(id: targetID))
        screen = .game
    }

    func startLevel(_ level: LevelDefinition) {
        loadLevel(level)
        if !level.isDaily {
            selectedChapterID = level.chapter
        }
        screen = .game
    }

    func startDailySort() {
        let daily = LevelCatalog.dailyLevel()
        loadLevel(daily)
        screen = .game
    }

    func openChapters(chapterID: Int? = nil) {
        if let cid = chapterID {
            selectedChapterID = cid
        } else {
            let nextLv = LevelCatalog.level(id: highestPlayableCampaignLevelID)
            selectedChapterID = nextLv.chapter
        }
        screen = .levels
    }

    func goHome() {
        hintTask?.cancel()
        screen = .title
    }

    // MARK: - Level Loading & Reset

    func loadLevel(_ level: LevelDefinition) {
        hintTask?.cancel()
        bannerTask?.cancel()

        currentLevel = level
        var built: [TubeState] = []
        for idx in level.initialTubes.indices {
            let rawColors = level.initialTubes[idx]
            let cap = idx < level.capacities.count ? level.capacities[idx] : level.colorSize
            let items: [OrbItem] = rawColors.enumerated().map { slot, raw in
                let col = OrbColor(rawValue: raw % OrbColor.allCases.count) ?? .coral
                let revealed = !level.isMystery || (slot == rawColors.count - 1)
                return OrbItem(color: col, isRevealed: revealed)
            }
            built.append(TubeState(id: idx, capacity: cap, orbs: items, isBonusTube: false))
        }

        tubes = built
        selectedTubeIndex = nil
        moves = 0
        undoStack = []
        usedBonusTube = false
        hintMove = nil
        isComputingHint = false
        isDeadlocked = false
        isLevelComplete = false
        lastEarnedStars = 0
        lastWasNewBest = false
        isAnimatingPour = false
        flyingOrbs = []
        hiddenDestSlots = [:]
        celebratingTubeIDs = []
        shakingTubeID = nil
        revealedOrbIDs = []
        statusBanner = nil

        if level.id == 1 {
            showTransientBanner("Tap a glass vial to lift orbs, then tap a matching color or empty vial.", duration: 5.5)
        } else if level.id == 21 {
            showTransientBanner("Mystery Veils: Frosted ? orbs unveil once the orb above moves away.", duration: 5.5)
        } else if level.id == 31 {
            showTransientBanner("Tall Vessels: Each crystal chalice holds 5 matching orbs.", duration: 4.8)
        } else if level.id == 33 {
            showTransientBanner("Mini Buffer: The shorter vial holds 2 orbs for tight tactical swaps.", duration: 5.0)
        } else if level.id == 39 {
            showTransientBanner("Single Sanctuary: Only one empty vessel — plan every pour carefully.", duration: 5.0)
        }
    }

    func restartLevel() {
        guard !isAnimatingPour else { return }
        HapticsManager.shared.undoOrReset()
        SoundManager.shared.playUndo()
        loadLevel(currentLevel)
    }

    // MARK: - Core Pour Interaction

    func isValidDestination(_ index: Int) -> Bool {
        guard let srcIdx = selectedTubeIndex, srcIdx != index,
              srcIdx < tubes.count, index < tubes.count else { return false }
        return BallSortSolver.canPour(from: tubes[srcIdx], to: tubes[index], targetSize: currentLevel.colorSize)
    }

    func tapTube(at index: Int) {
        guard !isAnimatingPour, !isLevelComplete, index < tubes.count else { return }

        // Deselect if tapping the already-selected source vial
        if let srcIdx = selectedTubeIndex {
            if srcIdx == index {
                withAnimation(.spring(response: 0.24, dampingFraction: 0.78)) {
                    selectedTubeIndex = nil
                }
                HapticsManager.shared.orbReturn()
                SoundManager.shared.playOrbReturn()
                return
            }

            // Try pouring from srcIdx -> index
            if BallSortSolver.canPour(from: tubes[srcIdx], to: tubes[index], targetSize: currentLevel.colorSize) {
                performPour(from: srcIdx, to: index)
                return
            }

            // Invalid destination: if destination is selectable (non-empty, not complete), smoothly switch selection!
            let tapped = tubes[index]
            if !tapped.isEmpty && !tapped.isComplete(targetSize: currentLevel.colorSize) {
                withAnimation(.spring(response: 0.25, dampingFraction: 0.76)) {
                    selectedTubeIndex = index
                }
                HapticsManager.shared.orbLift()
                SoundManager.shared.playOrbLift()
                return
            }

            // Otherwise bounce/shake to explain invalid move
            triggerInvalidFeedback(tubeID: tubes[index].id)
            return
        }

        // No tube selected yet -> try selecting this tube
        let tapped = tubes[index]
        if tapped.isEmpty || tapped.isComplete(targetSize: currentLevel.colorSize) {
            triggerInvalidFeedback(tubeID: tapped.id)
            return
        }

        withAnimation(.spring(response: 0.25, dampingFraction: 0.75)) {
            selectedTubeIndex = index
        }
        HapticsManager.shared.orbLift()
        SoundManager.shared.playOrbLift()
    }

    private func triggerInvalidFeedback(tubeID: Int) {
        HapticsManager.shared.invalidTap()
        SoundManager.shared.playInvalidTap()
        shakingTubeID = tubeID
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.32) { [weak self] in
            if self?.shakingTubeID == tubeID {
                self?.shakingTubeID = nil
            }
        }
    }

    private func performPour(from srcIdx: Int, to dstIdx: Int) {
        let src = tubes[srcIdx]
        let dst = tubes[dstIdx]
        let runCount = src.topMatchingRunCount
        let moveCount = min(runCount, dst.freeSpace)
        guard moveCount > 0 else { return }

        // Save lossless Undo snapshot before mutating
        undoStack.append(MoveSnapshot(tubes: tubes, moves: moves))
        hintMove = nil
        selectedTubeIndex = nil
        isAnimatingPour = true

        let srcStartCount = src.orbs.count
        let dstStartCount = dst.orbs.count
        var movedItems: [OrbItem] = []
        for _ in 0..<moveCount {
            if let popped = tubes[srcIdx].orbs.popLast() {
                movedItems.append(popped)
            }
        }

        // Build staggered parabolic flight tokens
        var tokens: [FlyingOrbToken] = []
        var hiddenSlots = Set<Int>()
        for step in 0..<movedItems.count {
            let item = movedItems[step]
            let fromSlot = srcStartCount - 1 - step
            let toSlot = dstStartCount + step
            tubes[dstIdx].orbs.append(item)
            hiddenSlots.insert(toSlot)
            tokens.append(
                FlyingOrbToken(
                    id: item.id,
                    color: item.color,
                    fromTube: srcIdx,
                    fromSlot: fromSlot,
                    toTube: dstIdx,
                    toSlot: toSlot,
                    delay: Double(step) * 0.055
                )
            )
        }

        moves += 1
        hiddenDestSlots[dstIdx] = hiddenSlots
        flyingOrbs = tokens

        let flightDuration = 0.26
        for (step, token) in tokens.enumerated() {
            let landDelay = token.delay + flightDuration
            DispatchQueue.main.asyncAfter(deadline: .now() + landDelay) { [weak self] in
                guard let self else { return }
                self.hiddenDestSlots[dstIdx]?.remove(token.toSlot)
                self.flyingOrbs.removeAll { $0.id == token.id }
                SoundManager.shared.playOrbDrop(stackSlot: token.toSlot, cascadeIndex: step)
                HapticsManager.shared.orbDrop(cascadeStep: step)
            }
        }

        let totalDuration = Double(max(0, tokens.count - 1)) * 0.055 + flightDuration + 0.04
        DispatchQueue.main.asyncAfter(deadline: .now() + totalDuration) { [weak self] in
            self?.finishPour(srcIdx: srcIdx, dstIdx: dstIdx)
        }
    }

    private func finishPour(srcIdx: Int, dstIdx: Int) {
        hiddenDestSlots = [:]
        flyingOrbs = []
        isAnimatingPour = false

        // Reveal newly exposed Mystery Orb on source tube if hidden
        if let lastIdx = tubes[srcIdx].orbs.indices.last, !tubes[srcIdx].orbs[lastIdx].isRevealed {
            let revealedID = tubes[srcIdx].orbs[lastIdx].id
            withAnimation(.spring(response: 0.34, dampingFraction: 0.72)) {
                tubes[srcIdx].orbs[lastIdx].isRevealed = true
                revealedOrbIDs.insert(revealedID)
            }
            SoundManager.shared.playMysteryReveal()
            HapticsManager.shared.mysteryReveal()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.65) { [weak self] in
                self?.revealedOrbIDs.remove(revealedID)
            }
        }

        // Check if destination vial just became sealed complete!
        if tubes[dstIdx].isComplete(targetSize: currentLevel.colorSize) {
            let tubeID = tubes[dstIdx].id
            celebratingTubeIDs.insert(tubeID)
            SoundManager.shared.playTubeComplete(completedCount: completedTubeCount)
            HapticsManager.shared.tubeComplete()
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
                self?.celebratingTubeIDs.remove(tubeID)
            }
        }

        // Check Win condition
        if checkVictory() {
            handleVictory()
            return
        }

        // Check Deadlock
        let hasMoves = BallSortSolver.hasUsefulLegalMove(tubes: tubes, targetSize: currentLevel.colorSize)
        withAnimation(.easeInOut(duration: 0.25)) {
            isDeadlocked = !hasMoves
        }
    }

    private func checkVictory() -> Bool {
        for tube in tubes where !tube.isEmpty {
            if !tube.isComplete(targetSize: currentLevel.colorSize) {
                return false
            }
        }
        return true
    }

    private func handleVictory() {
        isDeadlocked = false
        let par = currentLevel.parMoves
        let stars: Int
        if !usedBonusTube && moves <= par + 4 {
            stars = 3
        } else if moves <= par + 12 {
            stars = 2
        } else {
            stars = 1
        }

        lastEarnedStars = stars
        var isNewBest = false

        if currentLevel.isDaily, let key = currentLevel.dailyDateKey {
            if !progress.dailyCompletedKeys.contains(key) {
                progress.dailyCompletedKeys.insert(key)
                updateDailyStreak(with: key)
                progress.hintsRemaining = min(15, progress.hintsRemaining + 1)
                isNewBest = true
            }
        } else {
            let existing = progress.records[currentLevel.id]
            if let prev = existing {
                let bestMoves = min(prev.bestMoves, moves)
                let bestStars = max(prev.stars, stars)
                if bestMoves < prev.bestMoves || bestStars > prev.stars {
                    isNewBest = true
                }
                progress.records[currentLevel.id] = LevelRecord(bestMoves: bestMoves, stars: bestStars)
            } else {
                isNewBest = true
                progress.records[currentLevel.id] = LevelRecord(bestMoves: moves, stars: stars)
                progress.totalClearsForHintRefill += 1
                if progress.totalClearsForHintRefill % 2 == 0 {
                    progress.hintsRemaining = min(15, progress.hintsRemaining + 1)
                }
            }
        }

        lastWasNewBest = isNewBest
        saveProgress()

        victoryBurstTrigger += 1
        SoundManager.shared.playLevelVictory()
        HapticsManager.shared.levelVictory()

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { [weak self] in
            withAnimation(.spring(response: 0.42, dampingFraction: 0.82)) {
                self?.isLevelComplete = true
            }
        }
    }

    private func updateDailyStreak(with todayKey: String) {
        if let last = progress.lastDailyKey {
            if let yesterday = previousUTCDateKey(before: todayKey), last == yesterday {
                progress.dailyStreak += 1
            } else if last != todayKey {
                progress.dailyStreak = 1
            }
        } else {
            progress.dailyStreak = 1
        }
        progress.lastDailyKey = todayKey
    }

    private func previousUTCDateKey(before key: String) -> String? {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        guard let date = formatter.date(from: key),
              let prev = Calendar(identifier: .gregorian).date(byAdding: .day, value: -1, to: date) else {
            return nil
        }
        return formatter.string(from: prev)
    }

    // MARK: - Tools: Undo, Live A* Hint, +1 Extra Glass Vial

    func undo() {
        guard canUndo, let snapshot = undoStack.popLast() else { return }
        withAnimation(.spring(response: 0.28, dampingFraction: 0.8)) {
            tubes = snapshot.tubes
            moves = snapshot.moves
            selectedTubeIndex = nil
            hintMove = nil
            isDeadlocked = false
        }
        HapticsManager.shared.undoOrReset()
        SoundManager.shared.playUndo()
    }

    func addBonusTube() {
        guard canAddBonusTube else { return }
        let newID = (tubes.map(\.id).max() ?? 0) + 1
        // Give a helpful half-size or full glass buffer (min(2, colorSize) for tight feel or full empty? Let's give capacity = min(2, colorSize) if > 12 tubes else full capacity so it always rescues cleanly!)
        let cap = currentLevel.colorSize
        withAnimation(.spring(response: 0.36, dampingFraction: 0.78)) {
            tubes.append(TubeState(id: newID, capacity: cap, orbs: [], isBonusTube: true))
            usedBonusTube = true
            isDeadlocked = false
            hintMove = nil
        }
        SoundManager.shared.playHintChime()
        HapticsManager.shared.tubeComplete()
        showTransientBanner("Added an extra glass vessel! (2★ max on this run)", duration: 3.4)
    }

    func requestHint() {
        guard !isAnimatingPour, !isLevelComplete, !isComputingHint else { return }
        if progress.hintsRemaining <= 0 {
            showTransientBanner("Complete 2 new levels or Daily Sort to refill Hints.", duration: 3.5)
            HapticsManager.shared.invalidTap()
            return
        }

        // If hint is already shown for this exact state, just re-chime without spending again
        if hintMove != nil {
            SoundManager.shared.playHintChime()
            HapticsManager.shared.orbLift()
            return
        }

        isComputingHint = true
        let rawTubes = tubes.map { $0.orbs.map(\.color.rawValue) }
        let capacities = tubes.map(\.capacity)
        let colorSize = currentLevel.colorSize

        hintTask?.cancel()
        hintTask = Task { [weak self] in
            let found = await Task.detached(priority: .userInitiated) {
                BallSortSolver.findNextMove(
                    tubes: rawTubes,
                    capacities: capacities,
                    colorSize: colorSize,
                    maxExpansions: 32_000,
                    weight: 1.9
                )
            }.value

            guard let self, !Task.isCancelled else { return }
            self.isComputingHint = false

            if let move = found {
                self.progress.hintsRemaining = max(0, self.progress.hintsRemaining - 1)
                self.saveProgress()
                withAnimation(.spring(response: 0.3, dampingFraction: 0.78)) {
                    self.selectedTubeIndex = move.from
                    self.hintMove = HintMove(fromIndex: move.from, toIndex: move.to)
                }
                SoundManager.shared.playHintChime()
                HapticsManager.shared.orbLift()
            } else {
                self.showTransientBanner("No winning path from here — try Undo or +Tube.", duration: 3.6)
                HapticsManager.shared.invalidTap()
            }
        }
    }

    // MARK: - Helpers

    private func showTransientBanner(_ message: String, duration: Double) {
        bannerTask?.cancel()
        withAnimation(.easeInOut(duration: 0.22)) {
            statusBanner = message
        }
        bannerTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: UInt64(duration * 1_000_000_000))
            guard let self, !Task.isCancelled else { return }
            withAnimation(.easeInOut(duration: 0.25)) {
                self.statusBanner = nil
            }
        }
    }

    private func saveProgress() {
        if let encoded = try? JSONEncoder().encode(progress) {
            UserDefaults.standard.set(encoded, forKey: progressKey)
        }
    }
}
