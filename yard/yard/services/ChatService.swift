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
    case detail = "chat/detail"
    case send = "chat/send"
    case read = "chat/read"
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
    
    static func loadChat(id: Int, uid: Int, partner: Int) -> Promise<Chat> {
        let url = urls.detail.rawValue
        return Request.post(url, params: ["uid": uid, "partner": partner]).then{ result -> Chat in
            let chat = Chat.parse(json: result)
            
            if chat.id > 0 {
                chats.removeValue(forKey: id)
                chats[chat.id] = chat
            }
            
            return chat
        }
    }
    
    static func send(message: ChatMessage) -> Promise<ChatMessage> {
        let url = urls.send.rawValue
        let params: [String: Any] = [
            "sender": message.sender.id,
            "receiver": message.receiver.id,
            "content": message.content,
            "date": message.date
        ]
        return Request.post(url, params: params).then{ result -> ChatMessage in
            return ChatMessage.parse(json: result["message"])
        }
    }
    
    static func read(uid: Int, chat: Chat, ids: [Int]) -> Promise<Void> {
        let url = urls.read.rawValue
        let params: [String: Any] = ["uid": uid, "cid": chat.id, "ids": ids]
        
        return Request.post(url, params: params).then{ result -> Void in}
    }
}
