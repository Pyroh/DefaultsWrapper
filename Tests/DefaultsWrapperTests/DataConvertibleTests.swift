//
//  DataConvertibleTests.swift
//  DefaultsWrapper
//

import Foundation
import Testing
@testable import DefaultsWrapper

@Suite("DataConvertible")
struct DataConvertibleTests {

    private func checkRoundTrip<T: _DataConvertible & FixedWidthInteger>(_: T.Type, sourceLocation: SourceLocation = #_sourceLocation) {
        let samples: [T] = [.min, .max, .zero, 1, T(truncatingIfNeeded: 0x0123_4567_89AB_CDEF)]
        for sample in samples {
            let data: Data = sample.convert()
            #expect(data.count == MemoryLayout<T>.size, sourceLocation: sourceLocation)
            #expect(T.reverse(from: data) == sample, "\(T.self) \(sample)", sourceLocation: sourceLocation)
        }
    }

    @Test func unsignedIntegersRoundTrip() {
        checkRoundTrip(UInt.self)
        checkRoundTrip(UInt8.self)
        checkRoundTrip(UInt16.self)
        checkRoundTrip(UInt32.self)
        checkRoundTrip(UInt64.self)
    }

    @Test func signedIntegersRoundTrip() {
        checkRoundTrip(Int8.self)
        checkRoundTrip(Int16.self)
        checkRoundTrip(Int32.self)
        checkRoundTrip(Int64.self)
    }

    @Test func rejectsDataOfTheWrongSize() {
        #expect(UInt32.reverse(from: Data()) == nil)
        #expect(UInt32.reverse(from: Data([1, 2, 3])) == nil)
        #expect(UInt32.reverse(from: Data([1, 2, 3, 4, 5])) == nil)
    }

    @Test func readsUnalignedSlices() {
        let value: UInt64 = 0x0102_0304_0506_0708
        let buffer = Data([0xFF]) + value.convert()
        let slice = buffer[(buffer.startIndex + 1)...]
        #expect(UInt64.reverse(from: slice) == value)
    }

    #if _endian(little)
    @Test func storesNativeByteOrder() {
        #expect(UInt16(0x0102).convert() == Data([0x02, 0x01]))
    }
    #endif

    @Test func publicConformanceForwardsToRawBytes() {
        let value: Int16 = -2
        #expect(value.convertedObject() == value.convert())
        #expect(Int16.instantiate(from: value.convert()) == value)
    }

    // MARK: UserDefaults

    @Test func valuesOutOfPropertyListRangeSurviveUserDefaults() {
        let sandbox = DefaultsSandbox()
        defer { sandbox.tearDown() }

        sandbox.defaults.set(UInt64.max, forKey: sandbox.rawKey)
        #expect(sandbox.defaults.object(forKey: sandbox.rawKey) is Data)
        #expect(sandbox.defaults.convertible(forKey: sandbox.rawKey) == UInt64.max)
    }

    @Test @MainActor func worksWithDefaultsValue() {
        let sandbox = DefaultsSandbox()
        defer { sandbox.tearDown() }

        let value = DefaultsValue<UInt8>(key: sandbox.key, initialValue: 1, defaults: sandbox.defaults)
        value.value = 200
        #expect(value.value == 200)
        #expect(sandbox.defaults.convertible(forKey: sandbox.rawKey) == UInt8(200))
    }
}
