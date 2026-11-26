# Using DefaultsValue

Handle a single defaults value without a property wrapper.

## Overview

Sometimes a property wrapper is not what you need: you want to keep a value in a local constant, pass it to a function, or read it once. ``DefaultsValue`` is a small `@MainActor` adaptor for that.

```swift
let volume = DefaultsValue(key: "Volume", initialValue: 0.5)

volume.value          // 0.5, or whatever is stored for "Volume"
volume.value = 0.8    // Written to UserDefaults
```

`value` has a `nonmutating` setter, so a `let` constant is enough.

## Being notified of changes

Pass a closure as `onChange` and ``DefaultsValue`` observes the key:

```swift
let theme = DefaultsValue(key: "Theme", initialValue: Theme.system) { newTheme in
    print("Theme is now \(newTheme)")
}
```

The closure runs on the main actor and is called after every change, whether it comes from `value` or from `UserDefaults` itself.

## Comparing values

When `Element` is `Equatable` or `Comparable`, so is ``DefaultsValue``. It compares the values currently stored, either with another ``DefaultsValue`` or directly with an `Element`:

```swift
let volume = DefaultsValue(key: "Volume", initialValue: 0.5)
let maxVolume = DefaultsValue(key: "MaxVolume", initialValue: 1.0)

volume == 0.5          // true until someone changes it
volume < maxVolume     // Compares the stored values
```

These conformances are isolated to the main actor, like ``DefaultsValue`` itself, including when used through generic code such as `sorted()`. The result reflects the stored values at the time of the comparison. ``DefaultsValue`` is not `Hashable`.
