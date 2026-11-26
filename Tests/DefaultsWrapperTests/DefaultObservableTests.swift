//
//  DefaultObservableTests.swift
//  DefaultsWrapper
//

import Foundation
import Observation
import SwiftUI
import Testing
import DefaultsWrapper

@Observable @MainActor
final class ObservableModel {
    var count = 10
    var direction: Direction = .north
    var scheme: ColorScheme = .light
    var person: Person? = nil
}

@MainActor
@Suite("DefaultObservable")
final class DefaultObservableTests {
    let sandbox = DefaultsSandbox()
    let model = ObservableModel()

    deinit { sandbox.tearDown() }

    private func bind(observeDefaults: Bool = true) -> DefaultObservable<ObservableModel, Int> {
        DefaultObservable(model, keyPath: \.count, key: sandbox.key, defaults: sandbox.defaults, observeDefaults: observeDefaults)
    }

    // MARK: Initial state

    @Test func storedValueWinsAtStartup() {
        sandbox.defaults.set(5, forKey: sandbox.rawKey)
        let binding = bind()
        #expect(model.count == 5)
        binding.cancel()
    }

    @Test func propertyValueIsUsedAsDefault() {
        let binding = bind()
        #expect(model.count == 10)
        #expect(sandbox.defaults.integer(forKey: sandbox.rawKey) == 10)
        binding.cancel()
    }

    @Test func defaultValueIsOnlyRegistered() {
        let binding = bind()
        #expect(sandbox.persistedValue == nil)
        binding.cancel()
    }

    // MARK: Propagation

    @Test func propertyChangesAreWrittenToDefaults() async {
        let binding = bind()
        model.count = 3
        #expect(await waitUntil { sandbox.defaults.integer(forKey: sandbox.rawKey) == 3 })
        binding.cancel()
    }

    @Test func defaultsChangesAreWrittenToProperty() async {
        let binding = bind()
        sandbox.defaults.set(8, forKey: sandbox.rawKey)
        #expect(await waitUntil { model.count == 8 })
        binding.cancel()
    }

    @Test func successivePropertyChangesAreAllWritten() async {
        let binding = bind()
        for n in 1...5 {
            model.count = n
            #expect(await waitUntil { sandbox.defaults.integer(forKey: sandbox.rawKey) == n })
        }
        binding.cancel()
    }

    @Test func doesNotEchoChangesForever() async {
        let binding = bind()
        await settle()

        let writes = Counter()
        let token = NotificationCenter.default.addObserver(forName: UserDefaults.didChangeNotification, object: sandbox.defaults, queue: nil) { _ in
            writes.increment()
        }
        defer { NotificationCenter.default.removeObserver(token) }

        model.count = 3
        await settle(for: .milliseconds(300))
        // One write from the property, maybe one more echoed back from KVO, never a loop.
        #expect(writes.value <= 2)
        #expect(model.count == 3)
        binding.cancel()
    }

    @Test func ignoresDefaultsChangesWhenNotObserving() async {
        let binding = bind(observeDefaults: false)
        sandbox.defaults.set(8, forKey: sandbox.rawKey)
        await settle()
        #expect(model.count == 10)

        model.count = 4
        #expect(await waitUntil { sandbox.defaults.integer(forKey: sandbox.rawKey) == 4 })
        binding.cancel()
    }

    // MARK: Lifetime

    @Test func cancelStopsBothDirections() async {
        let binding = bind()
        binding.cancel()

        model.count = 3
        await settle()
        #expect(sandbox.defaults.integer(forKey: sandbox.rawKey) == 10)

        sandbox.defaults.set(8, forKey: sandbox.rawKey)
        await settle()
        #expect(model.count == 3)
    }

    @Test func releasingTheBindingStopsIt() async {
        do { _ = bind() }

        model.count = 3
        await settle()
        #expect(sandbox.defaults.integer(forKey: sandbox.rawKey) == 10)
    }

    @Test func copiesShareTheBinding() {
        let binding = bind()
        let copy = binding
        let otherKey = UserDefaultsKeyName(rawValue: "other\(sandbox.rawKey)")!
        let other = DefaultObservable(model, keyPath: \.count, key: otherKey, defaults: sandbox.defaults)
        #expect(binding == copy)
        #expect(binding != other)
        #expect(binding.hashValue == copy.hashValue)
        #expect(Set([binding, copy]).count == 1)
        binding.cancel()
        other.cancel()
        sandbox.defaults.removeObject(forKey: otherKey.rawValue)
    }

    // MARK: Other families

    @Test func rawRepresentable() async {
        let binding = DefaultObservable(model, keyPath: \.direction, key: sandbox.key, defaults: sandbox.defaults)
        model.direction = .west
        #expect(await waitUntil { sandbox.defaults.integer(forKey: sandbox.rawKey) == Direction.west.rawValue })
        sandbox.defaults.set(Direction.east, forKey: sandbox.rawKey)
        #expect(await waitUntil { model.direction == .east })
        binding.cancel()
    }

    @Test func userDefaultsConvertible() async {
        let binding = DefaultObservable(model, keyPath: \.scheme, key: sandbox.key, defaults: sandbox.defaults)
        model.scheme = .dark
        #expect(await waitUntil { sandbox.defaults.bool(forKey: sandbox.rawKey) })
        sandbox.defaults.set(ColorScheme.light, forKey: sandbox.rawKey)
        #expect(await waitUntil { model.scheme == .light })
        binding.cancel()
    }

    @Test func optionalUserDefaultsCodable() async {
        let john = Person(firstName: "John", lastName: "Doe")
        let binding = DefaultObservable(model, keyPath: \.person, key: sandbox.key, defaults: sandbox.defaults)
        #expect(sandbox.defaults.object(forKey: sandbox.rawKey) == nil)

        model.person = john
        #expect(await waitUntil { sandbox.defaults.decodable(forKey: sandbox.rawKey) == john })

        model.person = nil
        #expect(await waitUntil { sandbox.defaults.object(forKey: sandbox.rawKey) == nil })
        #expect(model.person == nil)
        binding.cancel()
    }
}
