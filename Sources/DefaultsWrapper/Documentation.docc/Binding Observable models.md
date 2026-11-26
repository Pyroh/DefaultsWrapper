# Binding Observable models

Keep a property of an `@Observable` class in sync with `UserDefaults`.

## Overview

Property wrappers don't play well with the `@Observable` macro. ``DefaultObservable`` takes another route: it **binds** an existing property to a `UserDefaults` key through a key path.

```swift
import Observation
import DefaultsWrapper

@MainActor @Observable
final class Settings {
    var volume: Double = 0.5

    @ObservationIgnored private var volumeBinding: DefaultObservable<Settings, Double>?

    init() {
        volumeBinding = DefaultObservable(self, keyPath: \.volume, key: "Volume")
    }
}
```

## How the binding works

- **On creation**, the property's current value becomes the default value. If `UserDefaults` already holds a value for the key, it is written to the property. Nothing is written to `UserDefaults` at that point, the default value is only registered (unless `registerValue` is `false`).
- **Property to `UserDefaults`**: every change to the property is written to `UserDefaults`.
- **`UserDefaults` to property**: every change made to the key outside of the binding (another part of your app, another process, the `defaults` tool) is written back to the property. Pass `observeDefaults: false` to disable it.

Changes are propagated asynchronously on the main actor.

## Lifetime

``DefaultObservable`` holds the object weakly. The binding stays active as long as you keep the ``DefaultObservable`` around, or until you call ``DefaultObservable/cancel()``. Cancelling leaves both the property and `UserDefaults` untouched.

It is `Hashable` and conforms to Combine's `Cancellable`.
