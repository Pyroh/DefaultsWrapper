//
//  TestSupport.swift
//  DefaultsWrapper
//

import Foundation
import Synchronization
import DefaultsWrapper

/// An isolated `UserDefaults` suite and a unique key for a single test.
///
/// The registration domain is shared by every `UserDefaults` instance of the process,
/// so each sandbox also gets its own key to keep registered values from leaking between tests.
/// `@unchecked` because `UserDefaults` is documented as thread-safe but not marked `Sendable`,
/// and `UserDefaultsKeyName` is an immutable wrapper around a `String`.
struct DefaultsSandbox: @unchecked Sendable {
    let suiteName: String
    let defaults: UserDefaults
    let key: UserDefaultsKeyName

    init() {
        let id = UUID().uuidString.replacingOccurrences(of: "-", with: "")
        suiteName = "DefaultsWrapperTests_\(id)"
        defaults = UserDefaults(suiteName: suiteName)!
        // Alphanumerics only: the key is also used as a KVO key path.
        key = UserDefaultsKeyName(rawValue: "key\(id)")!
    }

    /// The raw key.
    var rawKey: String { key.rawValue }

    /// The value stored in the persistent domain, ignoring the registration domain.
    var persistedValue: Any? {
        defaults.persistentDomain(forName: suiteName)?[rawKey]
    }

    func tearDown() {
        defaults.removePersistentDomain(forName: suiteName)
    }
}

/// Repeatedly evaluates `condition` on the main actor until it holds or `timeout` elapses.
/// - Returns: `true` if the condition was met in time.
@MainActor
@discardableResult
func waitUntil(timeout: Duration = .seconds(1), _ condition: @MainActor () -> Bool) async -> Bool {
    let clock = ContinuousClock()
    let deadline = clock.now + timeout
    while clock.now < deadline {
        if condition() { return true }
        try? await Task.sleep(for: .milliseconds(10))
    }
    return condition()
}

/// Lets pending main actor work run for a while, used to check that something does *not* happen.
@MainActor
func settle(for duration: Duration = .milliseconds(200)) async {
    try? await Task.sleep(for: duration)
}

/// A thread-safe counter.
final class Counter: Sendable {
    private let storage = Mutex(0)

    var value: Int { storage.withLock { $0 } }

    func increment() { storage.withLock { $0 += 1 } }
}

/// A mutable reference used to collect values from callbacks.
@MainActor
final class Box<Value> {
    var value: Value

    init(_ value: Value) { self.value = value }
}
