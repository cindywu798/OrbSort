import SwiftUI

// MARK: - 12 Perceptually Distinct Murano Glass Orb Colors

enum OrbColor: Int, CaseIterable, Codable, Hashable, Identifiable {
    case coral = 0
    case amber = 1
    case sapphire = 2
    case emerald = 3
    case amethyst = 4
    case tangerine = 5
    case lagoon = 6
    case rose = 7
    case peridot = 8
    case bronze = 9
    case indigo = 10
    case pearl = 11

    var id: Int { rawValue }

    var displayName: String {
        switch self {
        case .coral: return "Crimson Coral"
        case .amber: return "Sunlit Amber"
        case .sapphire: return "Cobalt Sapphire"
        case .emerald: return "Jade Emerald"
        case .amethyst: return "Royal Amethyst"
        case .tangerine: return "Warm Tangerine"
        case .lagoon: return "Lagoon Cyan"
        case .rose: return "Rose Quartz"
        case .peridot: return "Lime Peridot"
        case .bronze: return "Spiced Bronze"
        case .indigo: return "Deep Indigo"
        case .pearl: return "Silver Pearl"
        }
    }

    /// Rich midtone body color for the Murano glass sphere.
    var primaryColor: Color {
        switch self {
        case .coral:     return Color(red: 0.91, green: 0.27, blue: 0.35)
        case .amber:     return Color(red: 0.96, green: 0.72, blue: 0.14)
        case .sapphire:  return Color(red: 0.18, green: 0.49, blue: 0.95)
        case .emerald:   return Color(red: 0.10, green: 0.73, blue: 0.54)
        case .amethyst:  return Color(red: 0.61, green: 0.34, blue: 0.90)
        case .tangerine: return Color(red: 0.96, green: 0.47, blue: 0.15)
        case .lagoon:    return Color(red: 0.08, green: 0.74, blue: 0.86)
        case .rose:      return Color(red: 0.94, green: 0.46, blue: 0.74)
        case .peridot:   return Color(red: 0.56, green: 0.81, blue: 0.18)
        case .bronze:    return Color(red: 0.62, green: 0.40, blue: 0.25)
        case .indigo:    return Color(red: 0.27, green: 0.28, blue: 0.68)
        case .pearl:     return Color(red: 0.65, green: 0.72, blue: 0.80)
        }
    }

    /// Subsurface luminous highlight tint inside the sphere.
    var glowColor: Color {
        switch self {
        case .coral:     return Color(red: 1.00, green: 0.68, blue: 0.64)
        case .amber:     return Color(red: 1.00, green: 0.94, blue: 0.62)
        case .sapphire:  return Color(red: 0.62, green: 0.85, blue: 1.00)
        case .emerald:   return Color(red: 0.58, green: 0.98, blue: 0.86)
        case .amethyst:  return Color(red: 0.86, green: 0.71, blue: 1.00)
        case .tangerine: return Color(red: 1.00, green: 0.80, blue: 0.55)
        case .lagoon:    return Color(red: 0.64, green: 0.96, blue: 1.00)
        case .rose:      return Color(red: 1.00, green: 0.78, blue: 0.91)
        case .peridot:   return Color(red: 0.86, green: 0.98, blue: 0.62)
        case .bronze:    return Color(red: 0.89, green: 0.72, blue: 0.56)
        case .indigo:    return Color(red: 0.64, green: 0.67, blue: 0.98)
        case .pearl:     return Color(red: 0.94, green: 0.97, blue: 1.00)
        }
    }

