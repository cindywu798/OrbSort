import SwiftUI

// MARK: - Board Coordinate Preference Key for Exact Parabolic Orb Flight

struct TubeFramePreferenceKey: PreferenceKey {
    static var defaultValue: [Int: CGRect] = [:]
    static func reduce(value: inout [Int: CGRect], nextValue: () -> [Int: CGRect]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

// MARK: - Hand-Blown Borosilicate Glass Vessel View

struct TubeView: View {
    let index: Int
    let tube: TubeState
    let targetColorSize: Int
    let orbSize: CGFloat
    let maxCapacityInBoard: Int
    let theme: StudioTheme
    let isSelected: Bool
    let isValidTarget: Bool
    let isHintSource: Bool
    let isHintTarget: Bool
    let isCelebrating: Bool
    let isShaking: Bool
    let hiddenSlots: Set<Int>
    let showSymbols: Bool
    let revealedOrbIDs: Set<UUID>
    let onTap: () -> Void

    @State private var shakePhase: CGFloat = 0
    @State private var pulseScale: CGFloat = 1.0

    private var palette: ThemePalette { ThemePalette.palette(for: theme) }
    private var isComplete: Bool { tube.isComplete(targetSize: targetColorSize) }
    private var isMini: Bool { tube.isMiniBuffer(targetSize: targetColorSize) }

    private var tubeWidth: CGFloat { orbSize + 14 }
    private var orbSpacing: CGFloat { 2.5 }
    private var slotPitch: CGFloat { orbSize + orbSpacing }
    private var bottomPadding: CGFloat { 7 }
    private var topHeadspace: CGFloat { 14 }

    /// Vessel height scales proportionally to its own capacity so Mini Buffers visibly look shorter!
    private var bodyHeight: CGFloat {
        CGFloat(tube.capacity) * orbSize + CGFloat(max(0, tube.capacity - 1)) * orbSpacing + bottomPadding + topHeadspace
    }

    private var maxBoardBodyHeight: CGFloat {
        CGFloat(maxCapacityInBoard) * orbSize + CGFloat(max(0, maxCapacityInBoard - 1)) * orbSpacing + bottomPadding + topHeadspace
    }

    /// How many top orbs float upward together when this tube is selected.
    private var liftedCount: Int {
        guard isSelected, !tube.isEmpty else { return 0 }
        return max(1, tube.topMatchingRunCount)
    }

    private var rimStrokeColor: Color {
        if isComplete { return palette.gold }
        if isHintSource || isHintTarget { return palette.gold }
        if isSelected { return palette.accent }
        if isValidTarget { return palette.accent.opacity(0.88) }
        return palette.glassStroke
    }

    private var rimLineWidth: CGFloat {
        if isComplete || isSelected || isHintSource || isHintTarget { return 2.4 }
        if isValidTarget { return 2.0 }
        return 1.5
    }

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 4) {
                // Top headspace area where lifted orb(s), Hint badge, or Completed Seal Star float
                ZStack {
                    if isComplete {
                        Image(systemName: "sparkle")
                            .font(.system(size: min(16, orbSize * 0.42), weight: .bold))
                            .foregroundColor(palette.gold)
                            .scaleEffect(isCelebrating ? 1.38 : 1.0)
                            .transition(.scale.combined(with: .opacity))
                    } else if isHintSource {
                        hintPill(text: "PICK")
                    } else if isHintTarget {
                        hintPill(text: "DROP")
                    }
                }
                .frame(height: orbSize * 0.72)

                // Align shorter mini-buffer vessels cleanly along the bottom table shelf!
                if maxBoardBodyHeight > bodyHeight {
                    Color.clear
                        .frame(width: 1, height: maxBoardBodyHeight - bodyHeight)
                }

                // Main Borosilicate Glass Tube
                ZStack(alignment: .bottom) {
                    // Soft warm floor contact shadow beneath the glass vessel
                    Ellipse()
                        .fill(palette.shadowColor)
                        .frame(width: tubeWidth * 0.84, height: 9)
                        .blur(radius: 3)
                        .offset(y: 6)

                    // Subtle golden glow halo on completion or hint
                    if isComplete || isHintSource || isHintTarget || isValidTarget {
                        TubeBodyShape()
                            .fill(
                                (isComplete || isHintSource || isHintTarget ? palette.gold : palette.accent)
                                    .opacity(isCelebrating ? 0.30 : (isValidTarget ? 0.11 : 0.14))
                            )
                            .frame(width: tubeWidth + 6, height: bodyHeight + 4)
                            .blur(radius: isCelebrating ? 8 : 4)
                    }

                    // Translucent glass interior backdrop
                    TubeBodyShape()
                        .fill(palette.glassFill)
                        .frame(width: tubeWidth, height: bodyHeight)

                    // Stacked Murano Glass Orbs (index 0 at bottom -> top)
                    ZStack(alignment: .bottom) {
                        ForEach(Array(tube.orbs.enumerated()), id: \.element.id) { slotIndex, orb in
                            let isHiddenForFlight = hiddenSlots.contains(slotIndex)
                            let isLifted = isSelected && slotIndex >= (tube.orbs.count - liftedCount)
                            let baseY = -(bottomPadding + CGFloat(slotIndex) * slotPitch)
                            let liftOffset: CGFloat = isLifted
                                ? -(bodyHeight - bottomPadding - CGFloat(slotIndex) * slotPitch + orbSize * 0.14)
                                    + CGFloat((tube.orbs.count - 1 - slotIndex)) * (orbSize * 0.24)
                                : 0

                            MuranoOrbView(
                                color: orb.color,
                                size: orbSize,
                                isRevealed: orb.isRevealed,
                                showSymbol: showSymbols,
                                isJustRevealed: revealedOrbIDs.contains(orb.id)
                            )
                            .scaleEffect(isLifted ? 1.07 : 1.0)
                            .opacity(isHiddenForFlight ? 0 : 1)
                            .offset(y: baseY + liftOffset)
                            .animation(.spring(response: 0.26, dampingFraction: 0.72), value: isSelected)
                            .animation(.spring(response: 0.28, dampingFraction: 0.78), value: tube.orbs.count)
                        }
                    }
                    .frame(width: tubeWidth, height: bodyHeight, alignment: .bottom)

                    // Front Borosilicate Glass Reflections & Specular Streaks
                    HStack {
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [palette.glassHighlight, palette.glassHighlight.opacity(0.08)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .frame(width: max(3, tubeWidth * 0.10), height: max(12, bodyHeight - tubeWidth * 0.65))
                            .padding(.leading, tubeWidth * 0.13)
                            .padding(.bottom, tubeWidth * 0.34)
                        Spacer()
                    }
                    .frame(width: tubeWidth, height: bodyHeight)
                    .allowsHitTesting(false)

                    // Glass U-shaped Wall Outline
                    TubeBodyShape()
                        .stroke(rimStrokeColor, lineWidth: rimLineWidth)
                        .frame(width: tubeWidth, height: bodyHeight)

                    // Rolled Glass Lip at Mouth
                    Capsule()
                        .fill(isComplete ? palette.gold.opacity(0.32) : palette.glassRimFill)
                        .overlay(
                            Capsule()
                                .stroke(rimStrokeColor, lineWidth: max(1.3, rimLineWidth - 0.3))
                        )
                        .frame(width: tubeWidth + 8, height: 8)
                        .offset(y: -(bodyHeight - 3))

                    // Golden Wax/Cork Seal Cap when vessel is completed!
                    if isComplete {
                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [Color(red: 0.99, green: 0.86, blue: 0.46), palette.gold],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 4, style: .continuous)
                                    .stroke(Color.white.opacity(0.55), lineWidth: 1)
                            )
                            .frame(width: tubeWidth * 0.64, height: 8)
                            .offset(y: -(bodyHeight + 2))
                            .transition(.move(edge: .top).combined(with: .opacity))
                    }

                    // Sparkle ring burst when a tube just sealed complete
                    if isCelebrating {
                        Circle()
                            .stroke(palette.gold.opacity(0.75), lineWidth: 2.5)
                            .frame(width: tubeWidth * 1.45, height: tubeWidth * 1.45)
                            .offset(y: -(bodyHeight * 0.55))
                            .transition(.scale.combined(with: .opacity))
                    }
                }
                .frame(width: tubeWidth + 10, height: bodyHeight)
                .background(
                    GeometryReader { geo in
                        Color.clear.preference(
                            key: TubeFramePreferenceKey.self,
                            value: [index: geo.frame(in: .named("OrbBoardSpace"))]
                        )
                    }
                )
                .modifier(ShakeEffect(animatableData: shakePhase))

                // Subtle capacity / bonus label underneath special vessels
                Group {
                    if tube.isBonusTube {
                        Text("EXTRA")
                            .font(.system(size: 9, weight: .bold, design: .rounded))
                            .foregroundColor(palette.gold)
                    } else if isMini {
                        Text("MINI · \(tube.capacity)")
                            .font(.system(size: 9, weight: .bold, design: .rounded))
                            .foregroundColor(palette.textSecondary)
                    } else {
                        Text(" ")
                            .font(.system(size: 9, weight: .bold, design: .rounded))
                    }
                }
                .frame(height: 12)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityText)
        .onChange(of: isShaking) { shaking in
            if shaking {
                shakePhase = 0
                withAnimation(.linear(duration: 0.30)) {
                    shakePhase = 1.0
                }
            }
        }
    }

    private func hintPill(text: String) -> some View {
        Text(text)
            .font(.system(size: 9, weight: .heavy, design: .rounded))
            .tracking(0.6)
            .foregroundColor(.white)
            .padding(.horizontal, 6)
            .padding(.vertical, 2.5)
            .background(Capsule().fill(palette.gold))
            .shadow(color: palette.gold.opacity(0.45), radius: 4, y: 2)
    }

    private var accessibilityText: String {
        if tube.isEmpty {
            return "Vessel \(index + 1), empty, capacity \(tube.capacity)"
        }
        let topName = tube.topOrb?.isRevealed == true ? (tube.topColor?.displayName ?? "Orb") : "Mystery orb"
        return "Vessel \(index + 1), \(tube.orbs.count) of \(tube.capacity) orbs, top is \(topName)"
    }
}

// MARK: - Borosilicate U-Bottom Tube Shape

struct TubeBodyShape: Shape {
    func path(in rect: CGRect) -> Path {
        let radius = rect.width * 0.48
        let centerY = rect.maxY - radius
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX, y: centerY))
        let steps = 24
        for i in 1...steps {
            let theta = CGFloat.pi * (1.0 - CGFloat(i) / CGFloat(steps))
            let x = rect.midX + radius * cos(theta)
            let y = centerY + radius * sin(theta)
            path.addLine(to: CGPoint(x: x, y: y))
        }
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        return path
    }
}
