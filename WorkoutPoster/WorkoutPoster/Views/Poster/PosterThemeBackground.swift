import SwiftUI
import WorkoutPosterShared

struct PosterThemeBackground: View {
    let theme: PosterTheme

    var body: some View {
        switch theme {
        case .dark:
            LinearGradient(
                colors: [Color(red: 0.08, green: 0.09, blue: 0.12), Color(red: 0.15, green: 0.16, blue: 0.2)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .light:
            LinearGradient(
                colors: [Color(red: 0.97, green: 0.98, blue: 1.0), Color(red: 0.9, green: 0.93, blue: 0.98)],
                startPoint: .top,
                endPoint: .bottom
            )
        case .gradient:
            LinearGradient(
                colors: [
                    Color(red: 0.12, green: 0.16, blue: 0.35),
                    Color(red: 0.2, green: 0.45, blue: 0.55),
                    Color(red: 0.35, green: 0.2, blue: 0.45)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }

    var primaryTextColor: Color {
        theme == .light ? Color(red: 0.1, green: 0.12, blue: 0.18) : .white
    }

    var secondaryTextColor: Color {
        theme == .light ? Color(red: 0.35, green: 0.4, blue: 0.48) : Color.white.opacity(0.78)
    }

    var cardBackground: Color {
        theme == .light ? Color.white.opacity(0.85) : Color.white.opacity(0.12)
    }
}

struct PosterStatBlock: View {
    let title: String
    let value: String
    let textColor: Color
    let secondaryColor: Color

    var body: some View {
        VStack(spacing: 8) {
            Text(title)
                .font(.system(size: 28, weight: .medium))
                .foregroundStyle(secondaryColor)
            Text(value)
                .font(.system(size: 42, weight: .bold, design: .rounded))
                .foregroundStyle(textColor)
                .minimumScaleFactor(0.7)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
    }
}

struct ActivityIconView: View {
    let activityName: String

    var body: some View {
        ZStack {
            Circle()
                .fill(Color.white.opacity(0.18))
                .frame(width: 96, height: 96)
            Image(systemName: symbolName)
                .font(.system(size: 42, weight: .semibold))
                .foregroundStyle(.white)
        }
    }

    private var symbolName: String {
        switch activityName {
        case "跑步": return "figure.run"
        case "步行": return "figure.walk"
        case "骑行": return "bicycle"
        case "游泳": return "figure.pool.swim"
        case "徒步": return "figure.hiking"
        case "瑜伽": return "figure.yoga"
        case "力量训练", "器械训练": return "dumbbell.fill"
        case "高强度间歇": return "bolt.heart.fill"
        default: return "figure.mixed.cardio"
        }
    }
}
