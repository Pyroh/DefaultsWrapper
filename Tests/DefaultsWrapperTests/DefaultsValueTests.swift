//
//  DefaultsValueTests.swift
//  DefaultsWrapper
//

import CoreGraphics
import Foundation
import Testing
import DefaultsWrapper

@MainActor
@Suite("DefaultsValue")
final class DefaultsValueTests {
    let sandbox = DefaultsSandbox()

    deinit { sandbox.tearDown() }

    // MARK: Property list serializable

    @Test func usesInitialValueWhenNothingIsStored() {
        let value = DefaultsValue<Int>(key: sandbox.key, initialValue: 42, defaults: sandbox.defaults)
        #expect(value.value == 42)
    }

    @Test func storedValueWinsOverInitialValue() {
        sandbox.defaults.set(7, forKey: sandbox.rawKey)
        let value = DefaultsValue<Int>(key: sandbox.key, initialValue: 42, defaults: sandbox.defaults)
        #expect(value.value == 7)
    }

    @Test func writesToDefaults() {
        let value = DefaultsValue<Int>(key: sandbox.key, initialValue: 42, defaults: sandbox.defaults)
        value.value = 3
        #expect(value.value == 3)
        #expect(sandbox.defaults.integer(forKey: sandbox.rawKey) == 3)
    }

    @Test func registersInitialValueWithoutPersistingIt() {
        _ = DefaultsValue<Int>(key: sandbox.key, initialValue: 42, defaults: sandbox.defaults)
        #expect(sandbox.defaults.integer(forKey: sandbox.rawKey) == 42)
        #expect(sandbox.persistedValue == nil)
    }

    @Test func doesNotRegisterWhenAskedNotTo() {
        _ = DefaultsValue<Int>(key: sandbox.key, initialValue: 42, defaults: sandbox.defaults, registerValue: false)
        #expect(sandbox.defaults.object(forKey: sandbox.rawKey) == nil)
    }

    // MARK: Other families

    @Test func rawRepresentable() {
        let value = DefaultsValue<Direction>(key: sandbox.key, initialValue: .north, defaults: sandbox.defaults)
        value.value = .east
        #expect(value.value == .east)
        #expect(sandbox.defaults.integer(forKey: sandbox.rawKey) == Direction.east.rawValue)
    }

    @Test func userDefaultsConvertible() {
        let value = DefaultsValue<CGPoint>(key: sandbox.key, initialValue: .zero, defaults: sandbox.defaults)
        value.value = CGPoint(x: 1, y: 2)
        #expect(value.value == CGPoint(x: 1, y: 2))
        #expect(sandbox.defaults.convertible(forKey: sandbox.rawKey) == CGPoint(x: 1, y: 2))
    }

    @Test func userDefaultsCodable() {
        let john = Person(firstName: "John", lastName: "Doe")
        let jane = Person(firstName: "Jane", lastName: "Doe")
        let value = DefaultsValue<Person>(key: sandbox.key, initialValue: john, defaults: sandbox.defaults)
        #expect(value.value == john)
        value.value = jane
        #expect(value.value == jane)
        #expect(sandbox.defaults.decodable(forKey: sandbox.rawKey) == jane)
    }

    // MARK: Optionals

    @Test func optionalSetToNilRemovesPersistedValue() {
        let value = DefaultsValue<Int?>(key: sandbox.key, initialValue: 1, defaults: sandbox.defaults)
        value.value = 5
        #expect(sandbox.persistedValue as? Int == 5)
        value.value = nil
        #expect(value.value == nil)
        #expect(sandbox.persistedValue == nil)
    }

    @Test func optionalNilInitialValueIsNotRegistered() {
        let value = DefaultsValue<Int?>(key: sandbox.key, initialValue: nil, defaults: sandbox.defaults)
        #expect(value.value == nil)
        #expect(sandbox.defaults.object(forKey: sandbox.rawKey) == nil)
    }

    @Test func optionalRawRepresentable() {
        let value = DefaultsValue<Direction?>(key: sandbox.key, initialValue: nil, defaults: sandbox.defaults)
        value.value = .south
        #expect(value.value == .south)
        #expect(sandbox.defaults.integer(forKey: sandbox.rawKey) == Direction.south.rawValue)
        value.value = nil
        #expect(sandbox.defaults.object(forKey: sandbox.rawKey) == nil)
    }

