import SwiftUI
import UIKit
import UserNotifications
import WorkoutPosterShared

@MainActor
final class PosterGenerationCoordinator: ObservableObject {
    static let shared = PosterGenerationCoordinator()

    @Published var isGenerating = false
    @Published var errorMessage: String?
    @Published var shareImage: UIImage?
    @Published var showShareSheet = false

    @AppStorage("posterAspectRatio") private var aspectRatioRaw = PosterAspectRatio.square.rawValue
    @AppStorage("posterTheme") private var themeRaw = PosterTheme.gradient.rawValue

    var preferences: PosterPreferences {
        PosterPreferences(
            aspectRatio: PosterAspectRatio(rawValue: aspectRatioRaw) ?? .square,
            theme: PosterTheme(rawValue: themeRaw) ?? .gradient
        )
    }

    private init() {}

    func configureWatchConnectivity() {
        let manager = WatchConnectivityManager.shared
        manager.onGenerateSinglePoster = { [weak self] id, preferences in
            await self?.generateSinglePoster(workoutID: id, preferences: preferences)
        }
        manager.onGeneratePeriodPoster = { [weak self] period, preferences in
            await self?.generatePeriodPoster(period: period, preferences: preferences)
        }
    }

    func generateSinglePoster(workoutID: UUID, preferences: PosterPreferences? = nil) async {
        let prefs = preferences ?? self.preferences
        isGenerating = true
        errorMessage = nil
        defer { isGenerating = false }

        do {
            try await HealthKitService.shared.requestAuthorization()
            let summary = try await HealthKitService.shared.fetchWorkoutSummary(id: workoutID)

            var routeImage: UIImage?
            if await RouteMapService.shared.hasRoute(for: workoutID) {
                let mapSize = CGSize(width: 900, height: prefs.aspectRatio == .story ? 520 : 420)
                routeImage = try? await RouteMapService.shared.routeSnapshot(for: workoutID, size: mapSize)
            }

            guard let image = PosterRenderer.shared.renderSingleWorkout(
                summary: summary,
                routeImage: routeImage,
                preferences: prefs
            ) else {
                throw PosterGenerationError.renderFailed
            }

            await presentShare(image: image, title: "运动海报已生成")
            WatchConnectivityManager.shared.sendPosterReady(success: true, message: nil)
        } catch {
            errorMessage = error.localizedDescription
            WatchConnectivityManager.shared.sendPosterReady(success: false, message: error.localizedDescription)
            await notifyFailure(error.localizedDescription)
        }
    }

    func generatePeriodPoster(period: ReportPeriod, preferences: PosterPreferences? = nil) async {
        let prefs = preferences ?? self.preferences
        isGenerating = true
        errorMessage = nil
        defer { isGenerating = false }

        do {
            try await HealthKitService.shared.requestAuthorization()
            let report = try await HealthKitService.shared.fetchPeriodReport(period: period)

            guard let image = PosterRenderer.shared.renderPeriodReport(report: report, preferences: prefs) else {
                throw PosterGenerationError.renderFailed
            }

            await presentShare(image: image, title: "\(period.displayName)运动报告已生成")
            WatchConnectivityManager.shared.sendPosterReady(success: true, message: nil)
        } catch {
            errorMessage = error.localizedDescription
            WatchConnectivityManager.shared.sendPosterReady(success: false, message: error.localizedDescription)
            await notifyFailure(error.localizedDescription)
        }
    }

    private func presentShare(image: UIImage, title: String) async {
        shareImage = image
        showShareSheet = true
        await notifySuccess(title: title)
    }

    private func notifySuccess(title: String) async {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        guard settings.authorizationStatus == .authorized else { return }

        let content = UNMutableNotificationContent()
        content.title = title
        content.body = "点按打开 App 分享到社交平台"
        content.sound = .default

        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        )
        try? await center.add(request)
    }

    private func notifyFailure(_ message: String) async {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        guard settings.authorizationStatus == .authorized else { return }

        let content = UNMutableNotificationContent()
        content.title = "海报生成失败"
        content.body = message

        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        )
        try? await center.add(request)
    }
}

enum PosterGenerationError: LocalizedError {
    case renderFailed

    var errorDescription: String? {
        switch self {
        case .renderFailed: return "海报渲染失败。"
        }
    }
}
