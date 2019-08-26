//
//  DeviceInfo.swift
//  huanono
//
//  Created by wen on 2017/12/14.
//  Copyright © 2017年 wenfeng. All rights reserved.
//

import UIKit
import DeviceKit

class DeviceInfo {
    static var resolution = CGSize(width: 375, height: 667)
    static var isIphoneX = false
    static var device = Device.current
    
    static func setup(window: UIWindow) {
        resolution = UIScreen.main.bounds.size
        isIphoneX = window.safeAreaInsets.top == 44
    }
}
