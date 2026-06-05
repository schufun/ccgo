import SwiftUI
import WorkoutPosterShared

struct PeriodReportView: View {
    @StateObject private var coordinator = PosterGenerationCoordinator.shared

    @State private var weekReport: PeriodReport?
    @State private var monthReport: PeriodReport?
    @State private var isLoading = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            Group {
                if isLoading && weekReport == nil {
                    ProgressView("正在汇总运动数据…")
                } else if let errorMessage, weekReport == nil {
                    ContentUnavailableView("加载失败", systemImage: "calendar", description: Text(errorMessage))
                } else {
                    List {
                        if let weekReport {
                            periodSection(report: weekReport)
                        }
                        if let monthReport {
                            periodSection(report: monthReport)
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("运动报告")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("刷新") {
                        Task { await loadReports() }
                    }
                }
            }
            .task {
                await loadReports()
            }
        }
    }

    @ViewBuilder
    private func periodSection(report: PeriodReport) -> some View {
        Section(report.period.displayName) {
            LabeledContent("运动次数", value: "\(report.workoutCount) 次")
            LabeledContent("总时长", value: WorkoutFormatter.duration(report.totalDuration))
            LabeledContent("总距离", value: WorkoutFormatter.distance(report.totalDistanceMeters))
            LabeledContent("总消耗", value: WorkoutFormatter.energy(report.totalEnergyKcal))

            Button("生成\(report.period.displayName)海报") {
                Task {
                    await coordinator.generatePeriodPoster(period: report.period)
                }
            }
            .buttonStyle(.borderedProminent)
            .tint(.green)
        }
    }

    private func loadReports() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            try await HealthKitService.shared.requestAuthorization()
            weekReport = try await HealthKitService.shared.fetchPeriodReport(period: .week)
            monthReport = try await HealthKitService.shared.fetchPeriodReport(period: .month)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
