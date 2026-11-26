//
//  DefaultsValue.swift
//
//  DefaultsWrapper
//
//  MIT License
//
//  Copyright (c) 2020-2022 Pierre Tacchi
//
//  Permission is hereby granted, free of charge, to any person obtaining a copy
//  of this software and associated documentation files (the "Software"), to deal
//  in the Software without restriction, including without limitation the rights
//  to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
//  copies of the Software, and to permit persons to whom the Software is
//  furnished to do so, subject to the following conditions:
//
//  The above copyright notice and this permission notice shall be included in all
//  copies or substantial portions of the Software.
//
//  THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
//  IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
//  FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
//  AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
//  LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
//  OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
//  SOFTWARE.
//

#if !os(Linux)
import Foundation
import OptionalType

/// An adaptor to manipulate a specific value linked to a given key from `UserDefaults`.

@MainActor
public struct DefaultsValue<Element: Sendable>: Sendable {
    public typealias ChangeCallback = @MainActor (Element) -> Void
    typealias Adapter = UserDefaultsValueAdapter<Element>
    
    private let adapter: Adapter
    
    /// The underlying value.
    public var value: Element {
        get { adapter.value }
        nonmutating set { adapter.setValue(newValue) }
    }
    
    private init(adapter: Adapter, callback: ChangeCallback?) {
        self.adapter = adapter
        adapter.didChange = callback
    }
}

/// Two values are equal when the values currently stored for their keys are equal.
///
/// The conformance is isolated to the main actor, like ``DefaultsValue`` itself: it can only be used
/// on the main actor, including through generic code such as `Array.contains(_:)`.
/// The result reflects the stored values at the time of the comparison and can change as `UserDefaults` changes.
extension DefaultsValue: @MainActor Equatable where Element: Equatable {
    /// Returns a Boolean value indicating whether the values stored for both keys are equal.
    public static func ==(lhs: Self, rhs: Self) -> Bool {
        lhs.value == rhs.value
    }
    
    /// Returns a Boolean value indicating whether the stored value equals the given value.
    public static func ==(lhs: Self, rhs: Element) -> Bool {
        return lhs.value == rhs
    }
    
    /// Returns a Boolean value indicating whether the given value equals the stored value.
    public static func ==(lhs: Element, rhs: Self) -> Bool {
        return lhs == rhs.value
    }
}

/// Values are ordered by the values currently stored for their keys.
///
/// The conformance is isolated to the main actor, like ``DefaultsValue`` itself: it can only be used
/// on the main actor, including through generic code such as `Array.sorted()`.
extension DefaultsValue: @MainActor Comparable where Element: Comparable {
    /// Returns a Boolean value indicating whether the value stored for `lhs` is less than the value stored for `rhs`.
    public static func <(lhs: Self, rhs: Self) -> Bool {
        return lhs.value < rhs.value
    }
    
    /// Returns a Boolean value indicating whether the stored value is less than the given value.
    public static func <(lhs: Self, rhs: Element) -> Bool {
        return lhs.value < rhs
    }
    
    /// Returns a Boolean value indicating whether the given value is less than the stored value.
    public static func <(lhs: Element, rhs: Self) -> Bool {
        return lhs < rhs.value
    }
}

public extension DefaultsValue where Element: PropertyListSerializable {
    
    /// Creates an adaptor to a `UserDefaults` value conforming to `PropertyListSerializable` linked to the given key.
    /// - Parameters:
    ///   - key: The key with which to associate the value.
    ///   - initialValue: The default value.
    ///   - defaults: The `UserDefaults` instance where to do it.
    ///   - registerValue: A boolean value that indicates if the default value should be added to de registration domain.
    ///   - callback: A callback called everytime the value changes.
    init(key: UserDefaultsKeyName,
         initialValue: Element,
         defaults: UserDefaults = .standard,
         registerValue: Bool = true,
         onChange callback: ChangeCallback? = nil) {
        let adapter = UserDefaultsValueAdapter(key: key.rawValue, defaultValue: { initialValue }, defaults: defaults, register: registerValue, observeChanges: !callback.isNil)
        self.init(adapter: adapter, callback: callback)
    }
}

public extension DefaultsValue where Element: RawRepresentable, Element.RawValue: PropertyListSerializable {
    
    /// Creates an adaptor to a `UserDefaults` value conforming to `RawRepresentable` and its corresponding `RawValue` conforms to `PropertyListSerializable` linked to the given key.
    /// - Parameters:
    ///   - key: The key with which to associate the value.
    ///   - initialValue: The default value.
    ///   - defaults: The `UserDefaults` instance where to do it.
    ///   - registerValue: A boolean value that indicates if the default value should be added to de registration domain.
    ///   - callback: A callback called everytime the value changes.
    init(key: UserDefaultsKeyName,
         initialValue: Element,
         defaults: UserDefaults = .standard,
         registerValue: Bool = true,
         onChange callback: ChangeCallback? = nil) {
        let adapter = UserDefaultsRawRepresentableValueAdapter(key: key.rawValue, defaultValue: { initialValue }, defaults: defaults, register: registerValue, observeChanges: !callback.isNil)
        self.init(adapter: adapter, callback: callback)
    }
}

public extension DefaultsValue where Element: UserDefaultsConvertible {
    
