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
    
    static func loadList(beforeId: Int? = nil, afterId: Int? = nil) -> Promise<[HomeCard]> {
        let url = urls["list"]!
        var params: [String: Any] = [:]
        if let user = AuthServive.user {
            params["uid"] = user.id
        }
        if let b = beforeId {
            params["beforeId"] = b
        }
        if let a = afterId {
            params["afterId"] = a
        }
        
        return Request.post(url, params: params).then { data -> [HomeCard] in
            var result = [HomeCard]()
            
            for (_, item) in data["list"] {
                let type = item["type"].stringValue
                if type == "readRank" {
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
