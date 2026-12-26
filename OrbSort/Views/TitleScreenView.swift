import SwiftUI

struct TitleScreenView: View {
    @ObservedObject var vm: GameViewModel
    @State private var floatUp = false

    private var palette: ThemePalette { ThemePalette.palette(for: vm.activeTheme) }

    var body: some View {
        ZStack {
            AtelierBackgroundView(theme: vm.activeTheme)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    // Top Status Bar
                    HStack {
                        HStack(spacing: 6) {
                            Image(systemName: "star.fill")
                                .foregroundColor(palette.gold)
                                .font(.system(size: 14, weight: .bold))
                            Text("\(vm.totalStars) / \(vm.maxPossibleStars)")
                                .font(.system(size: 14, weight: .bold, design: .rounded))
                                .foregroundColor(palette.textPrimary)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(Capsule().fill(palette.cardBg).overlay(Capsule().stroke(palette.cardBorder, lineWidth: 1)))

                        Spacer()

                        HStack(spacing: 10) {
                            iconCircleButton(systemName: "paintpalette.fill", label: "Themes") {
                                vm.showThemesSheet = true
                            }
                            iconCircleButton(systemName: "gearshape.fill", label: "Settings") {
                                vm.showSettingsSheet = true
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 12)

                    // Hero Glass Vials Emblem
                    heroVialShowcase
                        .padding(.top, 6)

                    // App Title & Tagline
                    VStack(spacing: 6) {
                        Text("OrbSort")
                            .font(.system(size: 40, weight: .heavy, design: .rounded))
                            .tracking(-0.5)
                            .foregroundColor(palette.textPrimary)

                        Text("MURANO GLASS SORTING PUZZLE")
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .tracking(2.0)
                            .foregroundColor(palette.textSecondary)
                    }

                    // Primary Campaign Action + Daily Sort + Chapters
                    VStack(spacing: 14) {
                        let nextLevel = LevelCatalog.level(id: vm.highestPlayableCampaignLevelID)

                        Button {
                            HapticsManager.shared.orbLift()
                            SoundManager.shared.playOrbLift()
                            vm.startContinuePlay()
                        } label: {
                            HStack(spacing: 14) {
                                ZStack {
                                    Circle()
                                        .fill(Color.white.opacity(0.22))
                                        .frame(width: 44, height: 44)
                                    Image(systemName: "play.fill")
                                        .font(.system(size: 19, weight: .bold))
                                        .foregroundColor(.white)
                                        .offset(x: 1.5)
                                }

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(vm.completedCampaignCount == 0 ? "Start Journey" : "Continue · Level \(nextLevel.id)")
                                        .font(.system(size: 19, weight: .bold, design: .rounded))
                                        .foregroundColor(.white)
                                    Text("\(nextLevel.name) · \(nextLevel.difficulty.rawValue)")
                                        .font(.system(size: 13, weight: .medium, design: .rounded))
                                        .foregroundColor(.white.opacity(0.86))
                                }

                                Spacer()

                                Image(systemName: "chevron.right")
                                    .font(.system(size: 15, weight: .bold))
                                    .foregroundColor(.white.opacity(0.85))
                            }
                            .padding(.horizontal, 18)
                            .padding(.vertical, 15)
                            .background(
                                RoundedRectangle(cornerRadius: 22, style: .continuous)
                                    .fill(
                                        LinearGradient(
                                            colors: [palette.accent, palette.accent.opacity(0.82)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .shadow(color: palette.accent.opacity(0.35), radius: 14, y: 7)
                            )
                        }
                        .buttonStyle(.plain)

                        // Chapters Browser Card
                        Button {
                            HapticsManager.shared.orbLift()
                            vm.openChapters()
                        } label: {
                            HStack(spacing: 14) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .fill(palette.gold.opacity(0.16))
                                        .frame(width: 44, height: 44)
                                    Image(systemName: "square.grid.2x2.fill")
                                        .font(.system(size: 18, weight: .bold))
                                        .foregroundColor(palette.gold)
                                }

                                VStack(alignment: .leading, spacing: 3) {
                                    Text("60 Progressive Levels")
                                        .font(.system(size: 16, weight: .bold, design: .rounded))
                                        .foregroundColor(palette.textPrimary)
                                    Text("Easy to Master · 6 Chapters · \(vm.completedCampaignCount)/60 Cleared")
                                        .font(.system(size: 12, weight: .medium, design: .rounded))
                                        .foregroundColor(palette.textSecondary)
                                }

                                Spacer()

                                Image(systemName: "chevron.right")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(palette.textSecondary)
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 20, style: .continuous)
                                    .fill(palette.cardBg)
                                    .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(palette.cardBorder, lineWidth: 1))
                            )
                        }
                        .buttonStyle(.plain)

                        // Daily Sort Card
                        Button {
                            HapticsManager.shared.orbLift()
                            SoundManager.shared.playHintChime()
                            vm.startDailySort()
                        } label: {
                            HStack(spacing: 14) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .fill(OrbColor.emerald.primaryColor.opacity(0.18))
                                        .frame(width: 44, height: 44)
                                    Image(systemName: vm.isTodayDailyCompleted ? "checkmark.seal.fill" : "calendar.badge.clock")
                                        .font(.system(size: 19, weight: .bold))
                                        .foregroundColor(OrbColor.emerald.primaryColor)
                                }

                                VStack(alignment: .leading, spacing: 3) {
                                    HStack(spacing: 6) {
                                        Text("Daily Sort")
                                            .font(.system(size: 16, weight: .bold, design: .rounded))
                                            .foregroundColor(palette.textPrimary)
                                        if vm.progress.dailyStreak > 0 {
                                            Text("🔥 \(vm.progress.dailyStreak)")
                                                .font(.system(size: 11, weight: .bold, design: .rounded))
                                                .foregroundColor(palette.gold)
                                                .padding(.horizontal, 7)
                                                .padding(.vertical, 2)
                                                .background(Capsule().fill(palette.gold.opacity(0.16)))
                                        }
                                    }
                                    Text(vm.isTodayDailyCompleted ? "Today's puzzle cleared · Replay anytime" : "Fresh UTC puzzle · Earn +1 Hint")
                                        .font(.system(size: 12, weight: .medium, design: .rounded))
                                        .foregroundColor(palette.textSecondary)
                                }

                                Spacer()

                                Image(systemName: "chevron.right")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(palette.textSecondary)
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 20, style: .continuous)
                                    .fill(palette.cardBg)
                                    .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(palette.cardBorder, lineWidth: 1))
                            )
                        }
                        .buttonStyle(.plain)
                    }
                    .frame(maxWidth: 460)
                    .padding(.horizontal, 20)

                    // Difficulty Tier Quick-Jump Strip
                    VStack(alignment: .leading, spacing: 10) {
                        Text("DIFFICULTY TIERS")
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            .tracking(1.4)
                            .foregroundColor(palette.textSecondary)
                            .padding(.horizontal, 4)

                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 102), spacing: 8)], spacing: 8) {
                            ForEach(LevelCatalog.chapters) { chapter in
                                Button {
                                    HapticsManager.shared.orbLift()
                                    vm.openChapters(chapterID: chapter.id)
                                } label: {
                                    HStack(spacing: 6) {
                                        Circle()
                                            .fill(chapter.difficulty.badgeColor)
                                            .frame(width: 8, height: 8)
                                        Text(chapter.difficulty.rawValue)
                                            .font(.system(size: 13, weight: .bold, design: .rounded))
                                            .foregroundColor(palette.textPrimary)
                                        Spacer()
                                        Text("\(vm.completedCount(in: chapter))/10")
                                            .font(.system(size: 11, weight: .semibold, design: .rounded))
                                            .foregroundColor(palette.textSecondary)
                                    }
                                    .padding(.horizontal, 11)
                                    .padding(.vertical, 9)
                                    .background(
                                        RoundedRectangle(cornerRadius: 13, style: .continuous)
                                            .fill(palette.cardBg)
                                            .overlay(RoundedRectangle(cornerRadius: 13, style: .continuous).stroke(palette.cardBorder, lineWidth: 1))
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .frame(maxWidth: 460)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 28)
                }
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
                floatUp = true
            }
        }
    }

    // MARK: - Decorative Live Glass Vials Showcase

    private var heroVialShowcase: some View {
        let orbSize: CGFloat = 34
        return HStack(alignment: .bottom, spacing: 18) {
            decorativeVial(orbs: [.sapphire, .sapphire, .sapphire, .sapphire], isGold: true, floatingOrb: nil, orbSize: orbSize)
            decorativeVial(orbs: [.emerald, .emerald, .coral], isGold: false, floatingOrb: .amber, orbSize: orbSize)
            decorativeVial(orbs: [.amber, .amber, .amber], isGold: false, floatingOrb: nil, orbSize: orbSize)
        }
        .padding(.top, 16)
    }

    private func decorativeVial(orbs: [OrbColor], isGold: Bool, floatingOrb: OrbColor?, orbSize: CGFloat) -> some View {
        let w = orbSize + 14
        let h = orbSize * 4 + 28
        return ZStack(alignment: .bottom) {
            Ellipse()
                .fill(palette.shadowColor)
                .frame(width: w * 0.85, height: 8)
                .blur(radius: 3)
                .offset(y: 6)

            TubeBodyShape()
                .fill(palette.glassFill)
                .frame(width: w, height: h)

            VStack(spacing: 2.5) {
                ForEach(Array(orbs.reversed().enumerated()), id: \.offset) { _, color in
                    MuranoOrbView(color: color, size: orbSize, showSymbol: vm.colorblindSymbols)
                }
            }
            .padding(.bottom, 7)

            TubeBodyShape()
                .stroke(isGold ? palette.gold : palette.glassStroke, lineWidth: isGold ? 2.2 : 1.5)
                .frame(width: w, height: h)

            Capsule()
                .fill(isGold ? palette.gold.opacity(0.32) : palette.glassRimFill)
                .overlay(Capsule().stroke(isGold ? palette.gold : palette.glassStroke, lineWidth: 1.4))
                .frame(width: w + 8, height: 7)
                .offset(y: -(h - 3))

            if let floater = floatingOrb {
                MuranoOrbView(color: floater, size: orbSize * 1.06, showSymbol: vm.colorblindSymbols)
                    .offset(y: -(h + 18) + (floatUp ? -10 : 2))
            }
        }
        .frame(width: w + 10, height: h + 38, alignment: .bottom)
    }

    private func iconCircleButton(systemName: String, label: String, action: @escaping () -> Void) -> some View {
        Button {
            HapticsManager.shared.orbLift()
            action()
        } label: {
            Image(systemName: systemName)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(palette.textPrimary)
                .frame(width: 38, height: 38)
                .background(
                    Circle()
                        .fill(palette.cardBg)
                        .overlay(Circle().stroke(palette.cardBorder, lineWidth: 1))
                )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}
