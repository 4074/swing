//
//  Home.swift
//  yard
//
//  Created by wen on 2018/3/5.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import Foundation
import SwiftyJSON

class HomeCard {
    var id: Int
    
    init(id: Int) {
        self.id = id
    }
}

class HomeLoading: HomeCard {
    
}

class HomeReadRank: HomeCard {
    var title: String
    var description: String
    var data: [HomeReadRankItem]
    
    init(id: Int, title: String, description: String, data: [HomeReadRankItem]) {
        self.title = title
        self.description = description
        self.data = data
        
        super.init(id: id)
    }
    
    static func parse(json: JSON) -> HomeReadRank {
        var data = [HomeReadRankItem]()
        
        for (_, item) in json["data"]["data"] {
            data.append(HomeReadRankItem.parse(json: item))
        }
        
        return HomeReadRank(
            id: json["id"].intValue,
            title: json["data"]["title"].stringValue,
            description: json["data"]["description"].stringValue,
            data: data
        )
    }
}

struct HomeReadRankItem {
    let user: UserLite
    let score: Int
    let minute: Int
    let count: Int
    
    static func parse(json: JSON) -> HomeReadRankItem {
        return HomeReadRankItem(
            user: UserLite.parse(json: json["user"]),
            score: json["score"].intValue,
            minute: json["minute"].intValue,
            count: json["count"].intValue
        )
    }
}


class HomeKr: HomeCard {
    var pid: String
    var title: String
    var mode: HomeKrMode
    var description: String
    var author: String
    var content: [String]
    var image: String
    var side: HomeKrSide
    var color: String
    
    init(id: Int, pid: String, title: String, mode: HomeKrMode, description: String, author: String, content: [String], image: String = "", side: HomeKrSide = .right, color: String = "") {
        self.pid = pid
        self.title = title
        self.mode = mode
        self.description = description
        self.author = author
        self.content = content
        self.image = image
        self.side = side
        self.color = color
        
        super.init(id: id)
    }
    
    static func parse(json: JSON) -> HomeKr {
        let data = json["data"]
        var content = [String]()
        
        for (_, item) in data["content"] {
            content.append(item.stringValue)
        }
        
        return HomeKr(
            id: json["id"].intValue,
            pid: data["id"].stringValue,
            title: data["title"].stringValue,
            mode: data["mode"].stringValue == "朝" ? .m : .e,
            description: data["description"].stringValue,
            author: data["author"].stringValue,
            content: content,
            image: data["image"].stringValue,
            side: HomeKrSide(rawValue: data["side"].stringValue.lowercased()) ?? .right,
            color: data["color"].stringValue
        )
    }
}

enum HomeKrMode: String {
    case m = "朝"
    case e = "夕"
}

enum HomeKrSide: String {
    case left = "left"
    case right = "right"
}

class HomeHotPost: HomeCard {
    var pid: Int
    let author: UserLite
    let content: String
    let image: String
    let date: Int
    let poetry: WikiPoetryContent?
    
    init(id: Int, pid: Int, author: UserLite, content: String, image: String, date: Int, poetry: WikiPoetryContent?) {
        self.pid = pid
        self.author = author
        self.content = content
        self.image = image
        self.date = date
        self.poetry = poetry
        
        super.init(id: id)
    }
    
    static func parse(json: JSON) -> HomeHotPost {
        let data = json["data"]
        let poetry = WikiPoetryContent.parse(json: data["poetry"])
        return HomeHotPost(
            id: json["id"].intValue,
            pid: data["id"].intValue,
            author: UserLite.parse(json: data["author"]),
            content: data["content"].stringValue,
            image: data["image"].stringValue,
            date: data["date"].intValue,
            poetry: poetry.id.isEmpty ? nil : poetry
        )
    }
}
