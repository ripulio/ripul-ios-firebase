#if os(iOS)
import FirebaseCore
import FirebaseMessaging
import Foundation
import OSLog
import RipulAgent

/// Firebase Cloud Messaging, for a CMS site whose server sends its notifications through it. What Firebase knows the app by is
/// in the site's own settings (`portalConfig.notifications.service`), so there is no GoogleService-Info.plist in the app.
///
///     CmsNotifications.start(through: [RipulFirebase()])
@MainActor
public final class RipulFirebase: NSObject, CmsPushService {
    public let kind = "firebase"
    private var given: (@MainActor (String) -> Void)?
    private static let log = Logger(subsystem: "io.ripul.firebase", category: "notifications")

    public override init() { super.init() }

    public func register(_ apple: Data, settings: [String: String], given: @escaping @MainActor (String) -> Void) {
        self.given = given
        // An app that has Firebase for something else has set it up already, and keeps it.
        if FirebaseApp.app() == nil {
            guard let known = RipulFirebaseSettings(settings) else {
                return Self.log.error("the site's Firebase settings for this app can't be right: \(RipulFirebaseSettings.wrong(settings).joined(separator: ", "), privacy: .public)")
            }
            let options = FirebaseOptions(googleAppID: known.appId, gcmSenderID: known.senderId)
            options.apiKey = known.webKey
            options.projectID = known.projectId
            FirebaseApp.configure(options: options)
        }
        let messaging = Messaging.messaging()
        messaging.delegate = self
        messaging.apnsToken = apple
        messaging.token { [weak self] token, error in
            Task { @MainActor in
                if let token { self?.given?(token) }
                // Asked again the next time iOS gives its own token, which is each time the app opens.
                else if let error { Self.log.error("Firebase gave no token: \((error as NSError).code)") }
            }
        }
    }
}

extension RipulFirebase: MessagingDelegate {
    /// Firebase changes a phone's token now and then.
    public nonisolated func messaging(_ messaging: Messaging, didReceiveRegistrationToken token: String?) {
        Task { @MainActor in if let token { given?(token) } }
    }
}
#endif
