import SwiftUI

struct ThemesSheetView: View {
    @ObservedObject var vm: GameViewModel
    @Environment(\.dismiss) private var dismiss

    private var palette: ThemePalette { ThemePalette.palette(for: vm.activeTheme) }

    var body: some View {
        NavigationStack {
            ZStack {
                AtelierBackgroundView(theme: vm.activeTheme)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 14) {
                        HStack {
                            Image(systemName: "star.fill")
                                .foregroundColor(palette.gold)
                            Text("You have \(vm.totalStars) Stars — unlock new studios purely by playing!")
                                .font(.system(size: 13, weight: .semibold, design: .rounded))
                                .foregroundColor(palette.textSecondary)
                            Spacer()
                        }
                        .padding(14)
                        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(palette.cardBg).overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(palette.cardBorder, lineWidth: 1)))

                        ForEach(StudioTheme.allCases) { theme in
                            themeCard(theme)
                        }
                    }
                    .padding(18)
                }
            }
            .navigationTitle("Studio Themes")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .fontWeight(.bold)
                }
            }
        }
    }

    private func themeCard(_ theme: StudioTheme) -> some View {
        let p = ThemePalette.palette(for: theme)
        let unlocked = vm.isThemeUnlocked(theme)
        let selected = vm.activeTheme == theme

        return Button {
            if unlocked {
                vm.selectTheme(theme)
            } else {
                HapticsManager.shared.invalidTap()
                SoundManager.shared.playInvalidTap()
            }
        } label: {
            HStack(spacing: 14) {
                // Live Mini Studio Swatch
                ZStack {
                    LinearGradient(colors: [p.bgTop, p.bgBottom], startPoint: .topLeading, endPoint: .bottomTrailing)
                    HStack(spacing: 4) {
                        MuranoOrbView(color: .coral, size: 16)
                        MuranoOrbView(color: .amber, size: 16)
                        MuranoOrbView(color: .sapphire, size: 16)
                    }
                }
                .frame(width: 72, height: 54)
                .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 13, style: .continuous).stroke(p.glassStroke, lineWidth: 1.2))

                VStack(alignment: .leading, spacing: 3) {
                    Text(theme.title)
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(palette.textPrimary)
                    Text(theme.subtitle)
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundColor(palette.textSecondary)
                        .lineLimit(2)
                }

                Spacer()

                if selected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 22))
                        .foregroundColor(palette.accent)
                } else if unlocked {
                    Text("Select")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor(palette.accent)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(palette.accent.opacity(0.14)))
                } else {
                    HStack(spacing: 3) {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 10, weight: .bold))
                        Text("\(theme.starsRequired)★")
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                    }
                    .foregroundColor(palette.textSecondary)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 5)
                    .background(Capsule().fill(palette.cardBorder.opacity(0.45)))
                }
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(palette.cardBg)
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(selected ? palette.accent : palette.cardBorder, lineWidth: selected ? 2 : 1)
                    )
            )
        }
        .buttonStyle(.plain)
    }
}