    /// Deep rim shadow tone for 3D glass depth.
    var deepColor: Color {
        switch self {
        case .coral:     return Color(red: 0.54, green: 0.08, blue: 0.16)
        case .amber:     return Color(red: 0.66, green: 0.39, blue: 0.02)
        case .sapphire:  return Color(red: 0.06, green: 0.21, blue: 0.58)
        case .emerald:   return Color(red: 0.02, green: 0.38, blue: 0.28)
        case .amethyst:  return Color(red: 0.30, green: 0.11, blue: 0.54)
        case .tangerine: return Color(red: 0.58, green: 0.20, blue: 0.03)
        case .lagoon:    return Color(red: 0.02, green: 0.39, blue: 0.52)
        case .rose:      return Color(red: 0.58, green: 0.15, blue: 0.42)
        case .peridot:   return Color(red: 0.26, green: 0.46, blue: 0.04)
        case .bronze:    return Color(red: 0.33, green: 0.18, blue: 0.09)
        case .indigo:    return Color(red: 0.11, green: 0.11, blue: 0.38)
        case .pearl:     return Color(red: 0.33, green: 0.39, blue: 0.48)
        }
    }

    /// High-contrast SF Symbol icon for Colorblind Symbol Mode.
    var symbolName: String {
        switch self {
        case .coral:     return "heart.fill"
        case .amber:     return "sun.max.fill"
        case .sapphire:  return "drop.fill"
        case .emerald:   return "leaf.fill"
        case .amethyst:  return "diamond.fill"
        case .tangerine: return "flame.fill"
        case .lagoon:    return "wind"
        case .rose:      return "sparkles"
        case .peridot:   return "star.fill"
        case .bronze:    return "hexagon.fill"
        case .indigo:    return "moon.fill"
        case .pearl:     return "circle.grid.cross.fill"
        }
    }

    /// Contrasting ink color for the colorblind symbol on top of the orb.
    var symbolInkColor: Color {
        switch self {
        case .amber, .peridot, .pearl:
            return Color(red: 0.14, green: 0.12, blue: 0.10).opacity(0.84)
        default:
            return Color.white.opacity(0.92)
        }
    }
}

// MARK: - Difficulty Tiers & Chapters

enum DifficultyTier: String, Codable, CaseIterable, Identifiable {
    case easy = "Easy"
    case medium = "Medium"
    case tricky = "Tricky"
    case hard = "Hard"
    case expert = "Expert"
    case master = "Master"

    var id: String { rawValue }

    var badgeColor: Color {
        switch self {
        case .easy:   return Color(red: 0.16, green: 0.68, blue: 0.48)
        case .medium: return Color(red: 0.18, green: 0.54, blue: 0.88)
        case .tricky: return Color(red: 0.58, green: 0.38, blue: 0.86)
        case .hard:   return Color(red: 0.90, green: 0.49, blue: 0.16)
        case .expert: return Color(red: 0.85, green: 0.24, blue: 0.36)
        case .master: return Color(red: 0.78, green: 0.56, blue: 0.14)
        }
    }
}

struct ChapterDefinition: Identifiable {
    let id: Int
    let title: String
    let subtitle: String
    let difficulty: DifficultyTier
    let iconName: String
    let mechanicSummary: String
    let levelRange: ClosedRange<Int>
}

// MARK: - Runtime Board & Orb Models

struct OrbItem: Identifiable, Equatable, Codable {
    let id: UUID
    let color: OrbColor
    var isRevealed: Bool

    init(id: UUID = UUID(), color: OrbColor, isRevealed: Bool = true) {
        self.id = id
        self.color = color
        self.isRevealed = isRevealed
    }
}

struct TubeState: Identifiable, Equatable {
    let id: Int
    let capacity: Int
    var orbs: [OrbItem]
    var isBonusTube: Bool = false

    var isEmpty: Bool { orbs.isEmpty }
    var isFull: Bool { orbs.count >= capacity }
    var freeSpace: Int { max(0, capacity - orbs.count) }
    var topOrb: OrbItem? { orbs.last }
    var topColor: OrbColor? { orbs.last?.color }

