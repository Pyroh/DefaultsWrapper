//
//  PublishedExtension.swift
//
//  DefaultsWrapper
//
//  MIT License
//
//  Copyright (c) 2020-2021 Pierre Tacchi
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
import Combine

extension Published: @retroactive Encodable where Value: Encodable {
    public func encode(to encoder: Encoder) throws {
        // `projectedValue` is marked `mutating` but `self` is immutable.
        // So we create a mutable copy of `self.
        var mutableProxy = self
        _ = mutableProxy.projectedValue.sink { try? $0.encode(to: encoder) }
    }
}

extension Published: @retroactive Decodable where Value: Decodable {
    public init(from decoder: Decoder) throws {
        self = Self.init(initialValue: try .init(from: decoder))
    }
}
#endif
