import CoreLocation
import HealthKit
import MapKit
import UIKit
import WorkoutPosterShared

enum RouteMapError: LocalizedError {
    case noRoute
    case snapshotFailed

    var errorDescription: String? {
        switch self {
        case .noRoute: return "此运动没有 GPS 轨迹。"
        case .snapshotFailed: return "地图快照生成失败。"
        }
    }
}

@MainActor
final class RouteMapService {
    static let shared = RouteMapService()

    private let store = HKHealthStore()

    func routeSnapshot(for workoutID: UUID, size: CGSize) async throws -> UIImage {
        guard let workout = try await HealthKitService.shared.workout(with: workoutID) else {
            throw HealthKitError.workoutNotFound
        }

        let locations = try await fetchRouteLocations(for: workout)
        guard locations.count >= 2 else {
            throw RouteMapError.noRoute
        }

        let coordinates = locations.map(\.coordinate)
        let polyline = MKPolyline(coordinates: coordinates, count: coordinates.count)
        let rect = polyline.boundingMapRect.insetBy(dx: -rectInset(for: rect: polyline.boundingMapRect), dy: -rectInset(for: rect: polyline.boundingMapRect))

        let options = MKMapSnapshotter.Options()
        options.mapRect = rect
        options.size = size
        options.scale = 2.0
        options.pointOfInterestFilter = .excludingAll

        let snapshotter = MKMapSnapshotter(options: options)
        let snapshot = try await snapshotter.start()

        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { context in
            snapshot.image.draw(at: .zero)

            let path = UIBezierPath()
            var isFirst = true
            for coordinate in coordinates {
                let point = snapshot.point(for: coordinate)
                if isFirst {
                    path.move(to: point)
                    isFirst = false
                } else {
                    path.addLine(to: point)
                }
            }

            path.lineWidth = 5
            UIColor.systemGreen.setStroke()
            path.stroke()

            if let start = coordinates.first {
                let startPoint = snapshot.point(for: start)
                let startRect = CGRect(x: startPoint.x - 6, y: startPoint.y - 6, width: 12, height: 12)
                UIColor.systemGreen.setFill()
                UIBezierPath(ovalIn: startRect).fill()
            }

            if let end = coordinates.last {
                let endPoint = snapshot.point(for: end)
                let endRect = CGRect(x: endPoint.x - 6, y: endPoint.y - 6, width: 12, height: 12)
                UIColor.systemRed.setFill()
                UIBezierPath(ovalIn: endRect).fill()
            }
        }
    }

    func hasRoute(for workoutID: UUID) async -> Bool {
        guard let workout = try? await HealthKitService.shared.workout(with: workoutID) else {
            return false
        }
        let locations = (try? await fetchRouteLocations(for: workout)) ?? []
        return locations.count >= 2
    }

    private func fetchRouteLocations(for workout: HKWorkout) async throws -> [CLLocation] {
        let routeType = HKSeriesType.workoutRoute()
        let predicate = HKQuery.predicateForObjects(from: workout)

        let routes: [HKWorkoutRoute] = try await withCheckedThrowingContinuation { continuation in
            let query = HKSampleQuery(
                sampleType: routeType,
                predicate: predicate,
                limit: HKObjectQueryNoLimit,
                sortDescriptors: nil
            ) { _, samples, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }
                continuation.resume(returning: (samples as? [HKWorkoutRoute]) ?? [])
            }
            store.execute(query)
        }

        guard let route = routes.first else { return [] }

        return try await withCheckedThrowingContinuation { continuation in
            var collected: [CLLocation] = []
            let query = HKWorkoutRouteQuery(route: route) { _, locations, done, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }
                if let locations {
                    collected.append(contentsOf: locations)
                }
                if done {
                    continuation.resume(returning: collected)
                }
            }
            store.execute(query)
        }
    }

    private func rectInset(for rect: MKMapRect) -> Double {
        max(rect.size.width, rect.size.height) * 0.15
    }
}
