//
//  Theme.swift
//  huanono
//
//  Created by wen on 2016/12/20.
//  Copyright © 2016年 wenfeng. All rights reserved.
//

import UIKit
import ExtensionKit

class Theme {
    
    struct color {
        static let tint = UIColor.fromHexString("b72b31")
        static let white = UIColor.white
        static let darkBorder = UIColor.fromHexString("c8c8c8")
        
        static let grayBorder = UIColor.groupTableViewBackground
        static let grayBackground = UIColor.fromHexString("F0F0ED")
        static let grayBackgroundCellSelected = UIColor.black.withAlphaComponent(0.04)
        
        static let whiteBackgroundAlpha = UIColor.white.withAlphaComponent(0.96)
        
        static let red = UIColor.fromHexString("b81b37")
        static let darkRed = UIColor.fromHexString("860b1f")
    }
    
    struct textColor {
        static let navigation = UIColor.darkGray
        
        static let black = UIColor.fromHexString("444444")
        static let white = UIColor.white
        static let extraLightGray = UIColor.fromHexString("d8d8d8")
        static let lightGray = UIColor.fromHexString("cccccc")
        static let gray = UIColor.fromHexString("a0a0a0")
        static let darkGray = UIColor.fromHexString("787878")
        
        static let red = UIColor.fromHexString("ec1f27")
        static let darkRed = UIColor.fromHexString("b4282d")
//        static let darkRed = UIColor.fromHexString("860b1f")
        
        static let success = UIColor.fromHexString("46BC5A")
        static let warn = UIColor.fromHexString("FDAB3C")
        static let info = UIColor.fromHexString("2A86E4")
        
        static let whiteButton = UIColor.white.withAlphaComponent(0.94)
    }
    
    struct font {
        static let poem = UIFont(name: "FZFangSong-Z02T", size: 14)!
        static let text = UIFont.systemFont(ofSize: 14)
    }
}
