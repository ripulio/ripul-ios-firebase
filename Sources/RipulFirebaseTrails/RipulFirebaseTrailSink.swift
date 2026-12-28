#if os(iOS)
import FirebaseAuth
import FirebaseFirestore
import Foundation
import OSLog
import RipulAgent
import RipulFirebaseCore

/// Uploads sealed CMS location trails to Cloud Firestore (`action.after.locationTrail.upload` with `kind: "firestore"`).
///
///     CmsLocationTrails.start(sinks: [RipulFirebaseTrailSink()])
@MainActor
public final class RipulFirebaseTrailSink: CmsLocationTrailSink {
    public let kind = "firestore"
    private static let log = Logger(subsystem: "io.ripul.firebase", category: "trails")

    public init() {}

    public func upload(recordKey: String, account: String, points: [CmsLocationTrailPoint],
                       config: CmsLocationTrailUploadConfig, serviceSettings: [String: String]) async throws {
        guard !points.isEmpty, !account.isEmpty, !recordKey.isEmpty else { return }
        guard RipulFirebaseBootstrap.ensureConfigured(serviceSettings) else { return }

        if config.auth == "anonymous", Auth.auth().currentUser == nil {
            _ = try await Auth.auth().signInAnonymously()
        }

        let db = Firestore.firestore()
        let parentDoc = db.collection(config.parentCollection).document(account)
        try await parentDoc.setData([config.parentIdField: account], merge: true)

        let encodedPoints: [[String: Any]] = points.map { point in
            var entry: [String: Any] = [
                "lat": point.lat,
                "lng": point.lng,
                "timestamp": Int(point.timestamp.timeIntervalSince1970),
                "accuracy": point.accuracy,
            ]
            if point.inferred { entry["inferred"] = true }
            return entry
        }

        let trailDoc = parentDoc.collection(config.collection).document(recordKey)
        try await trailDoc.setData([
            config.idField: recordKey,
            config.pointsField: encodedPoints,
        ])
        Self.log.notice("uploaded \(points.count, privacy: .public) trail point(s) to Firestore \(config.parentCollection, privacy: .public)/\(config.collection, privacy: .public)")
    }

    public func fetch(recordKey: String, account: String,
                      config: CmsLocationTrailUploadConfig, serviceSettings: [String: String]) async throws -> [CmsLocationTrailPoint] {
        guard !account.isEmpty, !recordKey.isEmpty else { return [] }
        guard RipulFirebaseBootstrap.ensureConfigured(serviceSettings) else { return [] }

        if config.auth == "anonymous", Auth.auth().currentUser == nil {
            _ = try await Auth.auth().signInAnonymously()
        }

        let db = Firestore.firestore()
        let snapshot = try await db.collection(config.parentCollection)
            .document(account)
            .collection(config.collection)
            .document(recordKey)
            .getDocument()
        guard let rawPoints = snapshot.data()?[config.pointsField] as? [[String: Any]], !rawPoints.isEmpty else {
            return []
        }

        let parsed: [CmsLocationTrailPoint] = rawPoints.compactMap { entry in
            guard let lat = Self.number(entry["lat"]), let lng = Self.number(entry["lng"]),
                  lat.isFinite, lng.isFinite else { return nil }
            let ts = Self.number(entry["timestamp"]) ?? 0
            let acc = Self.number(entry["accuracy"]) ?? 0
            let inferred = (entry["inferred"] as? Bool) ?? false
            return CmsLocationTrailPoint(
                lat: lat,
                lng: lng,
                timestamp: Date(timeIntervalSince1970: ts),
                accuracy: acc,
                inferred: inferred
            )
        }
        return parsed.sorted { $0.timestamp < $1.timestamp }
    }

    private static func number(_ raw: Any?) -> Double? {
        if let d = raw as? Double { return d }
        if let i = raw as? Int { return Double(i) }
        if let n = raw as? NSNumber { return n.doubleValue }
        if let s = raw as? String { return Double(s.trimmingCharacters(in: .whitespaces)) }
        return nil
    }
}
#endif
