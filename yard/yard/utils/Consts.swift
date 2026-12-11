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
        let statusBarHeight: CGFloat = DeviceInfo.safeAreaInsets.top > 0
            ? DeviceInfo.safeAreaInsets.top
            : (DeviceInfo.isIphoneX ? 44 : 20)
        let navigationContentHeight: CGFloat = 44
        let bottomInset: CGFloat = DeviceInfo.safeAreaInsets.bottom
        
        height = (
            statusBarHeight,
            navigationContentHeight,
            statusBarHeight + navigationContentHeight,
            bottomInset,
            49 + bottomInset
        )
        
        #if targetEnvironment(simulator)
            isSimulator = true
        #else
          // your real device code
        #endif
    }
    
}
