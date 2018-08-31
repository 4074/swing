//
//  MineService.swift
//  yard
//
//  Created by wen on 2018/8/8.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import Foundation
import PromiseKit
import SwiftyJSON

fileprivate enum urls: String {
    case save_favorite = "poetry/save_favorite"
    case remove_favorite = "poetry/remove_favorite"
    case favorite_list = "poetry/favorite_list"
    case follow_favorite_list = "mine/follow_favorite_list"
    case follow_favorite = "mine/follow_favorite"
    case favorite_poetry = "poetry/favorite_poetry"
    case favorite_poetry_list = "poetry/favorite_poetry_list"
    case favorite_follow_list = "poetry/favorite_follow_list"
    
    case read_history_list = "mine/read_history_list"
}

class MineService {
    
    static func loadPoetryFavoriteList(uid: Int) -> Promise<[FavoriteItem]> {
        let url = urls.favorite_list.rawValue
        
        return Request.post(url, params: ["uid": uid]).then{ result -> [FavoriteItem] in
            var list = [FavoriteItem]()
            
            for (_, item) in result {
                list.append(
                    getFavoriteItemFromJSON(json: item)
                )
            }
            
            return list
        }
    }
    
    static func loadFollowFavoriteList(uid: Int) -> Promise<[FavoriteItem]> {
        let url = urls.follow_favorite_list.rawValue
        
        return Request.post(url, params: ["uid": uid]).then{ result -> [FavoriteItem] in
            var list = [FavoriteItem]()
            
            for (_, item) in result {
                list.append(
                    getFavoriteItemFromJSON(json: item)
                )
            }
            
            return list
        }
    }
    
    static func loadFavoriteFollowList(uid: Int, keyword: String, offset: Int) -> Promise<[FavoriteItem]> {
        let url = urls.favorite_follow_list.rawValue
        
        return Request.post(url, params: ["uid": uid, "keyword": keyword, "offset": offset]).then{ result -> [FavoriteItem] in
            var list = [FavoriteItem]()
            
            for (_, item) in result {
                list.append(
                    getFavoriteItemFromJSON(json: item)
                )
            }
            
            return list
        }
    }
    
    static func loadFavoritePoetry(id: Int) -> Promise<[WikiPoetrySummaryItem]> {
        let url = urls.favorite_poetry_list.rawValue
        
        return Request.post(url, params: ["id": id]).then{ result -> [WikiPoetrySummaryItem] in
            var list = [WikiPoetrySummaryItem]()
            
            for (_, item) in result {
                list.append(
                    WikiPoetrySummaryItem(
                        id: item["_id"].stringValue,
                        title: item["title"].stringValue,
                        description: item["description"].stringValue,
                        author: item["author"].stringValue,
                        dynasty: item["dynasty"].stringValue
                    )
                )
            }
            
            return list
        }
    }
    
    static func savePoetryFavorite(source: FavoriteItem) -> Promise<FavoriteItem> {
        let url = urls.save_favorite.rawValue
        
        return Request.post(url, params: [
            "id": source.id,
            "uid": source.author.id,
            "pids": source.pids,
            "name": source.name,
            "description": source.description,
            "privacy": source.privacy
        ]).then{ result -> FavoriteItem in
            return getFavoriteItemFromJSON(json: result)
        }
    }
    
    static func removePoetryFavorite(source: FavoriteItem) -> Promise<Void> {
        let url = urls.remove_favorite.rawValue
        
        return Request.post(url, params: ["id": source.id]).then{ result -> Void in}
    }
    
    static func getFavoriteItemFromJSON(json: JSON) -> FavoriteItem {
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
            author: MainService.getUserLiteFromJSON(json: json["author"]),
            pids: pids,
            name: json["name"].stringValue,
            description: json["description"].stringValue,
            privacy: json["privacy"].boolValue,
            followers: followers
        )
    }
    
    static func setFavoritePoetry(pid: String, addIds: [Int], removeIds: [Int]) -> Promise<Void> {
        let url = urls.favorite_poetry.rawValue
        
        return Request.post(url, params: ["pid": pid, "addIds": addIds, "removeIds": removeIds]).then{ result -> Void in}
    }
    
    static func followFavorite(uid: Int, id: Int, follow: Bool) -> Promise<FavoriteItem> {
        let url = urls.follow_favorite.rawValue
        
        return Request.post(url, params: ["uid": uid, "id": id, "follow": follow]).then{ result -> FavoriteItem in
            return getFavoriteItemFromJSON(json: result)
        }
    }
    
    static func loadReadHistory(uid: Int, type: String = "", limit: Int = 100) -> Promise<[ReadHistoryItem]> {
        let url = urls.read_history_list.rawValue
        
        return Request.post(url, params: ["uid": uid, "type": type, "limit": limit]).then{ result -> [ReadHistoryItem] in
            var list = [ReadHistoryItem]()
            
            for (_, item) in result {
                if let type = ReadHistoryItemType(rawValue: item["type"].stringValue) {
                    var content: Any = ""
                    switch type {
                    case .poetry:
                        content = WikiPoetrySummaryItem(
                            id: item["content"]["_id"].stringValue,
                            title: item["content"]["title"].stringValue,
                            description: item["content"]["description"].stringValue,
                            author: item["content"]["author"].stringValue,
                            dynasty: item["content"]["dynasty"].stringValue
                        )
                    default:
                        break
                    }
                    
                    let data = ReadHistoryItem(
                        uid: item["uid"].intValue,
                        title: item["title"].stringValue,
                        description: item["description"].stringValue,
                        type: type,
                        date: item["date"].intValue,
                        content: content
                    )
                    
                    list.append(data)
                }
            }
            
            return list
        }
    }
}
