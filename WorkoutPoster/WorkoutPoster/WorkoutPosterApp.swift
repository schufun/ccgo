import SwiftUI
import UserNotifications
import WorkoutPosterShared

@main
struct WorkoutPosterApp: App {
    @StateObject private var coordinator = PosterGenerationCoordinator.shared

    init() {
        WatchConnectivityManager.shared.activateIfNeeded()
        PosterGenerationCoordinator.shared.configureWatchConnectivity()
    }

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environmentObject(coordinator)
                .sheet(isPresented: $coordinator.showShareSheet, onDismiss: {
                    coordinator.shareImage = nil
                }) {
                    if let image = coordinator.shareImage {
                        ShareSheet(items: [image])
                    }
                }
                .task {
                    await requestNotificationPermission()
                }
        }
    }

    private func requestNotificationPermission() async {
        _ = try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
    }
}

struct RootTabView: View {
    var body: some View {
        TabView {
            WorkoutListView()
                .tabItem {
                    Label("运动", systemImage: "figure.run")
                }

            PeriodReportView()
                .tabItem {
                    Label("报告", systemImage: "chart.bar.doc.horizontal")
                }

            SettingsView()
                .tabItem {
                    Label("设置", systemImage: "gearshape")
                }
        }
    }
}
