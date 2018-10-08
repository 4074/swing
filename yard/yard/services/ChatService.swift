//
//  ChatService.swift
//  yard
//
//  Created by wen on 2018/10/6.
//  Copyright © 2018 wenfeng. All rights reserved.
//

import Foundation
import PromiseKit
import SwiftyJSON

fileprivate enum urls: String {
    case list = "chat/list"
    case send = "chat/send"
}

class ChatService {
    static var chats: [Int: Chat] = [:]
    static var idIndex: Int = -1
    
    static func appendMessage(chat: Chat, message: ChatMessage) {
        chats[chat.id]?.content = message.content
        chats[chat.id]?.date = message.date
        chats[chat.id]?.messages.append(message)
    }
    
    static func loadChats(uid: Int) -> Promise<[Chat]> {
        let url = urls.list.rawValue
        return Request.post(url, params: ["uid": uid]).then{ result -> [Chat] in
            var list = [Chat]()
            for (_, item) in result["chats"] {
                list.append(Chat.parse(json: item))
            }
            return list
        }
    }
    
    static func send(message: ChatMessage) -> Promise<Void> {
        let url = urls.send.rawValue
        let params: [String: Any] = [
            "sender": message.sender.id,
            "receiver": message.receiver.id,
            "content": message.content,
            "date": message.date
        ]
        return Request.post(url, params: params).then{ result -> Void in}
    }
}
