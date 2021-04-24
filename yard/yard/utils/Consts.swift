//
//  Consts.swift
//  huanono
//
//  Created by wen on 2017/12/14.
//  Copyright © 2017年 wenfeng. All rights reserved.
//

import UIKit

class Consts {
    
    static var height: (
        statusBar: CGFloat,
        navigationContent: CGFloat,
        navigationBar: CGFloat,
        bottomBar: CGFloat,
        tabBar: CGFloat
    ) = (
        20,
        44,
        64,
        0,
        49
    )
    
    static var isSimulator = false
    
    static func setup() {
        height = (
            DeviceInfo.isIphoneX ? 44 : 20,
            44,
            DeviceInfo.isIphoneX ? 88 : 64,
            DeviceInfo.isIphoneX ? 30 : 0,
            DeviceInfo.isIphoneX ? 83 : 49
        )
        
        #if targetEnvironment(simulator)
            isSimulator = true
        #else
          // your real device code
        #endif
    }
    
}
