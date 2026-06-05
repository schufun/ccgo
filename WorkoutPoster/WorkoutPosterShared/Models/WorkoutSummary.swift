import Foundation
import CoreGraphics

public struct WorkoutSummary: Identifiable, Codable, Hashable, Sendable {
    public let id: UUID
    public let activityTypeRaw: UInt
    public let activityName: String
    public let startDate: Date
    public let duration: TimeInterval
    public let distanceMeters: Double?
    public let energyKcal: Double?
    public let averageHeartRate: Double?
    public let maxHeartRate: Double?

    public init(
        id: UUID,
        activityTypeRaw: UInt,
        activityName: String,
        startDate: Date,
        duration: TimeInterval,
        distanceMeters: Double? = nil,
        energyKcal: Double? = nil,
        averageHeartRate: Double? = nil,
        maxHeartRate: Double? = nil
    ) {
        self.id = id
        self.activityTypeRaw = activityTypeRaw
        self.activityName = activityName
        self.startDate = startDate
        self.duration = duration
        self.distanceMeters = distanceMeters
        self.energyKcal = energyKcal
        self.averageHeartRate = averageHeartRate
        self.maxHeartRate = maxHeartRate
    }
}

public enum ReportPeriod: String, Codable, CaseIterable, Sendable {
    case week
    case month

    public var displayName: String {
        switch self {
        case .week: return "本周"
        case .month: return "本月"
        }
    }
}

public enum PosterAspectRatio: String, Codable, CaseIterable, Sendable {
    case square
    case story

    public var displayName: String {
        switch self {
        case .square: return "1:1"
        case .story: return "9:16"
        }
    }

    public var size: CGSize {
        switch self {
        case .square: return CGSize(width: 1080, height: 1080)
        case .story: return CGSize(width: 1080, height: 1920)
        }
    }
}

public enum PosterTheme: String, Codable, CaseIterable, Sendable {
    case dark
    case light
    case gradient

    public var displayName: String {
        switch self {
        case .dark: return "深色"
        case .light: return "浅色"
        case .gradient: return "渐变"
        }
    }
}

public struct PosterPreferences: Codable, Sendable {
    public var aspectRatio: PosterAspectRatio
    public var theme: PosterTheme

    public init(aspectRatio: PosterAspectRatio = .square, theme: PosterTheme = .gradient) {
        self.aspectRatio = aspectRatio
        self.theme = theme
    }

    public static let `default` = PosterPreferences()
}

public enum WorkoutFormatter {
    public static func duration(_ interval: TimeInterval) -> String {
        let total = Int(interval)
        let hours = total / 3600
        let minutes = (total % 3600) / 60
        let seconds = total % 60
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        }
        return String(format: "%02d:%02d", minutes, seconds)
    }

    public static func distance(_ meters: Double?) -> String {
        guard let meters, meters > 0 else { return "—" }
        if meters >= 1000 {
            return String(format: "%.2f km", meters / 1000)
        }
        return String(format: "%.0f m", meters)
    }

    public static func energy(_ kcal: Double?) -> String {
        guard let kcal, kcal > 0 else { return "—" }
        return String(format: "%.0f kcal", kcal)
    }

    public static func heartRate(_ bpm: Double?) -> String {
        guard let bpm, bpm > 0 else { return "—" }
        return String(format: "%.0f", bpm)
    }

    public static func date(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy年M月d日 EEEE"
        return formatter.string(from: date)
    }

    public static func shortDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "M/d HH:mm"
        return formatter.string(from: date)
    }
}

public enum ConnectivityMessage {
    public static let generateSinglePoster = "generateSinglePoster"
    public static let generatePeriodPoster = "generatePeriodPoster"
    public static let posterReady = "posterReady"
    public static let workoutUUID = "workoutUUID"
    public static let period = "period"
    public static let success = "success"
    public static let errorMessage = "errorMessage"
}
