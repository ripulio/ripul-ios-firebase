import Foundation

/// What a site says Firebase knows this build by. Firebase ends an app that starts it with an id or a key that can't be one, and
/// these come from a site's settings, where a slip of the finger would then keep everybody out: they are looked at first.
struct RipulFirebaseSettings: Equatable {
    let appId, senderId, projectId, webKey: String

    init?(_ settings: [String: String]) {
        guard Self.wrong(settings).isEmpty else { return nil }
        appId = settings["appId"]!
        senderId = settings["senderId"]!
        projectId = settings["projectId"]!
        webKey = settings["webKey"]!
    }

    /// The ones that are missing, or can't be what Firebase gives.
    static func wrong(_ settings: [String: String]) -> [String] {
        [("appId", #"^\d+:\d+:ios:[a-f0-9]+$"#), ("senderId", #"^\d+$"#), ("projectId", #"^[a-z0-9][a-z0-9-]{3,}$"#), ("webKey", #"^A[A-Za-z0-9_-]{38}$"#)]
            .filter { name, shape in settings[name]?.range(of: shape, options: .regularExpression) == nil }
            .map(\.0)
    }
}
