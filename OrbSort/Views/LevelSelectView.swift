import SwiftUI

struct LevelSelectView: View {
    @ObservedObject var vm: GameViewModel
    @Environment(\.horizontalSizeClass) private var sizeClass

    private var palette: ThemePalette { ThemePalette.palette(for: vm.activeTheme) }

    private var activeChapter: ChapterDefinition {
        LevelCatalog.chapters.first(where: { $0.id == vm.selectedChapterID }) ?? LevelCatalog.chapters[0]
    }

    private var gridColumns: [GridItem] {
        let count = sizeClass == .regular ? 5 : 2
        return Array(repeating: GridItem(.flexible(), spacing: 12), count: count)
    }

    var body: some View {
        ZStack {
            AtelierBackgroundView(theme: vm.activeTheme)

            VStack(spacing: 0) {
                // Top Bar
                HStack {
                    Button {
                        HapticsManager.shared.orbLift()
                        vm.goHome()
                    } label: {
                        HStack(spacing: 5) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 14, weight: .bold))
                            Text("Home")
                                .font(.system(size: 15, weight: .semibold, design: .rounded))
                        }
                        .foregroundColor(palette.textPrimary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(Capsule().fill(palette.cardBg).overlay(Capsule().stroke(palette.cardBorder, lineWidth: 1)))
                    }
                    .buttonStyle(.plain)

                    Spacer()

                    Text("Campaign")
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundColor(palette.textPrimary)

                    Spacer()

                    HStack(spacing: 5) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(palette.gold)
                        Text("\(vm.totalStars)")
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(palette.textPrimary)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Capsule().fill(palette.cardBg).overlay(Capsule().stroke(palette.cardBorder, lineWidth: 1)))
                }
                .padding(.horizontal, 18)
                .padding(.top, 10)
                .padding(.bottom, 12)

