import SwiftUI
import WorkoutPosterShared

struct WatchPeriodReportView: View {
    @StateObject private var connectivity = WatchConnectivityManager.shared

    @State private var weekReport: PeriodReport?
    @State private var isLoading = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            Group {
                if isLoading && weekReport == nil {
                    ProgressView()
                } else if let weekReport {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 14) {
                            Text(weekReport.periodTitle)
                                .font(.headline)

                            metricRow(title: "次数", value: "\(weekReport.workoutCount)")
                            metricRow(title: "时长", value: WorkoutFormatter.duration(weekReport.totalDuration))
                            metricRow(title: "距离", value: WorkoutFormatter.distance(weekReport.totalDistanceMeters))
                            metricRow(title: "消耗", value: WorkoutFormatter.energy(weekReport.totalEnergyKcal))

                            Button("生成本周海报") {
                                connectivity.requestPeriodPoster(period: .week)
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(.green)

                            Button("生成本月海报") {
                                connectivity.requestPeriodPoster(period: .month)
                            }
                            .buttonStyle(.bordered)

                            if let message = connectivity.lastStatusMessage {
                                Text(message)
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                } else {
                    ContentUnavailableView(
                        "暂无报告",
                        systemImage: "chart.bar",
                        description: Text(errorMessage ?? "本周还没有运动记录")
                    )
                }
            }
            .navigationTitle("运动报告")
            .task {
                await loadReport()
            }
        }
    }

    private func metricRow(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .fontWeight(.semibold)
        }
        .font(.caption)
    }

    private func loadReport() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            try await HealthKitService.shared.requestAuthorization()
            weekReport = try await HealthKitService.shared.fetchPeriodPreview(period: .week)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
