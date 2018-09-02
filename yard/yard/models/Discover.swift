//
//  Discover.swift
//  yard
//
//  Created by wen on 2018/3/26.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import Foundation

struct DiscoverApplication {
    let key: String
    let name: String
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
    let got: Bool
}

struct PostItem {
    let id: Int
    let author: UserLite
    let content: String
    let images: [String]
    let poetry: WikiPoetryContent?
    let date: Int
    var likes: [UserLite]
    var comments: [Comment]
}


