//
//  Notifications.swift
//  huanono
//
//  Created by wen on 2016/12/25.
//  Copyright © 2016年 wenfeng. All rights reserved.
//

import Foundation

struct NotificationName {
    struct auth {
        static let loginSuccess = NSNotification.Name("auth.loginSuccess")
        static let logoutSuccess = NSNotification.Name("auth.logoutSuccess")
    }
    
    struct post {
        static let remove = NSNotification.Name("post.remove")
        static let like = NSNotification.Name("post.like")
    }
    
    struct pickup {
        static let pass = NSNotification.Name("pickup.pass")
    }
}
