//
//  ColorSchemeTests.swift
//  DefaultsWrapper
//

import Foundation
import SwiftUI
import Testing
import DefaultsWrapper

@Suite("ColorScheme")
struct ColorSchemeTests {

    @Test(arguments: [(ColorScheme.light, false), (ColorScheme.dark, true)])
    func convertsToBool(scheme: ColorScheme, flag: Bool) {
        #expect(scheme.convertedObject() == flag)
        #expect(ColorScheme.instantiate(from: flag) == scheme)
    }

    @Test func roundTripsThroughUserDefaults() {
        let sandbox = DefaultsSandbox()
        defer { sandbox.tearDown() }

        sandbox.defaults.set(ColorScheme.dark, forKey: sandbox.rawKey)
        #expect(sandbox.defaults.bool(forKey: sandbox.rawKey))
        #expect(sandbox.defaults.convertible(forKey: sandbox.rawKey) == ColorScheme.dark)

        sandbox.defaults.set(ColorScheme.light, forKey: sandbox.rawKey)
        #expect(sandbox.defaults.convertible(forKey: sandbox.rawKey) == ColorScheme.light)
    }

    @Test @MainActor func worksWithDefaultsValue() {
        let sandbox = DefaultsSandbox()
        defer { sandbox.tearDown() }

        let value = DefaultsValue<ColorScheme>(key: sandbox.key, initialValue: .light, defaults: sandbox.defaults)
        #expect(value.value == .light)
        value.value = .dark
        #expect(value.value == .dark)
        #expect(sandbox.defaults.bool(forKey: sandbox.rawKey))
    }
}
