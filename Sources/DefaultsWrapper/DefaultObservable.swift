//
//  DefaultObservable.swift
//  DefaultsWrapper
//
//  Created by Pierre Tacchi on 01/10/2026.
//

#if !os(Linux)
import Combine
import Foundation
import Observation
import OptionalType

/// Binds a property of an `Observable` object to a value stored in `UserDefaults`.
///
/// On creation, the value stored in `UserDefaults` for the given key is written to the property; the property's current value is used as the default value. Each subsequent change made to the property is then written to `UserDefaults` and, unless `observeDefaults` is `false`, each change made directly or indirectly to `UserDefaults` is written back to the property.
///
/// Changes are propagated asynchronously on the main actor. The binding remains active as long as a copy of the instance is retained, or until ``cancel()`` is called.
@MainActor
public struct DefaultObservable<Root: AnyObject&Observable, Element: Sendable>: Sendable, Hashable, @MainActor Cancellable {
    /// The type of key path that identifies the bound property.
    public typealias KeyPath = ReferenceWritableKeyPath<Root, Element>
    typealias Adapter = UserDefaultsValueAdapter<Element>
    
    private let keyPath: KeyPath
    private let adapter: Adapter
    private let tracker: Tracker

    private init(object: Root, keyPath: KeyPath, adapter: Adapter) {
        self.keyPath = keyPath
        self.adapter = adapter
        self.tracker = .init()
        
        // Stored value wins at startup
        object[keyPath: keyPath] = adapter.value

        // Object -> UserDefaults
        tracker.observe({ [weak object] in object?[keyPath: keyPath] }) { newValue in
            if let newValue { adapter.setValue(newValue) }
        }

        // UserDefaults -> object, only for changes made by someone else to avoid echoes
        guard adapter.observesChanges else { return }
        adapter.didChangeExternally = { [weak object] newValue in
            object?[keyPath: keyPath] = newValue
        }
    }

    /// Stops the binding between the property and `UserDefaults`.
    ///
    /// The values currently held by the property and by `UserDefaults` are left untouched.
    public func cancel() {
        tracker.cancel()
        adapter.didChangeExternally = nil
    }

    public nonisolated static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.tracker === rhs.tracker
    }

    public nonisolated func hash(into hasher: inout Hasher) {
        hasher.combine(ObjectIdentifier(tracker))
    }
}

// MARK: - Initializers

public extension DefaultObservable where Element: PropertyListSerializable {
    
    /// Binds the property of an `Observable` object to the value associated with the given key which type conforms to `PropertyListSerializable`.
    ///
    /// - Parameters:
    ///   - object: The object owning the property.
    ///   - keyPath: The key path to the property. Its current value is used as the default value.
    ///   - key: The key with which to associate the property's value.
    ///   - defaults: The `UserDefaults` instance where to do it.
    ///   - registerValue: A boolean value that indicates if the default value should be added to de registration domain.
    ///   - observeDefaults: A boolean value that indicates if changes made to `UserDefaults` should be written back to the property.
    init(_ object: Root, keyPath: KeyPath,
         key: UserDefaultsKeyName,
         defaults: UserDefaults = .standard,
         registerValue: Bool = true,
         observeDefaults: Bool = true) {
        let initialValue = object[keyPath: keyPath]
        self.init(object: object, keyPath: keyPath, adapter: UserDefaultsValueAdapter(key: key.rawValue, defaultValue: { initialValue }, defaults: defaults, register: registerValue, observeChanges: observeDefaults))
    }
}

public extension DefaultObservable where Element: RawRepresentable, Element.RawValue: PropertyListSerializable {
    
    /// Binds the property of an `Observable` object to the value associated with the given key which type conforms to `RawRepresentable` and its corresponding `RawValue` conforms to `PropertyListSerializable`.
    ///
    /// - Parameters:
    ///   - object: The object owning the property.
    ///   - keyPath: The key path to the property. Its current value is used as the default value.
    ///   - key: The key with which to associate the property's value.
    ///   - defaults: The `UserDefaults` instance where to do it.
    ///   - registerValue: A boolean value that indicates if the default value should be added to de registration domain.
    ///   - observeDefaults: A boolean value that indicates if changes made to `UserDefaults` should be written back to the property.
    init(_ object: Root, keyPath: KeyPath,
         key: UserDefaultsKeyName,
         defaults: UserDefaults = .standard,
         registerValue: Bool = true,
         observeDefaults: Bool = true) {
        let initialValue = object[keyPath: keyPath]
        self.init(object: object, keyPath: keyPath, adapter: UserDefaultsRawRepresentableValueAdapter(key: key.rawValue, defaultValue: { initialValue }, defaults: defaults, register: registerValue, observeChanges: observeDefaults))
    }
}

