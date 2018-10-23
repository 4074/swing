
//
//  DiscoverService.swift
//  yard
//
//  Created by wen on 2018/3/26.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import Foundation
import PromiseKit

fileprivate enum urls: String {
    case headPoetry = "discover/create_poetry"
}


class DiscoverService {
    
    static func loadHeadPoetry(params: [String: Any]) -> Promise<[[String]]> {
        return Request.post(urls.headPoetry.rawValue, params: params).then{ response -> [[String]] in
            var result = [[String]]()
            for (_, item) in response["poetry"] {
                var paragraghs = [String]()
                for (_, p) in item {
                    paragraghs.append(p.stringValue)
                }
                
                result.append(paragraghs)
            }
            
            return result
        }
    }
    
}
