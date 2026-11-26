# Getting started

Pick the right tool for the job.

## Overview

DefaultsWrapper offers several ways to work with the same `UserDefaults` value. They all support the same types (see <doc:Supported-types>) and the same keys.

| You are writing... | Use |
|---|---|
| A plain Swift type | ``Defaults`` |
| A one-off value you pass around | ``DefaultsValue`` |
| A SwiftUI view that must refresh when the value changes | ``Preference`` |
| A SwiftUI view that owns the value, like `@State` | ``SavedState`` |
| An `@Observable` model | ``DefaultObservable`` |
| An `ObservableObject` | ``PublishedPreference`` |

## Declaring keys

String literals work everywhere a key is expected, but typos happen. Declare your keys once in a ``UserDefaultsKeyName`` extension:

```swift
extension UserDefaultsKeyName {
    static var numberOfPlayers: UserDefaultsKeyName { "NumberOfPlayers" }
    static var playerName: UserDefaultsKeyName { "PlayerName" }
}

struct Game {
    @Defaults(.numberOfPlayers) var playerCount: Int = 3
}
```

## Using another defaults database

Every wrapper takes a `defaults` parameter, `UserDefaults.standard` being the default:

```swift
@Defaults("Theme", defaults: UserDefaults(suiteName: "group.com.example")!)
var theme: Theme = .system
```
