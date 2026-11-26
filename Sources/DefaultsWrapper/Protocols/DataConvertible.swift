//
//  File.swift
//  DefaultsWrapper
//
//  Created by Pierre Tacchi on 02/10/2026.
//

import Foundation

/**
 A type that is stored in a user's defaults database as the raw bytes of its in-memory representation.

 Conforming types get a default implementation that copies `self` byte-for-byte into a `Data`
 value and reads it back from one.

 - Important: Only conform trivial (POD) types, meaning value types with no references,
   such as integers, floating-point numbers, or structs made only of those. The bytes of
   a type that contains references (classes, `String`, `Array`, and so on) are just pointers,
   so they don't survive a round trip. The `BitwiseCopyable` requirement makes the compiler
   reject such types. The stored bytes also depend on the machine's endianness and the
   type's memory layout.

 ```swift
 extension CGPoint: _DataConvertible { }

 let data = CGPoint(x: 1, y: 2).convert()      // 16 bytes on 64-bit platforms
 let point = CGPoint.reverse(from: data)       // Optional(CGPoint(x: 1.0, y: 2.0))
 ```
 */
protocol _DataConvertible: _UserDefaultsConvertible, BitwiseCopyable { }

extension _DataConvertible {
    /// Copies the raw bytes of `self` into a `Data` value.
    /// - Returns: A `Data` value holding exactly `MemoryLayout<Self>.size` bytes.
    func convert() -> Data {
        withUnsafeBytes(of: self) { Data($0) }
    }
    
    /// Rebuilds a value from its raw bytes.
    ///
    /// Every type has an alignment requirement (`MemoryLayout<Self>.alignment`): a value
    /// must start at an address that's a multiple of it, such as 8 for `Int64` or `Double`.
    /// `load(as:)` requires an aligned pointer and traps or causes undefined behavior otherwise,
    /// but `Data` makes no alignment guarantee for its bytes:
    /// - Small `Data` values (up to about 14 bytes) store their bytes inline, inside the
    ///   struct itself, at an arbitrary offset.
    /// - Slices such as `data[3...]` share the original storage but start at an offset.
    /// - Values read from `UserDefaults` are bridged `NSData` with storage we don't control.
    ///
    /// That's why the bytes are read with `loadUnaligned(as:)`, which copies them into a
    /// properly aligned value. The copy is only a few bytes, so it costs next to nothing.
    /// - Parameter object: Data produced by ``convert()``.
    /// - Returns: The decoded value, or `nil` if `object.count` doesn't equal
    ///   `MemoryLayout<Self>.size`.
    static func reverse(from object: Data) -> Self? {
        guard object.count == MemoryLayout<Self>.size else { return nil }
        return object.withUnsafeBytes { $0.loadUnaligned(as: Self.self) }
    }
}
