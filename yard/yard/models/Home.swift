//
//  Home.swift
//  yard
//
//  Created by wen on 2018/3/5.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import Foundation
import SwiftyJSON

struct HomePoem {
    let title: String
    let soul: [String]
    let author: String
}

struct HomeRecommendData {
    let image: String
    let content: String
    let author: String
}

struct HomeReadRank {
    let title: String
    let description: String
    let data: [HomeReadRankItem]
    
    static func parse(json: JSON) -> HomeReadRank {
        let json = json["data"]
        var data = [HomeReadRankItem]()
        
        for (_, item) in json["data"] {
            data.append(HomeReadRankItem.parse(json: item))
        }
        
        return HomeReadRank(
            title: json["title"].stringValue,
            description: json["description"].stringValue,
            data: data
        )
    }
}

struct HomeKr {
    let id: String
    let title: String
    let mode: HomeKrMode
    let description: String
    let author: String
    let content: [String]
    
    static func parse(json: JSON) -> HomeKr {
        let data = json["data"]
        var content = [String]()
        
        for (_, item) in data["content"] {
            content.append(item.stringValue)
        }
        
        return HomeKr(
            id: data["id"].stringValue,
            title: data["title"].stringValue,
            mode: data["mode"].stringValue == "朝" ? .m : .e,
            description: data["description"].stringValue,
            author: data["author"].stringValue,
            content: content
        )
    }
}

enum HomeKrMode: String {
    case m = "朝"
    case e = "夕"
}

struct HomeReadRankItem {
    let user: UserLite
    let score: Int
    let minute: Int
    
    static func parse(json: JSON) -> HomeReadRankItem {
        return HomeReadRankItem(
            user: UserLite.parse(json: json["user"]),
            score: json["score"].intValue,
            minute: json["minute"].intValue
        )
    }
}

struct HomeHotPost {
    let id: Int
    let author: UserLite
    let content: String
    let image: String
    let date: Int
    let poetry: WikiPoetryContent?
    
    static func parse(json: JSON) -> HomeHotPost {
        let data = json["data"]
        let poetry = WikiService.getPoetryContentFromJSON(json: data["poetry"])
        return HomeHotPost(
            id: data["id"].intValue,
            author: UserLite.parse(json: data["author"]),
            content: data["content"].stringValue,
            image: data["image"].stringValue,
            date: data["date"].intValue,
            poetry: poetry.id.isEmpty ? nil : poetry
        )
    }
}
