# Supported types

The types supported *out-of-the-box*.

## Overview

`UserDefaults` only accepts a handful of types, so DefaultsWrapper must never hand it anything else. Here is what you can use right away with every wrapper, ``DefaultsValue`` and ``DefaultObservable``, optionals included.

## Property list types

`UserDefaults` natively stores `NSData`, `NSString`, `NSNumber`, `NSDate`, `NSArray`, `NSDictionary` and `NSURL`. In Swift that means these types, which conform to ``PropertyListSerializable`` and are stored verbatim:

- `Int`, `Double`, `Float`, `Bool`
- `String`, `Data`, `Date`, `URL`
- `Array`, if its `Element` is itself ``PropertyListSerializable``
- `Dictionary`, if its `Key` is `String` and its `Value` is ``PropertyListSerializable`` (or `Any`)

## Enums

An `enum` works without any extra code if:
- it has a raw value
- its raw value conforms to ``PropertyListSerializable``

```swift
enum Direction: Int {
    case north = 0
    case west, south, east
}
```

> Important: Don't conform such an `enum` to ``UserDefaultsCodable``. Its raw value is already enough.

Enums without a raw value, or with associated values, need some work. See <doc:Using-your-own-types>.

## Codable types

Any type conforming to ``UserDefaultsCodable`` is stored as JSON data. See <doc:Using-your-own-types> for why it is not plain `Codable`.

## Fixed-width integers

- `Int8`, `Int16`, `Int32`, `Int64`
- `UInt`, `UInt8`, `UInt16`, `UInt32`, `UInt64`

They are stored as the raw bytes of their in-memory representation.

## Foundation

- `Decimal`
- `UUID`
- `Locale`

## Core Graphics

- `CGFloat`, stored as a `Double`
- `CGPoint`, `CGSize`, `CGRect`, `CGVector`, stored as dictionaries
- `CGAffineTransform`, stored as an array of `Double` in this order: `a`, `b`, `c`, `d`, `tx`, `ty`

Dictionaries use the property names as keys, so values stay readable and editable with the `defaults` command line tool. For instance you can change the `width` of the `size` of a `CGRect` by hand.

## SwiftUI

- `ColorScheme`, stored as a `Bool` (`true` for dark)

## AppKit

- `NSColorSpace`, macOS only

## Objective-C types

They are not supported *out-of-the-box*. See <doc:Using-your-own-types>.
