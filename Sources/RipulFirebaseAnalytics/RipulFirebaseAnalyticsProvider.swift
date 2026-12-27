#if os(iOS)
import FirebaseAnalytics
import FirebaseCrashlytics
import Foundation
import RipulAgent
import RipulFirebaseCore
import UIKit

/// Firebase Analytics & Crashlytics adapter for `portalConfig.analytics` (`kind: "firebase"`).
///
///     CmsAnalytics.start(providers: [RipulFirebaseAnalyticsProvider(), ...])
@MainActor
public final class RipulFirebaseAnalyticsProvider: CmsAnalyticsProvider {
    public let kind = "firebase"
    private var analyticsEnabled = true
    private var crashlyticsEnabled = true
    private var configured = false
    private var currentUserId: String?

    public init() {}

    public func configure(settings: [String: CmsJSON], onAttribution: @escaping @MainActor (CmsAttributionData) -> Void) {
        let stringSettings = settings.compactMapValues(\.stringValue)
        guard RipulFirebaseBootstrap.ensureConfigured(stringSettings) else { return }
        analyticsEnabled = settings["analytics"]?.boolValue ?? true
        crashlyticsEnabled = settings["crashlytics"]?.boolValue ?? true
        Analytics.setAnalyticsCollectionEnabled(analyticsEnabled)
        Crashlytics.crashlytics().setCrashlyticsCollectionEnabled(crashlyticsEnabled)
        configured = true
    }

    public func identify(userId: String, traits: [String: Any]) {
        guard configured else { return }
        currentUserId = userId
        if analyticsEnabled {
            Analytics.setUserID(userId)
            for (name, value) in traits {
                Analytics.setUserProperty(String(describing: value), forName: name)
            }
            if let region = Locale.current.region?.identifier {
                Analytics.setUserProperty(region, forName: "Region_code")
            }
        }
        if crashlyticsEnabled {
            Crashlytics.crashlytics().setUserID(userId)
        }
    }

    public func track(event: String, properties: [String: Any]) {
        guard configured, analyticsEnabled else { return }
        var params = properties
        if params["user_id"] == nil, let currentUserId, !currentUserId.isEmpty {
            params["user_id"] = currentUserId
        }
        if let vendorId = UIDevice.current.identifierForVendor?.uuidString {
            params["device_id"] = vendorId
        }
        params["device_type"] = "iOS"
        Analytics.logEvent(event, parameters: params)
    }

    public func screen(name: String, properties: [String: Any]) {
        guard configured, analyticsEnabled else { return }
        let screenClass = (properties["screenClass"] as? String) ?? name
        Analytics.logEvent(AnalyticsEventScreenView, parameters: [
            AnalyticsParameterScreenName: name,
            AnalyticsParameterScreenClass: screenClass,
        ])
    }

    public func reset() {
        currentUserId = nil
        guard configured else { return }
        if analyticsEnabled { Analytics.setUserID(nil) }
        if crashlyticsEnabled { Crashlytics.crashlytics().setUserID("") }
    }

    public func recordError(domain: String, code: Int, info: [String: Any]) {
        guard configured, crashlyticsEnabled else { return }
        Crashlytics.crashlytics().record(error: NSError(domain: domain, code: code, userInfo: info))
    }
}
#endif
