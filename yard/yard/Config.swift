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
    static let env = 0
    
    static let host: String = {
        return ["https://yard.4074.name/", "https://yard.4074.name/", "http://169.254.129.121:4080/", "http://169.254.129.121:4080/"][env]
    }()
}
