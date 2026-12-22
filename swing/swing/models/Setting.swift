//
//  Setting.swift
//  huanono
//
//  Created by wen on 2017/1/2.
//  Copyright © 2017年 wenfeng. All rights reserved.
//

import Foundation

class Setting: NSObject, NSSecureCoding {
    static var supportsSecureCoding: Bool { true }
    var withoutImageOnWifi: Bool = false
    
    static let DocumentsDirectory = FileManager().urls(for: .documentDirectory, in: .userDomainMask).first!
    static let url = DocumentsDirectory.appendingPathComponent("setting")
    
    init(withoutImageOnWifi: Bool) {
        self.withoutImageOnWifi = withoutImageOnWifi
    }
    
    func save() -> Bool {
        do {
            let data = try NSKeyedArchiver.archivedData(withRootObject: self, requiringSecureCoding: true)
            try data.write(to: Setting.url, options: .atomic)
            return true
        } catch {
            return false
        }
    }
    
    static func loadFromStore() -> Setting? {
        guard let data = try? Data(contentsOf: Setting.url) else {
            return nil
        }
        do {
            let unarchiver = try NSKeyedUnarchiver(forReadingFrom: data)
            unarchiver.requiresSecureCoding = false
            unarchiver.setClass(Setting.self, forClassName: "yard.Setting")
            unarchiver.setClass(Setting.self, forClassName: "huanono.Setting")
            unarchiver.setClass(Setting.self, forClassName: "swing.Setting")
            defer { unarchiver.finishDecoding() }
            return unarchiver.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? Setting
        } catch {
            return nil
        }
    }
    
    required convenience init?(coder decoder: NSCoder) {
        let withoutImageOnWifi = decoder.decodeBool(forKey: "withoutImageOnWifi")
        
        self.init(withoutImageOnWifi: withoutImageOnWifi)
    }
    
    func encode(with coder: NSCoder) {
        coder.encode(withoutImageOnWifi, forKey: "withoutImageOnWifi")
    }
}
