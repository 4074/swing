# 诗芸 (swing)

iOS client for **诗芸 (Poetryun)** — a Chinese classical poetry reading, community, and discovery app written in Swift and UIKit.

## Features

- **今日 (Home)**: Daily curated poetry cards, trending community posts, and reading leaderboards.
- **发现 (Discover)**: Community feed with posting, liking, commenting, and sharing, plus interactive poetry mini-apps:
  - **藏头诗** (Acrostic poem generator)
  - **诗词消消看** (Poetry matching game)
- **文库 (Wiki)**: Browse poems by collections, categories, and authors; full-text search with local search history; poem detail view with translations, annotations, appreciation, background notes, likes, comments, and errata submissions.
- **我 (Mine)**: User authentication (email, mobile verification, social login, Sign in with Apple), favorites/collections, followers/following, reading history, direct messaging, real-time notifications via Socket.IO, feedback, and Light/Dark mode support.

## Requirements

- macOS with Xcode (verified with Xcode 26.5)
- iOS 13.0+ deployment target
- Swift 5
- [CocoaPods](https://cocoapods.org/) (`brew install cocoapods`)

## Getting Started

### 1. Clone the repository

```bash
git clone git@github.com:4074/yard-ios.git
cd yard-ios
```

### 2. Install CocoaPods dependencies

```bash
cd swing
pod install
```

> **Note:** `swing/Podfile` uses the Tsinghua TUNA CocoaPods specs mirror by default and configures:
> - A minimum `IPHONEOS_DEPLOYMENT_TARGET` of `13.0` across all pod targets.
> - `EXCLUDED_ARCHS[sdk=iphonesimulator*] = arm64` for legacy `Bugly.framework` simulator compatibility (physical device `arm64` builds are unaffected).

### 3. Open in Xcode

Always open the generated **workspace**, not the `.xcodeproj` file:

```bash
open swing/swing.xcworkspace
```

### 4. Build from the Command Line

```bash
xcodebuild \
  -workspace swing/swing.xcworkspace \
  -scheme swing \
  -configuration Debug \
  -sdk iphonesimulator \
  -destination "generic/platform=iOS Simulator" \
  build
```

## Configuration

- **API Environment**: Configured in `swing/swing/Config.swift` via `Config.env` (`0`: production, `1`: staging, `2`/`3`: local development).
- **App Info & Permissions**: Configured in `swing/swing/Info.plist` (bundle ID `name.4074.poetry`, custom fonts `fz_song_fan.ttf` / `fz_zzh_jian.ttf`, URL schemes for social sharing, and `UIDesignRequiresCompatibility = true` for classic UIKit chrome on iOS 26+).

## Project Structure

```text
yard-ios/
└── swing/
    ├── Podfile                 # CocoaPods dependencies & post_install config
    ├── Podfile.lock
    ├── swing.xcodeproj
    ├── swing.xcworkspace       # Open this in Xcode
    └── swing/
        ├── AppDelegate.swift   # App lifecycle & global setup
        ├── Config.swift        # Environment & API host configuration
        ├── Info.plist
        ├── Model.xcdatamodeld  # Core Data model (local search history store)
        ├── controllers/        # View controllers (home, discover, wiki, mine, chat, setting, public)
        ├── games/              # Poetry matching game (pickup)
        ├── models/             # Data models (App, Discover, Home, Mine, Notify, Setting, User, Wiki)
        ├── services/           # API & Socket.IO service layer
        ├── style/              # Theme colors/fonts and shared UI helpers (Shaper)
        ├── utils/              # Networking (Request), persistence (Store), sharing, constants, extensions
        ├── views/              # Custom reusable views, cells, and navigation bar
        └── widgets/            # Status/error views and photo browser overlays
```

## Key Dependencies

- **Networking & Realtime**: `Alamofire`, `PromiseKit`, `SwiftyJSON`, `Socket.IO-Client-Swift`, `ReachabilitySwift`
- **Layout & UI**: `SnapKit`, `IoniconsKit`, `SwiftIcons`, `VisualEffectView`, `ActiveLabel`, `KMPlaceholderTextView`, `TextFieldEffects`, `LCActionSheet`, `PullToRefresher`, `URefresher`, `UToast`, `ZLSwipeableViewSwift`
- **Media & Images**: `DKImagePickerController`, `ZLPhotoBrowser`, `JXPhotoBrowser`, `HanekeSwift`
- **Utilities & Crash Reporting**: `SwiftDate`, `DeviceKit`, `STRegex`, `ExtensionKit`, `OpenShare`, `Bugly`
