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
            let rank = HomeReadRank(
                title: "阅读排行",
                description: "10.1 ~ 10.7 诗词阅读时间",
                data: [
                    HomeReadRankItem(
                        user: AuthServive.user!.toLite(),
                        score: 1,
                        minute: 345
                    ),
                    HomeReadRankItem(
                        user: AuthServive.user!.toLite(),
                        score: 2,
                        minute: 302
                    ),
                    HomeReadRankItem(
                        user: AuthServive.user!.toLite(),
                        score: 3,
                        minute: 209
                    ),
                    HomeReadRankItem(
                        user: AuthServive.user!.toLite(),
                        score: 4,
                        minute: 100
                    ),
                    HomeReadRankItem(
                        user: AuthServive.user!.toLite(),
                        score: 5,
                        minute: 73
                    ),
                    HomeReadRankItem(
                        user: AuthServive.user!.toLite(),
                        score: 6,
                        minute: 54
                    )
                ]
            )
            result.insert(rank, at: 0)
            
            return result
        }
    }
}
