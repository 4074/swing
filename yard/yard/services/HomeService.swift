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
        return Request.post(url).then { data -> [Any] in
            var result = [Any]()
            
            for (_, item) in data["list"] {
                if item["type"] == "recommend" {
                    result.append(HomeRecommendData(
                        image: item["image"].stringValue,
                        content: item["content"].stringValue,
                        author: item["author"].stringValue
                    ))
                }
            }
            
            return result
        }
    }
}
