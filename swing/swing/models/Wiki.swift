//
//  Wiki.swift
//  yard
//
//  Created by wen on 2018/3/8.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import Foundation
import CoreData
import SwiftyJSON

struct WikiMeta {
    let group: [(key: String, title: String)]
}

struct WikiCollectionItem {
    let id: String
    let title: String
    let icon: String
    let description: String
    let poetrys: [String]
}

struct WikiCollectionGroup {
    let type: String
    let items: [WikiCollectionItem]
}

struct WikiCategoryItem {
    let title: String
    let description: String
}

struct WikiCategoryGroup {
    let type: String
    let items: [WikiCategoryItem]
}

struct WikiCollectionPoetryGroup {
    let title: String
    let data: [WikiPoetrySummaryItem]
}

struct WikiPoetrySummaryItem {
    let id: String
    let title: String
    let description: String
    let author: String
    let dynasty: String
    
    static func parse(json: JSON) -> WikiPoetrySummaryItem {
        return WikiPoetrySummaryItem(
            id: json["_id"].stringValue,
            title: json["title"].stringValue,
            description: json["description"].stringValue,
            author: json["author"].stringValue,
            dynasty: json["dynasty"].stringValue
        )
    }
}

struct WikiPoetryContent {
    let id: String
    let title: String
    let author: String
    let dynasty: String
    let genre: WikiPoetryContentGenre
    let description: String
    let paragraghs: [String]
    let translate: [String]
    let annotate: [String]
    let appreciation: [String]
    let background: [String]
    let tags: [String]
    
    static func parse(json: JSON) -> WikiPoetryContent {
        var genre: WikiPoetryContentGenre = .诗
        if json["genre"].stringValue == "词" {
            genre = .词
        } else if json["genre"].stringValue == "文" {
            genre = .文
        }
        
        return WikiPoetryContent(
            id: json["_id"].stringValue,
            title: json["title"].stringValue,
            author: json["author"].stringValue,
            dynasty: json["dynasty"].stringValue,
            genre: genre,
            description: json["desc"].stringValue,
            paragraghs: Utils.getStringFromJSON(source: json["paragraphs"]),
            translate: Utils.getStringFromJSON(source: json["translate"]),
            annotate: Utils.getStringFromJSON(source: json["annotate"]),
            appreciation: Utils.getStringFromJSON(source: json["appreciation"]),
            background: Utils.getStringFromJSON(source: json["background"]),
            tags: Utils.getStringFromJSON(source: json["tags"])
        )
    }
}

enum WikiPoetryContentGenre: String {
    case 诗 = "诗"
    case 词 = "词"
    case 文 = "文"
}

struct WikiPoetry {
    let author: WikiAuthorGroupItem
    let content: WikiPoetryContent
    var action: WikiPoetryAction
    var info: WikiPoetryInfo
    var readHistoryId: Int?
}

struct WikiPoetryAction {
    let uid: Int
    let pid: String
    var like: Bool
}

struct WikiPoetryInfo {
    var likes: [UserLite]
    var comments: [Comment]
}

struct Comment {
    let id: Int
    let rid: String
    let author: UserLite
    let content: String
    let time: Int
    var reply: [CommentReply]
    
    static func parse(json: JSON) -> Comment {
        var reply = [CommentReply]()
        
        for (_, item) in json["reply"] {
            reply.append(CommentReply.parse(json: item))
        }
        
        return Comment(
            id: json["id"].intValue,
            rid: json["rid"].stringValue,
            author: UserLite.parse(json: json["author"]),
            content: json["content"].stringValue,
            time: json["time"].intValue,
            reply: reply
        )
    }
}

struct CommentReply {
    let author: UserLite
    let reply: UserLite?
    let content: String
    let time: Int
    
    static func parse(json: JSON) -> CommentReply {
        let reply = UserLite.parse(json: json["reply"])
        return CommentReply(
            author: UserLite.parse(json: json["author"]),
            reply: reply.id > 0 ? reply : nil,
            content: json["content"].stringValue,
            time: json["time"].intValue
        )
    }
    
    func getText() -> String {
        if let r = reply {
            return "\(author.username) 回复 \(r.username) \(content)"
        } else {
            return "\(author.username) \(content)"
        }
    }
}

struct WikiAuthorGroup {
    let letter: String
    let authors: [WikiAuthorGroupItem]
}

struct WikiAuthorGroupItem {
    let name: String
    let sentence: String
    let description: String
    let dynasty: String
    let count: Int
    
    static func parse(json: JSON) -> WikiAuthorGroupItem {
        return WikiAuthorGroupItem(
            name: json["name"].stringValue,
            sentence: json["poetry"].stringValue,
            description: json["desc"].stringValue,
            dynasty: json["dynasty"].stringValue,
            count: json["count"].intValue
        )
    }
}

struct PoetryModify {
    let id: Int
    let author: UserLite
    let pid: String
    let content: String
    let date: Int
    let status: String
    let reply: PoetryModifyReply?
    
    static func parse(json: JSON) -> PoetryModify {
        let reply = PoetryModifyReply.parse(json: json["reply"])
        return PoetryModify(
            id: json["id"].intValue,
            author: UserLite.parse(json: json["author"]),
            pid: json["pid"].stringValue,
            content: json["content"].stringValue,
            date: json["date"].intValue,
            status: json["status"].stringValue,
            reply: reply.status.isEmpty ? nil : reply
        )
    }
}

struct PoetryModifyReply {
    let author: UserLite
    let content: String
    let date: Int
    let status: String
    
    static func parse(json: JSON) -> PoetryModifyReply {
        return PoetryModifyReply(
            author: UserLite.parse(json: json["author"]),
            content: json["content"].stringValue,
            date: json["date"].intValue,
            status: json["status"].stringValue
        )
    }
}





