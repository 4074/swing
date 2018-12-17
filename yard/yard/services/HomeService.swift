//
//  HomeService.swift
//  yard
//
//  Created by wen on 2018/7/29.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import Foundation
import PromiseKit
import SwiftyJSON

class HomeServive {
    
    static let urls = [
        "list": "home/list",
    ]
    
    static func loadList() -> Promise<[Any]> {
        let url = urls["list"]!
        var params: [String: Any] = [:]
        if let user = AuthServive.user {
            params["uid"] = user.id
        }
        return Request.post(url, params: params).then { data -> [Any] in
            var result = [Any]()
            
            for (_, item) in data["list"] {
                let type = item["type"].stringValue
                if type == "recommend" {
                    result.append(HomeRecommendData(
                        image: item["image"].stringValue,
                        content: item["content"].stringValue,
                        author: item["author"].stringValue
                    ))
                } else if type == "readRank" {
                    result.append(HomeReadRank.parse(json: item))
                } else if type == "kr" {
                    result.append(HomeKr.parse(json: item))
                } else if type == "hotPost" {
                    result.append(HomeHotPost.parse(json: item))
                }
            }
            
            return result
        }
    }
}
