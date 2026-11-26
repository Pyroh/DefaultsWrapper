//
//  File.swift
//  DefaultsWrapper
//
//  Created by Pierre Tacchi on 28/09/2026.
//
import SwiftUI

extension ColorScheme: UserDefaultsConvertible {
    @inlinable public func convertedObject() -> Bool {
        switch self {
        case .light: return false
        case .dark: return true
        @unknown default: return false
        }
    }
    
    @inlinable public static func instantiate(from flag: Bool) -> ColorScheme? {
        flag ? .dark : .light
    }
}
