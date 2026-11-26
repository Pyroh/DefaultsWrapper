# Using your own types

Store something that isn't supported *out-of-the-box*.

## Overview

``UserDefaultsCodable`` covers most cases. For the rest, how you add support depends on what the type is.

## The type is Codable, or can easily be

Conform it to ``UserDefaultsCodable`` instead of `Codable`. It is then stored as JSON data.

```swift
struct Player: UserDefaultsCodable {
    var name: String
    var score: Int
}
```

Why not plain `Codable`? Most ``PropertyListSerializable`` types are also `Codable`. With `Double`, for instance, the compiler couldn't tell which one to pick and would complain. ``UserDefaultsCodable`` is `Codable` without being `Codable`.

It also works for a `Codable` type you don't own: extend it and declare the conformance.

## The type is NSString, NSNumber, NSArray or NSDictionary

Declare ``PropertyListSerializable`` conformance:

```swift
extension NSNumber: PropertyListSerializable { }
```

``PropertyListSerializable`` requires `Sendable`: if the type isn't, you'll need an `@unchecked Sendable` conformance too.

> Warning: This is strongly discouraged. Use it at your own risk.

## Any other type

Conform it to ``UserDefaultsConvertible``:

```swift
associatedtype PropertyListSerializableType: PropertyListSerializable

/// Converts `self` to a serializable type.
func convertedObject() -> PropertyListSerializableType

/// Converts the serialized object back.
/// - Parameter object: The serialized object.
static func instantiate(from object: PropertyListSerializableType) -> Self?
```

1. Implement ``UserDefaultsConvertible/convertedObject()`` to turn an instance into something ``PropertyListSerializable``.
1. Implement ``UserDefaultsConvertible/instantiate(from:)`` to turn it back into an instance, if possible.

For example, `SIMD2`:

```swift
extension SIMD2: UserDefaultsConvertible where Scalar: PropertyListSerializable {
    public func convertedObject() -> [String: Scalar] {
        ["x": self.x, "y": self.y]
    }

    public static func instantiate(from object: [String: Scalar]) -> Self? {
        guard let x = object["x"], let y = object["y"] else { return nil }
        return .init(x: x, y: y)
    }
}
```

## A common type that deserves out-of-the-box support

1. Fork **DefaultsWrapper**
1. Implement support for the type
1. Open a pull request

Or just open an issue 😉

> Note: Opening an issue or a pull request doesn't necessarily mean support will be implemented or the PR accepted.
