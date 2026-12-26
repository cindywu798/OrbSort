import SwiftUI

// MARK: - Studio Theme Palettes

struct ThemePalette {
    let bgTop: Color
    let bgBottom: Color
    let radialGlow: Color
    let cardBg: Color
    let cardBorder: Color
    let textPrimary: Color
    let textSecondary: Color
    let accent: Color
    let gold: Color
    let glassFill: Color
    let glassStroke: Color
    let glassRimFill: Color
    let glassHighlight: Color
    let shadowColor: Color
    let dockBg: Color

    static func palette(for theme: StudioTheme) -> ThemePalette {
        switch theme {
        case .sunlitAtelier:
            return ThemePalette(
                bgTop: Color(red: 0.975, green: 0.962, blue: 0.938),
                bgBottom: Color(red: 0.925, green: 0.896, blue: 0.855),
                radialGlow: Color(red: 1.00, green: 0.95, blue: 0.84).opacity(0.75),
                cardBg: Color.white.opacity(0.76),
                cardBorder: Color(red: 0.78, green: 0.72, blue: 0.64).opacity(0.42),
                textPrimary: Color(red: 0.16, green: 0.14, blue: 0.13),
                textSecondary: Color(red: 0.44, green: 0.40, blue: 0.36),
                accent: Color(red: 0.17, green: 0.44, blue: 0.78),
                gold: Color(red: 0.84, green: 0.58, blue: 0.12),
                glassFill: Color.white.opacity(0.44),
                glassStroke: Color(red: 0.54, green: 0.50, blue: 0.46).opacity(0.45),
                glassRimFill: Color.white.opacity(0.68),
                glassHighlight: Color.white.opacity(0.72),
                shadowColor: Color(red: 0.25, green: 0.20, blue: 0.14).opacity(0.16),
                dockBg: Color.white.opacity(0.84)
            )
        case .botanicalConservatory:
            return ThemePalette(
                bgTop: Color(red: 0.935, green: 0.958, blue: 0.936),
                bgBottom: Color(red: 0.845, green: 0.895, blue: 0.858),
                radialGlow: Color(red: 0.95, green: 0.99, blue: 0.92).opacity(0.72),
                cardBg: Color.white.opacity(0.74),
                cardBorder: Color(red: 0.52, green: 0.64, blue: 0.55).opacity(0.38),
                textPrimary: Color(red: 0.12, green: 0.20, blue: 0.16),
                textSecondary: Color(red: 0.34, green: 0.46, blue: 0.39),
                accent: Color(red: 0.14, green: 0.56, blue: 0.42),
                gold: Color(red: 0.80, green: 0.52, blue: 0.18),
                glassFill: Color.white.opacity(0.42),
                glassStroke: Color(red: 0.35, green: 0.50, blue: 0.42).opacity(0.44),
                glassRimFill: Color.white.opacity(0.64),
                glassHighlight: Color.white.opacity(0.72),
                shadowColor: Color(red: 0.10, green: 0.22, blue: 0.16).opacity(0.16),
                dockBg: Color.white.opacity(0.82)
            )
        case .twilightObservatory:
            return ThemePalette(
                bgTop: Color(red: 0.10, green: 0.13, blue: 0.25),
                bgBottom: Color(red: 0.06, green: 0.07, blue: 0.16),
                radialGlow: Color(red: 0.24, green: 0.32, blue: 0.62).opacity(0.42),
                cardBg: Color(red: 0.15, green: 0.19, blue: 0.34).opacity(0.76),
                cardBorder: Color(red: 0.62, green: 0.74, blue: 0.96).opacity(0.24),
                textPrimary: Color(red: 0.96, green: 0.97, blue: 1.00),
                textSecondary: Color(red: 0.68, green: 0.74, blue: 0.88),
                accent: Color(red: 0.42, green: 0.70, blue: 1.00),
                gold: Color(red: 0.98, green: 0.78, blue: 0.32),
                glassFill: Color(red: 0.76, green: 0.86, blue: 1.00).opacity(0.09),
                glassStroke: Color(red: 0.78, green: 0.88, blue: 1.00).opacity(0.44),
                glassRimFill: Color(red: 0.85, green: 0.92, blue: 1.00).opacity(0.18),
                glassHighlight: Color.white.opacity(0.36),
                shadowColor: Color.black.opacity(0.45),
                dockBg: Color(red: 0.12, green: 0.15, blue: 0.28).opacity(0.90)
            )
        case .gildedApothecary:
            return ThemePalette(
                bgTop: Color(red: 0.16, green: 0.12, blue: 0.10),
                bgBottom: Color(red: 0.09, green: 0.07, blue: 0.06),
                radialGlow: Color(red: 0.55, green: 0.36, blue: 0.16).opacity(0.34),
                cardBg: Color(red: 0.22, green: 0.17, blue: 0.14).opacity(0.80),
                cardBorder: Color(red: 0.88, green: 0.68, blue: 0.34).opacity(0.28),
                textPrimary: Color(red: 0.98, green: 0.95, blue: 0.89),
                textSecondary: Color(red: 0.76, green: 0.68, blue: 0.58),
                accent: Color(red: 0.94, green: 0.68, blue: 0.26),
                gold: Color(red: 0.98, green: 0.77, blue: 0.30),
                glassFill: Color(red: 1.00, green: 0.90, blue: 0.76).opacity(0.08),
                glassStroke: Color(red: 0.92, green: 0.76, blue: 0.50).opacity(0.42),
                glassRimFill: Color(red: 0.96, green: 0.82, blue: 0.58).opacity(0.16),
                glassHighlight: Color(red: 1.00, green: 0.95, blue: 0.84).opacity(0.34),
                shadowColor: Color.black.opacity(0.50),
                dockBg: Color(red: 0.17, green: 0.13, blue: 0.10).opacity(0.92)
            )
        }
    }
}

