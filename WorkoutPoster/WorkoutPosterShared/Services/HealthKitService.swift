import Foundation
import HealthKit

public enum HealthKitError: LocalizedError {
    case unavailable
    case authorizationDenied
    case workoutNotFound
    case queryFailed(String)

    public var errorDescription: String? {
        switch self {
        case .unavailable:
            return "此设备不支持 HealthKit。"
        case .authorizationDenied:
            return "请在「健康」中允许访问运动数据。"
        case .workoutNotFound:
            return "未找到对应运动记录。"
        case .queryFailed(let message):
            return message
        }
    }
}

@MainActor
public final class HealthKitService: ObservableObject {
    public static let shared = HealthKitService()

    private let store = HKHealthStore()

    private var readTypes: Set<HKObjectType> {
        var types = Set<HKObjectType>()
        types.insert(HKObjectType.workoutType())
        types.insert(HKQuantityType(.distanceWalkingRunning))
        types.insert(HKQuantityType(.distanceCycling))
        types.insert(HKQuantityType(.distanceSwimming))
        types.insert(HKQuantityType(.activeEnergyBurned))
        types.insert(HKQuantityType(.heartRate))
        types.insert(HKSeriesType.workoutRoute())
        return types
    }

    public var isAvailable: Bool {
        HKHealthStore.isHealthDataAvailable()
    }

    public init() {}

    public func requestAuthorization() async throws {
        guard isAvailable else { throw HealthKitError.unavailable }
        try await store.requestAuthorization(toShare: [], read: readTypes)
    }

    public func fetchRecentWorkouts(limit: Int = 20) async throws -> [WorkoutSummary] {
        let workouts = try await queryWorkouts(limit: limit)
        var summaries: [WorkoutSummary] = []
        for workout in workouts {
            let summary = try await buildSummary(from: workout, includeHeartRate: false)
            summaries.append(summary)
        }
        return summaries
    }

    public func fetchWorkoutSummary(id: UUID) async throws -> WorkoutSummary {
        guard let workout = try await workout(with: id) else {
            throw HealthKitError.workoutNotFound
        }
        return try await buildSummary(from: workout, includeHeartRate: true)
    }

    public func fetchPeriodReport(period: ReportPeriod) async throws -> PeriodReport {
        let interval = dateInterval(for: period)
        let workouts = try await queryWorkouts(from: interval.start, to: interval.end)

        var summaries: [WorkoutSummary] = []
        for workout in workouts {
            summaries.append(try await buildSummary(from: workout, includeHeartRate: false))
        }

        let totalDuration = summaries.reduce(0) { $0 + $1.duration }
        let totalDistance = summaries.compactMap(\.distanceMeters).reduce(0, +)
        let totalEnergy = summaries.compactMap(\.energyKcal).reduce(0, +)

        var grouped: [String: [WorkoutSummary]] = [:]
        for summary in summaries {
            grouped[summary.activityName, default: []].append(summary)
        }

        let count = max(summaries.count, 1)
        let breakdowns = grouped.map { name, items in
            ActivityBreakdown(
                activityName: name,
                count: items.count,
                totalDuration: items.reduce(0) { $0 + $1.duration },
                totalDistanceMeters: items.compactMap(\.distanceMeters).reduce(0, +),
                totalEnergyKcal: items.compactMap(\.energyKcal).reduce(0, +),
                shareOfWorkouts: Double(items.count) / Double(count)
            )
        }
        .sorted { $0.count > $1.count }

        let highlight = summaries.max { lhs, rhs in
            if lhs.duration == rhs.duration {
                return (lhs.distanceMeters ?? 0) < (rhs.distanceMeters ?? 0)
            }
            return lhs.duration < rhs.duration
        }

        return PeriodReport(
            period: period,
            startDate: interval.start,
            endDate: interval.end,
            workoutCount: summaries.count,
            totalDuration: totalDuration,
            totalDistanceMeters: totalDistance,
            totalEnergyKcal: totalEnergy,
            breakdowns: breakdowns,
            highlight: highlight
        )
    }

    public func workout(with id: UUID) async throws -> HKWorkout? {
        let predicate = HKQuery.predicateForObject(with: id)
        return try await withCheckedThrowingContinuation { continuation in
            let query = HKSampleQuery(
                sampleType: .workoutType(),
                predicate: predicate,
                limit: 1,
                sortDescriptors: nil
            ) { _, samples, error in
                if let error {
                    continuation.resume(throwing: HealthKitError.queryFailed(error.localizedDescription))
                    return
                }
                continuation.resume(returning: samples?.first as? HKWorkout)
            }
            store.execute(query)
        }
    }

    private func queryWorkouts(limit: Int) async throws -> [HKWorkout] {
        try await queryWorkouts(from: nil, to: nil, limit: limit)
    }

