import SwiftUI

// MARK: - Parabolic Orb Flight Overlay

struct OrbFlyOverlay: View {
    let flyingOrbs: [FlyingOrbToken]
    let tubeFrames: [Int: CGRect]
    let orbSize: CGFloat
    let showSymbols: Bool

    var body: some View {
        ZStack {
            ForEach(flyingOrbs) { token in
                if let srcRect = tubeFrames[token.fromTube],
                   let dstRect = tubeFrames[token.toTube] {
                    ParabolicFlyingOrb(
                        token: token,
                        srcRect: srcRect,
                        dstRect: dstRect,
                        orbSize: orbSize,
                        showSymbols: showSymbols
                    )
                }
            }
        }
        .allowsHitTesting(false)
    }
}

private struct ParabolicFlyingOrb: View {
    let token: FlyingOrbToken
    let srcRect: CGRect
    let dstRect: CGRect
    let orbSize: CGFloat
    let showSymbols: Bool

    @State private var progress: CGFloat = 0

    private var startPoint: CGPoint {
        // Launch smoothly from just above the source vial mouth
        CGPoint(x: srcRect.midX, y: srcRect.minY - orbSize * 0.28)
    }

    private var endPoint: CGPoint {
        let pitch = orbSize + 2.5
        let bottomPadding: CGFloat = 7
        let y = dstRect.maxY - bottomPadding - orbSize * 0.5 - CGFloat(token.toSlot) * pitch
        return CGPoint(x: dstRect.midX, y: y)
    }

    private var controlPoint: CGPoint {
        let highestTop = min(srcRect.minY, dstRect.minY)
        let apexY = highestTop - max(52, orbSize * 1.45)
        return CGPoint(x: (startPoint.x + endPoint.x) * 0.5, y: apexY)
    }

    var body: some View {
        MuranoOrbView(color: token.color, size: orbSize, isRevealed: true, showSymbol: showSymbols)
            .modifier(
                QuadraticArcModifier(
                    progress: progress,
                    start: startPoint,
                    control: controlPoint,
                    end: endPoint
                )
            )
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + token.delay) {
                    withAnimation(.timingCurve(0.22, 0.82, 0.36, 1.0, duration: 0.25)) {
                        progress = 1.0
                    }
                }
            }
    }
}

private struct QuadraticArcModifier: AnimatableModifier {
    var progress: CGFloat
    let start: CGPoint
    let control: CGPoint
    let end: CGPoint

    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    func body(content: Content) -> some View {
        let t = max(0, min(1, progress))
        let oneMinusT = 1 - t
        let x = oneMinusT * oneMinusT * start.x + 2 * oneMinusT * t * control.x + t * t * end.x
        let y = oneMinusT * oneMinusT * start.y + 2 * oneMinusT * t * control.y + t * t * end.y
        let scale = 1.0 + 0.14 * sin(t * .pi)
        return content
            .scaleEffect(scale)
            .position(x: x, y: y)
    }
}

// MARK: - Lightweight Crystal Sparkle Victory Burst

struct ConfettiBurstView: View {
    let trigger: Int

    @State private var startDate: Date? = nil

    private struct Particle {
        let angle: Double
        let speed: Double
        let size: CGFloat
        let color: Color
        let spin: Double
    }

    private let particles: [Particle] = {
        let colors: [Color] = [
            OrbColor.coral.primaryColor,
            OrbColor.amber.primaryColor,
            OrbColor.sapphire.primaryColor,
            OrbColor.emerald.primaryColor,
            OrbColor.amethyst.primaryColor,
            OrbColor.lagoon.primaryColor
        ]
        var list: [Particle] = []
        for i in 0..<38 {
            let frac = Double(i) / 38.0
            let angle = frac * Double.pi * 2.0 + Double((i * 37) % 13) * 0.04
            let speed = 130.0 + Double((i * 73) % 190)
            let size = CGFloat(6 + (i % 6))
            list.append(Particle(angle: angle, speed: speed, size: size, color: colors[i % colors.count], spin: Double((i % 7) - 3) * 2.5))
        }
        return list
    }()

    var body: some View {
        Group {
            if let start = startDate {
                TimelineView(.animation(minimumInterval: 1.0 / 60.0)) { timeline in
                    let elapsed = timeline.date.timeIntervalSince(start)
                    if elapsed < 1.6 {
                        Canvas { ctx, size in
                            let cx = size.width * 0.5
                            let cy = size.height * 0.36
                            let gravity = 320.0
                            let alpha = max(0, 1.0 - elapsed / 1.55)
                            for p in particles {
                                let vx = cos(p.angle) * p.speed
                                let vy = sin(p.angle) * p.speed - 90.0
                                let x = cx + vx * elapsed
                                let y = cy + vy * elapsed + 0.5 * gravity * elapsed * elapsed
                                let rect = CGRect(x: -p.size * 0.5, y: -p.size * 0.5, width: p.size, height: p.size)
                                ctx.drawLayer { layer in
                                    layer.opacity = alpha
                                    layer.translateBy(x: x, y: y)
                                    layer.rotate(by: .radians(p.spin * elapsed))
                                    layer.fill(Path(ellipseIn: rect), with: .color(p.color))
                                }
                            }
                        }
                    }
                }
            }
        }
        .allowsHitTesting(false)
        .onChange(of: trigger) { _ in
            startDate = Date()
        }
    }
}
