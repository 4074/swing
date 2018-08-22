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
    static func createPost(uid: Int, content: String, images: [URL] = []) -> Promise<JSON> {
        let url = urls.create.rawValue
        return Request.upload(url, params: ["uid": uid, "content": content, "date": Utils.getTimestamp()], urls: images)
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
                
                list.append(
                    PostItem(
                        author: MainService.getUserLiteFromJSON(json: item["author"]),
                        content: item["content"].stringValue,
                        images: images,
                        date: item["date"].intValue
                    )
                )
            }
            
            return list
        }
    }
}