    private func queryWorkouts(from start: Date?, to end: Date?, limit: Int = HKObjectQueryNoLimit) async throws -> [HKWorkout] {
        try await withCheckedThrowingContinuation { continuation in
            var predicates: [NSPredicate] = []
            if let start, let end {
                predicates.append(HKQuery.predicateForSamples(withStart: start, end: end))
            }
            let predicate = predicates.isEmpty ? nil : NSCompoundPredicate(andPredicateWithSubpredicates: predicates)

            let query = HKSampleQuery(
                sampleType: .workoutType(),
                predicate: predicate,
                limit: limit,
                sortDescriptors: [NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)]
            ) { _, samples, error in
                if let error {
                    continuation.resume(throwing: HealthKitError.queryFailed(error.localizedDescription))
                    return
                }
                continuation.resume(returning: (samples as? [HKWorkout]) ?? [])
            }
            store.execute(query)
        }
    }

    private func buildSummary(from workout: HKWorkout, includeHeartRate: Bool) async throws -> WorkoutSummary {
        let activityName = localizedActivityName(for: workout.workoutActivityType)
        var heartRate: (avg: Double?, max: Double?) = (nil, nil)
        if includeHeartRate {
            heartRate = try await fetchHeartRate(for: workout)
        }

        return WorkoutSummary(
            id: workout.uuid,
            activityTypeRaw: workout.workoutActivityType.rawValue,
            activityName: activityName,
            startDate: workout.startDate,
            duration: workout.duration,
            distanceMeters: distanceMeters(from: workout),
            energyKcal: workout.totalEnergyBurned?.doubleValue(for: .kilocalorie()),
            averageHeartRate: heartRate.avg,
            maxHeartRate: heartRate.max
        )
    }

    private func distanceMeters(from workout: HKWorkout) -> Double? {
        if #available(iOS 18.0, watchOS 11.0, *) {
            if let quantity = workout.statistics(for: HKQuantityType(.distanceWalkingRunning))?.sumQuantity() {
                return quantity.doubleValue(for: .meter())
            }
        }
        return workout.totalDistance?.doubleValue(for: .meter())
    }

    private func fetchHeartRate(for workout: HKWorkout) async throws -> (avg: Double?, max: Double?) {
        let predicate = HKQuery.predicateForSamples(
            withStart: workout.startDate,
            end: workout.endDate,
            options: .strictStartDate
        )

        return try await withCheckedThrowingContinuation { continuation in
            let query = HKStatisticsQuery(
                quantityType: HKQuantityType(.heartRate),
                quantitySamplePredicate: predicate,
                options: [.discreteAverage, .discreteMax]
            ) { _, statistics, error in
                if let error {
                    continuation.resume(throwing: HealthKitError.queryFailed(error.localizedDescription))
                    return
                }
                let avg = statistics?.averageQuantity()?.doubleValue(for: HKUnit.count().unitDivided(by: .minute()))
                let max = statistics?.maximumQuantity()?.doubleValue(for: HKUnit.count().unitDivided(by: .minute()))
                continuation.resume(returning: (avg, max))
            }
            store.execute(query)
        }
    }

    private func localizedActivityName(for type: HKWorkoutActivityType) -> String {
        switch type {
        case .running: return "跑步"
        case .walking: return "步行"
        case .cycling: return "骑行"
        case .swimming: return "游泳"
        case .hiking: return "徒步"
        case .yoga: return "瑜伽"
        case .functionalStrengthTraining: return "力量训练"
        case .traditionalStrengthTraining: return "器械训练"
        case .highIntensityIntervalTraining: return "高强度间歇"
        case .elliptical: return "椭圆机"
        case .rowing: return "划船"
        case .stairClimbing: return "爬楼梯"
        case .dance: return "舞蹈"
        case .cooldown: return "放松整理"
        case .coreTraining: return "核心训练"
        case .pilates: return "普拉提"
        case .tennis: return "网球"
        case .basketball: return "篮球"
        case .soccer: return "足球"
        case .badminton: return "羽毛球"
        default: return "运动"
        }
    }

    private func dateInterval(for period: ReportPeriod) -> DateInterval {
        let calendar = Calendar.current
        let now = Date()
        switch period {
        case .week:
            let start = calendar.dateInterval(of: .weekOfYear, for: now)?.start ?? now
            return DateInterval(start: start, end: now)
        case .month:
            let start = calendar.dateInterval(of: .month, for: now)?.start ?? now
            return DateInterval(start: start, end: now)
        }
    }
}

#if os(watchOS)
public extension HealthKitService {
    func fetchRecentWorkoutsForWatch(limit: Int = 15) async throws -> [WorkoutSummary] {
        try await fetchRecentWorkouts(limit: limit)
    }

    func fetchPeriodPreview(period: ReportPeriod) async throws -> PeriodReport {
        try await fetchPeriodReport(period: period)
    }
}
#endif
