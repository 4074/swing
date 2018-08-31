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
}

class PostService {
    
    @discardableResult
    static func createPost(uid: Int, content: String, images: [URL] = [], poetry: WikiPoetryContent?) -> Promise<JSON> {
        let url = urls.create.rawValue
        var params: [String: Any] = ["uid": uid, "content": content, "date": Utils.getTimestamp()]
        if let p = poetry {
            params["pid"] = p.id
        }
        return Request.upload(url, params: params, urls: images)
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
                
                list.append(
                    PostItem(
                        author: MainService.getUserLiteFromJSON(json: item["author"]),
                        content: item["content"].stringValue,
                        images: images,
                        poetry: poetry.id.isEmpty ? nil : poetry,
                        date: item["date"].intValue
                    )
                )
            }
            
            return list
        }
    }
}
