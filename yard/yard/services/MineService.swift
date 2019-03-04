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
    case user = "mine/user"
    case userIndicator = "mine/user-indicator"
    case userSummary = "mine/user-summary"
    
    case saveUserInfo = "auth/save-user-info"
    case saveUserMobile = "auth/save-user-mobile"
    case usernameEditable = "auth/username-editable"
    
    case locations = "mine/province"
    
    case upload = "mine/upload"
    
    case followUser = "mine/follow-user"
    case followList = "mine/follow-list"
    
    case notify = "mine/notify"
    case hasBadge = "mine/has-badge"
}

class MineService {
    
    static func loadPoetryFavoriteList(uid: Int) -> Promise<[FavoriteItem]> {
        let url = urls.favorite_list.rawValue
        
        return Request.post(url, params: ["uid": uid]).then{ result -> [FavoriteItem] in
            var list = [FavoriteItem]()
            
            for (_, item) in result {
                list.append(
                    FavoriteItem.parse(json: item)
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
                    FavoriteItem.parse(json: item)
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
                    FavoriteItem.parse(json: item)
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
            return FavoriteItem.parse(json: result)
        }
    }
    
    static func removePoetryFavorite(source: FavoriteItem) -> Promise<Void> {
        let url = urls.remove_favorite.rawValue
        
        return Request.post(url, params: ["id": source.id]).then{ result -> Void in}
    }
    
    static func setFavoritePoetry(pid: String, addIds: [Int], removeIds: [Int]) -> Promise<Void> {
        let url = urls.favorite_poetry.rawValue
        
        return Request.post(url, params: ["pid": pid, "addIds": addIds, "removeIds": removeIds]).then{ result -> Void in}
    }
    
    static func followFavorite(uid: Int, id: Int, follow: Bool) -> Promise<FavoriteItem> {
        let url = urls.follow_favorite.rawValue
        
        return Request.post(url, params: ["uid": uid, "id": id, "follow": follow]).then{ result -> FavoriteItem in
            return FavoriteItem.parse(json: result)
        }
    }
    
    static func loadReadHistory(uid: Int, type: String = "", limit: Int = 100) -> Promise<[ReadHistoryItem]> {
        let url = urls.read_history_list.rawValue
        
        return Request.post(url, params: ["uid": uid, "type": type, "limit": limit]).then{ result -> [ReadHistoryItem] in
            var list = [ReadHistoryItem]()
            
            for (_, item) in result {
                list.append(ReadHistoryItem.parse(json: item))
            }
            
            return list
        }
    }
    
    static func loadUser(id: Int) -> Promise<User> {
        return Request.post(urls.user.rawValue, params: ["id": id]).then{ result -> User in
            return User.parse(json: result["user"])
        }
    }
    
    static func loadUserIndicator(id: Int) -> Promise<UserIndicator> {
        return Request.post(urls.userIndicator.rawValue, params: ["id": id]).then{ result -> UserIndicator in
            return UserIndicator.parse(json: result)
        }
    }
    
    static func loadUserSummary(id: Int) -> Promise<UserSummary> {
        return Request.post(urls.userSummary.rawValue, params: ["id": id]).then{ result -> UserSummary in
            return UserSummary.parse(json: result)
        }
    }
    
    static func saveUserInfo(id: Int, key: String, value: String, old: String = "") -> Promise<User> {
        return Request.post(urls.saveUserInfo.rawValue, params: ["id": id, "key": key, "value": value, "old": old]).then{ result -> User in
            return User.parse(json: result["user"])
        }
    }
    
    static func loadUsernameEditable(id: Int) -> Promise<(editable: Bool, message: String)> {
        return Request.post(urls.usernameEditable.rawValue, params: ["id": id]).then{ result -> (editable: Bool, message: String) in
            return (
                result["editable"].boolValue,
                result["message"].stringValue
            )
        }
    }
    
    static func loadProvince() -> Promise<[LocationGroup]> {
        return Request.post(urls.locations.rawValue).then{ result -> [LocationGroup] in
            var list = [LocationGroup]()
            for (_, item) in result["province"] {
                list.append(LocationGroup.parse(json: item))
            }
            return list
        }
    }
    
    static func upload(id: Int, type: String, image: RequestUploadFileItem) -> Promise<String> {
        let url = urls.upload.rawValue
        let params: [String: Any] = ["id": id, "type": type]
        
        return Request.upload(url, params: params, files: [image]).then{ result -> String in
            return result["url"].stringValue
        }
    }
    
    static func followUser(uid: Int, id: Int, follow: Bool) -> Promise<Void> {
        let params: [String: Any] = ["uid": uid, "id": id, "follow": follow]
        return Request.post(urls.followUser.rawValue, params: params).then{_ -> Void in }
    }
    
    static func loadFollowList(uid: Int, users: [UserLite] = []) -> Promise<(from: [UserForFollow], to: [UserForFollow])> {
        let url = urls.followList.rawValue
        let params: [String: Any] = ["uid": uid, "users": users.map({ (u) -> Int in
            return u.id
        })]
        return Request.post(url, params: params).then{ result -> (from: [UserForFollow], to: [UserForFollow]) in
            var from = [UserForFollow]()
            var to = [UserForFollow]()
            
            for (_, item) in result["from"] {
                from.append(UserForFollow.parse(json: item))
            }
            for (_, item) in result["to"] {
                to.append(UserForFollow.parse(json: item))
            }
            
            return (from, to)
        }
    }
    
    static func hasBadge(uid: Int) -> Promise<Bool> {
        let params: [String: Any] = ["uid": uid]
        return Request.post(urls.hasBadge.rawValue, params: params).then{ result -> Bool in
            return result["has"].boolValue
        }
    }
}
