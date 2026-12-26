import Foundation

/// All 60 mathematically solver-verified progressive levels (Easy -> Master)
/// plus deterministic UTC Daily Sort puzzle generation.
enum LevelCatalog {

    static let chapters: [ChapterDefinition] = [
        ChapterDefinition(id: 1, title: "First Pour", subtitle: "2–5 Murano hues · Relaxed warmup", difficulty: .easy, iconName: "drop.fill", mechanicSummary: "Classic 4-orb glass vials", levelRange: 1...10),
        ChapterDefinition(id: 2, title: "Rising Spectrum", subtitle: "6–8 interwoven colors · Deeper planning", difficulty: .medium, iconName: "sparkles", mechanicSummary: "Layered 6–8 color stacks", levelRange: 11...20),
        ChapterDefinition(id: 3, title: "Mystery Veils", subtitle: "Frosted ? orbs reveal as you uncover them", difficulty: .tricky, iconName: "eye.slash.fill", mechanicSummary: "Hidden Mystery Orbs", levelRange: 21...30),
        ChapterDefinition(id: 4, title: "Tall & Tight", subtitle: "5-orb chalices, mini buffers & single sanctuary", difficulty: .hard, iconName: "flask.fill", mechanicSummary: "5-Orb Vials & Mini Buffers", levelRange: 31...40),
        ChapterDefinition(id: 5, title: "Grand Palette", subtitle: "9–11 rich hues · Long tactical chains", difficulty: .expert, iconName: "diamond.fill", mechanicSummary: "9–11 Colors + Mystery Mix", levelRange: 41...50),
        ChapterDefinition(id: 6, title: "Master's Crucible", subtitle: "Up to 12 colors, tall vials & tight margins", difficulty: .master, iconName: "crown.fill", mechanicSummary: "All Mechanics Combined", levelRange: 51...60),
    ]

