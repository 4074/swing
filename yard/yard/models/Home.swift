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
    let title: String
    let mode: HomeKrMode
    let description: String
    let author: String
    let content: [String]
    
    static func parse(json: JSON) -> HomeKr {
        var content = [String]()
        
        for (_, item) in json["content"] {
            content.append(item.stringValue)
        }
        
        return HomeKr(
            title: json["title"].stringValue,
            mode: json["mode"].stringValue == "朝" ? .m : .e,
            description: json["description"].stringValue,
            author: json["author"].stringValue,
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
