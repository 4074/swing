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
}

enum WikiPoetryContentGenre {
    case 诗
    case 词
    case 文
}

struct WikiPoetry {
    let content: WikiPoetryContent
    var action: WikiPoetryAction
    var info: WikiPoetryInfo
}

struct WikiPoetryAction {
    let uid: Int
    let pid: String
    var like: Bool
}

struct WikiPoetryInfo {
    var likes: [WikiPoetryLike]
    var comments: [Comment]
}

struct Comment {
    let uid: Int
    let name: String
    let avatar: String
    let content: String
    let date: String
    let time: Int
    
    static func parse(json: JSON) -> Comment {
        return Comment(
            uid: json["uid"].intValue,
            name: json["name"].stringValue,
            avatar: json["avatar"].stringValue,
            content: json["content"].stringValue,
            date: json["date"].stringValue,
            time: json["time"].intValue
        )
    }
}

struct WikiPoetryLike {
    let uid: Int
    let name: String
    let avatar: String
    let time: Int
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
}







