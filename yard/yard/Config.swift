//
//  Config.swift
//  huanono
//
//  Created by wen on 2016/12/20.
//  Copyright © 2016年 wenfeng. All rights reserved.
//

import UIKit

class Config {
    // 0 for production, 1 for test, 2 for development
    static let env = 2
    
    static let host: String = {
        return ["https://yard.4074.name/", "https://yard.4074.name/", "http://10.249.133.255:4080/", "http://172.20.10.4:4080/"][env]
    }()
    
    static let version: String = (Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String) ?? ""
    static let buildVersion: String = (Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String) ?? ""
}
