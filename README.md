# RipulFirebase

Firebase Cloud Messaging for an iPhone app built on [Ripul's SDK](https://github.com/ripulio/ripul-ios-sdk), for a site whose own server sends its notifications through Firebase. An app whose server sends to Apple directly doesn't need it.

```swift
.package(url: "https://github.com/ripulio/ripul-ios-firebase", from: "0.1.0")
```

```swift
import RipulAgent
import RipulFirebase

@main struct LibraryApp: App {
    @UIApplicationDelegateAdaptor(Phone.self) private var phone
    init() { CmsNotifications.start(through: [RipulFirebase()]) }
    …
}
final class Phone: NSObject, UIApplicationDelegate {
    func application(_: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken token: Data) { CmsNotifications.token(token) }
}
```

## What the app needs

- **Push Notifications** in Signing & Capabilities (`aps-environment`).
- **`FirebaseAppDelegateProxyEnabled` = `NO`** in its Info.plist. Otherwise Firebase puts itself between iOS and the app, and hears of every notification before the app does.
- **In Firebase's console**, an Apple app with its bundle id, and Apple's sending key (APNs) uploaded for that app, or nothing arrives.
- **No `GoogleService-Info.plist`.** What Firebase knows the app by is in the site's settings.

## What the site says

`portalConfig.notifications.service`, with one line for each build of the app. Another build, or another Firebase project, is one more line there and no new app. None of the values is a secret.

```json
"notifications": {
  "register": { "run": "save_phone", "inputs": { "address": "{token}" } },
  "service": {
    "kind": "firebase",
    "apps": [
      { "bundle": "com.example.library", "appId": "1:123456789012:ios:0a1b2c", "senderId": "123456789012", "projectId": "library-1", "webKey": "AIza…" }
    ]
  }
}
```

| Here | In `GoogleService-Info.plist` |
|---|---|
| `bundle` | `BUNDLE_ID` |
| `appId` | `GOOGLE_APP_ID` |
| `senderId` | `GCM_SENDER_ID` |
| `projectId` | `PROJECT_ID` |
| `webKey` | `API_KEY` |

`register` names the site's own action that tells its server where the phone is. `{token}` is Firebase's token for it. It runs once for each person who signs in, and again when Firebase changes the token.

## Good to know

- **An app that already has Firebase** and has started it keeps its own set-up. Only the token is asked of it.
- **Settings that can't be right are left out**, and the log says which (subsystem `io.ripul.firebase`). Firebase itself would end the app.
- Only messaging is linked. Analytics isn't.

Requires iOS 17 and Ripul's SDK 0.10.1.
