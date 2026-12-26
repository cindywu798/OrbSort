import SwiftUI

struct GameScreenView: View {
    @ObservedObject var vm: GameViewModel
    @State private var tubeFrames: [Int: CGRect] = [:]

    private var palette: ThemePalette { ThemePalette.palette(for: vm.activeTheme) }

    var body: some View {
        GeometryReader { geo in
            let isLandscapeWorkbench = geo.size.width > 760 && geo.size.width > geo.size.height

            ZStack {
                AtelierBackgroundView(theme: vm.activeTheme)

                if isLandscapeWorkbench {
                    HStack(spacing: 20) {
                        VStack(spacing: 12) {
                            compactTopNav(showMoveStats: false)
                            boardStage(availableSize: CGSize(width: geo.size.width - 320, height: geo.size.height - 90))
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)

                        workbenchInspectorPanel
                            .frame(width: 280)
                            .padding(.vertical, 16)
                            .padding(.trailing, 18)
                    }
                } else {
                    VStack(spacing: 8) {
                        compactTopNav(showMoveStats: true)
                        bannerSlot
                        boardStage(availableSize: CGSize(width: geo.size.width, height: max(300, geo.size.height - 235)))
                        bottomToolDock
                            .padding(.horizontal, 18)
                            .padding(.bottom, 12)
                    }
                }

                // Victory Sparkle Burst
                ConfettiBurstView(trigger: vm.victoryBurstTrigger)

                // Level Clear Modal
                if vm.isLevelComplete {
                    victoryOverlay
                        .transition(.opacity.combined(with: .scale(scale: 0.94)))
                        .zIndex(20)
                }
            }
        }
    }

    // MARK: - Top Navigation HUD