    static let levels: [LevelDefinition] = [
        LevelDefinition(id: 1, chapter: 1, name: "First Pour", difficulty: .easy, colorSize: 4, initialTubes: [[0, 0, 1, 1], [1, 1, 0, 0], []], capacities: [4, 4, 4], isMystery: false, parMoves: 3),
        LevelDefinition(id: 2, chapter: 1, name: "Three Hues", difficulty: .easy, colorSize: 4, initialTubes: [[2, 2, 2, 1], [1, 0, 0, 1], [1, 0, 0, 2], [], []], capacities: [4, 4, 4, 4, 4], isMystery: false, parMoves: 7),
        LevelDefinition(id: 3, chapter: 1, name: "Gentle Cascade", difficulty: .easy, colorSize: 4, initialTubes: [[1, 1, 0, 2], [0, 1, 1, 0], [2, 0, 2, 2], [], []], capacities: [4, 4, 4, 4, 4], isMystery: false, parMoves: 7),
        LevelDefinition(id: 4, chapter: 1, name: "Prism Quartet", difficulty: .easy, colorSize: 4, initialTubes: [[1, 3, 2, 2], [1, 0, 3, 1], [2, 0, 3, 3], [1, 0, 0, 2], [], []], capacities: [4, 4, 4, 4, 4, 4], isMystery: false, parMoves: 12),
        LevelDefinition(id: 5, chapter: 1, name: "Morning Light", difficulty: .easy, colorSize: 4, initialTubes: [[0, 0, 2, 1], [3, 1, 2, 0], [1, 1, 2, 2], [3, 0, 3, 3], [], []], capacities: [4, 4, 4, 4, 4, 4], isMystery: false, parMoves: 10),
        LevelDefinition(id: 6, chapter: 1, name: "Crystal Rhythm", difficulty: .easy, colorSize: 4, initialTubes: [[3, 0, 1, 2], [3, 1, 3, 2], [0, 0, 0, 2], [2, 3, 1, 1], [], []], capacities: [4, 4, 4, 4, 4, 4], isMystery: false, parMoves: 11),
        LevelDefinition(id: 7, chapter: 1, name: "Five Jewels", difficulty: .easy, colorSize: 4, initialTubes: [[4, 1, 4, 3], [0, 2, 2, 0], [3, 4, 2, 0], [3, 1, 0, 1], [2, 1, 3, 4], [], []], capacities: [4, 4, 4, 4, 4, 4, 4], isMystery: false, parMoves: 17),
        LevelDefinition(id: 8, chapter: 1, name: "Atelier Balance", difficulty: .easy, colorSize: 4, initialTubes: [[4, 0, 4, 2], [2, 1, 3, 0], [1, 4, 1, 2], [3, 4, 0, 0], [2, 3, 1, 3], [], []], capacities: [4, 4, 4, 4, 4, 4, 4], isMystery: false, parMoves: 17),
        LevelDefinition(id: 9, chapter: 1, name: "Sunlit Shelf", difficulty: .easy, colorSize: 4, initialTubes: [[0, 3, 0, 4], [3, 2, 0, 4], [2, 4, 0, 2], [3, 1, 1, 3], [1, 1, 4, 2], [], []], capacities: [4, 4, 4, 4, 4, 4, 4], isMystery: false, parMoves: 15),
        LevelDefinition(id: 10, chapter: 1, name: "Glassblower's Exam", difficulty: .easy, colorSize: 4, initialTubes: [[2, 0, 2, 1], [3, 4, 3, 0], [4, 1, 0, 3], [4, 2, 2, 3], [1, 0, 1, 4], [], []], capacities: [4, 4, 4, 4, 4, 4, 4], isMystery: false, parMoves: 18),
        LevelDefinition(id: 11, chapter: 2, name: "Sixfold Harmony", difficulty: .medium, colorSize: 4, initialTubes: [[1, 5, 5, 2], [0, 4, 2, 2], [1, 4, 3, 0], [4, 3, 0, 1], [5, 4, 1, 0], [3, 2, 5, 3], [], []], capacities: [4, 4, 4, 4, 4, 4, 4, 4], isMystery: false, parMoves: 18),
        LevelDefinition(id: 12, chapter: 2, name: "Amber Interlude", difficulty: .medium, colorSize: 4, initialTubes: [[0, 1, 4, 0], [3, 3, 1, 2], [1, 2, 4, 2], [3, 5, 3, 5], [4, 5, 5, 4], [2, 1, 0, 0], [], []], capacities: [4, 4, 4, 4, 4, 4, 4, 4], isMystery: false, parMoves: 18),
        LevelDefinition(id: 13, chapter: 2, name: "Cobalt Drift", difficulty: .medium, colorSize: 4, initialTubes: [[0, 2, 2, 5], [3, 5, 0, 4], [5, 0, 5, 1], [4, 1, 4, 1], [1, 2, 3, 0], [3, 4, 2, 3], [], []], capacities: [4, 4, 4, 4, 4, 4, 4, 4], isMystery: false, parMoves: 19),
        LevelDefinition(id: 14, chapter: 2, name: "Seven Wonders", difficulty: .medium, colorSize: 4, initialTubes: [[0, 3, 2, 2], [4, 6, 0, 6], [1, 1, 5, 1], [5, 0, 5, 2], [0, 1, 3, 4], [3, 3, 6, 5], [4, 4, 2, 6], [], []], capacities: [4, 4, 4, 4, 4, 4, 4, 4, 4], isMystery: false, parMoves: 20),
        LevelDefinition(id: 15, chapter: 2, name: "Emerald Weave", difficulty: .medium, colorSize: 4, initialTubes: [[3, 0, 5, 4], [2, 4, 3, 2], [6, 1, 0, 2], [1, 2, 3, 5], [3, 6, 1, 6], [0, 4, 6, 1], [5, 4, 5, 0], [], []], capacities: [4, 4, 4, 4, 4, 4, 4, 4, 4], isMystery: false, parMoves: 24),
        LevelDefinition(id: 16, chapter: 2, name: "Murano Mosaic", difficulty: .medium, colorSize: 4, initialTubes: [[3, 6, 0, 1], [4, 5, 3, 0], [1, 2, 6, 2], [1, 6, 4, 2], [0, 0, 3, 5], [4, 2, 1, 5], [4, 3, 5, 6], [], []], capacities: [4, 4, 4, 4, 4, 4, 4, 4, 4], isMystery: false, parMoves: 25),
        LevelDefinition(id: 17, chapter: 2, name: "Octet Cascade", difficulty: .medium, colorSize: 4, initialTubes: [[7, 7, 3, 1], [0, 7, 4, 4], [7, 2, 3, 2], [5, 6, 6, 0], [6, 5, 1, 3], [0, 1, 5, 5], [1, 2, 6, 3], [0, 2, 4, 4], [], []], capacities: [4, 4, 4, 4, 4, 4, 4, 4, 4, 4], isMystery: false, parMoves: 24),
        LevelDefinition(id: 18, chapter: 2, name: "Refracted Path", difficulty: .medium, colorSize: 4, initialTubes: [[6, 5, 2, 7], [7, 5, 2, 6], [3, 1, 3, 0], [1, 6, 7, 4], [2, 5, 3, 0], [4, 4, 4, 1], [5, 3, 1, 0], [6, 0, 7, 2], [], []], capacities: [4, 4, 4, 4, 4, 4, 4, 4, 4, 4], isMystery: false, parMoves: 26),
        LevelDefinition(id: 19, chapter: 2, name: "Chromatic Lock", difficulty: .medium, colorSize: 4, initialTubes: [[6, 6, 3, 4], [1, 0, 5, 2], [3, 1, 4, 6], [6, 5, 5, 2], [0, 5, 7, 7], [2, 0, 7, 3], [4, 1, 7, 3], [1, 2, 0, 4], [], []], capacities: [4, 4, 4, 4, 4, 4, 4, 4, 4, 4], isMystery: false, parMoves: 26),
        LevelDefinition(id: 20, chapter: 2, name: "Spectrum Mastery", difficulty: .medium, colorSize: 4, initialTubes: [[0, 3, 4, 3], [0, 3, 5, 4], [6, 5, 1, 6], [6, 7, 2, 0], [7, 1, 2, 0], [1, 5, 7, 6], [1, 2, 4, 5], [2, 4, 7, 3], [], []], capacities: [4, 4, 4, 4, 4, 4, 4, 4, 4, 4], isMystery: false, parMoves: 28),
        LevelDefinition(id: 21, chapter: 3, name: "Frosted Glass", difficulty: .tricky, colorSize: 4, initialTubes: [[3, 2, 2, 0], [3, 4, 4, 4], [3, 4, 2, 0], [1, 0, 3, 1], [1, 2, 1, 0], [], []], capacities: [4, 4, 4, 4, 4, 4, 4], isMystery: true, parMoves: 15),
        LevelDefinition(id: 22, chapter: 3, name: "Hidden Depths", difficulty: .tricky, colorSize: 4, initialTubes: [[4, 3, 0, 1], [0, 2, 3, 5], [4, 4, 1, 3], [3, 0, 2, 1], [5, 2, 1, 5], [4, 5, 2, 0], [], []], capacities: [4, 4, 4, 4, 4, 4, 4, 4], isMystery: true, parMoves: 20),
        LevelDefinition(id: 23, chapter: 3, name: "Silver Mist", difficulty: .tricky, colorSize: 4, initialTubes: [[4, 0, 2, 3], [1, 5, 5, 5], [3, 1, 5, 4], [0, 2, 2, 0], [0, 1, 4, 4], [3, 2, 3, 1], [], []], capacities: [4, 4, 4, 4, 4, 4, 4, 4], isMystery: true, parMoves: 17),
        LevelDefinition(id: 24, chapter: 3, name: "Veiled Prism", difficulty: .tricky, colorSize: 4, initialTubes: [[6, 2, 3, 1], [5, 5, 3, 6], [0, 6, 2, 2], [0, 0, 2, 1], [4, 5, 3, 4], [1, 1, 5, 0], [4, 4, 3, 6], [], []], capacities: [4, 4, 4, 4, 4, 4, 4, 4, 4], isMystery: true, parMoves: 19),
        LevelDefinition(id: 25, chapter: 3, name: "Secret Chamber", difficulty: .tricky, colorSize: 4, initialTubes: [[0, 4, 0, 0], [3, 2, 6, 1], [3, 0, 6, 5], [5, 5, 6, 3], [1, 6, 4, 4], [4, 5, 1, 2], [1, 2, 2, 3], [], []], capacities: [4, 4, 4, 4, 4, 4, 4, 4, 4], isMystery: true, parMoves: 22),
        LevelDefinition(id: 26, chapter: 3, name: "Blind Deduction", difficulty: .tricky, colorSize: 4, initialTubes: [[3, 0, 0, 4], [2, 4, 0, 4], [2, 2, 3, 2], [0, 6, 5, 3], [5, 3, 1, 5], [4, 5, 1, 6], [6, 1, 1, 6], [], []], capacities: [4, 4, 4, 4, 4, 4, 4, 4, 4], isMystery: true, parMoves: 23),
        LevelDefinition(id: 27, chapter: 3, name: "Shrouded Octet", difficulty: .tricky, colorSize: 4, initialTubes: [[3, 6, 7, 2], [0, 2, 4, 7], [6, 2, 1, 6], [4, 1, 4, 3], [0, 5, 6, 1], [5, 5, 3, 3], [4, 0, 0, 2], [5, 7, 1, 7], [], []], capacities: [4, 4, 4, 4, 4, 4, 4, 4, 4, 4], isMystery: true, parMoves: 24),
        LevelDefinition(id: 28, chapter: 3, name: "Whispering Vials", difficulty: .tricky, colorSize: 4, initialTubes: [[0, 1, 7, 3], [3, 6, 2, 3], [6, 1, 5, 7], [4, 6, 3, 7], [5, 4, 0, 2], [7, 1, 1, 4], [2, 0, 5, 6], [4, 0, 5, 2], [], []], capacities: [4, 4, 4, 4, 4, 4, 4, 4, 4, 4], isMystery: true, parMoves: 27),
        LevelDefinition(id: 29, chapter: 3, name: "Fog of Murano", difficulty: .tricky, colorSize: 4, initialTubes: [[5, 3, 7, 0], [5, 0, 3, 7], [7, 1, 2, 1], [6, 6, 5, 3], [5, 2, 7, 0], [3, 6, 6, 2], [1, 4, 2, 1], [0, 4, 4, 4], [], []], capacities: [4, 4, 4, 4, 4, 4, 4, 4, 4, 4], isMystery: true, parMoves: 25),
        LevelDefinition(id: 30, chapter: 3, name: "Oracle's Cabinet", difficulty: .tricky, colorSize: 4, initialTubes: [[3, 6, 4, 1], [2, 2, 0, 1], [7, 4, 4, 3], [3, 6, 7, 5], [0, 3, 0, 1], [7, 1, 5, 7], [2, 0, 5, 4], [5, 2, 6, 6], [], []], capacities: [4, 4, 4, 4, 4, 4, 4, 4, 4, 4], isMystery: true, parMoves: 26),
        LevelDefinition(id: 31, chapter: 4, name: "Deep Chalice", difficulty: .hard, colorSize: 5, initialTubes: [[1, 0, 3, 1, 2], [4, 1, 2, 0, 0], [0, 2, 4, 2, 3], [3, 4, 3, 2, 3], [4, 1, 4, 1, 0], [], []], capacities: [5, 5, 5, 5, 5, 5, 5], isMystery: false, parMoves: 23),
        LevelDefinition(id: 32, chapter: 4, name: "Towering Stack", difficulty: .hard, colorSize: 5, initialTubes: [[1, 5, 3, 4, 0], [4, 3, 2, 0, 5], [0, 3, 4, 2, 2], [2, 4, 3, 3, 2], [5, 1, 5, 5, 0], [0, 1, 1, 4, 1], [], []], capacities: [5, 5, 5, 5, 5, 5, 5, 5], isMystery: false, parMoves: 23),
        LevelDefinition(id: 33, chapter: 4, name: "Half-Measure", difficulty: .hard, colorSize: 4, initialTubes: [[2, 1, 0, 3], [4, 0, 1, 2], [4, 0, 2, 0], [3, 5, 5, 5], [3, 4, 2, 4], [1, 5, 3, 1], [], []], capacities: [4, 4, 4, 4, 4, 4, 4, 2], isMystery: false, parMoves: 20),
        LevelDefinition(id: 34, chapter: 4, name: "Narrow Margin", difficulty: .hard, colorSize: 4, initialTubes: [[2, 3, 3, 0], [6, 4, 2, 4], [3, 1, 5, 5], [1, 1, 5, 3], [0, 2, 0, 4], [6, 1, 2, 0], [5, 6, 6, 4], [], []], capacities: [4, 4, 4, 4, 4, 4, 4, 4, 2], isMystery: false, parMoves: 21),
        LevelDefinition(id: 35, chapter: 4, name: "Fivefold Spire", difficulty: .hard, colorSize: 5, initialTubes: [[2, 6, 5, 3, 4], [3, 5, 1, 2, 2], [5, 3, 0, 4, 5], [1, 4, 1, 0, 3], [0, 1, 1, 6, 3], [6, 6, 6, 0, 4], [5, 0, 4, 2, 2], [], []], capacities: [5, 5, 5, 5, 5, 5, 5, 5, 5], isMystery: false, parMoves: 25),
        LevelDefinition(id: 36, chapter: 4, name: "Veiled Half-Vial", difficulty: .hard, colorSize: 4, initialTubes: [[0, 2, 1, 2], [2, 6, 5, 4], [1, 4, 3, 3], [3, 1, 4, 2], [5, 3, 0, 5], [6, 5, 0, 4], [1, 6, 0, 6], [], []], capacities: [4, 4, 4, 4, 4, 4, 4, 4, 2], isMystery: true, parMoves: 23),
        LevelDefinition(id: 37, chapter: 4, name: "Cathedral Glass", difficulty: .hard, colorSize: 5, initialTubes: [[6, 0, 4, 4, 5], [5, 7, 0, 0, 6], [1, 3, 1, 1, 1], [3, 2, 5, 4, 3], [2, 4, 2, 5, 3], [7, 6, 6, 2, 7], [1, 5, 7, 3, 0], [7, 4, 2, 0, 6], [], []], capacities: [5, 5, 5, 5, 5, 5, 5, 5, 5, 5], isMystery: false, parMoves: 31),
        LevelDefinition(id: 38, chapter: 4, name: "Pinch Point", difficulty: .hard, colorSize: 4, initialTubes: [[5, 5, 4, 6], [2, 2, 5, 6], [7, 4, 3, 0], [0, 3, 6, 4], [2, 7, 5, 1], [3, 0, 0, 1], [3, 1, 7, 2], [1, 7, 4, 6], [], []], capacities: [4, 4, 4, 4, 4, 4, 4, 4, 4, 2], isMystery: false, parMoves: 25),
        LevelDefinition(id: 39, chapter: 4, name: "Single Sanctuary", difficulty: .hard, colorSize: 4, initialTubes: [[0, 3, 0, 2], [4, 3, 4, 1], [1, 0, 3, 3], [2, 1, 0, 2], [4, 1, 2, 4], []], capacities: [4, 4, 4, 4, 4, 4], isMystery: false, parMoves: 16),
        LevelDefinition(id: 40, chapter: 4, name: "Apothecary Vault", difficulty: .hard, colorSize: 5, initialTubes: [[0, 0, 4, 1, 6], [1, 3, 2, 6, 6], [7, 5, 4, 1, 2], [4, 2, 3, 6, 7], [4, 7, 4, 0, 2], [6, 5, 5, 2, 3], [1, 0, 0, 7, 3], [5, 3, 7, 5, 1], [], []], capacities: [5, 5, 5, 5, 5, 5, 5, 5, 5, 3], isMystery: false, parMoves: 33),
        LevelDefinition(id: 41, chapter: 5, name: "Nine Muses", difficulty: .expert, colorSize: 4, initialTubes: [[3, 8, 7, 7], [0, 3, 5, 4], [5, 3, 4, 8], [1, 4, 3, 1], [6, 1, 2, 1], [5, 6, 5, 8], [8, 7, 0, 0], [4, 2, 6, 6], [2, 7, 2, 0], [], []], capacities: [4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4], isMystery: false, parMoves: 29),
        LevelDefinition(id: 42, chapter: 5, name: "Luminous Lattice", difficulty: .expert, colorSize: 4, initialTubes: [[7, 8, 2, 2], [6, 6, 4, 3], [4, 6, 3, 1], [0, 4, 0, 5], [4, 7, 5, 1], [6, 5, 1, 5], [2, 1, 3, 7], [8, 8, 3, 8], [0, 7, 2, 0], [], []], capacities: [4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4], isMystery: false, parMoves: 29),
        LevelDefinition(id: 43, chapter: 5, name: "Shadowed Nine", difficulty: .expert, colorSize: 4, initialTubes: [[7, 3, 0, 5], [1, 5, 8, 4], [4, 7, 6, 0], [3, 5, 8, 2], [1, 1, 3, 7], [3, 1, 4, 5], [6, 2, 0, 8], [8, 0, 2, 6], [4, 2, 7, 6], [], []], capacities: [4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4], isMystery: true, parMoves: 30),
        LevelDefinition(id: 44, chapter: 5, name: "Phantom Spectrum", difficulty: .expert, colorSize: 4, initialTubes: [[3, 8, 2, 2], [6, 8, 7, 5], [0, 5, 4, 3], [7, 8, 3, 2], [1, 6, 7, 1], [4, 7, 0, 0], [4, 1, 6, 5], [0, 1, 6, 5], [2, 8, 3, 4], [], []], capacities: [4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4], isMystery: true, parMoves: 28),
        LevelDefinition(id: 45, chapter: 5, name: "Decadent Prism", difficulty: .expert, colorSize: 4, initialTubes: [[0, 1, 7, 5], [5, 3, 7, 0], [9, 6, 9, 3], [8, 9, 8, 3], [4, 9, 6, 2], [2, 1, 8, 1], [4, 2, 6, 3], [1, 2, 5, 7], [0, 0, 4, 5], [7, 8, 4, 6], [], []], capacities: [4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4], isMystery: false, parMoves: 34),
        LevelDefinition(id: 46, chapter: 5, name: "Royal Treasury", difficulty: .expert, colorSize: 4, initialTubes: [[5, 4, 9, 4], [1, 2, 2, 8], [5, 3, 0, 8], [8, 0, 2, 8], [6, 1, 5, 9], [3, 9, 3, 6], [6, 6, 3, 7], [7, 2, 1, 4], [0, 7, 9, 0], [1, 5, 7, 4], [], []], capacities: [4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4], isMystery: false, parMoves: 33),
        LevelDefinition(id: 47, chapter: 5, name: "Grand Monolith", difficulty: .expert, colorSize: 5, initialTubes: [[3, 1, 1, 0, 6], [0, 7, 2, 4, 4], [8, 3, 6, 8, 0], [5, 3, 5, 7, 8], [2, 2, 4, 4, 3], [7, 7, 7, 0, 2], [8, 5, 5, 2, 0], [8, 1, 1, 4, 6], [6, 3, 6, 1, 5], [], []], capacities: [5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5], isMystery: false, parMoves: 34),
        LevelDefinition(id: 48, chapter: 5, name: "Midnight Decet", difficulty: .expert, colorSize: 4, initialTubes: [[9, 4, 3, 6], [5, 8, 0, 9], [6, 2, 5, 6], [2, 7, 8, 4], [1, 3, 0, 9], [5, 7, 3, 7], [3, 1, 0, 5], [2, 4, 7, 1], [1, 8, 9, 2], [4, 0, 6, 8], [], []], capacities: [4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4], isMystery: true, parMoves: 35),
        LevelDefinition(id: 49, chapter: 5, name: "Eleven Jewels", difficulty: .expert, colorSize: 4, initialTubes: [[10, 4, 5, 3], [8, 6, 1, 8], [9, 8, 1, 6], [8, 0, 3, 2], [1, 5, 9, 9], [7, 0, 5, 10], [7, 2, 10, 4], [6, 4, 0, 2], [6, 4, 1, 10], [7, 0, 2, 3], [5, 3, 9, 7], [], []], capacities: [4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4], isMystery: false, parMoves: 40),
        LevelDefinition(id: 50, chapter: 5, name: "Gallery of Mirrors", difficulty: .expert, colorSize: 4, initialTubes: [[10, 2, 5, 3], [2, 1, 8, 5], [8, 4, 0, 3], [10, 7, 7, 1], [5, 3, 4, 8], [7, 0, 6, 3], [5, 7, 6, 1], [9, 0, 10, 8], [9, 1, 4, 9], [6, 9, 0, 4], [6, 2, 2, 10], [], []], capacities: [4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4], isMystery: true, parMoves: 37),
        LevelDefinition(id: 51, chapter: 6, name: "Tight Decet", difficulty: .master, colorSize: 4, initialTubes: [[1, 3, 0, 6], [0, 5, 7, 3], [9, 7, 4, 5], [2, 2, 8, 0], [4, 5, 8, 5], [1, 2, 3, 9], [8, 6, 6, 1], [0, 1, 9, 6], [8, 3, 4, 7], [4, 9, 2, 7], [], []], capacities: [4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 2], isMystery: false, parMoves: 34),
        LevelDefinition(id: 52, chapter: 6, name: "Tenfold Spire", difficulty: .master, colorSize: 5, initialTubes: [[1, 3, 8, 0, 7], [9, 1, 6, 1, 7], [1, 3, 6, 4, 5], [9, 2, 0, 9, 5], [9, 6, 8, 2, 8], [4, 3, 4, 7, 1], [4, 0, 6, 3, 0], [5, 9, 7, 0, 7], [3, 2, 2, 5, 2], [4, 5, 8, 8, 6], [], []], capacities: [5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5], isMystery: false, parMoves: 45),
        LevelDefinition(id: 53, chapter: 6, name: "Razor's Edge", difficulty: .master, colorSize: 4, initialTubes: [[4, 9, 5, 10], [7, 0, 2, 10], [9, 8, 8, 3], [7, 1, 3, 0], [8, 1, 10, 4], [6, 10, 0, 5], [6, 4, 5, 7], [2, 5, 1, 2], [1, 3, 8, 6], [4, 9, 3, 0], [6, 2, 7, 9], [], []], capacities: [4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 2], isMystery: false, parMoves: 41),
        LevelDefinition(id: 54, chapter: 6, name: "Veiled Citadel", difficulty: .master, colorSize: 5, initialTubes: [[3, 10, 1, 10, 2], [7, 9, 5, 2, 9], [9, 10, 8, 0, 6], [8, 3, 9, 1, 2], [10, 6, 8, 4, 1], [4, 0, 7, 0, 1], [7, 5, 5, 2, 6], [4, 8, 8, 6, 3], [3, 0, 10, 7, 1], [7, 4, 5, 5, 4], [2, 6, 3, 9, 0], [], []], capacities: [5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5], isMystery: true, parMoves: 50),
        LevelDefinition(id: 55, chapter: 6, name: "Full Spectrum XII", difficulty: .master, colorSize: 4, initialTubes: [[6, 7, 1, 11], [3, 0, 4, 5], [8, 10, 2, 3], [6, 0, 6, 9], [9, 11, 3, 1], [10, 2, 2, 8], [9, 4, 7, 1], [6, 10, 4, 0], [0, 5, 11, 11], [7, 8, 9, 2], [5, 8, 7, 5], [1, 3, 4, 10], [], []], capacities: [4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4], isMystery: false, parMoves: 39),
        LevelDefinition(id: 56, chapter: 6, name: "Eclipse of Twelve", difficulty: .master, colorSize: 4, initialTubes: [[2, 0, 10, 0], [5, 2, 10, 10], [6, 9, 1, 5], [3, 11, 6, 10], [6, 2, 2, 1], [8, 4, 9, 7], [11, 1, 11, 4], [9, 4, 0, 3], [6, 8, 3, 5], [5, 7, 8, 4], [9, 11, 7, 1], [7, 0, 3, 8], [], []], capacities: [4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4], isMystery: true, parMoves: 38),
        LevelDefinition(id: 57, chapter: 6, name: "Blind Crucible", difficulty: .master, colorSize: 4, initialTubes: [[6, 6, 6, 5], [10, 7, 5, 7], [0, 2, 4, 8], [1, 2, 2, 1], [1, 9, 10, 8], [9, 7, 9, 4], [10, 3, 3, 3], [3, 0, 8, 2], [7, 4, 0, 5], [8, 5, 10, 6], [0, 1, 9, 4], [], []], capacities: [4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 2], isMystery: true, parMoves: 35),
        LevelDefinition(id: 58, chapter: 6, name: "Twelve Towers", difficulty: .master, colorSize: 5, initialTubes: [[4, 2, 5, 5, 11], [0, 4, 1, 7, 3], [8, 5, 10, 0, 2], [3, 3, 2, 4, 1], [1, 0, 0, 8, 10], [7, 1, 7, 9, 11], [7, 8, 2, 8, 2], [9, 4, 11, 3, 5], [10, 9, 6, 3, 10], [9, 0, 6, 11, 9], [5, 10, 6, 8, 4], [7, 11, 6, 1, 6], [], []], capacities: [5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5], isMystery: false, parMoves: 51),
        LevelDefinition(id: 59, chapter: 6, name: "Master's Bottleneck", difficulty: .master, colorSize: 4, initialTubes: [[8, 3, 8, 3], [1, 11, 8, 6], [2, 0, 0, 2], [5, 2, 5, 4], [4, 0, 1, 6], [3, 1, 10, 7], [9, 10, 9, 8], [11, 7, 5, 11], [0, 6, 3, 9], [10, 7, 5, 6], [10, 2, 11, 4], [7, 4, 9, 1], [], []], capacities: [4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 2], isMystery: false, parMoves: 40),
        LevelDefinition(id: 60, chapter: 6, name: "Crown of Murano", difficulty: .master, colorSize: 5, initialTubes: [[6, 6, 5, 7, 7], [8, 9, 1, 2, 9], [11, 3, 7, 4, 6], [4, 2, 9, 10, 9], [2, 4, 10, 9, 8], [1, 10, 0, 6, 0], [1, 10, 4, 5, 7], [3, 7, 3, 1, 3], [10, 1, 5, 8, 2], [11, 5, 11, 0, 6], [5, 8, 0, 4, 0], [2, 8, 3, 11, 11], [], []], capacities: [5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 3], isMystery: true, parMoves: 52),
    ]

