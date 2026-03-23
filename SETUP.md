# Block App — Xcode Setup Guide

## 1. Create the Xcode project

1. Open Xcode → **File > New > Project**
2. Choose **iOS > App**
3. Name: `BlockApp`, Bundle ID: `com.yourteam.blockapp`
4. Language: **Swift**, Interface: **SwiftUI**

## 2. Add the three extensions

For each extension below, go to **File > New > Target** and choose the listed template:

| Target Name                        | Template                              |
|------------------------------------|---------------------------------------|
| `DeviceActivityMonitorExtension`   | **Device Activity Monitor Extension** |
| `ShieldConfigurationExtension`     | **Shield Configuration Extension**    |
| `ShieldActionExtension`            | **Shield Action Extension**           |

When Xcode asks to activate the scheme, click **Activate**.

## 3. Copy the source files

Copy the Swift files from this repo into the matching Xcode targets:

- `BlockApp/**` → main app target
- `DeviceActivityMonitorExtension/DeviceActivityMonitorExtension.swift` → that target
- `ShieldConfigurationExtension/ShieldConfigurationExtension.swift` → that target
- `ShieldActionExtension/ShieldActionExtension.swift` → that target

**Delete** the stub files Xcode generated (they have the same names).

## 4. Configure App Groups

1. Select the **BlockApp** project in the navigator
2. For **each target** (main app + all 3 extensions):
   - Go to **Signing & Capabilities**
   - Click **+ Capability** → **App Groups**
   - Add: `group.com.yourteam.blockapp`

## 5. Enable Family Controls (main app target only)

1. Select the **BlockApp** target → **Signing & Capabilities**
2. Click **+ Capability** → **Family Controls**

This adds `com.apple.developer.family-controls` to your entitlements.
> Note: For App Store distribution you must request the Family Controls entitlement from Apple at
> https://developer.apple.com/contact/request/family-controls-distribution

## 6. Add the SharedDefaults file to all targets

`SharedDefaults.swift` must be compiled into every target (main app **and** the DeviceActivityMonitor extension) because the extension uses it to read the saved app selection.

In Xcode, select `SharedDefaults.swift` → **File Inspector** (right panel) → **Target Membership** → tick:
- `BlockApp`
- `DeviceActivityMonitorExtension`

Do the same for `BlockSession.swift`, `BlockSchedule.swift`.

## 7. Framework linking

Each target needs its framework:

| Target                             | Frameworks                                    |
|------------------------------------|-----------------------------------------------|
| `BlockApp`                         | FamilyControls, ManagedSettings, DeviceActivity |
| `DeviceActivityMonitorExtension`   | DeviceActivity, ManagedSettings, FamilyControls |
| `ShieldConfigurationExtension`     | ManagedSettingsUI, ManagedSettings             |
| `ShieldActionExtension`            | ManagedSettings                               |

Xcode usually adds these automatically when you pick the extension template.
If not: target → **General** → **Frameworks, Libraries** → **+**

## 8. Bundle ID convention

Apple requires extension bundle IDs to be prefixed with the main app's bundle ID:

| Target                           | Bundle ID                                               |
|----------------------------------|---------------------------------------------------------|
| Main App                         | `com.yourteam.blockapp`                                 |
| DeviceActivityMonitorExtension   | `com.yourteam.blockapp.DeviceActivityMonitorExtension`  |
| ShieldConfigurationExtension     | `com.yourteam.blockapp.ShieldConfigurationExtension`    |
| ShieldActionExtension            | `com.yourteam.blockapp.ShieldActionExtension`           |

## 9. PIN storage (production hardening)

The current code uses a hardcoded PIN (`"1234"`) in `HomeView.swift`.
Before shipping, replace this with Keychain storage:

```swift
// Write
let query: [CFString: Any] = [
    kSecClass: kSecClassGenericPassword,
    kSecAttrAccount: "blockapp-pin",
    kSecValueData: pin.data(using: .utf8)!
]
SecItemAdd(query as CFDictionary, nil)

// Read
var result: AnyObject?
SecItemCopyMatching([kSecClass: kSecClassGenericPassword, kSecAttrAccount: "blockapp-pin",
                     kSecReturnData: true] as CFDictionary, &result)
let pin = String(data: result as! Data, encoding: .utf8)
```

## 10. Run on a real device

Screen Time APIs **do not work in the simulator**. You must run on a physical iPhone.
