//
//  PickupService.swift
//  yard
//
//  Created by wen on 2018/10/22.
//  Copyright © 2018 wenfeng. All rights reserved.
//

import Foundation
import PromiseKit

fileprivate enum urls: String {
    case pickupList = "discover/pickup/list"
    case pickupMatch = "discover/pickup/match"
    case pickupPass = "discover/pickup/pass"
}


class PickupService {
    
    static var pickupStore = [
        "matchIndex"
    ]
    
    static func loadPickupMatchList() -> Promise<[PickupMatch]> {
        return Request.post(urls.pickupList.rawValue, params: ["uid": AuthServive.user?.id ?? -1]).then{ response -> [PickupMatch] in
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
    
    static func loadPickupMatch(uid: Int, index: Int) -> Promise<PickupMatch> {
        return Request.post(urls.pickupMatch.rawValue, params: ["uid": uid, "index": index]).then{ response -> PickupMatch in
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
    
    static func passPickupMatch(uid: Int, index: Int) -> Promise<Bool> {
        return Request.post(urls.pickupPass.rawValue, params: ["uid": uid, "index": index]).then{ response -> Bool in
            return true
        }
    }
}
