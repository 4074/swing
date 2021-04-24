//
//  Share.swift
//  yard
//
//  Created by wen on 2018/8/10.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import Foundation
import OpenShare

enum ShareTarget: String {
    case Weixin = "Weixin"
    case WeixinTimeline = "WeixinTimeline"
    case QQ = "QQ"
    case QQZone = "QQZone"
    case Weibo = "Weibo"
    case Download = "Download"
    case More = "More"
    case Apple = "Apple"
}

class Share {
    static let WXAppID = "wx8fe4d27caabf2c86"
    static let WeiboAppID = "3179435101"
    static let WeiboAppSecret = "5e944b49c65415d37e596ff47307b3be"
    static let WeiboRedirectURI = "https://api.weibo.com/oauth2/default.html"
    static let QQAppID = "101491799"
    
    static func setup() {
//        print(OpenShare.isWeixinInstalled())
        OpenShare.connectWeixin(withAppId: WXAppID, miniAppId: "")
        OpenShare.connectWeibo(withAppKey: WeiboAppID)
        OpenShare.connectWeibo(withAppKey: WeiboAppID, appSecret: WeiboAppSecret, redirectURI: WeiboRedirectURI)
        OpenShare.connectQQ(withAppId: QQAppID)
    }
    
    static func share(target: ShareTarget, title: String = "分享", image: UIImage? = nil, desc: String = "来自诗云的分享", completion: @escaping (Bool, String?) -> Void) {
        let message = OSMessage()
        if let image = image {
            message.image = image
        } else {
            message.title = title
        }
        
        switch target {
        case .Weixin:
            if OpenShare.isWeixinInstalled() {
                OpenShare.share(toWeixinSession: message, success: { (m) in
                    completion(true, nil)
                }) { (m, e) in
                    completion(false, nil)
                }
            } else {
                completion(false, "未安装微信")
            }
            
        case .WeixinTimeline:
            if OpenShare.isWeixinInstalled() {
                OpenShare.share(toWeixinTimeline: message, success: { (m) in
                    completion(true, nil)
                }) { (m, e) in
                    completion(false, nil)
                }
            } else {
                completion(false, "未安装微信")
            }
        case .Weibo:
            if OpenShare.isWeiboInstalled() {
                if let _ = image {
                    message.title = ""
                }
                OpenShare.share(toWeibo: message, success: { (m) in
                    completion(true, nil)
                }) { (m, e) in
                    completion(false, nil)
                }
            } else {
                completion(false, "未安装微博")
            }
        case .QQ:
            if OpenShare.isQQInstalled() {
                if let image = image {
                    message.title = title
                    message.thumbnail = image
                    message.desc = desc
                }
                OpenShare.share(toQQFriends: message, success: { (m) in
                    completion(true, nil)
                }) { (m, e) in
                    completion(false, nil)
                }
            } else {
                completion(false, "未安装QQ")
            }
        case .QQZone:
            if OpenShare.isQQInstalled() {
                if let image = image {
                    message.title = title
                    message.thumbnail = image
                    message.desc = desc
                }
                OpenShare.share(toQQZone: message, success: { (m) in
                    completion(true, nil)
                }) { (m, e) in
                    completion(false, nil)
                }
            } else {
                completion(false, "未安装QQ")
            }
        default:
            break
        }
        
    }
}
