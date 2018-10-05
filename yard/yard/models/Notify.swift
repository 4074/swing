//
//  Notify.swift
//  yard
//
//  Created by wen on 2018/10/2.
//  Copyright © 2018 wenfeng. All rights reserved.
//

import Foundation
import SwiftyJSON

struct Notify {
    let id: Int
    let ids: [Int]
    let senders: [UserLite]
    let type: String
    let target: Any
    let targetType: String
    let action: String
    var isRead: Bool
    let date: Int
    
    static func parse(json: JSON) -> Notify {
        
        var senders = [UserLite]()
        for (_, u) in json["senders"] {
            senders.append(UserLite.parse(json: u))
        }
        
        var target: Any = ""
        let targetType = json["targetType"].stringValue
        let action = json["action"].stringValue
        
        if targetType == "post" {
            target = PostItem.parse(json: json["target"])
        } else if targetType == "user" {
            if action == "follow" {
                target = UserForFollow.parse(json: json["target"])
            }
        }
        
        var ids = [Int]()
        for (_, i) in json["ids"] {
            ids.append(i.intValue)
        }
        
        return Notify(
            id: json["id"].intValue,
            ids: ids,
            senders: senders,
            type: json["type"].stringValue,
            target: target,
            targetType: targetType,
            action: action,
            isRead: json["isRead"].boolValue,
            date: json["date"].intValue
        )
    }
}
