# NickBaughanApps

This package provides UI elements and generic model helpers to use across apps.

## Installation and requirements

Add `https://github.com/Belacqua2000/NickBaughanApps` as a Swift package in
Xcode, add the `NickBaughanApps` library to your target, and import
`NickBaughanApps` in your Swift files. The package manifest requires Swift tools
6.0 and declares minimum deployments of iOS 16, macOS 13, watchOS 9, tvOS 16,
and visionOS 1. Individual APIs can require newer OS versions; for example,
`Store` and the iCloud sync views require iOS 17, macOS 14, watchOS 10, or tvOS 17.

## What's New

Create a `VersionManager` with your released versions and provide it to
`WhatsNewView` through the environment:

```swift
import SwiftUI
import NickBaughanApps

let versionManager = VersionManager {
    Version(majorNumber: 1, minorNumber: 0, thirdNumber: 0) {
        NewFeature(localizedTitle: "New feature", iconName: "star")
    }
}

// Inside a SwiftUI view:
WhatsNewView(appName: "My App")
    .environment(\.versionManager, versionManager)
```

The view shows unseen versions, or all versions in descending order when none
are unseen. It renders no content without a manager. After the user has seen the
updates, call `versionManager.setCurrentVersionAsLastSaved()`. Despite its name,
this saves the highest supplied version, not necessarily the app's bundle
version, so avoid including unreleased future versions in the manager.

`NewFeature` generates a UUID by default. Keep each feature or its ID stable
across view updates; pass the same `id:` when recreating the same feature.

## Review requests

Create a `RatingsModel` on the main actor at app launch; its initializer records
the first launch when needed. Intervals are in seconds:

```swift
let ratings = RatingsModel(
    minimumSignificantActionCount: 5,
    minimumTimeSinceFirstLaunch: 30 * 24 * 60 * 60,
    minimumTimeBetweenRequests: 90 * 24 * 60 * 60
)

ratings.appendSignificantActionCount()
if ratings.shouldPresentReview() {
    // Request a review using the appropriate StoreKit API for your app.
    ratings.reviewDidPresent()
}
```

Call `reviewDidPresent()` immediately after making the request. The model tracks
eligibility, but does not request the review itself; the system decides whether
to show a prompt. The action count is cumulative and is not reset by a request.

## Persistent values

`Store` saves a `Codable` and `Sendable` value as JSON in `UserDefaults` and
provides a default when no value is stored or decoding fails:

```swift
@Store(key: "savedNames") var savedNames: [String] = []
```

Pass a `store:` argument to use a different `UserDefaults` instance. Encoding
failures leave the previously stored value unchanged.

## iCloud sync status

The sync views observe events from `NSPersistentCloudKitContainer`; they do not
configure the container or enable iCloud themselves. Provide the shared model in
the view environment, ideally before sync events occur:

```swift
SyncStatusView()
    .environment(iCloudSyncModel.shared)

SyncDetailsView()
    .environment(iCloudSyncModel.shared)
```

## Localization

The package includes an English string catalog with British English and Italian
translations. Package-owned text is looked up in the package resource bundle.
Translations supplied by an app belong in the app's catalog; package-owned
translations belong in this package's catalog.

For content displayed by the package, use the localizable initializers to retain
the caller's bundle and resolve text in the view's locale:

```swift
NewFeature(
    localizedTitle: "New feature",
    localizedDescription: "A description of the feature.",
    iconName: "star"
)

OpenSourceFramework(
    title: "Framework name",
    localizedDescription: "A description of the framework.",
    url: frameworkURL,
    license: .mit
)

InformationView(iconName: "star", localizedTitle: "Favourites")
AboutView(localizedAppTitle: "My App", appIcon: "AppIcon")
WhatsNewView(localizedAppName: "My App")
```

The original `String` and `AttributedString` initializers remain available for
already-localized or dynamic content. Their values, `Labelable` titles, and custom
`CloseButton` titles are displayed as supplied rather than looked up as
localization keys. Without a custom title, `CloseButton` uses a system close-role
button on OS version 26 and later.
`NewFeature.title`, `NewFeature.description`,
and `OpenSourceFramework.description` expose values resolved when the model is
created; the package views use the original resources when available.

New translations should be reviewed by a fluent speaker, and consuming apps
should check their localized UI, including right-to-left layouts and longer text.
