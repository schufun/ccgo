import SwiftUI
import WorkoutPosterShared

struct WatchWorkoutListView: View {
    @StateObject private var connectivity = WatchConnectivityManager.shared

    @State private var workouts: [WorkoutSummary] = []
    @State private var isLoading = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            Group {
                if isLoading && workouts.isEmpty {
                    ProgressView()
                } else if workouts.isEmpty {
                    ContentUnavailableView(
                        "暂无运动",
                        systemImage: "figure.run",
                        description: Text(errorMessage ?? "完成运动后刷新列表")
                    )
                } else {
                    List(workouts) { workout in
                        NavigationLink {
                            WatchWorkoutDetailView(workout: workout)
                        } label: {
                            WatchWorkoutRowView(workout: workout)
                        }
                    }
                }
            }
            .navigationTitle("最近运动")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Task { await loadWorkouts() }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                }
            }
            .task {
                await loadWorkouts()
            }
        }
    }

    private func loadWorkouts() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            try await HealthKitService.shared.requestAuthorization()
            workouts = try await HealthKitService.shared.fetchRecentWorkoutsForWatch()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

struct WatchWorkoutRowView: View {
    let workout: WorkoutSummary

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(workout.activityName)
                .font(.headline)
            HStack {
                Text(WorkoutFormatter.duration(workout.duration))
                Text("·")
                Text(WorkoutFormatter.shortDate(workout.startDate))
            }
            .font(.caption2)
            .foregroundStyle(.secondary)
        }
    }
}

struct WatchWorkoutDetailView: View {
    let workout: WorkoutSummary
    @StateObject private var connectivity = WatchConnectivityManager.shared

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text(workout.activityName)
                    .font(.title3.bold())
                Label(WorkoutFormatter.duration(workout.duration), systemImage: "clock")
                Label(WorkoutFormatter.distance(workout.distanceMeters), systemImage: "map")
                Label(WorkoutFormatter.energy(workout.energyKcal), systemImage: "flame")

                Button("生成海报") {
                    connectivity.requestSinglePoster(workoutID: workout.id)
                }
                .buttonStyle(.borderedProminent)
                .tint(.green)

                if let message = connectivity.lastStatusMessage {
                    Text(message)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .navigationTitle("运动详情")
    }
}