                // Horizontal Progressive Chapter Tabs (Easy -> Master)
                ScrollViewReader { proxy in
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(LevelCatalog.chapters) { chapter in
                                let isSelected = chapter.id == activeChapter.id
                                Button {
                                    HapticsManager.shared.orbLift()
                                    withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
                                        vm.selectedChapterID = chapter.id
                                    }
                                } label: {
                                    HStack(spacing: 7) {
                                        Circle()
                                            .fill(chapter.difficulty.badgeColor)
                                            .frame(width: 8, height: 8)
                                        Text("Ch.\(chapter.id) · \(chapter.difficulty.rawValue)")
                                            .font(.system(size: 13, weight: .bold, design: .rounded))
                                            .foregroundColor(isSelected ? .white : palette.textPrimary)
                                    }
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 9)
                                    .background(
                                        Capsule()
                                            .fill(isSelected ? chapter.difficulty.badgeColor : palette.cardBg)
                                            .overlay(
                                                Capsule()
                                                    .stroke(isSelected ? Color.clear : palette.cardBorder, lineWidth: 1)
                                            )
                                    )
                                }
                                .buttonStyle(.plain)
                                .id(chapter.id)
                            }
                        }
                        .padding(.horizontal, 18)
                    }
                    .onAppear {
                        proxy.scrollTo(activeChapter.id, anchor: .center)
                    }
                    .onChange(of: vm.selectedChapterID) { newID in
                        withAnimation { proxy.scrollTo(newID, anchor: .center) }
                    }
                }
                .padding(.bottom, 12)

                // Chapter Overview & Level Grid
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        chapterHeaderCard(activeChapter)
                            .padding(.horizontal, 18)

                        LazyVGrid(columns: gridColumns, spacing: 12) {
                            ForEach(LevelCatalog.levels(in: activeChapter.id)) { level in
                                levelTile(level)
                            }
                        }
                        .padding(.horizontal, 18)
                        .padding(.bottom, 28)
                    }
                    .padding(.top, 4)
                }
            }
        }
    }

    private func chapterHeaderCard(_ chapter: ChapterDefinition) -> some View {
        let cleared = vm.completedCount(in: chapter)
        let stars = vm.starsEarned(in: chapter)
        return VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(chapter.difficulty.badgeColor.opacity(0.18))
                        .frame(width: 46, height: 46)
                    Image(systemName: chapter.iconName)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(chapter.difficulty.badgeColor)
                }

                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 8) {
                        Text(chapter.title)
                            .font(.system(size: 18, weight: .heavy, design: .rounded))
                            .foregroundColor(palette.textPrimary)
                        Text(chapter.difficulty.rawValue.uppercased())
                            .font(.system(size: 10, weight: .heavy, design: .rounded))
                            .tracking(0.8)
                            .foregroundColor(.white)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(Capsule().fill(chapter.difficulty.badgeColor))
                    }
                    Text(chapter.subtitle)
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundColor(palette.textSecondary)
                }

                Spacer()
            }

            HStack(spacing: 14) {
                Label("\(cleared)/10 Cleared", systemImage: "checkmark.circle.fill")
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundColor(palette.textSecondary)

                Label("\(stars)/30 Stars", systemImage: "star.fill")
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundColor(palette.gold)

                Spacer()

                Text(chapter.mechanicSummary)
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundColor(chapter.difficulty.badgeColor)
            }

            // Progress Bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(palette.cardBorder.opacity(0.6))
                    Capsule()
                        .fill(chapter.difficulty.badgeColor)
                        .frame(width: max(6, geo.size.width * CGFloat(cleared) / 10.0))
                }
            }
            .frame(height: 6)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(palette.cardBg)
                .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(palette.cardBorder, lineWidth: 1))
        )
    }

    private func levelTile(_ level: LevelDefinition) -> some View {
        let unlocked = vm.isLevelUnlocked(level.id)
        let record = vm.record(for: level.id)
        let isNextFocus = level.id == vm.highestPlayableCampaignLevelID

        return Button {
            guard unlocked else {
                HapticsManager.shared.invalidTap()
                SoundManager.shared.playInvalidTap()
                return
            }
            HapticsManager.shared.orbLift()
            SoundManager.shared.playOrbLift()
            vm.startLevel(level)
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("LVL \(level.id)")
                        .font(.system(size: 11, weight: .heavy, design: .rounded))
                        .tracking(0.6)
                        .foregroundColor(unlocked ? level.difficulty.badgeColor : palette.textSecondary.opacity(0.6))

                    Spacer()

                    if !unlocked {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(palette.textSecondary.opacity(0.55))
                    } else if let rec = record {
                        HStack(spacing: 2) {
                            ForEach(1...3, id: \.self) { star in
                                Image(systemName: star <= rec.stars ? "star.fill" : "star")
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundColor(star <= rec.stars ? palette.gold : palette.textSecondary.opacity(0.35))
                            }
                        }
                    } else if isNextFocus {
                        Text("NEXT")
                            .font(.system(size: 9, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Capsule().fill(palette.accent))
                    }
                }

                Text(level.name)
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(unlocked ? palette.textPrimary : palette.textSecondary.opacity(0.6))
                    .lineLimit(1)

                HStack(spacing: 6) {
                    Text("\(level.colorCount) colors")
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundColor(palette.textSecondary)

                    if level.isMystery {
                        miniBadge(icon: "questionmark.circle.fill", color: DifficultyTier.tricky.badgeColor)
                    }
                    if level.hasTallVessels {
                        miniBadge(icon: "arrow.up.and.down", color: DifficultyTier.hard.badgeColor)
                    }
                    if level.hasMiniBuffer {
                        miniBadge(icon: "rectangle.compress.vertical", color: DifficultyTier.expert.badgeColor)
                    }

                    Spacer()

                    if let rec = record {
                        Text("\(rec.bestMoves)m")
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            .foregroundColor(palette.textSecondary)
                    } else {
                        Text("Par \(level.parMoves)")
                            .font(.system(size: 11, weight: .medium, design: .rounded))
                            .foregroundColor(palette.textSecondary.opacity(0.75))
                    }
                }
            }
            .padding(13)
            .background(
                RoundedRectangle(cornerRadius: 17, style: .continuous)
                    .fill(palette.cardBg.opacity(unlocked ? 1.0 : 0.55))
                    .overlay(
                        RoundedRectangle(cornerRadius: 17, style: .continuous)
                            .stroke(
                                isNextFocus ? palette.accent : (record != nil ? level.difficulty.badgeColor.opacity(0.38) : palette.cardBorder),
                                lineWidth: isNextFocus ? 2 : 1
                            )
                    )
            )
        }
        .buttonStyle(.plain)
    }

    private func miniBadge(icon: String, color: Color) -> some View {
        Image(systemName: icon)
            .font(.system(size: 10, weight: .bold))
            .foregroundColor(color)
    }
}