    /// Creates an adaptor to a `UserDefaults` value conforming to `UserDefaulsConvertible` linked to the given key.
    /// - Parameters:
    ///   - key: The key with which to associate the value.
    ///   - initialValue: The default value.
    ///   - defaults: The `UserDefaults` instance where to do it.
    ///   - registerValue: A boolean value that indicates if the default value should be added to de registration domain.
    ///   - callback: A callback called everytime the value changes.
    init(key: UserDefaultsKeyName,
         initialValue: Element,
         defaults: UserDefaults = .standard,
         registerValue: Bool = true,
         onChange callback: ChangeCallback? = nil) {
        let adapter = UserDefaultsUserDefaultsConvertibleValueAdapter(key: key.rawValue, defaultValue: { initialValue }, defaults: defaults, register: registerValue, observeChanges: !callback.isNil)
        self.init(adapter: adapter, callback: callback)
    }
}

public extension DefaultsValue where Element: UserDefaultsCodable {
    
    /// Creates an adaptor to a `UserDefaults` value conforming to `UserDefaultsCodable` linked to the given key.
    /// - Parameters:
    ///   - key: The key with which to associate the value.
    ///   - initialValue: The default value.
    ///   - defaults: The `UserDefaults` instance where to do it.
    ///   - registerValue: A boolean value that indicates if the default value should be added to de registration domain.
    ///   - callback: A callback called everytime the value changes.
    init(key: UserDefaultsKeyName,
         initialValue: Element,
         defaults: UserDefaults = .standard,
         registerValue: Bool = true,
         onChange callback: ChangeCallback? = nil) {
        let adapter = UserDefaultsUserDefaultsCodableValueAdapter(key: key.rawValue, defaultValue: { initialValue }, defaults: defaults, register: registerValue, observeChanges: !callback.isNil)
        self.init(adapter: adapter, callback: callback)
    }
}

public extension DefaultsValue where Element: OptionalType, Element.Wrapped: PropertyListSerializable {
    
    /// Creates an adaptor to a `UserDefaults` optional value conforming to `PropertyListSerializable` linked to the given key.
    /// - Parameters:
    ///   - key: The key with which to associate the value.
    ///   - initialValue: The default value.
    ///   - defaults: The `UserDefaults` instance where to do it.
    ///   - registerValue: A boolean value that indicates if the default value should be added to de registration domain.
    ///   - callback: A callback called everytime the value changes.
    init(key: UserDefaultsKeyName,
         initialValue: Element,
         defaults: UserDefaults = .standard,
         registerValue: Bool = true,
         onChange callback: ChangeCallback? = nil) {
        let adapter = UserDefaultsOptionalValueAdapter(key: key.rawValue, defaultValue: { initialValue }, defaults: defaults, register: registerValue, observeChanges: !callback.isNil)
        self.init(adapter: adapter, callback: callback)
    }
}

public extension DefaultsValue where Element: OptionalType, Element.Wrapped: RawRepresentable, Element.Wrapped.RawValue: PropertyListSerializable {
    
    /// Creates an adaptor to a `UserDefaults` optional value conforming to `RawRepresentable` and its corresponding `RawValue` conforms to `PropertyListSerializable` linked to the given key.
    /// - Parameters:
    ///   - key: The key with which to associate the value.
    ///   - initialValue: The default value.
    ///   - defaults: The `UserDefaults` instance where to do it.
    ///   - registerValue: A boolean value that indicates if the default value should be added to de registration domain.
    ///   - callback: A callback called everytime the value changes.
    init(key: UserDefaultsKeyName,
         initialValue: Element,
         defaults: UserDefaults = .standard,
         registerValue: Bool = true,
         onChange callback: ChangeCallback? = nil) {
        let adapter = UserDefaultsOptionalRawRepresentableValueAdapter(key: key.rawValue, defaultValue: { initialValue }, defaults: defaults, register: registerValue, observeChanges: !callback.isNil)
        self.init(adapter: adapter, callback: callback)
    }
}

public extension DefaultsValue where Element: OptionalType, Element.Wrapped: UserDefaultsConvertible {
    
    /// Creates an adaptor to a `UserDefaults` optional value conforming to `UserDefaulsConvertible` linked to the given key.
    /// - Parameters:
    ///   - key: The key with which to associate the value.
    ///   - initialValue: The default value.
    ///   - defaults: The `UserDefaults` instance where to do it.
    ///   - registerValue: A boolean value that indicates if the default value should be added to de registration domain.
    ///   - callback: A callback called everytime the value changes.
    init(key: UserDefaultsKeyName,
         initialValue: Element,
         defaults: UserDefaults = .standard,
         registerValue: Bool = true,
         onChange callback: ChangeCallback? = nil) {
        let adapter = UserDefaultsOptionalUserDefaultsConvertibleValueAdapter(key: key.rawValue, defaultValue: { initialValue }, defaults: defaults, register: registerValue, observeChanges: !callback.isNil)
        self.init(adapter: adapter, callback: callback)
    }
}

public extension DefaultsValue where Element: OptionalType, Element.Wrapped: UserDefaultsCodable {
    
    /// Creates an adaptor to a `UserDefaults` optional value conforming to `UserDefaulsCodable` linked to the given key.
    /// - Parameters:
    ///   - key: The key with which to associate the value.
    ///   - initialValue: The default value.
    ///   - defaults: The `UserDefaults` instance where to do it.
    ///   - registerValue: A boolean value that indicates if the default value should be added to de registration domain.
    ///   - callback: A callback called everytime the value changes.
    init(key: UserDefaultsKeyName,
         initialValue: Element,
         defaults: UserDefaults = .standard,
         registerValue: Bool = true,
         onChange callback: ChangeCallback? = nil) {
        let adapter = UserDefaultsOptionalUserDefaultsCodableValueAdapter(key: key.rawValue, defaultValue: { initialValue }, defaults: defaults, register: registerValue, observeChanges: !callback.isNil)
        self.init(adapter: adapter, callback: callback)
    }
}
#endif
