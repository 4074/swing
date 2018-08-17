//
//  Mine.swift
//  yard
//
//  Created by wen on 2018/8/8.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import Foundation

struct FavoriteItem {
    var id: Int
    var author: UserLite
    var pids: [String]
    var name: String
    var description: String
    var privacy: Bool
    var followers: [Int]
}

struct UserLite {
    var id: Int
    var username: String
    var avatar: String
}

struct ReadHistoryItem {
    let uid: Int
    let title: String
    let description: String
    let type: ReadHistoryItemType
    let date: Int
    var content: Any
}

enum ReadHistoryItemType: String {
    case poetry = "poetry"
    case user = "user"
}
