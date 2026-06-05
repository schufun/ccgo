import SwiftUI
import WorkoutPosterShared

struct WorkoutListView: View {
    @StateObject private var healthKit = HealthKitService.shared
    @StateObject private var coordinator = PosterGenerationCoordinator.shared

    @State private var workouts: [WorkoutSummary] = []
    @State private var isLoading = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            Group {
                if isLoading && workouts.isEmpty {
                    ProgressView("正在读取运动记录…")
                } else if let errorMessage, workouts.isEmpty {
                    ContentUnavailableView(
                        "无法加载运动",
                        systemImage: "heart.text.square",
                        description: Text(errorMessage)
                    )
                } else if workouts.isEmpty {
                    ContentUnavailableView(
                        "暂无运动记录",
                        systemImage: "figure.run",
                        description: Text("完成一次运动后，记录会出现在这里。")
                    )
                } else {
                    List(workouts) { workout in
                        WorkoutRowView(workout: workout) {
                            Task {
                                await coordinator.generateSinglePoster(workoutID: workout.id)
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("最近运动")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("刷新") {
                        Task { await loadWorkouts() }
                    }
                }
            }
            .overlay {
                if coordinator.isGenerating {
                    ZStack {
                        Color.black.opacity(0.2).ignoresSafeArea()
                        ProgressView("正在生成海报…")
                            .padding()
                            .background(.regularMaterial)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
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
            try await healthKit.requestAuthorization()
            workouts = try await healthKit.fetchRecentWorkouts()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

struct WorkoutRowView: View {
    let workout: WorkoutSummary
    let onGenerate: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: iconName)
                .font(.title2)
                .foregroundStyle(.green)
                .frame(width: 36)

            VStack(alignment: .leading, spacing: 4) {
                Text(workout.activityName)
                    .font(.headline)
                Text(WorkoutFormatter.shortDate(workout.startDate))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text(WorkoutFormatter.duration(workout.duration))
                    .font(.headline.monospacedDigit())
                Button("生成海报", action: onGenerate)
                    .font(.caption.bold())
                    .buttonStyle(.borderedProminent)
                    .tint(.green)
            }
        }
        .padding(.vertical, 4)
    }

    private var iconName: String {
        switch workout.activityName {
        case "跑步": return "figure.run"
        case "骑行": return "bicycle"
        case "游泳": return "figure.pool.swim"
        default: return "figure.mixed.cardio"
        }
    }
}
