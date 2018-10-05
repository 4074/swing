//
//  App].swift
//  yard
//
//  Created by wen on 2018/10/5.
//  Copyright © 2018 wenfeng. All rights reserved.
//

import Foundation
import SwiftyJSON

struct AppBadge {
    let mine: AppBadgeItem
}

struct AppBadgeItem {
    let has: Bool
    var data: [String: Int]
    
    static func parse(json: JSON) -> AppBadgeItem {
        var has: Bool = false
        var data = [String: Int]()
        for (key, item) in json {
            let count = item.intValue
            if !has && count > 0 {
                has = true
            }
            data[key] = count
        }
        return AppBadgeItem(has: has, data: data)
    }
}

struct Chat {
    let partner: UserLite
    let start: Int
    var message: [ChatMessage]
}

struct ChatMessage {
    let sender: UserLite
    let receiver: UserLite
    let content: String
    let date: Int
    var isRead: Bool
    
    static func parse(json: JSON) -> ChatMessage {
        return ChatMessage(
            sender: UserLite.parse(json: json["sender"]),
            receiver: UserLite.parse(json: json["receiver"]),
            content: json["content"].stringValue,
            date: json["date"].intValue,
            isRead: json["isRead"].boolValue
        )
    }
}