    static func level(id: Int) -> LevelDefinition {
        levels.first(where: { $0.id == id }) ?? levels[0]
    }

    static func levels(in chapter: Int) -> [LevelDefinition] {
        levels.filter { $0.chapter == chapter }
    }

    /// First level of every chapter is immediately playable so players can progress
    /// sequentially (1 -> 60) OR jump straight into any difficulty tier.
    static let chapterStarterIDs: Set<Int> = [1, 11, 21, 31, 41, 51]

    // MARK: - Deterministic UTC Daily Sort

    private struct SplitMix64 {
        private var state: UInt64
        init(seed: UInt64) { self.state = seed }
        mutating func next() -> UInt64 {
            state &+= 0x9E37_79B9_7F4A_7C15
            var z = state
            z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
            z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
            return z ^ (z >> 31)
        }
        mutating func nextInt(_ upperBound: Int) -> Int {
            guard upperBound > 1 else { return 0 }
            return Int(next() % UInt64(upperBound))
        }
    }

    static func utcDateKey(for date: Date = Date()) -> String {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(secondsFromGMT: 0) ?? .current
        let c = cal.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 2026, c.month ?? 1, c.day ?? 1)
    }

    static func dailyLevel(for date: Date = Date()) -> LevelDefinition {
        let key = utcDateKey(for: date)
        var hash: UInt64 = 0x517C_C1B7_2722_0A95
        for byte in key.utf8 {
            hash = (hash ^ UInt64(byte)) &* 0x100_0000_01B3
        }
        var rng = SplitMix64(seed: hash)
        let dayIndex = Int(hash % 7)
        let colorCount = 7 + (dayIndex % 2) // 7 or 8 colors
        let colorSize = 4
        let isMystery = (dayIndex == 2 || dayIndex == 5)
        let emptyCaps = (dayIndex == 6) ? [4, 2] : [4, 4]
        let capacities = Array(repeating: colorSize, count: colorCount) + emptyCaps

        for _ in 0..<40 {
            var pool: [Int] = []
            for c in 0..<colorCount { pool.append(contentsOf: repeatElement(c, count: colorSize)) }
            for i in stride(from: pool.count - 1, through: 1, by: -1) {
                let j = rng.nextInt(i + 1)
                pool.swapAt(i, j)
            }
            var tubes: [[Int]] = []
            var valid = true
            for t in 0..<colorCount {
                let slice = Array(pool[(t * colorSize)..<((t + 1) * colorSize)])
                if Set(slice).count == 1 { valid = false; break }
                tubes.append(slice)
            }
            if !valid { continue }
            for _ in emptyCaps { tubes.append([]) }
            if let solvedMoves = BallSortSolver.solveMoveCount(tubes: tubes, capacities: capacities, colorSize: colorSize, maxExpansions: 14_000, weight: 2.0) {
                return LevelDefinition(
                    id: 10_000,
                    chapter: 0,
                    name: "Daily Sort · \(key)",
                    difficulty: isMystery ? .tricky : (emptyCaps == [4, 2] ? .hard : .medium),
                    colorSize: colorSize,
                    initialTubes: tubes,
                    capacities: capacities,
                    isMystery: isMystery,
                    parMoves: solvedMoves,
                    isDaily: true,
                    dailyDateKey: key
                )
            }
        }
        // Guaranteed fallback to curated Level 18 if search budget exhausted
        var fallback = level(id: 18)
        fallback.isDaily = true
        fallback.dailyDateKey = key
        return fallback
    }
}