public extension DefaultObservable where Element: UserDefaultsConvertible {
    
    /// Binds the property of an `Observable` object to the value associated with the given key which type conforms to `UserDefaultsConvertible`.
    ///
    /// - Parameters:
    ///   - object: The object owning the property.
    ///   - keyPath: The key path to the property. Its current value is used as the default value.
    ///   - key: The key with which to associate the property's value.
    ///   - defaults: The `UserDefaults` instance where to do it.
    ///   - registerValue: A boolean value that indicates if the default value should be added to de registration domain.
    ///   - observeDefaults: A boolean value that indicates if changes made to `UserDefaults` should be written back to the property.
    init(_ object: Root, keyPath: KeyPath,
         key: UserDefaultsKeyName,
         defaults: UserDefaults = .standard,
         registerValue: Bool = true,
         observeDefaults: Bool = true) {
        let initialValue = object[keyPath: keyPath]
        self.init(object: object, keyPath: keyPath, adapter: UserDefaultsUserDefaultsConvertibleValueAdapter(key: key.rawValue, defaultValue: { initialValue }, defaults: defaults, register: registerValue, observeChanges: observeDefaults))
    }
}

public extension DefaultObservable where Element: UserDefaultsCodable {
    
    /// Binds the property of an `Observable` object to the value associated with the given key which type conforms to `UserDefaultsCodable`.
    ///
    /// - Parameters:
    ///   - object: The object owning the property.
    ///   - keyPath: The key path to the property. Its current value is used as the default value.
    ///   - key: The key with which to associate the property's value.
    ///   - defaults: The `UserDefaults` instance where to do it.
    ///   - registerValue: A boolean value that indicates if the default value should be added to de registration domain.
    ///   - observeDefaults: A boolean value that indicates if changes made to `UserDefaults` should be written back to the property.
    init(_ object: Root, keyPath: KeyPath,
         key: UserDefaultsKeyName,
         defaults: UserDefaults = .standard,
         registerValue: Bool = true,
         observeDefaults: Bool = true) {
        let initialValue = object[keyPath: keyPath]
        self.init(object: object, keyPath: keyPath, adapter: UserDefaultsUserDefaultsCodableValueAdapter(key: key.rawValue, defaultValue: { initialValue }, defaults: defaults, register: registerValue, observeChanges: observeDefaults))
    }
}

public extension DefaultObservable where Element: OptionalType, Element.Wrapped: PropertyListSerializable {
    
    /// Binds the property of an `Observable` object to the value associated with the given key which type is an optional and conforms to `PropertyListSerializable`.
    ///
    /// - Note:
    ///     If the property's current value is `nil` setting it to `nil` at some point will remove the entry from the `UserDefaults` instance's registration domain.
    ///
    /// - Parameters:
    ///   - object: The object owning the property.
    ///   - keyPath: The key path to the property. Its current value is used as the default value.
    ///   - key: The key with which to associate the property's value.
    ///   - defaults: The `UserDefaults` instance where to do it.
    ///   - registerValue: A boolean value that indicates if the default value should be added to de registration domain. Ignored if the property's current value is `nil`.
    ///   - observeDefaults: A boolean value that indicates if changes made to `UserDefaults` should be written back to the property.
    init(_ object: Root, keyPath: KeyPath,
         key: UserDefaultsKeyName,
         defaults: UserDefaults = .standard,
         registerValue: Bool = true,
         observeDefaults: Bool = true) {
        let initialValue = object[keyPath: keyPath]
        self.init(object: object, keyPath: keyPath, adapter: UserDefaultsOptionalValueAdapter(key: key.rawValue, defaultValue: { initialValue }, defaults: defaults, register: registerValue, observeChanges: observeDefaults))
    }
}

public extension DefaultObservable where Element: OptionalType, Element.Wrapped: RawRepresentable, Element.Wrapped.RawValue: PropertyListSerializable {
    
