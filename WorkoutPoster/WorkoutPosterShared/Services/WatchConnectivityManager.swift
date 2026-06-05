import Foundation
import WatchConnectivity

@MainActor
public final class WatchConnectivityManager: NSObject, ObservableObject {
    public static let shared = WatchConnectivityManager()

    @Published public var lastStatusMessage: String?

    #if os(iOS)
    @Published public var pendingShareImage: UIImage?
    @Published public var showShareSheet = false

    public var onGenerateSinglePoster: ((UUID, PosterPreferences) async -> Void)?
    public var onGeneratePeriodPoster: ((ReportPeriod, PosterPreferences) async -> Void)?
    #endif

    private override init() {
        super.init()
        activateIfNeeded()
    }

    public func activateIfNeeded() {
        guard WCSession.isSupported() else { return }
        let session = WCSession.default
        session.delegate = self
        session.activate()
    }

    public func sendPosterReady(success: Bool, message: String?) {
        guard WCSession.default.activationState == .activated else { return }
        var payload: [String: Any] = [ConnectivityMessage.success: success]
        if let message {
            payload[ConnectivityMessage.errorMessage] = message
        }
        WCSession.default.sendMessage(payload, replyHandler: nil) { _ in }
    }

    #if os(iOS)
    private func handle(message: [String: Any]) async {
        let preferences = decodePreferences(from: message)

        if let type = message[ConnectivityMessage.generateSinglePoster] as? Bool, type,
           let uuidString = message[ConnectivityMessage.workoutUUID] as? String,
           let uuid = UUID(uuidString: uuidString) {
            await onGenerateSinglePoster?(uuid, preferences)
            return
        }

        if let type = message[ConnectivityMessage.generatePeriodPoster] as? Bool, type,
           let periodRaw = message[ConnectivityMessage.period] as? String,
           let period = ReportPeriod(rawValue: periodRaw) {
            await onGeneratePeriodPoster?(period, preferences)
        }
    }
    #endif

    private func decodePreferences(from message: [String: Any]) -> PosterPreferences {
        if let data = message["preferences"] as? Data,
           let preferences = try? JSONDecoder().decode(PosterPreferences.self, from: data) {
            return preferences
        }
        return .default
    }
}

extension WatchConnectivityManager: WCSessionDelegate {
    public func session(
        _ session: WCSession,
        activationDidCompleteWith activationState: WCSessionActivationState,
        error: Error?
    ) {
        Task { @MainActor in
            if let error {
                lastStatusMessage = error.localizedDescription
            }
        }
    }

    #if os(iOS)
    public func sessionDidBecomeInactive(_ session: WCSession) {}
    public func sessionDidDeactivate(_ session: WCSession) {
        session.activate()
    }

    public func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        Task { @MainActor in
            await handle(message: message)
        }
    }

    public func session(
        _ session: WCSession,
        didReceiveMessage message: [String: Any],
        replyHandler: @escaping ([String: Any]) -> Void
    ) {
        Task { @MainActor in
            await handle(message: message)
            replyHandler([ConnectivityMessage.success: true])
        }
    }
    #endif
}

#if os(watchOS)
public extension WatchConnectivityManager {
    func requestSinglePoster(workoutID: UUID, preferences: PosterPreferences = .default) {
        guard WCSession.default.activationState == .activated else {
            lastStatusMessage = "未连接到 iPhone"
            return
        }

        var message: [String: Any] = [
            ConnectivityMessage.generateSinglePoster: true,
            ConnectivityMessage.workoutUUID: workoutID.uuidString
        ]
        if let data = try? JSONEncoder().encode(preferences) {
            message["preferences"] = data
        }

        WCSession.default.sendMessage(message, replyHandler: nil) { [weak self] error in
            Task { @MainActor in
                self?.lastStatusMessage = error.localizedDescription
            }
        }
        lastStatusMessage = "已发送到 iPhone 生成海报"
    }

    func requestPeriodPoster(period: ReportPeriod, preferences: PosterPreferences = .default) {
        guard WCSession.default.activationState == .activated else {
            lastStatusMessage = "未连接到 iPhone"
            return
        }

        var message: [String: Any] = [
            ConnectivityMessage.generatePeriodPoster: true,
            ConnectivityMessage.period: period.rawValue
        ]
        if let data = try? JSONEncoder().encode(preferences) {
            message["preferences"] = data
        }

        WCSession.default.sendMessage(message, replyHandler: nil) { [weak self] error in
            Task { @MainActor in
                self?.lastStatusMessage = error.localizedDescription
            }
        }
        lastStatusMessage = "已发送周报请求"
    }
}
#endif

#if os(iOS)
import UIKit
#endif
