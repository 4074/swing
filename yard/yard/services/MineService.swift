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
    case favorite_list = "poetry/favorite_list"
    case favorite_poetry = "poetry/favorite_poetry"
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
    
    static func savePoetryFavorite(source: FavoriteItem) -> Promise<FavoriteItem> {
        let url = urls.save_favorite.rawValue
        
        return Request.post(url, params: [
            "id": source.id,
            "uid": source.uid,
            "pids": source.pids,
            "name": source.name,
            "description": source.description,
            "privacy": source.privacy
        ]).then{ result -> FavoriteItem in
            return getFavoriteItemFromJSON(json: result)
        }
    }
    
    static func getFavoriteItemFromJSON(json: JSON) -> FavoriteItem {
        var pids = [String]()
        do {
            try pids = JSONDecoder().decode([String].self, from: json["pids"].rawData())
        } catch {}
        return FavoriteItem(
            id: json["id"].intValue,
            uid: json["uid"].intValue,
            pids: pids,
            name: json["name"].stringValue,
            description: json["description"].stringValue,
            privacy: json["privacy"].boolValue
        )
    }
    
    static func setFavoritePoetry(pid: String, addIds: [Int], removeIds: [Int]) -> Promise<Void> {
        let url = urls.favorite_poetry.rawValue
        
        return Request.post(url, params: ["pid": pid, "addIds": addIds, "removeIds": removeIds]).then{ result -> Void in}
    }
}
