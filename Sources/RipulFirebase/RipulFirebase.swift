#if os(iOS)
import FirebaseMessaging
import Foundation
import OSLog
import RipulAgent
import RipulFirebaseCore

/// Firebase Cloud Messaging, for a CMS site whose server sends its notifications through it.
/// What Firebase knows the app by is in the site's own settings (`portalConfig.notifications.service`),
/// so there is no GoogleService-Info.plist in the app.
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
        guard RipulFirebaseBootstrap.ensureConfigured(settings) else { return }
        let messaging = Messaging.messaging()
        messaging.delegate = self
        messaging.apnsToken = apple
        messaging.token { [weak self] token, error in
            Task { @MainActor in
                if let token { self?.given?(token) }
                else if let error { Self.log.error("Firebase gave no token: \((error as NSError).code)") }
            }
        }
    }
}

extension RipulFirebase: MessagingDelegate {
    public nonisolated func messaging(_ messaging: Messaging, didReceiveRegistrationToken token: String?) {
        Task { @MainActor in if let token { given?(token) } }
    }
}
#endif
