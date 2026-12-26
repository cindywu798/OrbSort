import SwiftUI

struct SettingsSheetView: View {
    @ObservedObject var vm: GameViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("Audio & Tactile") {
                    Toggle(isOn: $vm.soundEnabled) {
                        Label("Glass Sound Effects", systemImage: "speaker.wave.2.fill")
                    }
                    Toggle(isOn: $vm.ambientEnabled) {
                        Label("Atelier Rain Ambience", systemImage: "cloud.rain.fill")
                    }
                    .disabled(!vm.soundEnabled)
                    Toggle(isOn: $vm.hapticsEnabled) {
                        Label("Haptic Feedback", systemImage: "waveform")
                    }
                }

                Section("Accessibility & Assist") {
                    Toggle(isOn: $vm.colorblindSymbols) {
                        Label("Colorblind Orb Symbols", systemImage: "eye.fill")
                    }
                    Toggle(isOn: $vm.highlightValidMoves) {
                        Label("Highlight Valid Vials", systemImage: "sparkle")
                    }
                }

                Section("Progress") {
                    LabeledContent("Campaign Cleared", value: "\(vm.completedCampaignCount) / 60")
                    LabeledContent("Stars Earned", value: "\(vm.totalStars) / \(vm.maxPossibleStars)")
                    LabeledContent("Daily Sort Streak", value: "\(vm.progress.dailyStreak) days")
                    LabeledContent("Available Hints", value: "\(vm.progress.hintsRemaining)")
                }

                Section("How to Play") {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Sort all Murano glass orbs so each full vessel holds one matching color.")
                        Text("• Tap a vial to lift its top orb(s), then tap an empty vial or one whose top orb matches.")
                        Text("• All 60 Easy-to-Master levels are mathematically verified solvable without boosters.")
                    }
                    .font(.footnote)
                    .foregroundColor(.secondary)
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .fontWeight(.bold)
                }
            }
        }
    }
}
