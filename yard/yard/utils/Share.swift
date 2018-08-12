//
//  Share.swift
//  yard
//
//  Created by wen on 2018/8/10.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import Foundation
import OpenShare

class Share {
    static var WXAppID = "wx8fe4d27caabf2c86"
    
    static func setup() {
        print(OpenShare.isWeixinInstalled())
        OpenShare.connectWeixin(withAppId: WXAppID, miniAppId: "")
    }
    
    static func shareToWeiXin() {
        let message = OSMessage()
        message.title = "shareToWeiXin"
        OpenShare.share(toWeixinTimeline: message, success: { (m) in
            print(m)
        }) { (m, e) in
            print(e)
        }
    }
}