// MARK: - Studio Background

struct AtelierBackgroundView: View {
    let theme: StudioTheme

    var body: some View {
        let p = ThemePalette.palette(for: theme)
        ZStack {
            LinearGradient(colors: [p.bgTop, p.bgBottom], startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()

            RadialGradient(
                colors: [p.radialGlow, .clear],
                center: UnitPoint(x: 0.5, y: 0.24),
                startRadius: 20,
                endRadius: 420
            )
            .ignoresSafeArea()
        }
    }
}

// MARK: - Lustrous 3D Murano Glass Orb Renderer

struct MuranoOrbView: View {
    let color: OrbColor
    let size: CGFloat
    var isRevealed: Bool = true
    var showSymbol: Bool = false
    var isJustRevealed: Bool = false

    var body: some View {
        ZStack {
            if isRevealed {
                // Base 3D shaded Murano glass sphere
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [color.glowColor, color.primaryColor, color.deepColor],
                            center: UnitPoint(x: 0.34, y: 0.28),
                            startRadius: size * 0.04,
                            endRadius: size * 0.62
                        )
                    )
                    .overlay(
                        // Subsurface warm caustic bounce in lower right
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [color.glowColor.opacity(0.58), .clear],
                                    center: UnitPoint(x: 0.68, y: 0.74),
                                    startRadius: 0,
                                    endRadius: size * 0.34
                                )
                            )
                    )
                    .overlay(
                        // Crisp glass specular highlight droplet (top-left)
                        Ellipse()
                            .fill(Color.white.opacity(0.76))
                            .frame(width: size * 0.34, height: size * 0.21)
                            .rotationEffect(.degrees(-32))
                            .offset(x: -size * 0.17, y: -size * 0.22)
                            .blur(radius: size * 0.025)
                    )
                    .overlay(
                        // Subtle glass rim reflection
                        Circle()
                            .strokeBorder(
                                LinearGradient(
                                    colors: [Color.white.opacity(0.45), color.deepColor.opacity(0.35)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: max(0.8, size * 0.032)
                            )
                    )
                    .shadow(color: color.deepColor.opacity(0.35), radius: size * 0.08, x: 0, y: size * 0.06)

                if showSymbol {
                    Image(systemName: color.symbolName)
                        .font(.system(size: size * 0.40, weight: .bold))
                        .foregroundColor(color.symbolInkColor)
                        .shadow(color: Color.black.opacity(0.22), radius: 1, x: 0, y: 1)
                }

                if isJustRevealed {
                    Circle()
                        .stroke(Color.white.opacity(0.85), lineWidth: 2.5)
                        .scaleEffect(1.14)
                        .transition(.opacity)
                }
            } else {
                // Mystery Veiled Frosted Silver Glass Orb
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color(red: 0.84, green: 0.87, blue: 0.92),
                                Color(red: 0.56, green: 0.60, blue: 0.68),
                                Color(red: 0.34, green: 0.38, blue: 0.45)
                            ],
                            center: UnitPoint(x: 0.34, y: 0.28),
                            startRadius: size * 0.05,
                            endRadius: size * 0.62
                        )
                    )
                    .overlay(
                        Ellipse()
                            .fill(Color.white.opacity(0.48))
                            .frame(width: size * 0.30, height: size * 0.16)
                            .rotationEffect(.degrees(-28))
                            .offset(x: -size * 0.16, y: -size * 0.22)
                            .blur(radius: 1)
                    )
                    .overlay(
                        Circle()
                            .strokeBorder(Color.white.opacity(0.42), lineWidth: 1.1)
                    )

                Text("?")
                    .font(.system(size: size * 0.48, weight: .heavy, design: .rounded))
                    .foregroundColor(.white.opacity(0.92))
                    .shadow(color: .black.opacity(0.28), radius: 1, x: 0, y: 1)
            }
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Horizontal Shake Effect for Illegal Taps

struct ShakeEffect: GeometryEffect {
    var animatableData: CGFloat

    func effectValue(size: CGSize) -> ProjectionTransform {
        let offset = sin(animatableData * .pi * 4.0) * 6.0 * (1.0 - animatableData)
        return ProjectionTransform(CGAffineTransform(translationX: offset, y: 0))
    }
}
