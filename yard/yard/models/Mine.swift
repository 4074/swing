//
//  Mine.swift
//  yard
//
//  Created by wen on 2018/8/8.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import Foundation
import SwiftyJSON

struct FavoriteItem {
    var id: Int
    var author: UserLite
    var pids: [String]
    var name: String
    var description: String
    var privacy: Bool
    var followers: [Int]
    
    static func parse(json: JSON) -> FavoriteItem {
        var pids = [String]()
        do {
            try pids = JSONDecoder().decode([String].self, from: json["pids"].rawData())
        } catch {
            pids = []
        }
        
        var followers = [Int]()
        for (_, item) in json["followers"] {
            if let i = item.int {
                followers.append(i)
            }
        }
        
        return FavoriteItem(
            id: json["id"].intValue,
            author: UserLite.parse(json: json["author"]),
            pids: pids,
            name: json["name"].stringValue,
            description: json["description"].stringValue,
            privacy: json["privacy"].boolValue,
            followers: followers
        )
    }
}

struct UserLite {
    var id: Int
    var type: String
    var username: String
    var avatar: String
    
    static func parse(json: JSON) -> UserLite {
        return UserLite(
            id: json["id"].intValue,
            type: json["type"].stringValue,
            username: json["username"].stringValue,
            avatar: json["avatar"].stringValue
        )
    }
}

struct UserForFollow {
    var user: UserLite
    var signature: String
    var followed: Bool
    
    static func parse(json: JSON) -> UserForFollow {
        return UserForFollow(
            user: UserLite.parse(json: json["user"]),
            signature: json["signature"].stringValue,
            followed: json["followed"].boolValue
        )
    }
}

struct UserSummary {
    var user: User
    var notify: Int
    var follow: (from: Int, to: Int)
    var favorite: (list: Int, poetry: Int)
    var modify: (success: Int, total: Int)
    var history: Int
    
    static func parse(json: JSON) -> UserSummary {
        return UserSummary(
            user: User.parse(json: json["user"]),
            notify: json["notify"].intValue,
            follow: (json["follow"]["from"].intValue, json["follow"]["to"].intValue),
            favorite: (json["favorite"]["list"].intValue, json["favorite"]["poetry"].intValue),
            modify: (json["modify"]["success"].intValue, json["modify"]["total"].intValue),
            history: json["history"].intValue
        )
    }
}

struct UserIndicator {
    var user: User
    var level: Int
    var like: Int
    var follow: (from: Int, to: Int)
    var followed: Bool
    var modify: (success: Int, total: Int)
    
    var history: [ReadHistoryItem]
    var favorite: [FavoriteItem]
    
    static func parse(json: JSON) -> UserIndicator {
        var history = [ReadHistoryItem]()
        for (_, item) in json["history"] {
            history.append(ReadHistoryItem.parse(json: item))
        }
        
        var favorite = [FavoriteItem]()
        for (_, item) in json["favorite"] {
            favorite.append(FavoriteItem.parse(json: item))
        }
        
        return UserIndicator(
            user: User.parse(json: json["user"]),
            level: json["level"].intValue,
            like: json["like"].intValue,
            follow: (from: json["follow"]["from"].intValue, to: json["follow"]["to"].intValue),
            followed: json["followed"].boolValue,
            modify: (json["modify"]["success"].intValue, json["modify"]["total"].intValue),
            
            history: history,
            favorite: favorite
        )
    }
}

struct ReadHistoryItem {
    let uid: Int
    let title: String
    let description: String
    let type: ReadHistoryItemType
    let date: Int
    var content: Any
    
    static func parse(json: JSON) -> ReadHistoryItem {
        let type = ReadHistoryItemType(rawValue: json["type"].stringValue) ?? .none
        
        var content: Any = ""
        switch type {
        case .poetry:
            content = WikiPoetrySummaryItem(
                id: json["content"]["_id"].stringValue,
                title: json["content"]["title"].stringValue,
                description: json["content"]["description"].stringValue,
                author: json["content"]["author"].stringValue,
                dynasty: json["content"]["dynasty"].stringValue
            )
        default:
            break
        }
        
        return ReadHistoryItem(
            uid: json["uid"].intValue,
            title: json["title"].stringValue,
            description: json["description"].stringValue,
            type: type,
            date: json["date"].intValue,
            content: content
        )
    }
    
}

enum ReadHistoryItemType: String {
    case poetry = "poetry"
    case user = "user"
    case none = "none"
}

struct LocationGroup {
    let letter: String
    let data: [LocationItem]
    
    static func parse(json: JSON) -> LocationGroup {
        var data = [LocationItem]()
        for (_, item) in json["data"] {
            data.append(LocationItem.parse(json: item))
        }
        return LocationGroup(
            letter: json["letter"].stringValue,
            data: data
        )
    }
}
struct LocationItem {
    let name: String
    let children: [LocationGroup]
    
    static func parse(json: JSON) -> LocationItem {
        var children = [LocationGroup]()
        for (_, item) in json["children"] {
            children.append(LocationGroup.parse(json: item))
        }
        return LocationItem(
            name: json["short"].stringValue,
            children: children
        )
    }
}
