import Foundation

public struct ActivityBreakdown: Identifiable, Codable, Hashable, Sendable {
    public let id: String
    public let activityName: String
    public let count: Int
    public let totalDuration: TimeInterval
    public let totalDistanceMeters: Double
    public let totalEnergyKcal: Double

    public var shareOfWorkouts: Double

    public init(
        activityName: String,
        count: Int,
        totalDuration: TimeInterval,
        totalDistanceMeters: Double,
        totalEnergyKcal: Double,
        shareOfWorkouts: Double
    ) {
        self.id = activityName
        self.activityName = activityName
        self.count = count
        self.totalDuration = totalDuration
        self.totalDistanceMeters = totalDistanceMeters
        self.totalEnergyKcal = totalEnergyKcal
        self.shareOfWorkouts = shareOfWorkouts
    }
}

public struct PeriodReport: Identifiable, Codable, Hashable, Sendable {
    public let id: UUID
    public let period: ReportPeriod
    public let startDate: Date
    public let endDate: Date
    public let workoutCount: Int
    public let totalDuration: TimeInterval
    public let totalDistanceMeters: Double
    public let totalEnergyKcal: Double
    public let breakdowns: [ActivityBreakdown]
    public let highlight: WorkoutSummary?

    public init(
        id: UUID = UUID(),
        period: ReportPeriod,
        startDate: Date,
        endDate: Date,
        workoutCount: Int,
        totalDuration: TimeInterval,
        totalDistanceMeters: Double,
        totalEnergyKcal: Double,
        breakdowns: [ActivityBreakdown],
        highlight: WorkoutSummary?
    ) {
        self.id = id
        self.period = period
        self.startDate = startDate
        self.endDate = endDate
        self.workoutCount = workoutCount
        self.totalDuration = totalDuration
        self.totalDistanceMeters = totalDistanceMeters
        self.totalEnergyKcal = totalEnergyKcal
        self.breakdowns = breakdowns
        self.highlight = highlight
    }

    public var periodTitle: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "M月d日"
        return "\(period.displayName) · \(formatter.string(from: startDate)) - \(formatter.string(from: endDate))"
    }
}
