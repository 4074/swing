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
    var id: Int
    let partner: UserLite
    var content: String
    var date: Int
    var messages: [ChatMessage]
    
    static func parse(json: JSON) -> Chat {
        var messages = [ChatMessage]()
        
        for (_, item) in json["messages"] {
            messages.append(ChatMessage.parse(json: item))
        }
        
        return Chat(
            id: json["id"].intValue,
            partner: UserLite.parse(json: json["partner"]),
            content: json["content"].stringValue,
            date: json["date"].intValue,
            messages: messages
        )
    }
}

enum ChatMessageStatus {
    case loading
    case success
    case fail
}

struct ChatMessage {
    var id: Int
    let sender: UserLite
    let receiver: UserLite
    let content: String
    let date: Int
    var isRead: Bool
    var status: ChatMessageStatus
    
    func getDateMessage() -> ChatMessage {
        return ChatMessage(
            id: 0,
            sender: UserLite(id: -1, type: "user", username: "", avatar: ""),
            receiver: receiver,
            content: Utils.getChatDateTextSinceNow(time: date),
            date: date,
            isRead: isRead,
            status: .success
        )
    }
    
    func isDateMessage() -> Bool {
        return sender.id == -1
    }
    
    static func parse(json: JSON) -> ChatMessage {
        return ChatMessage(
            id: json["id"].intValue,
            sender: UserLite.parse(json: json["sender"]),
            receiver: UserLite.parse(json: json["receiver"]),
            content: json["content"].stringValue,
            date: json["date"].intValue,
            isRead: json["isRead"].boolValue,
            status: .success
        )
    }
}
