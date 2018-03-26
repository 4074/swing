
//
//  DiscoverService.swift
//  yard
//
//  Created by wen on 2018/3/26.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import Foundation
import PromiseKit

class DiscoverService {
    static let urls = [
        "head_poetry": "discover/create_poetry",
    ]
    
    static func loadHeadPoetry(params: [String: Any]) -> Promise<[String]> {
        return Request.post(urls["head_poetry"]!, params: params).then{ response -> [String] in
            print(response)
            var paragraghs = [String]()
            for (_, p) in response["poetry"] {
                paragraghs.append(p.stringValue)
            }
            return paragraghs
        }
    }
}
