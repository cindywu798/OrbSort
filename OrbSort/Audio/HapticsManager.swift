import UIKit

/// Crisp tactile haptic feedback tuned for Murano glass vial & orb sorting.
final class HapticsManager {
    static let shared = HapticsManager()

    private let lightImpact = UIImpactFeedbackGenerator(style: .light)
    private let mediumImpact = UIImpactFeedbackGenerator(style: .medium)
    private let softImpact = UIImpactFeedbackGenerator(style: .soft)
    private let selectionGen = UISelectionFeedbackGenerator()
    private let notificationGen = UINotificationFeedbackGenerator()

    var isEnabled: Bool {
        get {
            if UserDefaults.standard.object(forKey: "OrbSort.hapticsEnabled") == nil {
                return true
            }
            return UserDefaults.standard.bool(forKey: "OrbSort.hapticsEnabled")
        }
        set {
            UserDefaults.standard.set(newValue, forKey: "OrbSort.hapticsEnabled")
        }
    }

    private init() {
        prepare()
    }

    func prepare() {
        lightImpact.prepare()
        mediumImpact.prepare()
        softImpact.prepare()
        selectionGen.prepare()
    }

    func orbLift() {
        guard isEnabled else { return }
        selectionGen.selectionChanged()
        selectionGen.prepare()
    }

    func orbDrop(cascadeStep: Int = 0) {
        guard isEnabled else { return }
        let intensity = min(0.85, 0.45 + CGFloat(cascadeStep) * 0.12)
        lightImpact.impactOccurred(intensity: intensity)
        lightImpact.prepare()
    }

    func orbReturn() {
        guard isEnabled else { return }
        softImpact.impactOccurred(intensity: 0.45)
        softImpact.prepare()
    }

    func tubeComplete() {
        guard isEnabled else { return }
        mediumImpact.impactOccurred(intensity: 0.85)
        mediumImpact.prepare()
    }

    func mysteryReveal() {
        guard isEnabled else { return }
        softImpact.impactOccurred(intensity: 0.65)
    }

    func invalidTap() {
        guard isEnabled else { return }
        notificationGen.notificationOccurred(.warning)
        notificationGen.prepare()
    }

    func undoOrReset() {
        guard isEnabled else { return }
        selectionGen.selectionChanged()
    }

    func levelVictory() {
        guard isEnabled else { return }
        notificationGen.notificationOccurred(.success)
    }
}