    private func compactTopNav(showMoveStats: Bool) -> some View {
        HStack(spacing: 10) {
            Button {
                HapticsManager.shared.orbLift()
                if vm.currentLevel.isDaily {
                    vm.goHome()
                } else {
                    vm.openChapters(chapterID: vm.currentLevel.chapter)
                }
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(palette.textPrimary)
                    .frame(width: 38, height: 38)
                    .background(Circle().fill(palette.cardBg).overlay(Circle().stroke(palette.cardBorder, lineWidth: 1)))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Back")

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(vm.currentLevel.isDaily ? "Daily Sort" : "Level \(vm.currentLevel.id)")
                        .font(.system(size: 16, weight: .heavy, design: .rounded))
                        .foregroundColor(palette.textPrimary)

                    Text(vm.currentLevel.difficulty.rawValue.uppercased())
                        .font(.system(size: 9, weight: .heavy, design: .rounded))
                        .tracking(0.7)
                        .foregroundColor(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2.5)
                        .background(Capsule().fill(vm.currentLevel.difficulty.badgeColor))
                }
                Text(vm.currentLevel.name)
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(palette.textSecondary)
                    .lineLimit(1)
            }

            Spacer()

            if showMoveStats {
                VStack(alignment: .trailing, spacing: 1) {
                    Text("MOVES")
                        .font(.system(size: 9, weight: .bold, design: .rounded))
                        .tracking(0.8)
                        .foregroundColor(palette.textSecondary)
                    HStack(alignment: .firstTextBaseline, spacing: 3) {
                        Text("\(vm.moves)")
                            .font(.system(size: 16, weight: .heavy, design: .rounded))
                            .foregroundColor(palette.textPrimary)
                        Text("/ \(vm.currentLevel.parMoves)")
                            .font(.system(size: 11, weight: .semibold, design: .rounded))
                            .foregroundColor(palette.textSecondary)
                    }
                }
                .padding(.horizontal, 11)
                .padding(.vertical, 5)
                .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(palette.cardBg).overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(palette.cardBorder, lineWidth: 1)))
            }

            Button {
                HapticsManager.shared.orbLift()
                vm.colorblindSymbols.toggle()
            } label: {
                Image(systemName: vm.colorblindSymbols ? "eye.fill" : "eye")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(vm.colorblindSymbols ? palette.accent : palette.textPrimary)
                    .frame(width: 38, height: 38)
                    .background(Circle().fill(palette.cardBg).overlay(Circle().stroke(vm.colorblindSymbols ? palette.accent : palette.cardBorder, lineWidth: 1)))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Toggle Colorblind Symbols")

            Button {
                HapticsManager.shared.orbLift()
                vm.showSettingsSheet = true
            } label: {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(palette.textPrimary)
                    .frame(width: 38, height: 38)
                    .background(Circle().fill(palette.cardBg).overlay(Circle().stroke(palette.cardBorder, lineWidth: 1)))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Settings")
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }

    // MARK: - Contextual Tutorial / Deadlock Banner

    private var bannerSlot: some View {
        Group {
            if vm.isDeadlocked {
                HStack(spacing: 10) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(.orange)
                    Text("No legal moves left — Undo, add +Tube, or Restart.")
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundColor(palette.textPrimary)
                    Spacer()
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 9)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Color.orange.opacity(0.16))
                        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Color.orange.opacity(0.45), lineWidth: 1))
                )
                .padding(.horizontal, 16)
                .transition(.move(edge: .top).combined(with: .opacity))
            } else if let msg = vm.statusBanner {
                HStack(spacing: 8) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(palette.gold)
                    Text(msg)
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundColor(palette.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(palette.cardBg)
                        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(palette.cardBorder, lineWidth: 1))
                )
                .padding(.horizontal, 16)
                .transition(.opacity)
            } else {
                // Subtle level mechanic pill bar
                HStack(spacing: 8) {
                    mechanicChip(icon: "checkmark.seal", text: "\(vm.completedTubeCount)/\(vm.currentLevel.colorCount) Sorted")
                    if vm.currentLevel.isMystery {
                        mechanicChip(icon: "questionmark.circle", text: "Mystery Orbs")
                    }
                    if vm.currentLevel.hasTallVessels {
                        mechanicChip(icon: "arrow.up.and.down", text: "5-Orb Vials")
                    }
                    if vm.currentLevel.hasMiniBuffer {
                        mechanicChip(icon: "rectangle.compress.vertical", text: "Mini Buffer")
                    }
                }
                .padding(.horizontal, 16)
                .frame(height: 28)
            }
        }
    }

    private func mechanicChip(icon: String, text: String) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 10, weight: .bold))
            Text(text)
                .font(.system(size: 11, weight: .semibold, design: .rounded))
        }
        .foregroundColor(palette.textSecondary)
        .padding(.horizontal, 9)
        .padding(.vertical, 4)
        .background(Capsule().fill(palette.cardBg.opacity(0.85)).overlay(Capsule().stroke(palette.cardBorder, lineWidth: 0.8)))
    }

    // MARK: - Responsive Glass Tube Stage

    private func boardStage(availableSize: CGSize) -> some View {
        let totalTubes = vm.tubes.count
        let maxCap = vm.tubes.map(\.capacity).max() ?? 4
        let rows = splitTubeIndices(count: totalTubes)
        let maxPerRow = rows.map(\.count).max() ?? 1
        let rowCount = rows.count

        // Calculate optimal orb size so tubes NEVER clip on iPhone SE up to iPad Pro 13"!
        let hPad: CGFloat = 14
        let colSpacing: CGFloat = maxPerRow >= 7 ? 6 : (maxPerRow == 6 ? 9 : 14)
        let maxTubeW = (availableSize.width - hPad * 2 - colSpacing * CGFloat(max(0, maxPerRow - 1))) / CGFloat(maxPerRow)
        let orbFromWidth = maxTubeW - 24 // tubeWidth = orb + 14, frame = tubeWidth + 10

        let rowSpacing: CGFloat = rowCount > 1 ? 14 : 0
        let maxRowH = (availableSize.height - 24 - rowSpacing) / CGFloat(rowCount)
        // Row total height ≈ orbSize * (maxCap + 0.72) + 46
        let orbFromHeight = (maxRowH - 46) / (CGFloat(maxCap) + 0.78)

        let orbSize = max(25, min(52, min(orbFromWidth, orbFromHeight)))

        return ZStack {
            VStack(spacing: rowSpacing) {
                ForEach(Array(rows.enumerated()), id: \.offset) { _, rowIndices in
                    HStack(alignment: .bottom, spacing: colSpacing) {
                        ForEach(rowIndices, id: \.self) { idx in
                            if idx < vm.tubes.count {
                                let tube = vm.tubes[idx]
                                TubeView(
                                    index: idx,
                                    tube: tube,
                                    targetColorSize: vm.currentLevel.colorSize,
                                    orbSize: orbSize,
                                    maxCapacityInBoard: maxCap,
                                    theme: vm.activeTheme,
                                    isSelected: vm.selectedTubeIndex == idx,
                                    isValidTarget: vm.highlightValidMoves && vm.isValidDestination(idx),
                                    isHintSource: vm.hintMove?.fromIndex == idx,
                                    isHintTarget: vm.hintMove?.toIndex == idx,
                                    isCelebrating: vm.celebratingTubeIDs.contains(tube.id),
                                    isShaking: vm.shakingTubeID == tube.id,
                                    hiddenSlots: vm.hiddenDestSlots[idx] ?? [],
                                    showSymbols: vm.colorblindSymbols,
                                    revealedOrbIDs: vm.revealedOrbIDs,
                                    onTap: { vm.tapTube(at: idx) }
                                )
                            }
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            // Smooth parabolic orb flight overlay across rows & columns
            OrbFlyOverlay(
                flyingOrbs: vm.flyingOrbs,
                tubeFrames: tubeFrames,
                orbSize: orbSize,
                showSymbols: vm.colorblindSymbols
            )
        }
        .coordinateSpace(name: "OrbBoardSpace")
        .onPreferenceChange(TubeFramePreferenceKey.self) { frames in
            tubeFrames = frames
        }
    }

    private func splitTubeIndices(count: Int) -> [[Int]] {
        guard count > 0 else { return [] }
        if count <= 5 {
            return [Array(0..<count)]
        }
        let topCount = (count + 1) / 2
        return [Array(0..<topCount), Array(topCount..<count)]
    }

    // MARK: - Bottom 4-Tool Atelier Dock (iPhone & iPad Portrait)

    private var bottomToolDock: some View {
        HStack(spacing: 10) {
            dockButton(
                title: "Undo",
                icon: "arrow.uturn.backward",
                badge: vm.undoStack.isEmpty ? nil : "\(vm.undoStack.count)",
                isDisabled: !vm.canUndo,
                isLoading: false
            ) {
                vm.undo()
            }

            dockButton(
                title: "Hint",
                icon: "lightbulb.fill",
                badge: "\(vm.progress.hintsRemaining)",
                isDisabled: vm.isAnimatingPour || vm.isLevelComplete,
                isLoading: vm.isComputingHint,
                highlightColor: palette.gold
            ) {
                vm.requestHint()
            }

            dockButton(
                title: "+Tube",
                icon: "plus.rectangle.portrait.fill",
                badge: vm.usedBonusTube ? "Used" : "1",
                isDisabled: !vm.canAddBonusTube,
                isLoading: false
            ) {
                vm.addBonusTube()
            }

            dockButton(
                title: "Restart",
                icon: "arrow.counterclockwise",
                badge: nil,
                isDisabled: vm.isAnimatingPour,
                isLoading: false
            ) {
                vm.restartLevel()
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .frame(maxWidth: 480)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(palette.dockBg)
                .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(palette.cardBorder, lineWidth: 1))
                .shadow(color: palette.shadowColor, radius: 14, y: 6)
        )
    }

    private func dockButton(
        title: String,
        icon: String,
        badge: String?,
        isDisabled: Bool,
        isLoading: Bool,
        highlightColor: Color? = nil,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                ZStack(alignment: .topTrailing) {
                    Group {
                        if isLoading {
                            ProgressView()
                                .scaleEffect(0.8)
                        } else {
                            Image(systemName: icon)
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(isDisabled ? palette.textSecondary.opacity(0.4) : (highlightColor ?? palette.textPrimary))
                        }
                    }
                    .frame(width: 34, height: 26)

                    if let badge = badge {
                        Text(badge)
                            .font(.system(size: 9, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 1.5)
                            .background(Capsule().fill(isDisabled ? palette.textSecondary.opacity(0.45) : (highlightColor ?? palette.accent)))
                            .offset(x: 10, y: -5)
                    }
                }

                Text(title)
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .foregroundColor(isDisabled ? palette.textSecondary.opacity(0.45) : palette.textPrimary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 6)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(isDisabled)
    }

    // MARK: - iPad Landscape Workbench Inspector Panel

    private var workbenchInspectorPanel: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Text("WORKBENCH")
                    .font(.system(size: 10, weight: .heavy, design: .rounded))
                    .tracking(1.5)
                    .foregroundColor(palette.textSecondary)

                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Moves")
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                            .foregroundColor(palette.textSecondary)
                        Text("\(vm.moves)")
                            .font(.system(size: 28, weight: .heavy, design: .rounded))
                            .foregroundColor(palette.textPrimary)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("3★ Target")
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                            .foregroundColor(palette.textSecondary)
                        Text("≤ \(vm.currentLevel.parMoves + 4)")
                            .font(.system(size: 22, weight: .bold, design: .rounded))
                            .foregroundColor(palette.gold)
                    }
                }

                Divider().opacity(0.35)

                HStack {
                    Label("\(vm.completedTubeCount)/\(vm.currentLevel.colorCount) Sorted", systemImage: "checkmark.seal.fill")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundColor(palette.textPrimary)
                    Spacer()
                }
            }
            .padding(16)
            .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(palette.cardBg).overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(palette.cardBorder, lineWidth: 1)))

            if vm.isDeadlocked {
                HStack(spacing: 8) {
                    Image(systemName: "exclamationmark.triangle.fill").foregroundColor(.orange)
                    Text("No legal moves left. Use Undo, +Tube, or Restart.")
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundColor(palette.textPrimary)
                }
                .padding(12)
                .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color.orange.opacity(0.16)))
            } else if let msg = vm.statusBanner {
                Text(msg)
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundColor(palette.textPrimary)
                    .padding(12)
                    .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(palette.cardBg))
            }

            // 2x2 Tool Grid
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                workbenchToolCard(title: "Undo", icon: "arrow.uturn.backward", detail: vm.undoStack.isEmpty ? "Ready" : "\(vm.undoStack.count) steps", disabled: !vm.canUndo) { vm.undo() }
                workbenchToolCard(title: "Hint", icon: "lightbulb.fill", detail: "\(vm.progress.hintsRemaining) left", disabled: vm.isAnimatingPour || vm.isLevelComplete, accent: palette.gold) { vm.requestHint() }
                workbenchToolCard(title: "+Tube", icon: "plus.rectangle.portrait.fill", detail: vm.usedBonusTube ? "Used" : "1 avail", disabled: !vm.canAddBonusTube) { vm.addBonusTube() }
                workbenchToolCard(title: "Restart", icon: "arrow.counterclockwise", detail: "Reset", disabled: vm.isAnimatingPour) { vm.restartLevel() }
            }

            Spacer()

            Button {
                HapticsManager.shared.orbLift()
                vm.showThemesSheet = true
            } label: {
                HStack {
                    Image(systemName: "paintpalette.fill")
                    Text("Studio Themes")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .bold))
                }
                .foregroundColor(palette.textPrimary)
                .padding(14)
                .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(palette.cardBg).overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(palette.cardBorder, lineWidth: 1)))
            }
            .buttonStyle(.plain)
        }
    }

    private func workbenchToolCard(title: String, icon: String, detail: String, disabled: Bool, accent: Color? = nil, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(disabled ? palette.textSecondary.opacity(0.4) : (accent ?? palette.accent))
                Text(title)
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundColor(disabled ? palette.textSecondary.opacity(0.45) : palette.textPrimary)
                Text(detail)
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundColor(palette.textSecondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(palette.cardBg).overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(palette.cardBorder, lineWidth: 1)))
        }
        .buttonStyle(.plain)
        .disabled(disabled)
    }

    // MARK: - Victory Celebration Modal

    private var victoryOverlay: some View {
        ZStack {
            Color.black.opacity(0.42)
                .ignoresSafeArea()

            VStack(spacing: 18) {
                Text(vm.currentLevel.isDaily ? "DAILY SORT COMPLETE" : "LEVEL \(vm.currentLevel.id) CLEARED")
                    .font(.system(size: 11, weight: .heavy, design: .rounded))
                    .tracking(1.6)
                    .foregroundColor(palette.gold)

                Text(vm.currentLevel.name)
                    .font(.system(size: 24, weight: .heavy, design: .rounded))
                    .foregroundColor(palette.textPrimary)
                    .multilineTextAlignment(.center)

                // Animated 3-Star Rating
                HStack(spacing: 12) {
                    ForEach(1...3, id: \.self) { star in
                        let earned = star <= vm.lastEarnedStars
                        Image(systemName: earned ? "star.fill" : "star")
                            .font(.system(size: star == 2 ? 42 : 34, weight: .bold))
                            .foregroundColor(earned ? palette.gold : palette.textSecondary.opacity(0.28))
                            .shadow(color: earned ? palette.gold.opacity(0.45) : .clear, radius: 8, y: 3)
                            .offset(y: star == 2 ? -6 : 0)
                    }
                }
                .padding(.vertical, 4)

                // Stats Strip
                HStack(spacing: 16) {
                    statPill(label: "Moves", value: "\(vm.moves)")
                    statPill(label: "Par", value: "\(vm.currentLevel.parMoves)")
                    if vm.lastWasNewBest {
                        statPill(label: "Record", value: "New Best!", tint: palette.gold)
                    }
                }

                // Actions
                VStack(spacing: 10) {
                    if let next = vm.nextCampaignLevel {
                        Button {
                            HapticsManager.shared.orbLift()
                            SoundManager.shared.playOrbLift()
                            vm.startLevel(next)
                        } label: {
                            HStack {
                                Text("Next · Level \(next.id)")
                                    .font(.system(size: 17, weight: .bold, design: .rounded))
                                Image(systemName: "arrow.right")
                                    .font(.system(size: 15, weight: .bold))
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(palette.accent))
                        }
                        .buttonStyle(.plain)
                    }

                    HStack(spacing: 10) {
                        Button {
                            vm.restartLevel()
                        } label: {
                            Label("Replay", systemImage: "arrow.counterclockwise")
                                .font(.system(size: 14, weight: .bold, design: .rounded))
                                .foregroundColor(palette.textPrimary)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(palette.cardBorder.opacity(0.35)))
                        }
                        .buttonStyle(.plain)

                        Button {
                            if vm.currentLevel.isDaily {
                                vm.goHome()
                            } else {
                                vm.openChapters(chapterID: vm.currentLevel.chapter)
                            }
                        } label: {
                            Label(vm.currentLevel.isDaily ? "Home" : "Levels", systemImage: "square.grid.2x2")
                                .font(.system(size: 14, weight: .bold, design: .rounded))
                                .foregroundColor(palette.textPrimary)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(palette.cardBorder.opacity(0.35)))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(24)
            .frame(maxWidth: 340)
            .background(
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .fill(palette.dockBg)
                    .overlay(RoundedRectangle(cornerRadius: 26, style: .continuous).stroke(palette.gold.opacity(0.45), lineWidth: 1.5))
                    .shadow(color: Color.black.opacity(0.32), radius: 26, y: 12)
            )
            .padding(.horizontal, 24)
        }
    }

    private func statPill(label: String, value: String, tint: Color? = nil) -> some View {
        VStack(spacing: 2) {
            Text(label.uppercased())
                .font(.system(size: 9, weight: .bold, design: .rounded))
                .tracking(0.8)
                .foregroundColor(palette.textSecondary)
            Text(value)
                .font(.system(size: 15, weight: .heavy, design: .rounded))
                .foregroundColor(tint ?? palette.textPrimary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(palette.cardBg))
    }
}
