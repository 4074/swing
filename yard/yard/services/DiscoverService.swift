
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
        "pickup/list": "discover/pickup/list",
        "pickup/match": "discover/pickup/match",
        "pickup/pass": "discover/pickup/pass",
    ]
    
    static var pickupStore = [
        "matchIndex"
    ]
    
    static func loadHeadPoetry(params: [String: Any]) -> Promise<[[String]]> {
        return Request.post(urls["head_poetry"]!, params: params).then{ response -> [[String]] in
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
    
    static func loadPickupMatchList() -> Promise<[PickupMatch]> {
        return Request.post(urls["pickup/list"]!).then{ response -> [PickupMatch] in
            print(response)
            var result = [PickupMatch]()
            
            for (_, item) in response {
                result.append(
                    PickupMatch(
                        index: item["index"].intValue,
                        questions: [],
                        words: [],
                        got: item["got"].boolValue
                    )
                )
            }
            
            return result
        }
    }
    
    static func loadPickupMatch(index: Int) -> Promise<PickupMatch> {
        return Request.post(urls["pickup/match"]!, params: ["index": index]).then{ response -> PickupMatch in
            var questions = [PickupQuestion]()
            var words = [PickupWord]()
            
            for (_, item) in response["questions"] {
                questions.append(
                    PickupQuestion(
                        poetry: (id: item["poetry"]["id"].stringValue, title: item["poetry"]["title"].stringValue),
                        answer: item["answer"].stringValue,
                        got: item["got"].boolValue
                    )
                )
            }
            
            for (_, item) in response["words"] {
                words.append(
                    PickupWord(text: item.stringValue, active: true)
                )
            }
            
            return PickupMatch(
                index: response["index"].intValue,
                questions: questions,
                words: words,
                got: response["got"].boolValue
            )
        }
    }
    
    static func passPickupMatch(id: Int) -> Promise<Bool> {
        return Request.post(urls["pickup/pass"]!, params: ["id": id]).then{ response -> Bool in
            return true
        }
    }
}





