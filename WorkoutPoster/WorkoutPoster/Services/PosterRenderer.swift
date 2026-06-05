import SwiftUI
import UIKit
import WorkoutPosterShared

@MainActor
final class PosterRenderer {
    static let shared = PosterRenderer()

    func renderSingleWorkout(
        summary: WorkoutSummary,
        routeImage: UIImage?,
        preferences: PosterPreferences
    ) -> UIImage? {
        let view = SingleWorkoutPosterView(
            summary: summary,
            routeImage: routeImage,
            preferences: preferences
        )
        .frame(width: preferences.aspectRatio.size.width, height: preferences.aspectRatio.size.height)

        let renderer = ImageRenderer(content: view)
        renderer.scale = 1
        return renderer.uiImage
    }

    func renderPeriodReport(
        report: PeriodReport,
        preferences: PosterPreferences
    ) -> UIImage? {
        let view = PeriodReportPosterView(report: report, preferences: preferences)
            .frame(width: preferences.aspectRatio.size.width, height: preferences.aspectRatio.size.height)

        let renderer = ImageRenderer(content: view)
        renderer.scale = 1
        return renderer.uiImage
    }
}
