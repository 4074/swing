//
//  Discover.swift
//  yard
//
//  Created by wen on 2018/3/26.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import Foundation
import SwiftyJSON

struct DiscoverApplication {
    let key: String
    let name: String
    let tag: String
}

struct PickupWord {
    let text: String
    var active: Bool
}

struct PickupQuestion {
    let poetry: (id: String, title: String)
    let answer: String
    let got: Bool
}

struct PickupMatch {
    let index: Int
    let questions: [PickupQuestion]
    var words: [PickupWord]
    var got: Bool
}

struct PostItem {
    let id: Int
    let author: UserLite
    let content: String
    let thumbnails: [String]
    let images: [String]
    let imageSizes: [CGSize]
    let poetry: WikiPoetryContent?
    let date: Int
    var likes: [UserLite]
    var comments: [Comment]
    var local: Bool
    var link: String
    
    static func parse(json: JSON) -> PostItem {
        var thumbnails = [String]()
        var images = [String]()
        var imageSizes = [CGSize]()
        
        for (_, i) in json["thumbnails"] {
            thumbnails.append(i.stringValue)
        }
        
        for (_, i) in json["images"] {
            images.append(i.stringValue)
        }
        
        for (_, i) in json["imageSizes"] {
            imageSizes.append(CGSize(width: i["w"].intValue, height: i["h"].intValue))
        }
        
        let poetry = WikiPoetryContent.parse(json: json["poetry"])
        
        var likes = [UserLite]()
        for (_, l) in json["likes"] {
            likes.append(UserLite.parse(json: l))
        }
        
        var comments = [Comment]()
        for (_, l) in json["comments"] {
            comments.append(Comment.parse(json: l))
        }
        
        return PostItem(
            id: json["id"].intValue,
            author: UserLite.parse(json: json["author"]),
            content: json["content"].stringValue,
            thumbnails: thumbnails,
            images: images,
            imageSizes: imageSizes,
            poetry: poetry.id.isEmpty ? nil : poetry,
            date: json["date"].intValue,
            likes: likes,
            comments: comments,
            local: json["local"].boolValue,
            link: json["link"].stringValue
        )
    }
}


