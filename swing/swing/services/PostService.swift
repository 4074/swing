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
    case upload = "post/upload"
    case remove = "post/remove"
    case list = "post/list"
    case detail = "post/detail"
    case like = "post/like"
    case comment = "post/comment"
    case comments = "post/comments"
    case view = "post/view"
}

class PostService {
    
    static func createPost(uid: Int, content: String, images: [URL] = [], imageSizes: [CGSize], poetry: WikiPoetryContent?) -> Promise<PostItem> {
        let url = urls.create.rawValue
        let imageString = images.map { u -> String in
            return u.absoluteString
        }
        var sizes = [[String: Int]]()
        for s in imageSizes {
            sizes.append(["w": Int(s.width), "h": Int(s.height)])
        }
        
        var params: [String: Any] = [
            "uid": uid,
            "content": content,
            "thumbnails": imageString,
            "images": imageString,
            "imageSizes": sizes,
            "date": Utils.getTimestamp()
        ]
        if let p = poetry {
            params["pid"] = p.id
        }
        
        return Request.post(url, params: params).map{ result -> PostItem in
            return PostItem.parse(json: result["post"])
        }
    }
    
    static func removePost(uid: Int, id: Int) -> Promise<Void> {
        return Request.post(urls.remove.rawValue, params: ["uid": uid, "id": id]).map{ _ -> Void in }
    }
    
    static func uploadImage(id: Int, images: [RequestUploadFileItem] = []) -> Promise<PostItem> {
        let url = urls.upload.rawValue
        let params: [String: Any] = ["id": id]

        return Request.upload(url, params: params, files: images).map{ result -> PostItem in
            return PostItem.parse(json: result["post"])
        }
    }
    
    static func loadList(uid: Int? = nil, reason: String, beforeDate: Int? = nil, afterDate: Int? = nil) -> Promise<[PostItem]> {
        let url = urls.list.rawValue
        var params: [String: Any] = ["reason": reason]
        if let u = uid {
            params["uid"] = u
        }
        if let b = beforeDate {
            params["beforeDate"] = b
        }
        if let a = afterDate {
            params["afterDate"] = a
        }
        return Request.post(url, params: params).map{ result -> [PostItem] in
            var list = [PostItem]()
            
            for (_, item) in result["list"] {
                list.append(
                    PostItem.parse(json: item)
                )
            }
            return list
        }
    }
    
    static func loadDetail(id: Int) -> Promise<PostItem> {
        let url = urls.detail.rawValue
        let params: [String: Any] = ["id": id]
        return Request.post(url, params: params).map{ result -> PostItem in
            return PostItem.parse(json: result["post"])
        }
    }
    
    static func likePost(uid: Int, id: Int, like: Bool) -> Promise<Bool> {
        return Request.post(urls.like.rawValue, params: ["uid": uid, "id": id, "like": like, "time": Utils.getTimestamp()]).map{ response -> Bool in
            return true
        }
    }
    
    static func commentPost(uid: Int, rid: String, content: String, cid: Int = 0, reply: Int = 0) -> Promise<Comment> {
        let time = Utils.getTimestamp()
        return Request.post(urls.comment.rawValue, params: [
            "uid": uid,
            "rid": rid,
            "content": content,
            "time": time,
            "cid": cid,
            "reply": reply
        ]).map{ response -> Comment in
            let comment = response["comment"]
            return Comment.parse(json: comment)
        }
    }
    
    static func loadComments(id: Int, lastId: Int) -> Promise<(comments: [Comment], lastId: Int, hasMore: Bool)> {
        return Request.post(urls.comments.rawValue, params: ["id": id, "lastId": lastId]).map{ response -> (comments: [Comment], lastId: Int, hasMore: Bool) in
            var comments = [Comment]()
            
            for (_, item) in response["comments"] {
                comments.append(Comment.parse(json: item))
            }
            
            return (comments, response["lastId"].intValue, response["hasMore"].boolValue)
        }
    }
    
    static func viewPost(id: Int, uid: Int) -> Promise<JSON> {
        return Request.post(urls.view.rawValue, params: ["id": id, "uid": uid])
    }
}
