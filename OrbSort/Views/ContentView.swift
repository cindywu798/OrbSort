import SwiftUI

struct ContentView: View {
    @StateObject private var vm = GameViewModel()
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        Group {
            switch vm.screen {
            case .title:
                TitleScreenView(vm: vm)
                    .transition(.opacity)
            case .levels:
                LevelSelectView(vm: vm)
                    .transition(.opacity)
            case .game:
                GameScreenView(vm: vm)
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.22), value: vm.screen)
        .preferredColorScheme(vm.activeTheme.isDark ? .dark : .light)
        .sheet(isPresented: $vm.showThemesSheet) {
            ThemesSheetView(vm: vm)
        }
        .sheet(isPresented: $vm.showSettingsSheet) {
            SettingsSheetView(vm: vm)
        }
        .onChange(of: scenePhase) { newPhase in
            SoundManager.shared.setSceneActive(newPhase == .active)
        }
    }
}
