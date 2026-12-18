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
        static let systemTint: UIColor = UIColor.fromHexString("#e02829")
        static let tint = UIColor.fromHexString("e02829")
        static let barTint = UIColor.fromHexString("e02829")
        static let white = UIColor.white
        static let black = UIColor.black
        static let whiteWithTheme = UIColor(named: "white") ?? UIColor.white
        static let blackWithTheme = UIColor(named: "black") ?? UIColor.black
        static let toastBackground = Theme.color.black.withAlphaComponent(0.8)
        static let darkBorder = UIColor.fromHexString("c8c8c8")
        static let grayBorder = UIColor.fromHexString("e8e8e8")
        static let green = UIColor.fromHexString("46BC5A")
        
        static let loading = UIColor.fromHexString("e02829")
        
        static let lightGrayBorder = UIColor.groupTableViewBackground
        
        static let background = UIColor(named: "background") ?? UIColor.fromHexString("f4f4f4")
        static let content = UIColor(named: "content") ?? UIColor.white
        static let shadow = UIColor(named: "shadow") ?? UIColor.white
        static let selected = UIColor(named: "selected") ?? UIColor.fromHexString("f4f4f4")
        
        struct separator {
            static let dark = UIColor(named: "separator.dark") ?? UIColor.fromHexString("c8c8c8")
            static let light = UIColor(named: "separator.light") ?? UIColor.fromHexString("e8e8e8")
        }
        
        
        static let lightGrayBackground = UIColor.fromHexString("f4f4f4").withAlphaComponent(0.5)
        
        
        static let contentBackgroundAlpha = color.content.withAlphaComponent(0.96)
        
        static let red = UIColor.fromHexString("fa605c")
        static let darkRed = UIColor.fromHexString("fa605c")
        
        static let blue = UIColor.fromHexString("4089ee")
        static let orange = UIColor.fromHexString("fd8344")
        static let yellow = UIColor.fromHexString("ffbb2c")
        
        struct weibo {
            static let orange = UIColor.fromHexString("fdb01b")
            static let green = UIColor.fromHexString("66c907")
            static let blue = UIColor.fromHexString("3c9edf")
            static let red = UIColor.fromHexString("f16464")
        }
        
        struct yixinEditor {
            static let blue: (light: UIColor, dark: UIColor) = (
                UIColor.fromHexString("1ba0ec"),
                UIColor.fromHexString("095ab5")
            )
            static let cyan: (light: UIColor, dark: UIColor) = (
                UIColor.fromHexString("30d5c7"),
                UIColor.fromHexString("07937d")
            )
            static let purple: (light: UIColor, dark: UIColor) = (
                UIColor.fromHexString("a1aefb"),
                UIColor.fromHexString("5d6dc0")
            )
            static let yellow: (light: UIColor, dark: UIColor) = (
                UIColor.fromHexString("ffad0f"),
                UIColor.fromHexString("da6b06")
            )
            static let green: (light: UIColor, dark: UIColor) = (
                UIColor.fromHexString("a6d449"),
                UIColor.fromHexString("72a112")
            )
            static let cyanLight: (light: UIColor, dark: UIColor) = (
                UIColor.fromHexString("6fe3cd"),
                UIColor.fromHexString("12b092")
            )
            static let orange: (light: UIColor, dark: UIColor) = (
                UIColor.fromHexString("eea660"),
                UIColor.fromHexString("b5702e")
            )
        }
        
        struct yixinList {
            static let red: (light: UIColor, dark: UIColor) = (
                UIColor.fromHexString("fff0f0"),
                UIColor.fromHexString("eb9881")
            )
            static let purple: (light: UIColor, dark: UIColor) = (
                UIColor.fromHexString("f4f2fd"),
                UIColor.fromHexString("b598ff")
            )
            static let purpleDark: (light: UIColor, dark: UIColor) = (
                UIColor.fromHexString("ececff"),
                UIColor.fromHexString("9696f0")
            )
            static let yellow: (light: UIColor, dark: UIColor) = (
                UIColor.fromHexString("f8f2da"),
                UIColor.fromHexString("f3bc32")
            )
            static let orange: (light: UIColor, dark: UIColor) = (
                UIColor.fromHexString("fbe4d0"),
                UIColor.fromHexString("fab474")
            )
            
            
            static let blue: (light: UIColor, dark: UIColor) = (
                UIColor.fromHexString("e0f3ff"),
                UIColor.fromHexString("97d1f7")
            )
            static let blueGray: (light: UIColor, dark: UIColor) = (
                UIColor.fromHexString("ebf1fe"),
                UIColor.fromHexString("95bcfe")
            )
            static let bluePurple: (light: UIColor, dark: UIColor) = (
                UIColor.fromHexString("eff4ff"),
                UIColor.fromHexString("b0c1ed")
            )
            static let blueGreen: (light: UIColor, dark: UIColor) = (
                UIColor.fromHexString("e8f8fb"),
                UIColor.fromHexString("77d6e6")
            )
            
            
            static let green: (light: UIColor, dark: UIColor) = (
                UIColor.fromHexString("f0f8e5"),
                UIColor.fromHexString("a6dc70")
            )
            static let greenBlue: (light: UIColor, dark: UIColor) = (
                UIColor.fromHexString("e6f4f4"),
                UIColor.fromHexString("7cd3cb")
            )
            
            static let cyan: (light: UIColor, dark: UIColor) = (
                UIColor.fromHexString("e3f9f9"),
                UIColor.fromHexString("1ed6c6")
            )
            static let cyanLight: (light: UIColor, dark: UIColor) = (
                UIColor.fromHexString("e8fbf8"),
                UIColor.fromHexString("6fe2cc")
            )
        }
        
        struct pickup {
            static let black = UIColor.fromHexString("3d374e")
        }
        
        static func parseHexColor(_ raw: String) -> UIColor? {
            var hex = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            if hex.hasPrefix("#") {
                hex.removeFirst()
            }
            guard hex.count == 6, let value = UInt64(hex, radix: 16) else {
                return nil
            }
            let r = CGFloat((value & 0xFF0000) >> 16) / 255.0
            let g = CGFloat((value & 0x00FF00) >> 8) / 255.0
            let b = CGFloat(value & 0x0000FF) / 255.0
            return UIColor(red: r, green: g, blue: b, alpha: 1.0)
        }
    }
    
    struct textColor {
        static let navigation = UIColor(named: "text.b1") ?? UIColor.fromHexString("242424")
        
        static let tint = UIColor.fromHexString("e02829") //fa605c
        
        static let black = UIColor.fromHexString("242424")
        static let b1 = UIColor(named: "text.b1") ?? UIColor.fromHexString("242424")
        static let b2 = UIColor(named: "text.b2") ?? UIColor.fromHexString("787878")
        static let b3 = UIColor(named: "text.b3") ?? UIColor.fromHexString("a0a0a0")
        
        static let w1 = UIColor(named: "text.w1") ?? UIColor.white
        static let w2 = UIColor(named: "text.w2") ?? UIColor.fromHexString("cccccc")
        static let w3 = UIColor(named: "text.w3") ?? UIColor.fromHexString("d8d8d8")
        
        static let green = UIColor.fromHexString("46BC5A")
        
        static let red = UIColor.fromHexString("e02829")
//        static let darkRed = UIColor.fromHexString("fa605c")
        static let darkRed = UIColor.fromHexString("860b1f")
        
        static let success = UIColor.fromHexString("46BC5A")
        static let warn = UIColor.fromHexString("FDAB3C")
        static let error = UIColor.fromHexString("fa605c")
        static let info = UIColor.fromHexString("2A86E4")
        
        static let link = UIColor.fromHexString("587fab")
        
        static let whiteButton = UIColor.white.withAlphaComponent(0.94)
    }
    
    struct font {
        static let poem = UIFont(name: "FZFSK--GBK1-0", size: 14) ?? UIFont.systemFont(ofSize: 14)
        static let kr = poem
        static let logo = UIFont(name: "FZZhengHeiS-DB-GB", size: 14)!
        static let text = UIFont.systemFont(ofSize: 14)
        static let thin = UIFont.systemFont(ofSize: 14, weight: UIFont.Weight.thin)
        static let medium = UIFont.systemFont(ofSize: 14, weight: UIFont.Weight.medium)
        static let bold = UIFont.boldSystemFont(ofSize: 14)
    }
    
    static var fontNames: [String] = []
}
