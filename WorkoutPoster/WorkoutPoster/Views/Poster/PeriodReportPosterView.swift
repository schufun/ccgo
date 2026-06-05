import SwiftUI
import WorkoutPosterShared

struct PeriodReportPosterView: View {
    let report: PeriodReport
    let preferences: PosterPreferences

    private var themeBackground: PosterThemeBackground {
        PosterThemeBackground(theme: preferences.theme)
    }

    var body: some View {
        ZStack {
            themeBackground

            VStack(alignment: .leading, spacing: 28) {
                header
                overviewCard
                breakdownSection
                if let highlight = report.highlight {
                    highlightSection(highlight)
                }
                Spacer(minLength: 0)
                footer
            }
            .padding(56)
        }
        .clipped()
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("运动报告")
                .font(.system(size: 34, weight: .medium))
                .foregroundStyle(themeBackground.secondaryTextColor)
            Text(report.periodTitle)
                .font(.system(size: 52, weight: .bold))
                .foregroundStyle(themeBackground.primaryTextColor)
        }
    }

    private var overviewCard: some View {
        VStack(spacing: 24) {
            HStack(spacing: 16) {
                overviewItem(title: "运动次数", value: "\(report.workoutCount) 次")
                overviewItem(title: "总时长", value: WorkoutFormatter.duration(report.totalDuration))
            }
            HStack(spacing: 16) {
                overviewItem(title: "总距离", value: WorkoutFormatter.distance(report.totalDistanceMeters))
                overviewItem(title: "总消耗", value: WorkoutFormatter.energy(report.totalEnergyKcal))
            }
        }
        .padding(28)
        .background(themeBackground.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
    }

    private var breakdownSection: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("运动分布")
                .font(.system(size: 30, weight: .semibold))
                .foregroundStyle(themeBackground.secondaryTextColor)

            ForEach(report.breakdowns.prefix(4)) { item in
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text(item.activityName)
                            .font(.system(size: 28, weight: .semibold))
                            .foregroundStyle(themeBackground.primaryTextColor)
                        Spacer()
                        Text("\(item.count) 次 · \(Int(item.shareOfWorkouts * 100))%")
                            .font(.system(size: 24, weight: .medium))
                            .foregroundStyle(themeBackground.secondaryTextColor)
                    }

                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(Color.white.opacity(preferences.theme == .light ? 0.35 : 0.15))
                            Capsule()
                                .fill(Color.green.opacity(0.85))
                                .frame(width: geometry.size.width * item.shareOfWorkouts)
                        }
                    }
                    .frame(height: 14)
                }
            }
        }
        .padding(28)
        .background(themeBackground.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
    }

    private func highlightSection(_ highlight: WorkoutSummary) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("最佳单次")
                .font(.system(size: 28, weight: .semibold))
                .foregroundStyle(themeBackground.secondaryTextColor)
            HStack {
                ActivityIconView(activityName: highlight.activityName)
                    .scaleEffect(0.7)
                VStack(alignment: .leading, spacing: 6) {
                    Text(highlight.activityName)
                        .font(.system(size: 32, weight: .bold))
                        .foregroundStyle(themeBackground.primaryTextColor)
                    Text("\(WorkoutFormatter.duration(highlight.duration)) · \(WorkoutFormatter.distance(highlight.distanceMeters))")
                        .font(.system(size: 24, weight: .medium))
                        .foregroundStyle(themeBackground.secondaryTextColor)
                }
                Spacer()
            }
        }
        .padding(24)
        .background(themeBackground.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
    }

    private var footer: some View {
        HStack {
            Text("动迹海报 · FitPoster")
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(themeBackground.secondaryTextColor)
            Spacer()
        }
    }

    private func overviewItem(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 24, weight: .medium))
                .foregroundStyle(themeBackground.secondaryTextColor)
            Text(value)
                .font(.system(size: 36, weight: .bold, design: .rounded))
                .foregroundStyle(themeBackground.primaryTextColor)
                .minimumScaleFactor(0.7)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