    /// Binds the property of an `Observable` object to the value associated with the given key which type is an optional and conforms to `RawRepresentable` and its corresponding `RawValue` conforms to `PropertyListSerializable`.
    ///
    /// - Note:
    ///     If the property's current value is `nil` setting it to `nil` at some point will remove the entry from the `UserDefaults` instance's registration domain.
    ///
    /// - Parameters:
    ///   - object: The object owning the property.
    ///   - keyPath: The key path to the property. Its current value is used as the default value.
    ///   - key: The key with which to associate the property's value.
    ///   - defaults: The `UserDefaults` instance where to do it.
    ///   - registerValue: A boolean value that indicates if the default value should be added to de registration domain. Ignored if the property's current value is `nil`.
    ///   - observeDefaults: A boolean value that indicates if changes made to `UserDefaults` should be written back to the property.
    init(_ object: Root, keyPath: KeyPath,
         key: UserDefaultsKeyName,
         defaults: UserDefaults = .standard,
         registerValue: Bool = true,
         observeDefaults: Bool = true) {
        let initialValue = object[keyPath: keyPath]
        self.init(object: object, keyPath: keyPath, adapter: UserDefaultsOptionalRawRepresentableValueAdapter(key: key.rawValue, defaultValue: { initialValue }, defaults: defaults, register: registerValue, observeChanges: observeDefaults))
    }
}

public extension DefaultObservable where Element: OptionalType, Element.Wrapped: UserDefaultsConvertible {
    
    /// Binds the property of an `Observable` object to the value associated with the given key which type is an optional and conforms to `UserDefaultsConvertible`.
    ///
    /// - Note:
    ///     If the property's current value is `nil` setting it to `nil` at some point will remove the entry from the `UserDefaults` instance's registration domain.
    ///
    /// - Parameters:
    ///   - object: The object owning the property.
    ///   - keyPath: The key path to the property. Its current value is used as the default value.
    ///   - key: The key with which to associate the property's value.
    ///   - defaults: The `UserDefaults` instance where to do it.
    ///   - registerValue: A boolean value that indicates if the default value should be added to de registration domain. Ignored if the property's current value is `nil`.
    ///   - observeDefaults: A boolean value that indicates if changes made to `UserDefaults` should be written back to the property.
    init(_ object: Root, keyPath: KeyPath,
         key: UserDefaultsKeyName,
         defaults: UserDefaults = .standard,
         registerValue: Bool = true,
         observeDefaults: Bool = true) {
        let initialValue = object[keyPath: keyPath]
        self.init(object: object, keyPath: keyPath, adapter: UserDefaultsOptionalUserDefaultsConvertibleValueAdapter(key: key.rawValue, defaultValue: { initialValue }, defaults: defaults, register: registerValue, observeChanges: observeDefaults))
    }
}

public extension DefaultObservable where Element: OptionalType, Element.Wrapped: UserDefaultsCodable {
    
    /// Binds the property of an `Observable` object to the value associated with the given key which type is an optional and conforms to `UserDefaultsCodable`.
    ///
    /// - Note:
    ///     If the property's current value is `nil` setting it to `nil` at some point will remove the entry from the `UserDefaults` instance's registration domain.
    ///
    /// - Parameters:
    ///   - object: The object owning the property.
    ///   - keyPath: The key path to the property. Its current value is used as the default value.
    ///   - key: The key with which to associate the property's value.
    ///   - defaults: The `UserDefaults` instance where to do it.
    ///   - registerValue: A boolean value that indicates if the default value should be added to de registration domain. Ignored if the property's current value is `nil`.
    ///   - observeDefaults: A boolean value that indicates if changes made to `UserDefaults` should be written back to the property.
    init(_ object: Root, keyPath: ReferenceWritableKeyPath<Root, Element>,
        key: UserDefaultsKeyName,
        defaults: UserDefaults = .standard,
        registerValue: Bool = true,
        observeDefaults: Bool = true) {
        let initialValue = object[keyPath: keyPath]
        self.init(object: object, keyPath: keyPath, adapter: UserDefaultsOptionalUserDefaultsCodableValueAdapter(key: key.rawValue, defaultValue: { initialValue }, defaults: defaults, register: registerValue, observeChanges: observeDefaults))
    }
}

// MARK: - Tracker

/// Re-arms `withObservationTracking` after each change so observation persists until cancelled.
@MainActor
private final class Tracker {
    private var loops: [@MainActor (_ notify: Bool) -> Void] = []
    private var isCancelled = false

    func observe<T>(_ read: @escaping @MainActor () -> T, onChange: @escaping @MainActor (T) -> Void) {
        let index = loops.count
        loops.append { [weak self] notify in
            let value = withObservationTracking {
                read()
            } onChange: { [weak self] in
                // Fired on willSet: defer so we read the new value
                Task { @MainActor in self?.run(index, notify: true) }
            }
            if notify { onChange(value) }
        }
        // The first run only arms the tracking: the current value is already in sync
        run(index, notify: false)
    }

    func cancel() {
        isCancelled = true
        loops.removeAll()
    }

    private func run(_ index: Int, notify: Bool) {
        guard !isCancelled, loops.indices.contains(index) else { return }
        loops[index](notify)
    }
}
#endif
