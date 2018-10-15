//
//  SocketService.swift
//  yard
//
//  Created by wen on 2018/10/4.
//  Copyright © 2018 wenfeng. All rights reserved.
//

import Foundation
import SocketIO
import SwiftyJSON

class SocketService {
    static let manager = SocketManager(socketURL: URL(string: Config.host)!, config: [.log(true), .compress])
    static let notify = manager.socket(forNamespace: "/s/notify")
    
    static func setup() {
        notify.on(clientEvent: .connect) { (_, _) in
            online()
        }
        notify.on(clientEvent: .reconnect) { (_, _) in
            online()
        }
    }
    
    static func connect() {
        notify.connect()
    }
    
    static func disconnect() {
        manager.disconnect()
    }
    
    static func online() {
        if let user = AuthServive.user {
            notify.emit("online", with: [["uid": user.id]])
        }
    }
    
    static func offline() {
        if let user = AuthServive.user {
            notify.emit("offline", with: [["uid": user.id]])
        }
    }
    
    static func onBadge(handle: ((AppBadge) -> Void)? = nil) {
        notify.on("badge") { (data, emitter) in
            let json = JSON(data[0])
            let badge = AppBadge(mine: AppBadgeItem.parse(json: json["mine"]))
            handle?(badge)
        }
        emitBadge()
    }
    
    static func emitBadge() {
        guard let user = AuthServive.user else {
            return
        }
        notify.once(clientEvent: .connect) { (_, _) in
            notify.emit("trigger", with: ["badge", ["uid": user.id]])
        }
        connect()
    }
    
    static func offBadge() {
        notify.off("badge")
    }
    
    static func onChatMessage(id: Int, handle: ((ChatMessage) -> Void)?) {
        notify.on("chat-message-send-\(id)") { (data, emitter) in
            let json = JSON(data[0])
            let message = ChatMessage.parse(json: json)
            handle?(message)
        }
    }
    
    static func offChatMessage(id: Int) {
        notify.off("chat-message-send-\(id)")
    }
    
    static func onReceive(handle: ((ChatMessage) -> Void)? = nil) {
        notify.on("receive") { (data, emitter) in
            let json = JSON(data[0])
            let message = ChatMessage.parse(json: json)
            handle?(message)
        }
    }
    
    static func offReceive() {
        notify.off("receive")
    }
    
}
