import SwiftUI
import WorkoutPosterShared

@main
struct WorkoutPosterWatchApp: App {
    init() {
        WatchConnectivityManager.shared.activateIfNeeded()
    }

    var body: some Scene {
        WindowGroup {
            WatchRootView()
        }
    }
}

struct WatchRootView: View {
    var body: some View {
        TabView {
            WatchWorkoutListView()
                .tabItem {
                    Label("运动", systemImage: "figure.run")
                }

            WatchPeriodReportView()
                .tabItem {
                    Label("报告", systemImage: "chart.bar")
                }
        }
    }
}
