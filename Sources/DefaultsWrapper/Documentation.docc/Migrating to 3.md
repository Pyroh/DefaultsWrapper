# Migrating to 3.0

What changed since DefaultsWrapper 2.

## Overview

DefaultsWrapper 3.0 is a modernization release and a breaking one. If you need to support older OS versions, stay on 2.x.

## Requirements

- Swift 6.2, built with strict concurrency checking.
- macOS 15, iOS 18, tvOS 18 or watchOS 10.

## Concurrency

``Preference``, ``SavedState``, ``LoadedState``, ``DefaultsValue`` and ``DefaultObservable`` are `@MainActor` and `Sendable`. So is ``UserDefaultsKeyName``.

``PropertyListSerializable`` now requires `Sendable`. If you conformed an Objective-C type to it, you may need `@unchecked Sendable`.

## New

- ``DefaultObservable``, see <doc:Binding-Observable-models>.
- ``DefaultsValue`` reworked for Swift 6, see <doc:Using-DefaultsValue>.
- New supported types: fixed-width integers, `ColorScheme` and, on macOS, `NSColorSpace`. See <doc:Supported-types>.