    @Test func optionalUserDefaultsConvertible() {
        let value = DefaultsValue<CGSize?>(key: sandbox.key, initialValue: nil, defaults: sandbox.defaults)
        value.value = CGSize(width: 3, height: 4)
        #expect(sandbox.defaults.convertible(forKey: sandbox.rawKey) == CGSize(width: 3, height: 4))
        value.value = nil
        #expect(sandbox.defaults.object(forKey: sandbox.rawKey) == nil)
    }

    @Test func optionalUserDefaultsCodable() {
        let john = Person(firstName: "John", lastName: "Doe")
        let value = DefaultsValue<Person?>(key: sandbox.key, initialValue: nil, defaults: sandbox.defaults)
        value.value = john
        #expect(sandbox.defaults.decodable(forKey: sandbox.rawKey) == john)
        value.value = nil
        #expect(sandbox.defaults.object(forKey: sandbox.rawKey) == nil)
    }

    // MARK: Change observation

    @Test func readsBackWriteImmediatelyWhenObserving() {
        // Passing a callback turns on KVO, which makes the adapter update `value` asynchronously.
        let value = DefaultsValue<Int>(key: sandbox.key, initialValue: 42, defaults: sandbox.defaults) { _ in }
        value.value = 3
        #expect(value.value == 3)
    }

    @Test func picksUpExternalChangesWhenObserving() async {
        let value = DefaultsValue<Int>(key: sandbox.key, initialValue: 42, defaults: sandbox.defaults) { _ in }
        sandbox.defaults.set(8, forKey: sandbox.rawKey)
        #expect(await waitUntil { value.value == 8 })
    }

    @Test func callsCallbackOnExternalChange() async {
        let received = Box<[Int]>([])
        let value = DefaultsValue<Int>(key: sandbox.key, initialValue: 42, defaults: sandbox.defaults) { received.value.append($0) }
        sandbox.defaults.set(8, forKey: sandbox.rawKey)
        #expect(await waitUntil { received.value == [8] })
        withExtendedLifetime(value) { }
    }

    // MARK: Comparison

    /// Two values on distinct keys of the same suite.
    private func pair(_ first: Int, _ second: Int) -> (DefaultsValue<Int>, DefaultsValue<Int>) {
        let otherKey = UserDefaultsKeyName(rawValue: "other\(sandbox.rawKey)")!
        let a = DefaultsValue<Int>(key: sandbox.key, initialValue: first, defaults: sandbox.defaults, registerValue: false)
        let b = DefaultsValue<Int>(key: otherKey, initialValue: second, defaults: sandbox.defaults, registerValue: false)
        a.value = first
        b.value = second
        return (a, b)
    }

    @Test func equalStoredValuesAreEqual() {
        let (a, b) = pair(21, 21)
        #expect(a == b)
        #expect(!(a != b))
    }

    @Test func differentStoredValuesAreNotEqual() {
        let (a, b) = pair(21, 42)
        #expect(a != b)
        #expect(!(a == b))
    }

    @Test func equalityFollowsTheStoredValues() {
        let (a, b) = pair(21, 42)
        b.value = 21
        #expect(a == b)
        a.value = 7
        #expect(a != b)
    }

    @Test func ordering() {
        let (a, b) = pair(21, 42)
        #expect(a < b)
        #expect(b > a)
        #expect(a <= b)
        #expect(b >= a)
        #expect(!(b < a))
    }

    @Test func comparesWithElement() {
        let (a, _) = pair(21, 42)
        #expect(a == 21)
        #expect(!(a == 42))
        #expect(a < 42)
        #expect(!(a < 21))
        #expect(21 == a)
        #expect(!(42 == a))
        #expect(7 < a)
        #expect(!(21 < a))
    }

    @Test func conformancesWorkInGenericCodeOnTheMainActor() {
        let (a, b) = pair(42, 21)
        #expect([a, b].sorted().map(\.value) == [21, 42])
        #expect([a, b].max()?.value == 42)
        #expect([a, b].contains(DefaultsValue<Int>(key: sandbox.key, initialValue: 0, defaults: sandbox.defaults, registerValue: false)))
    }
}
