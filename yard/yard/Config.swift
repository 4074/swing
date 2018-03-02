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
        return ["https://api.4074.name/", "https://api.4074.name/", "http://localhost:4070/"][Config.env]
    }()
}
