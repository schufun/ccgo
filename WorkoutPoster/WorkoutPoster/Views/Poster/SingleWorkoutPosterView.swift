import SwiftUI
import WorkoutPosterShared

struct SingleWorkoutPosterView: View {
    let summary: WorkoutSummary
    let routeImage: UIImage?
    let preferences: PosterPreferences

    private var themeBackground: PosterThemeBackground {
        PosterThemeBackground(theme: preferences.theme)
    }

    var body: some View {
        ZStack {
            themeBackground

            VStack(alignment: .leading, spacing: 28) {
                header
                durationBlock
                statsRow
                heartRateRow
                routeSection
                Spacer(minLength: 0)
                footer
            }
            .padding(56)
        }
        .clipped()
    }

    private var header: some View {
        HStack(alignment: .center, spacing: 24) {
            ActivityIconView(activityName: summary.activityName)
            VStack(alignment: .leading, spacing: 8) {
                Text(summary.activityName)
                    .font(.system(size: 54, weight: .bold))
                    .foregroundStyle(themeBackground.primaryTextColor)
                Text(WorkoutFormatter.date(summary.startDate))
                    .font(.system(size: 26, weight: .medium))
                    .foregroundStyle(themeBackground.secondaryTextColor)
            }
            Spacer()
        }
    }

    private var durationBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("运动时长")
                .font(.system(size: 28, weight: .medium))
                .foregroundStyle(themeBackground.secondaryTextColor)
            Text(WorkoutFormatter.duration(summary.duration))
                .font(.system(size: 96, weight: .bold, design: .rounded))
                .foregroundStyle(themeBackground.primaryTextColor)
                .minimumScaleFactor(0.5)
                .lineLimit(1)
        }
        .padding(.vertical, 8)
    }

    private var statsRow: some View {
        HStack(spacing: 20) {
            PosterStatBlock(
                title: "距离",
                value: WorkoutFormatter.distance(summary.distanceMeters),
                textColor: themeBackground.primaryTextColor,
                secondaryColor: themeBackground.secondaryTextColor
            )
            PosterStatBlock(
                title: "消耗",
                value: WorkoutFormatter.energy(summary.energyKcal),
                textColor: themeBackground.primaryTextColor,
                secondaryColor: themeBackground.secondaryTextColor
            )
        }
        .padding(28)
        .background(themeBackground.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
    }

    private var heartRateRow: some View {
        HStack(spacing: 20) {
            PosterStatBlock(
                title: "平均心率",
                value: formattedHeartRate(summary.averageHeartRate),
                textColor: themeBackground.primaryTextColor,
                secondaryColor: themeBackground.secondaryTextColor
            )
            PosterStatBlock(
                title: "最高心率",
                value: formattedHeartRate(summary.maxHeartRate),
                textColor: themeBackground.primaryTextColor,
                secondaryColor: themeBackground.secondaryTextColor
            )
        }
        .padding(28)
        .background(themeBackground.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
    }

    @ViewBuilder
    private var routeSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("运动轨迹")
                .font(.system(size: 28, weight: .semibold))
                .foregroundStyle(themeBackground.secondaryTextColor)

            if let routeImage {
                Image(uiImage: routeImage)
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity)
                    .frame(height: preferences.aspectRatio == .story ? 520 : 380)
                    .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 28, style: .continuous)
                            .stroke(Color.white.opacity(0.15), lineWidth: 2)
                    )
            } else {
                ZStack {
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .fill(themeBackground.cardBackground)
                    VStack(spacing: 12) {
                        Image(systemName: "map")
                            .font(.system(size: 42))
                            .foregroundStyle(themeBackground.secondaryTextColor)
                        Text("本次运动无 GPS 轨迹")
                            .font(.system(size: 24, weight: .medium))
                            .foregroundStyle(themeBackground.secondaryTextColor)
                    }
                }
                .frame(height: preferences.aspectRatio == .story ? 320 : 240)
            }
        }
    }

    private var footer: some View {
        HStack {
            Text("动迹海报 · FitPoster")
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(themeBackground.secondaryTextColor)
            Spacer()
            Text(preferences.aspectRatio.displayName)
                .font(.system(size: 22, weight: .medium))
                .foregroundStyle(themeBackground.secondaryTextColor.opacity(0.8))
        }
    }

    private func formattedHeartRate(_ value: Double?) -> String {
        guard let value, value > 0 else { return "—" }
        return "\(WorkoutFormatter.heartRate(value)) BPM"
    }
}
