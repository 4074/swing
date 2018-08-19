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

class PostService {
    static let urls = [
        "create": "post/create"
    ]
    
    @discardableResult
    static func createPost(uid: Int, content: String, images: [URL] = []) -> Promise<JSON> {
        let url = urls["create"]!
        return Request.upload(url, params: ["uid": uid, "content": content, "date": Utils.getTimestamp()], urls: images)
    }
}
