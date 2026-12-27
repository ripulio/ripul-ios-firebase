import Foundation
#if os(iOS)
import FirebaseCore
import OSLog
#endif

/// What a site says Firebase knows this build by. Validated before `FirebaseApp.configure(options:)`
/// so a typo in site config can never crash the app.
public struct RipulFirebaseSettings: Equatable, Sendable {
    public let appId, senderId, projectId, webKey: String

    public init?(_ settings: [String: String]) {
        guard Self.wrong(settings).isEmpty else { return nil }
        appId = settings["appId"]!
        senderId = settings["senderId"]!
        projectId = settings["projectId"]!
        webKey = settings["webKey"]!
    }

    public static func wrong(_ settings: [String: String]) -> [String] {
        [
            ("appId", #"^\d+:\d+:ios:[a-f0-9]+$"#),
            ("senderId", #"^\d+$"#),
            ("projectId", #"^[a-z0-9][a-z0-9-]{3,}$"#),
            ("webKey", #"^A[A-Za-z0-9_-]{38}$"#),
        ]
        .filter { name, shape in settings[name]?.range(of: shape, options: .regularExpression) == nil }
        .map(\.0)
    }
}

#if os(iOS)
/// Shared one-time FirebaseApp bootstrap used by Messaging, Firestore trails, Analytics and Crashlytics.
@MainActor
public enum RipulFirebaseBootstrap {
    private static let log = Logger(subsystem: "io.ripul.firebase", category: "core")

    @discardableResult
    public static func ensureConfigured(_ settings: [String: String]) -> Bool {
        if FirebaseApp.app() != nil { return true }
        guard let known = RipulFirebaseSettings(settings) else {
            log.error("invalid Firebase settings in site config: \(RipulFirebaseSettings.wrong(settings).joined(separator: ", "), privacy: .public)")
            return false
        }
        let options = FirebaseOptions(googleAppID: known.appId, gcmSenderID: known.senderId)
        options.apiKey = known.webKey
        options.projectID = known.projectId
        FirebaseApp.configure(options: options)
        return true
    }
}
#endif
