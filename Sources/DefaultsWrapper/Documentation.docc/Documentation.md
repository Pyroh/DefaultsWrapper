# ``DefaultsWrapper``

Type-safe property wrappers and helpers for `UserDefaults`, from plain structs to SwiftUI views and `@Observable` models.

## Overview

DefaultsWrapper reads and writes values in `UserDefaults` for you. It supports every type `UserDefaults` supports, `RawRepresentable` enums, `Codable` types, the common Core Graphics value types and optionals. Default values are registered automatically.

```swift
import DefaultsWrapper

struct Game {
    @Defaults("NumberOfPlayers") var playerCount: Int = 3
}

struct SettingsView: View {
    @Preference("PlayerName") var playerName: String = "Red"
    ...
}
```

DefaultsWrapper 3.0 requires Swift 6.2, macOS 15, iOS 18, tvOS 18 or watchOS 10. Everything that touches SwiftUI or Observation is `@MainActor` and `Sendable`.

## Topics

### Essentials

- <doc:Getting-started>
- ``UserDefaultsKeyName``
- <doc:Default-value-registration>
- <doc:Dealing-with-optionals>

### Plain Swift

- ``Defaults``
- ``DefaultsValue``
- <doc:Using-DefaultsValue>

### SwiftUI

- ``Preference``
- ``SavedState``
- ``LoadedState``

### Observation and Combine

- ``DefaultObservable``
- <doc:Binding-Observable-models>
- ``PublishedPreference``

### Supported types

- <doc:Supported-types>
- <doc:Using-your-own-types>
- ``PropertyListSerializable``
- ``UserDefaultsConvertible``
- ``UserDefaultsCodable``

### Migration

- <doc:Migrating-to-3>
