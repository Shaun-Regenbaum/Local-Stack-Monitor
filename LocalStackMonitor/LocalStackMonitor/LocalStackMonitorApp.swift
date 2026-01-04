import SwiftUI

@main
struct LocalStackMonitorApp: App {
    @StateObject private var viewModel = MonitorViewModel()

    var body: some Scene {
        MenuBarExtra {
            ContentView()
                .environmentObject(viewModel)
                .frame(width: 380, height: 500)
        } label: {
            HStack(spacing: 4) {
                Image(systemName: "network")
                if viewModel.totalCount > 0 {
                    Text("\(viewModel.totalCount)")
                        .font(.system(size: 10, weight: .medium))
                }
            }
        }
        .menuBarExtraStyle(.window)
    }
}
