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
    static let env = 3
    
    static let host: String = {
        return ["https://api.poetryun.com/", "https://yard.4074.name/", "http://localhost:4080/", "http://192.168.3.8:4080/", "http://10.0.0.15:4080/", ][env]
    }()
    
    static let version: String = (Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String) ?? ""
    static let buildVersion: String = (Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String) ?? ""
}