    /// Count of contiguous revealed orbs matching the top orb color.
    var topMatchingRunCount: Int {
        guard let top = orbs.last, top.isRevealed else { return 0 }
        var count = 0
        for item in orbs.reversed() {
            if item.isRevealed && item.color == top.color {
                count += 1
            } else {
                break
            }
        }
        return count
    }

    var isMonochrome: Bool {
        guard let first = orbs.first else { return false }
        return orbs.allSatisfy { $0.color == first.color }
    }

    /// A tube is sealed complete when it holds a full set of one revealed color.
    func isComplete(targetSize: Int) -> Bool {
        orbs.count == targetSize &&
        capacity >= targetSize &&
        isMonochrome &&
        orbs.allSatisfy { $0.isRevealed }
    }

    func isMiniBuffer(targetSize: Int) -> Bool {
        capacity < targetSize
    }
}

struct LevelDefinition: Identifiable, Equatable {
    let id: Int
    let chapter: Int
    let name: String
    let difficulty: DifficultyTier
    let colorSize: Int
    let initialTubes: [[Int]]
    let capacities: [Int]
    let isMystery: Bool
    let parMoves: Int
    var isDaily: Bool = false
    var dailyDateKey: String? = nil

    var colorCount: Int {
        let totalOrbs = initialTubes.reduce(0) { $0 + $1.count }
        return colorSize > 0 ? totalOrbs / colorSize : 0
    }

    var hasMiniBuffer: Bool {
        capacities.contains { $0 < colorSize }
    }

    var hasTallVessels: Bool {
        colorSize >= 5
    }

    var hasSingleBuffer: Bool {
        let emptyCount = initialTubes.filter { $0.isEmpty }.count
        return emptyCount == 1
    }
}

struct MoveSnapshot {
    let tubes: [TubeState]
    let moves: Int
}

struct HintMove: Equatable {
    let fromIndex: Int
    let toIndex: Int
}

struct FlyingOrbToken: Identifiable, Equatable {
    let id: UUID
    let color: OrbColor
    let fromTube: Int
    let fromSlot: Int
    let toTube: Int
    let toSlot: Int
    let delay: Double
}

// MARK: - Persistence & Themes

struct LevelRecord: Codable, Equatable {
    var bestMoves: Int
    var stars: Int
}

enum StudioTheme: String, CaseIterable, Codable, Identifiable {
    case sunlitAtelier = "sunlitAtelier"
    case botanicalConservatory = "botanicalConservatory"
    case twilightObservatory = "twilightObservatory"
    case gildedApothecary = "gildedApothecary"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .sunlitAtelier: return "Sunlit Atelier"
        case .botanicalConservatory: return "Botanical Glass"
        case .twilightObservatory: return "Twilight Observatory"
        case .gildedApothecary: return "Gilded Apothecary"
        }
    }

    var subtitle: String {
        switch self {
        case .sunlitAtelier: return "Warm alabaster linen & sunlit crystal"
        case .botanicalConservatory: return "Sage parchment & terracotta brass"
        case .twilightObservatory: return "Midnight sapphire velvet & moonlit glass"
        case .gildedApothecary: return "Smoked walnut & antique amber gold"
        }
    }

    var starsRequired: Int {
        switch self {
        case .sunlitAtelier: return 0
        case .botanicalConservatory: return 12
        case .twilightObservatory: return 30
        case .gildedApothecary: return 55
        }
    }

    var isDark: Bool {
        switch self {
        case .sunlitAtelier, .botanicalConservatory: return false
        case .twilightObservatory, .gildedApothecary: return true
        }
    }
}

struct SavedProgress: Codable {
    var records: [Int: LevelRecord] = [:]
    var hintsRemaining: Int = 5
    var totalClearsForHintRefill: Int = 0
    var dailyCompletedKeys: Set<String> = []
    var dailyStreak: Int = 0
    var lastDailyKey: String? = nil
    var selectedTheme: StudioTheme = .sunlitAtelier
}

enum AppScreen: Equatable {
    case title
    case levels
    case game
}
