//
//  NSColorSpaceExtension.swift
//  HSBShadingTester
//
//  Created by Pierre Tacchi on 12/05/22.
//
#if os(macOS)
import Cocoa

private let typeCodeKey = "NSColorSpaceDefaultsTypeCode"
private let plistKey = "NSColorSpaceDefaultsPList"

extension NSColorSpace: UserDefaultsConvertible {
    public func convertedObject() -> [String: Any] {
        if self == NSColorSpace.deviceRGB {
            return [typeCodeKey: -1]
        }
        
        guard
            let cgColorSpace = cgColorSpace,
            let plist = cgColorSpace.copyPropertyList()
        else { return [:] }
        
        if let string = plist as? String {
            return [typeCodeKey: 0,
                       plistKey: string]
        } else if let data = plist as? Data {
            return [typeCodeKey: 1,
                       plistKey: data]
        } else {
            return [:]
        }
    }
    
    public static func instantiate(from object: [String : Any]) -> Self? {
        guard let typeCode = object[typeCodeKey] as? Int else { return nil }
        
        if typeCode == -1 {
            return Self.init(cgColorSpace: NSColorSpace.deviceRGB.cgColorSpace!)
        }
        
        let plist: CFPropertyList
        switch typeCode {
        case 0:
            guard let string = object[plistKey] as? String else { return nil }
            plist = string as CFPropertyList
        case 1:
            guard let data = object[plistKey] as? Data else { return nil }
            plist = data as CFPropertyList
        default:
            return nil
        }
        
        guard let cgColorSpace = CGColorSpace(propertyListPlist: plist) else { return nil }
        
        return Self.init(cgColorSpace: cgColorSpace)
    }
}
#endif
