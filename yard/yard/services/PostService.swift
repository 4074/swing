//
//  PostService.swift
//  yard
//
//  Created by wen on 2018/8/19.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import Foundation
import PromiseKit
import SwiftyJSON
import Alamofire

fileprivate enum urls: String {
    case create = "post/create"
    case list = "post/list"
    case like = "post/like"
    case comment = "post/comment"
}

class PostService {
    
    @discardableResult
    static func createPost(uid: Int, content: String, images: [URL] = [], poetry: WikiPoetryContent?) -> Promise<PostItem> {
        let url = urls.create.rawValue
        var params: [String: Any] = ["uid": uid, "content": content, "date": Utils.getTimestamp()]
        if let p = poetry {
            params["pid"] = p.id
        }
        return Request.upload(url, params: params, urls: images).then{ result -> PostItem in
            var images = [String]()
            let item = result["post"]
            
            for (_, i) in item["images"] {
                images.append(i.stringValue)
            }
            
            let poetry = WikiService.getPoetryContentFromJSON(json: item["poetry"])
            
            var likes = [UserLite]()
            for (_, l) in item["likes"] {
                likes.append(UserLite.parse(json: l))
            }
            
            var comments = [Comment]()
            for (_, l) in item["comments"] {
                comments.append(Comment.parse(json: l))
            }
            
            return PostItem(
                id: item["id"].intValue,
                author: UserLite.parse(json: item["author"]),
                content: item["content"].stringValue,
                images: images,
                poetry: poetry.id.isEmpty ? nil : poetry,
                date: item["date"].intValue,
                likes: likes,
                comments: comments
            )
            
        }
    }
    
    static func loadList() -> Promise<[PostItem]> {
        let url = urls.list.rawValue
        return Request.post(url).then{ result -> [PostItem] in
            var list = [PostItem]()
            
            for (_, item) in result["list"] {
                var images = [String]()
                
                for (_, i) in item["images"] {
                    images.append(i.stringValue)
                }
                
                let poetry = WikiService.getPoetryContentFromJSON(json: item["poetry"])
                
                var likes = [UserLite]()
                for (_, l) in item["likes"] {
                    likes.append(UserLite.parse(json: l))
                }
                
                var comments = [Comment]()
                for (_, l) in item["comments"] {
                    comments.append(Comment.parse(json: l))
                }
                
                list.append(
                    PostItem(
                        id: item["id"].intValue,
                        author: UserLite.parse(json: item["author"]),
                        content: item["content"].stringValue,
                        images: images,
                        poetry: poetry.id.isEmpty ? nil : poetry,
                        date: item["date"].intValue,
                        likes: likes,
                        comments: comments
                    )
                )
            }
            return list
        }
    }
    
    static func likePost(uid: Int, id: Int, like: Bool) -> Promise<Bool> {
        return Request.post(urls.like.rawValue, params: ["uid": uid, "id": id, "like": like, "time": Utils.getTimestamp()]).then{ response -> Bool in
            return true
        }
    }
    
    static func commentPost(uid: Int, id: Int, content: String) -> Promise<Comment> {
        let time = Utils.getTimestamp()
        return Request.post(urls.comment.rawValue, params: ["uid": uid, "id": id, "content": content, "time": time]).then{ response -> Comment in
            let comment = response["comment"]
            return Comment.parse(json: comment)
        }
    }
}
