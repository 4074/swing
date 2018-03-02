//
//  Setting.swift
//  huanono
//
//  Created by wen on 2017/1/2.
//  Copyright © 2017年 wenfeng. All rights reserved.
//

import Foundation

class Setting: NSObject, NSCoding {
    var withoutImageOnWifi: Bool = false
    
    static let DocumentsDirectory = FileManager().urls(for: .documentDirectory, in: .userDomainMask).first!
    static let url = DocumentsDirectory.appendingPathComponent("setting")
    
    init(withoutImageOnWifi: Bool) {
        self.withoutImageOnWifi = withoutImageOnWifi
    }
    
    func save() -> Bool {
        return NSKeyedArchiver.archiveRootObject(self, toFile: Setting.url.path)
    }
    
    static func loadFromStore() -> Setting? {
        return NSKeyedUnarchiver.unarchiveObject(withFile: Setting.url.path) as? Setting
    }
    
    required convenience init?(coder decoder: NSCoder) {
        let withoutImageOnWifi = decoder.decodeBool(forKey: "withoutImageOnWifi")
        
        self.init(withoutImageOnWifi: withoutImageOnWifi)
    }
    
    func encode(with coder: NSCoder) {
        coder.encode(withoutImageOnWifi, forKey: "withoutImageOnWifi")
    }
}
