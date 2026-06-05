import SwiftUI
import WidgetKit
import WorkoutPosterShared

struct WorkoutComplicationEntry: TimelineEntry {
    let date: Date
    let todayDurationText: String
}

struct WorkoutComplicationProvider: TimelineProvider {
    func placeholder(in context: Context) -> WorkoutComplicationEntry {
        WorkoutComplicationEntry(date: .now, todayDurationText: "32:15")
    }

    func getSnapshot(in context: Context, completion: @escaping (WorkoutComplicationEntry) -> Void) {
        completion(WorkoutComplicationEntry(date: .now, todayDurationText: "—"))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<WorkoutComplicationEntry>) -> Void) {
        Task {
            let durationText = await fetchTodayDurationText()
            let entry = WorkoutComplicationEntry(date: .now, todayDurationText: durationText)
            let timeline = Timeline(entries: [entry], policy: .after(.now.addingTimeInterval(1800)))
            completion(timeline)
        }
    }

    private func fetchTodayDurationText() async -> String {
        do {
            try await HealthKitService.shared.requestAuthorization()
            let start = Calendar.current.startOfDay(for: .now)
            let workouts = try await HealthKitService.shared.fetchRecentWorkouts(limit: 50)
            let todayDuration = workouts
                .filter { $0.startDate >= start }
                .reduce(0) { $0 + $1.duration }
            return WorkoutFormatter.duration(todayDuration)
        } catch {
            return "—"
        }
    }
}

struct WorkoutComplicationView: View {
    let entry: WorkoutComplicationEntry

    var body: some View {
        VStack(spacing: 2) {
            Image(systemName: "figure.run")
            Text(entry.todayDurationText)
                .font(.caption2.bold())
                .minimumScaleFactor(0.6)
        }
    }
}

@main
struct WorkoutComplicationWidget: Widget {
    let kind = "WorkoutComplication"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: WorkoutComplicationProvider()) { entry in
            WorkoutComplicationView(entry: entry)
        }
        .configurationDisplayName("今日运动")
        .description("显示今天的累计运动时长")
        .supportedFamilies([
            .accessoryCircular,
            .accessoryRectangular,
            .accessoryInline
        ])
    }
}
